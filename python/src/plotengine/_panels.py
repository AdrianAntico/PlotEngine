"""Isolated reader panels. Owners validate, serialize and render their own objects."""
import json
from html import escape
from functools import lru_cache
from importlib.resources import files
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


@lru_cache(maxsize=1)
def _reader_script():
    return files("plotengine").joinpath("assets/reader-link.js").read_text(encoding="utf8")


def _bridge():
    return "<script>" + _reader_script() + "</script>"


class ReaderPanel(Chart):
    """A native document in a layout slot, never an ECharts series."""
    def __init__(self, engine, document, link_by=None, link_aggregate=None, link_selection="single", link_points=None, link_marks=None):
        super().__init__({})
        if not isinstance(engine, str) or engine not in _OWNERS or not isinstance(document, str):
            raise VIError("VI_DISPLAY: expected an owner and its saved document")
        if link_selection not in ("single", "multiple"):
            raise VIError("Display.link_selection: choose single or multiple")
        self.link_selection = link_selection
        self.link_points = link_points
        self.link_marks = link_marks
        self.link_by = link_by
        self.link_aggregate = link_aggregate
        self.engine = engine
        self.document = document

    @classmethod
    def capture(cls, value):
        name = owner(value)
        if not name:
            return value
        if name == "TableEngine":
            return cls(name, _engine(name).ArchiveBytes(value).decode("utf8"))
        if name == "TextEngine" or value.get("format") == "DiagramEngine":
            # Both JSON readers accept native documents. Validate and detach before
            # retaining only the immutable wire, using the owners' Save whitespace.
            snapshot = _engine(name).Open(value)
            options = {"indent": 2} if name == "TextEngine" else {"separators": (",", ":")}
            wire = json.dumps(snapshot, ensure_ascii=False, allow_nan=False, **options) + "\n"
            panel = cls(name, wire)
            panel._captured = (name, wire)
            return panel
        with TemporaryDirectory() as root:
            path = Path(root) / "panel.json"
            _engine(name).Save(value, path)
            return cls(name, path.read_text(encoding="utf8"))

    def to_spec(self):
        return dict(contract="plotengine.spec", version="1.0", family="reader_panel",
                    args=dict(engine=self.engine, document=self.document, **({"link_by":self.link_by} if self.link_by else {}),
                              **({"link_aggregate":self.link_aggregate} if self.link_aggregate else {}),
                              **({"link_marks":self.link_marks} if self.link_marks else {}),
                              **({"link_points":self.link_points} if self.link_points else {}),
                              **({"link_selection":"multiple"} if self.link_selection=="multiple" else {})))

    def inspect(self):
        return dict(family="reader_panel", engine=self.engine)

    def _customize(self, **settings):
        # A PlotEngine theme applies to charts. Keep the owner's authored theme.
        return self

    def _replace_data(self, *args, **kwargs):
        raise VIError(f"VI_DISPLAY: edit the {self.engine} object and rebuild Display")

    def open_value(self, engine):
        # Only our own validated captures qualify. Restored or edited archives
        # go through the owner's file decoder, including its wire-level checks.
        if self.engine == "TableEngine" and hasattr(engine, "OpenBytes"):
            return engine.OpenBytes(self.document.encode("utf8"))
        name, wire = getattr(self, "_captured", (None, None))
        if self.engine == name and self.document is wire:
            return json.loads(wire)
        with TemporaryDirectory() as root:
            path = Path(root) / "panel.json"
            path.write_text(self.document, encoding="utf8")
            return engine.Open(path)

    def markup(self, documents=None):
        engine = _engine(self.engine)
        return self._markup(engine, self.open_value(engine), documents)

    def _markup(self, engine, value, documents):
        if owner(value) != self.engine:
            raise VIError("VI_DISPLAY: expected a saved table, text or diagram")
        if value.get("format") == "DiagramEngineScene3D":
            with TemporaryDirectory() as root:
                html = Path(root) / "panel.html"
                engine.Export(value, html)
                body = html.read_text(encoding="utf8")
        elif self.engine == "TableEngine":
            body = engine.Render(value)
            if self.link_by and self.link_selection != "multiple" and documents is None and len(body) > 3000000:
                # Compress only the inert data before nested HTML and JSON escaping.
                import base64
                import zlib
                start = 'id="te-grid-payload">'
                end = '</script>\n<script>TableEngineGrid.mount("te-grid");</script>'
                before, found, tail = body.partition(start)
                data, mounted, after = tail.partition(end)
                if found and mounted and len(data) > 1000000:
                    packed = base64.b64encode(zlib.compress(data.encode("utf8"), 1)).decode("ascii")
                    body = before + 'id="te-grid-payload" data-pe-packed>' + packed + '</script>' + after
        else:
            if self.engine == "DiagramEngine":
                fragment = engine.Render(value, mode="reader")
            elif documents is not None:
                fragment = engine.Render(value, AssetParams=engine.AssetParams(fonts="document"))
            else:
                fragment = engine.Render(value)
            style = ""
            if self.engine == "TextEngine":
                paper = "#101827" if value["theme"]["mode"] == "ink" else "#fff"
                style = "body{padding:clamp(14px,4vw,32px);box-sizing:border-box;background:" + paper + "}"
            body = ('<!doctype html><meta charset="utf-8"><style>html,body{margin:0;height:100%}'
                    + style + '</style>' + str(fragment))
        if self.link_by:
            body += _bridge()
        return self.frame(value.get("title"), documents, body)

    def frame(self, title, documents, body):
        link = ""
        if self.link_by:
            import json
            fields = self.link_by if isinstance(self.link_by, list) else [self.link_by]
            link = ' data-pe-link="' + escape(fields[0]) + '"'
            if len(fields) > 1:
                link += ' data-pe-fields="' + escape(json.dumps(fields)) + '"'
            if self.link_marks:
                link += ' data-pe-marks="' + escape(json.dumps(self.link_marks)) + '"'
            if self.link_points:
                link += ' data-pe-points="' + escape(json.dumps(self.link_points)) + '"'
            if self.link_selection == "multiple":
                link += ' data-pe-multiple="true"'
            if self.link_aggregate:
                link += ' data-pe-aggregate="' + escape(self.link_aggregate) + '"'
        title = title or self.engine
        if documents is None:
            source='srcdoc="' + escape(body) + '"'
        else:
            source='data-document="' + str(len(documents)) + '"'
            documents.append(body)
        return ('<iframe data-pe-reader="' + self.engine + '"' + link + ' title="' + escape(str(title)) +
                '" style="border:0;display:block;width:100%;height:100%" sandbox="allow-scripts allow-downloads allow-modals"'
                ' allow="clipboard-write" ' + source + '></iframe>')


