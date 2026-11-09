# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Forest as _engine_Forest
from plotengine.design import designs as _engine_designs
import math
import polars as pl



def _interval(chart):
    return next(series for series in chart.option["series"] if series.get("id") == "vi:interval")


def test_forest_keeps_supplied_rows_and_adapts_ink():
    rows = pl.DataFrame({
        "label": ["alpha", "signed"],
        "estimate": [1.25, -0.0],
        "lower": [1.1, -0.4],
        "upper": [1.4, 0.2],
    })
    chart = _engine_Forest(rows, "label", "estimate", "lower", "upper", reference=0, title="Supplied intervals", theme="studio", height=560)
    series = _interval(chart)
    assert series["data"][0] == [1.25, "alpha", 1.1, 1.4]
    assert math.copysign(1.0, series["data"][1][0]) == -1
    assert chart.option["yAxis"]["data"] == ["alpha", "signed"]
    assert chart.option["yAxis"]["inverse"] is True
    assert chart.option["animation"] is False
    assert series["itemStyle"]["color"].lower() == _engine_designs().get("studio")["colors"][0].lower()
    assert "dataInsideLength" in str(series["renderItem"])
    assert "n>80" in str(series["renderItem"])
    assert "palette" in str(series["renderItem"])
    assert "Estimate:" in str(chart.option["tooltip"]["formatter"])
    assert "Lower:" in str(chart.option["tooltip"]["formatter"])
    assert "Upper:" in str(chart.option["tooltip"]["formatter"])
    assert chart.option["graphic"][0]["children"][1]["style"]["text"] == "Supplied rows"
    assert any(child.get("style", {}).get("text") == "-0" for child in chart.option["graphic"][0]["children"])
    reference = next(item for item in chart.option["series"] if item.get("id") == "vi:reference")
    assert reference["markLine"]["data"] == [{"xAxis": 0}]
    assert reference["markLine"]["lineStyle"]["type"] == "dashed"
    assert reference["markLine"]["label"]["show"] is False
    assert chart.option["title"]["subtext"] == "supplied interval; level unspecified · Reference 0"
    held = _engine_Forest(rows, "label", "estimate", "lower", "upper", native={"series": [{"itemStyle": {"color": "#aa0000"}}], "yAxis": {"inverse": False}})
    assert _interval(held)["itemStyle"]["color"] == "#aa0000"
    assert "palette" not in str(_interval(held)["renderItem"])
    assert held.option["yAxis"]["inverse"] is False
    assert _interval(held)["data"][0][0] == 1.25
    long = _engine_Forest(
        pl.DataFrame({"label": ["North Atlantic winter station"], "estimate": [1.0], "lower": [0.5], "upper": [1.5]}),
        "label", "estimate", "lower", "upper", theme="editorial",
    )
    assert long.option["grid"]["left"] <= 24
    assert long.option["grid"]["containLabel"] is True
    assert long.option["yAxis"]["axisLabel"]["width"] == 132
    assert long.option["yAxis"]["data"] == ["North Atlantic winter station"]
    assert "\n" not in long.option["yAxis"]["data"][0]
    themed = chart._customize(theme="aurora")
    assert _interval(themed)["data"] == series["data"]
    assert _interval(themed)["itemStyle"]["color"].lower() == "#57f2cf"
    assert "Estimate:" in str(themed.option["tooltip"]["formatter"])
    painted = str(_interval(themed)["renderItem"]).lower()
    assert "#57f2cf" in painted
    assert "#2458a6" not in painted
    widths = [item.get("query", {}).get("maxWidth") for item in chart.option.get("media") or []]
    assert widths.count(980) == 1
    text_fills = {str(child.get("style", {}).get("fill", "")).lower() for child in themed.option["graphic"][0]["children"] if child.get("type") == "text"}
    assert "#f8fafc" in text_fills
    many = _engine_Forest(
        pl.DataFrame({"label": [f"r{i}" for i in range(30)], "estimate": list(range(30)), "lower": list(range(30)), "upper": [i + 1 for i in range(30)]}),
        "label", "estimate", "lower", "upper",
    )
    assert len(_interval(many)["data"]) == 30
    assert _interval(many)["data"][29][0] == 29


def test_omitted_forest_arguments_use_the_public_defaults():
    rows = pl.DataFrame({
        "label": [f"r{i}" for i in range(6)],
        "estimate": [1.25, -0.0, 0.4, 0.2, 0.1, -0.3],
        "lower": [0.8, -0.35, None, 0.0, -0.1, -0.5],
        "upper": [1.7, 0.2, None, 0.4, 0.3, -0.1],
    })
    bare = _engine_Forest(rows, "label", "estimate", "lower", "upper")
    studio = _engine_Forest(rows, "label", "estimate", "lower", "upper", theme="studio")
    night = _engine_Forest(rows, "label", "estimate", "lower", "upper", theme="nocturne")
    assert bare.height is None
    assert bare.option["title"]["text"] == "Supplied effect intervals"
    assert bare.option["title"]["subtext"] == "supplied interval; level unspecified"
    assert bare.option["xAxis"]["name"] == "estimate"
    assert _interval(bare)["data"][0][:4] == [1.25, "r0", 0.8, 1.7]
    assert math.copysign(1.0, _interval(bare)["data"][1][0]) == -1
    assert _interval(bare)["data"][2][2] is None
    assert all(item.get("id") != "vi:reference" for item in bare.option["series"])
    assert _interval(studio)["data"] == _interval(bare)["data"]
    assert _interval(studio)["itemStyle"]["color"].lower() == _engine_designs().get("studio")["colors"][0].lower()
    assert _interval(bare)["itemStyle"]["color"] == _interval(night)["itemStyle"]["color"]
    assert _interval(night)["data"] == _interval(bare)["data"]
    assert _interval(night)["itemStyle"]["color"].lower() == _engine_designs().get("nocturne")["colors"][0].lower()
    pinned = _engine_Forest(
        rows, "label", "estimate", "lower", "upper",
        reference=0, title="Supplied intervals", height=520, x_label="effect, supplied units",
        native={"series": [{"itemStyle": {"color": "#aa0000"}}]},
    )
    assert pinned.height == 520
    assert pinned.option["title"]["text"] == "Supplied intervals"
    assert pinned.option["title"]["subtext"] == "supplied interval; level unspecified · Reference 0"
    assert pinned.option["xAxis"]["name"] == "effect, supplied units"
    assert _interval(pinned)["itemStyle"]["color"] == "#aa0000"
    assert "palette" not in str(_interval(pinned)["renderItem"])
    assert _interval(pinned)["data"][0][0] == 1.25
