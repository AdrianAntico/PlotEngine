import math
import polars as pl
import visualization_intelligence as vi


def _interval(chart):
    return next(series for series in chart.option["series"] if series.get("id") == "vi:interval")


def test_forest_keeps_supplied_rows_and_adapts_ink():
    rows = pl.DataFrame({
        "label": ["alpha", "signed"],
        "estimate": [1.25, -0.0],
        "lower": [1.1, -0.4],
        "upper": [1.4, 0.2],
    })
    chart = vi.Forest(rows, "label", "estimate", "lower", "upper", reference=0, title="Supplied intervals", theme="studio", height=560)
    series = _interval(chart)
    assert series["data"][0] == [1.25, "alpha", 1.1, 1.4]
    assert math.copysign(1.0, series["data"][1][0]) == -1
    assert chart.option["yAxis"]["data"] == ["alpha", "signed"]
    assert chart.option["yAxis"]["inverse"] is True
    assert chart.option["animation"] is False
    assert series["itemStyle"]["color"].lower() == "#2458a6"
    assert "dataInsideLength" in str(series["renderItem"])
    assert "n>80" in str(series["renderItem"])
    reference = next(item for item in chart.option["series"] if item.get("id") == "vi:reference")
    assert reference["markLine"]["data"] == [{"xAxis": 0}]
    assert reference["markLine"]["lineStyle"]["type"] == "dashed"
    assert reference["markLine"]["label"]["show"] is False
    assert chart.option["title"]["subtext"] == "Reference 0"
    held = vi.Forest(rows, "label", "estimate", "lower", "upper", native={"series": [{"itemStyle": {"color": "#aa0000"}}], "yAxis": {"inverse": False}})
    assert _interval(held)["itemStyle"]["color"] == "#aa0000"
    assert held.option["yAxis"]["inverse"] is False
    assert _interval(held)["data"][0][0] == 1.25
    long = vi.Forest(
        pl.DataFrame({"label": ["North Atlantic winter station"], "estimate": [1.0], "lower": [0.5], "upper": [1.5]}),
        "label", "estimate", "lower", "upper", theme="editorial",
    )
    assert long.option["grid"]["left"] <= 24
    assert long.option["grid"]["containLabel"] is True
    assert long.option["yAxis"]["axisLabel"]["width"] == 132
    assert long.option["yAxis"]["data"] == ["North Atlantic winter station"]
    assert "\n" not in long.option["yAxis"]["data"][0]
    themed = chart.customize(theme="aurora")
    assert _interval(themed)["data"] == series["data"]
    assert _interval(themed)["itemStyle"]["color"].lower() == "#57f2cf"
    many = vi.Forest(
        pl.DataFrame({"label": [f"r{i}" for i in range(30)], "estimate": list(range(30)), "lower": list(range(30)), "upper": [i + 1 for i in range(30)]}),
        "label", "estimate", "lower", "upper",
    )
    assert len(_interval(many)["data"]) == 30
    assert _interval(many)["data"][29][0] == 29
