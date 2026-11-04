# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.advanced import Candles as _engine_Candles
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Pie as _engine_Pie
from plotengine.charts import Points as _engine_Points
from plotengine.design import design as _engine_design
import polars as pl



def line(n=12):
    return pl.DataFrame({"x": list(range(n)), "y": [float(i) for i in range(n)]})


def test_short_line_keeps_horizontal_navigator_and_native_toolbox():
    d = line()
    c = _engine_Lines(d, "x", "y")
    zoom = c.option["dataZoom"]
    assert [item["type"] for item in zoom] == ["inside", "slider"]
    assert all(item["filterMode"] == "none" for item in zoom)
    assert all("yAxisIndex" not in item for item in zoom)
    feature = c.option["toolbox"]["feature"]
    assert feature["dataView"]["readOnly"] is True
    assert feature["magicType"]["type"] == ["line", "bar", "stack"]
    assert c.option["tooltip"]["axisPointer"]["type"] == "cross"
    assert c.option["brush"]["brushLink"] == "all"
    assert list(feature)[-1] == "restore"
    assert c.data().equals(d)
    assert c.viewport()["x"]["enabled"] and not c.viewport()["y"]["enabled"]


def test_explicit_switches_win():
    d = line()
    assert not _engine_Lines(d, "x", "y", zoom=False).option.get("dataZoom")
    assert _engine_Lines(d, "x", "y", native={"toolbox": {"show": False}}).option["toolbox"]["show"] is False
    custom = _engine_Lines(d, "x", "y", native={"toolbox": {"feature": {"magicType": {"show": False}}}})
    assert custom.option["toolbox"]["feature"]["magicType"]["show"] is False
    typed = _engine_Lines(d, "x", "y", native={"toolbox": {"feature": {"magicType": {"type": ["line", "bar"]}}}})
    assert typed.option["toolbox"]["feature"]["magicType"]["type"] == ["line", "bar"]
    brushed = _engine_Lines(d, "x", "y", native={"brush": {"toolbox": ["lineX"]}})
    assert brushed.option["brush"]["toolbox"] == ["lineX"]
    quiet = _engine_Lines(d, "x", "y", design=_engine_design(interaction="quiet"))
    assert quiet.option["toolbox"]["show"] is False
    assert not quiet.option.get("dataZoom")


def test_family_and_series_count_choose_controls():
    many = pl.DataFrame({"x": [0, 1, 2] * 100, "group": [str(g) for g in range(100) for _ in range(3)], "y": [1.0, 2.0, 3.0] * 100})
    assert not _engine_Lines(many, "x", "y", group="group").option.get("dataZoom")
    two = pl.DataFrame({"x": list(range(8)), "a": [float(i) for i in range(8)], "b": [float(i + 1) for i in range(8)]})
    grouped = _engine_Lines(two, "x", ["a", "b"])
    assert any(z.get("type") == "slider" for z in grouped.option["dataZoom"])
    points = _engine_Points(line(8), "x", "y", legend="bottom")
    assert points.option["dataZoom"] and all(z["type"] == "inside" for z in points.option["dataZoom"])
    assert "magicType" not in points.option["toolbox"]["feature"]
    assert points.option["legend"]["bottom"] == 0
    bars = _engine_Bars(pl.DataFrame({"x": ["A", "B", "C"], "y": [1.0, 2.0, 3.0]}), "x", "y")
    assert not bars.option.get("dataZoom")
    assert bars.option["toolbox"]["feature"]["dataView"]["readOnly"] is True
    assert bars.option["tooltip"]["axisPointer"]["type"] == "cross"
    assert bars.option["toolbox"]["feature"]["magicType"]["type"] == ["line", "bar", "stack"]
    pie = _engine_Pie(pl.DataFrame({"name": ["A", "B"], "value": [1.0, 2.0]}), "name", "value")
    assert not pie.option.get("dataZoom")
    assert pie.option["toolbox"]["feature"]["dataView"]["readOnly"] is True
    assert "magicType" not in pie.option["toolbox"]["feature"]
    assert list(pie.option["toolbox"]["feature"])[-1] == "restore"
    candles = _engine_Candles(pl.DataFrame({
        "day": ["a", "b", "c"], "open": [1.0, 2.0, 3.0], "close": [1.2, 1.8, 2.5],
        "low": [0.8, 1.5, 2.2], "high": [1.4, 2.2, 3.1],
    }), "day")
    assert candles.option["toolbox"]["feature"]["dataView"]["readOnly"] is True
    assert "magicType" not in candles.option["toolbox"]["feature"]
    assert "brush" not in candles.option
