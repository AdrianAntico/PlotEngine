"""Publication work limits and correctness, including mutable inputs."""
import json
import polars as pl
import pytest
import plotengine as pe
from plotengine import basis
from plotengine._data import VIError
from plotengine.design import _chart_defaults
from plotengine._panels import ReaderPanel


def test_validation_cache_uses_complete_current_rows():
    basis._checked_small.cache_clear()
    opt = {"title": {"text": "One"}}
    basis.refuse(opt)
    basis.refuse(opt)
    assert basis._checked_small.cache_info().hits == 1
    opt["title"]["text"] = ["One", "Two"]
    with pytest.raises(VIError, match="CONFIG_INVALID"):
        basis.refuse(opt)
    opt["title"]["text"] = "One"
    basis.refuse(opt)
    assert basis._checked_small.cache_info().hits == 2


def test_default_composition_reuses_validated_registry():
    frame = pl.DataFrame({"x":["a","b"], "y":[1,2]})
    chart = pe.Bars(frame,"x","y")
    board = pe.Display([chart,chart],kind="board")
    assert board._designs is _chart_defaults()
    first = board._designs.inspect()
    first.clear()
    assert board._designs.inspect()
    assert pe.Mount(board)["charts"][0]["value"]["option"]["dataset"]


def test_separate_readers_keep_sandbox_and_content(monkeypatch):
    class Owner:
        @staticmethod
        def Open(path):
            return {"contract":"tableengine.table"}
        @staticmethod
        def Render(value):
            return '<p title="&amp;">A &amp; B</p>'
    monkeypatch.setattr("plotengine._panels._engine",lambda name: Owner)
    reader = ReaderPanel("TableEngine","{}")
    chart=pe.Display([reader],kind="board")
    default=pe.Mount(chart)
    raw=pe.Mount(chart,separate_readers=True)
    from html import escape
    assert raw["documents"]==[Owner.Render(None)]
    assert 'sandbox="allow-scripts allow-downloads allow-modals"' in raw["markup"]
    assert raw["markup"].replace('data-document="0"', 'srcdoc="'+escape(raw["documents"][0])+'"')==default["markup"]
    assert json.loads(raw["json"])["markup"]==raw["markup"]
    with pytest.raises(TypeError):
        pe.Mount(chart,separate_readers=1)


def test_bundle_reuses_only_exact_text_and_keeps_frame_attributes(monkeypatch):
    rendered = []

    class Text:
        @staticmethod
        def Open(path):
            return json.loads(path.read_text())

        @staticmethod
        def AssetParams(**kwargs):
            return kwargs

        @staticmethod
        def Render(value, AssetParams):
            rendered.append(value["title"])
            return '<script type="application/json" data-te-value>'+json.dumps(value)+'</script>'

    monkeypatch.setattr("plotengine._panels._engine",lambda name: Text)
    bundle = pe.ApplicationBundle()
    for title in ["One", "One", "Two"]:
        wire = json.dumps(dict(format="TextEngine", theme={"mode":"ink"}, title=title))
        panel = ReaderPanel("TextEngine",wire,link_by="group")
        display = pe.Display([panel],kind="board")
        result = bundle.mount(display)
        before, payload, after = result["documents"][0]
        assert json.loads(payload)["title"] == title
        assert 'data-pe-link="group"' in result["markup"]
        assert 'sandbox="allow-scripts allow-downloads allow-modals"' in result["markup"]
        assert before.endswith('data-te-value>') and after.startswith('</script>')
    assert rendered == ["One", "Two"]


def test_bundle_rejects_unknown_reader_contract():
    with pytest.raises(ValueError, match="companion reader format"):
        pe.ApplicationBundle._split("<script>broken</script>", "data-te-value")


def test_repeated_bars_keep_only_layout_and_rebind_current_rows(tmp_path, monkeypatch):
    from plotengine import _api_runtime as runtime
    from unittest.mock import patch
    monkeypatch.setattr(runtime._bar_local, "layouts", {}, raising=False)
    def draw(frame):
        return pe.Bars(frame, "Region", "Sales", animation=False,
                       LabelParams=pe.LabelParams(show=False),
                       TitleParams=pe.TitleParams(show=False),
                       ToolboxParams=pe.ToolboxParams(show=False),
                       DataZoomParams=pe.DataZoomParams(
                           SliderZoomParams=pe.SliderZoomParams(show=False)))
    initial = pl.DataFrame({"Region":["A","B","C"], "Sales":[1.,2.,3.]})
    latest = pl.DataFrame({"Region":["Z","D","E"], "Sales":[None,-0.,1/3]})
    first = draw(initial)
    template, = runtime._bar_local.layouts.values()
    assert not template._datasets and template._option["dataset"][0]["source"] == {}
    before = pe.Mount(first)["json"]
    with patch.object(runtime, "_remember_bar", side_effect=AssertionError("layout rebuilt")):
        hit = draw(latest)
    assert hit.data().equals(latest) and first.data().equals(initial)
    with patch.object(runtime, "_bar_key", return_value=None):
        fresh = draw(latest)
    assert pe.Mount(hit)["json"] == pe.Mount(fresh)["json"]
    assert hit.to_spec() == fresh.to_spec()
    path = tmp_path / "bars.json"
    pe.Save(hit, path)
    restored = pe.Open(path)
    assert restored.data().equals(latest)
    assert restored.option == fresh.option
    pe.Mount(hit)["charts"][0]["value"]["controls"]["registerTheme"]["theme"].clear()
    assert pe.Mount(first)["json"] == before == pe.Mount(draw(initial))["json"]