def _mark_binding(option, fields, columns, supplied):
    """Resolve against the rendered mark order, never the table row order."""
    series = option.get("series", [])
    if len(series) == 4 and series[-1].get("id") == "supplied-compositions":
        series = series[-1:]
    if supplied is not None and len(series) == 1 and "data" not in series[0]:
        dataset = option.get("dataset", [])
        if isinstance(dataset, dict):
            dataset = [dataset]
        source = dataset[0].get("source") if len(dataset) == 1 else None
        if isinstance(source, dict) and source:
            series = [dict(series[0], data=[None] * len(next(iter(source.values()))))]
    if len(series) != 1 or not isinstance(series[0].get("data"), list):
        if supplied is not None:
            raise VIError("Display.link_marks requires one series with explicit data items")
        return None
    mark = series[0]
    kind = mark.get("type")
    if kind in ("surface", "line3D", "lines3D", "themeRiver"):
        raise VIError("Display.link_by requires discrete marks. Use Points3D for sampled coordinates.")

    def walk(items):
        for item in items:
            yield item
            if isinstance(item, dict):
                yield from walk(item.get("children") or [])

    rows = list(walk(mark["data"]))
    if supplied is not None:
        if not isinstance(supplied, dict) or len(supplied) != 1:
            raise VIError("Display.link_marks: supply {column: labels} for this plot")
        candidates = list(supplied.items())
    else:
        vectors = [[row.get(attr) if isinstance(row, dict) else None for row in rows]
                   for attr in ("id", "name")]
        if mark.get("coordinateSystem") == "calendar":
            vectors.append([row[0] for row in rows])
        if kind in ("bar", "line", "boxplot", "candlestick"):
            for axis in ("xAxis", "yAxis"):
                spec = option.get(axis) or {}
                if isinstance(spec, list):
                    spec = spec[0]
                if spec.get("type") == "category":
                    vectors.append(spec.get("data"))
        candidates = [(field, labels) for field in fields for labels in vectors]
    matches = []
    for field, labels in candidates:
        if (field in fields and rows and isinstance(labels, (tuple, list)) and len(labels) == len(rows)
                and all(isinstance(v, str) for v in labels) and set(labels) <= set(columns[field])
                and (field, labels) not in matches):
            matches.append((field, labels))
    if len(matches) != 1:
        raise VIError(f"Display.link_marks: supply one matching text key per {kind} mark, e.g. {{'Store': stores}} in the plot's slot")
    field, labels = matches[0]
    return dict(field=field, labels=list(labels), kind=kind)


