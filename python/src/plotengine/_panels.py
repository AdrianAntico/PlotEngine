"""Isolated reader panels. Owners validate, serialize and render their own objects."""
from html import escape
from importlib import import_module
from pathlib import Path
from tempfile import TemporaryDirectory

from .core import Chart
from ._data import VIError

_OWNERS = {"TableEngine", "TextEngine", "DiagramEngine"}


def owner(value):
    if isinstance(value, dict):
        if value.get("contract") == "tableengine.table":
            return "TableEngine"
        if value.get("format") in ("DiagramEngine", "DiagramEngineScene3D"):
            return "DiagramEngine"
        if value.get("format") == "TextEngine":
            return "TextEngine"


def _engine(name):
    if name not in _OWNERS:
        raise VIError("VI_DISPLAY: unknown panel engine")
    try:
        return import_module(name.lower())
    except ImportError as exc:
        raise VIError(f"VI_DISPLAY: install {name.lower()} to use this panel. {exc}") from exc


class ReaderPanel(Chart):
    """A native document in a layout slot, never an ECharts series."""
    def __init__(self, engine, document):
        super().__init__({})
        if not isinstance(engine, str) or engine not in _OWNERS or not isinstance(document, str):
            raise VIError("VI_DISPLAY: expected an owner and its saved document")
        self.engine = engine
        self.document = document

    @classmethod
    def capture(cls, value):
        name = owner(value)
        if not name:
            return value
        with TemporaryDirectory() as root:
            path = Path(root) / "panel.json"
            _engine(name).Save(value, path)
            return cls(name, path.read_text(encoding="utf8"))

    def to_spec(self):
        return dict(contract="plotengine.spec", version="1.0", family="reader_panel",
                    args=dict(engine=self.engine, document=self.document))

    def inspect(self):
        return dict(family="reader_panel", engine=self.engine)

    def _customize(self, **settings):
        # A PlotEngine theme applies to charts. Keep the owner's authored theme.
        return self

    def _replace_data(self, *args, **kwargs):
        raise VIError(f"VI_DISPLAY: edit the {self.engine} object and rebuild Display")

    def markup(self):
        engine = _engine(self.engine)
        with TemporaryDirectory() as root:
            path = Path(root) / "panel.json"
            path.write_text(self.document, encoding="utf8")
            value = engine.Open(path)
            if owner(value) != self.engine:
                raise VIError("VI_DISPLAY: expected a saved table, text or diagram")
            if value.get("format") == "DiagramEngineScene3D":
                html = path.with_suffix(".html")
                engine.Export(value, html)
                body = html.read_text(encoding="utf8")
            elif self.engine == "TableEngine":
                body = engine.Render(value)
            else:
                fragment = engine.Render(value, **({"mode":"reader"} if self.engine == "DiagramEngine" else {}))
                style = ""
                if self.engine == "TextEngine":
                    paper = "#101827" if value["theme"]["mode"] == "ink" else "#fff"
                    style = "body{padding:clamp(14px,4vw,32px);box-sizing:border-box;background:" + paper + "}"
                body = ('<!doctype html><meta charset="utf-8"><style>html,body{margin:0;height:100%}'
                        + style + '</style>' + str(fragment))
        title = value.get("title") or self.engine
        return ('<iframe data-pe-reader="' + self.engine + '" title="' + escape(str(title)) +
                '" style="border:0;display:block;width:100%;height:100%" sandbox="allow-scripts allow-downloads allow-modals"'
                ' allow="clipboard-write" srcdoc="' + escape(body) + '"></iframe>')