@pytest.mark.parametrize("height,unique", [(7,7),(8,8),(9,8),(9,9),(24,9),(25,9)])
def test_bar_layout_tracks_category_density_theme_and_overrides(height, unique, monkeypatch):
    from plotengine import _api_runtime as runtime
    monkeypatch.setattr(runtime._bar_local, "layouts", {}, raising=False)
    def frame(n,m):
        return pl.DataFrame({"g":[str(i%m) for i in range(n)],"y":list(range(n))})
    for n,m in [(9,8),(9,9),(8,8),(24,9),(25,9)]:
        pe.Bars(frame(n,m),"g","y")
    for name in ("nocturne","studio"):
        for visible in [False,True]:
            def make():
                return pe.Bars(frame(height,unique),"g","y",theme=name,
                               LabelParams=pe.LabelParams(show=visible))
            make()
            actual = pe.Mount(make())["json"]
            with monkeypatch.context() as ctx:
                ctx.setattr(runtime, "_bar_key", lambda *args: None)
                assert actual == pe.Mount(make())["json"]
    assert len(runtime._bar_local.layouts) <= 32


@pytest.mark.parametrize("bad,good,error", [
    (float("nan"),1.,"VI_NONFINITE"),(float("inf"),1.,"VI_NONFINITE"),
    (2**53,1,"VI_INTEGER")])
def test_bar_hit_still_validates_transport(bad,good,error):
    def draw(v):
        return pe.Bars(pl.DataFrame({"Place":["x"], "Total":[v]}),"Place","Total")
    draw(good)
    with pytest.raises(VIError, match=error):
        draw(bad)


def test_bar_cache_evicts_old_layouts_and_bypasses_custom_labels(monkeypatch):
    from plotengine import _api_runtime as runtime
    layouts = {}
    monkeypatch.setattr(runtime._bar_local, "layouts", layouts, raising=False)
    df = pl.DataFrame({"Place":["West","East"],"Total":[3,4]})
    for n in range(35):
        pe.Bars(df,"Place","Total", height=350+n)
    assert len(layouts) == 32
    original = tuple(layouts)
    custom = pe.Bars(df,"Place","Total",LabelParams=pe.LabelParams(position="inside"))
    assert pe.PlotOption(custom)["series"][0]["label"]["position"] == "inside"
    assert tuple(layouts) == original


@pytest.mark.parametrize("name", ["TextEngine", "DiagramEngine"])
def test_native_panel_keeps_detached_wire_and_revalidates_edits(name, monkeypatch):
    opened = []

    class Engine:
        @staticmethod
        def Open(source):
            opened.append(isinstance(source, dict))
            doc = source if isinstance(source, dict) else json.loads(source.read_text(encoding="utf8"))
            if doc.get("format") != name:
                raise ValueError("wrong owner")
            return doc

    monkeypatch.setattr("plotengine._panels._engine", lambda _: Engine)
    source = dict(format=name, items=["A \u2192 B"])
    panel = ReaderPanel.capture(source)
    source["items"].clear()
    panel.open_value(Engine)["items"].clear()
    assert panel.open_value(Engine)["items"] == ["A \u2192 B"]
    assert opened == [True]
    restored = ReaderPanel(**panel.to_spec()["args"])
    assert restored.open_value(Engine) == json.loads(panel.document)
    panel.document = "{}"
    with pytest.raises(ValueError, match="wrong owner"):
        panel.open_value(Engine)
    assert opened == [True, False, False]


def test_table_opens_once_from_bytes_and_never_retries_invalid_input():
    calls = []

    class Engine:
        @staticmethod
        def OpenBytes(wire):
            calls.append(wire)
            return json.loads(wire)

    panel = ReaderPanel("TableEngine", '{"label":"\u03b1"}')
    assert panel.open_value(Engine) == {"label": "\u03b1"}
    assert calls == [panel.document.encode()]
    panel.document = "{"
    with pytest.raises(json.JSONDecodeError):
        panel.open_value(Engine)
    assert calls[-1] == b"{"