def link_panels(charts, key, aggregate, selection, marks):
    if selection not in ("single", "multiple"):
        raise VIError("Display.link_selection: choose single or multiple")
    import json
    tables = [x for x in charts if isinstance(x, ReaderPanel) and x.engine == "TableEngine"]
    fields = list(key) if isinstance(key, (list, tuple)) else [key]
    if (not fields or not all(isinstance(k, str) and k.strip() for k in fields)
            or len(set(fields)) != len(fields) or len(tables) != 1):
        raise VIError("Display.link_by requires distinct text column names and one TableEngine table")
    if aggregate not in (None, "sum", "count", "mean", "min", "max"):
        raise VIError("Display.link_aggregate: choose sum, count, mean, min or max")
    table = json.loads(tables[0].document)
    for key in fields:
        keys = table["columns"].get(key, [])
        if (not keys or not all(isinstance(x, str) and x.strip() for x in keys)
                or len({x.lower() for x in keys}) != len(set(keys)) or table.get("suppressed")):
            raise VIError(f"Display.link_by: supply nonempty text keys with consistent casing in {key} and an unsuppressed table")
    used = set()
    tables[0].link_points = {}
    count = sum(not isinstance(item, ReaderPanel) for item in charts)
    if marks is not None and (not isinstance(marks, (tuple, list)) or len(marks) != count):
        raise VIError("Display.link_marks: give one entry per plot, omitting companion panels")
    bindings = []
    tables[0].link_marks = None
    for item in charts:
        if isinstance(item, ReaderPanel):
            if item.engine == "DiagramEngine" and json.loads(item.document)["format"] != "DiagramEngine":
                raise VIError("Display.link_by requires a 2D diagram")
            item.link_by = fields if len(fields) > 1 else fields[0]
            if item.engine == "TableEngine":
                item.link_aggregate = aggregate
                item.link_selection = selection
            continue
        option = item.option
        binding = _mark_binding(option, fields, table["columns"], marks[len(bindings)] if marks is not None else None)
        bindings.append(binding)
        if binding:
            tables[0].link_marks = bindings
            used.add(binding["field"])
            continue
        datasets = option.get("dataset", [])
        if isinstance(datasets, dict):
            datasets = [datasets]
        source = datasets[0].get("source") if len(datasets) == 1 else None
        series = option.get("series", [])
        if (isinstance(source, dict) and len(series) == 1
                and series[0].get("type") == "scatter" and "data" not in series[0]
                and series[0].get("viKeyDimension")):
            import polars as pl
            from ._data import identity
            ids = source[series[0]["viKeyDimension"]]
            matches = {}
            for field in fields:
                labels = list(dict.fromkeys(table["columns"][field]))
                encoded = identity(pl.DataFrame({field: labels}), [field])
                if set(encoded) == set(ids):
                    matches[field] = dict(zip(encoded, labels))
            if len(matches) != 1:
                raise VIError("Display.link_by: use Points(keys=...) matching exactly one linked text column")
            tables[0].link_points.update(matches)
            used.update(matches)
            continue
        key = fields[0]
        if len(fields) > 1:
            enc = option["series"][0].get("encode", {})
            matches = [k for k in fields if k in (enc.get("x"), enc.get("y"))]
            if len(matches) != 1:
                raise VIError("Display.link_by: put exactly one linked field on each chart's axes")
            key = matches[0]
            used.add(key)
        keys = table["columns"][key]
        values = source.get(key, []) if isinstance(source, dict) else []
        if (not isinstance(values, list) or len(values) != len(set(keys)) or not all(isinstance(k,str) for k in values)
                or set(values) != set(keys)
                or not option.get("series") or any("data" in s for s in option["series"])):
            raise VIError(f"Display.link_by: build each chart from a single dataset with the same {key} keys")
        if aggregate:
            for series in option["series"]:
                enc = series.get("encode", {})
                metric = enc.get("y") if enc.get("x") == key else enc.get("x") if enc.get("y") == key else None
                if not isinstance(metric, str) or metric not in source or (aggregate != "count" and
                        table["types"].get(metric) not in ("integer", "number")):
                    raise VIError(f"Display.link_aggregate: use {key} on one axis and a numeric table column on the other (count needs only the key)")
    if len(fields) > 1 and used != set(fields):
        raise VIError("Display.link_by: include a chart for each linked field")
