import math

import polars as pl
import pytest

from visualization_intelligence import (
    Lines, VIError, config_diagnose, config_inspect, config_parameter, config_parameters,
)


def test_family_catalog_is_atomic():
    candles = config_parameters("candles")
    assert candles.height > 1000
    assert set(candles.get_column("family").unique().to_list()) <= {"candles", "common", "vi"}
    assert candles.get_column("parameter_id").n_unique() == candles.height
    for column in candles.columns:
        values = [v for v in candles.get_column(column).to_list() if isinstance(v, str) and v]
        assert not any(v.startswith("{") or v.startswith("[") for v in values)
    zoom = config_parameter("vi:zoom")
    assert {"boolean", "string"} <= set(zoom["accepted_types"])
    assert {"x", "y", "both", "none"} <= set(zoom["allowed_values"])


def test_diagnose_matches_the_chart_contract():
    title = config_diagnose({"title": {"text": ["a", "b"]}})
    assert "expected an option object" in title.filter(pl.col("path") == "title.text").get_column("reason").to_list()
    xmin = config_diagnose({"xAxis": {"min": math.inf}})
    assert xmin.filter(pl.col("path") == "xAxis.min").get_column("reason").to_list() == ["non-finite numbers are refused"]
    grid = config_diagnose({"grid": {"left": [1, 2]}})
    assert grid.filter(pl.col("path") == "grid.left").get_column("reason").to_list() == ["expected an option object"]
    item = config_diagnose({"series": [{"itemStyle": "nope"}]})
    assert item.filter(pl.col("reason") != "").height == 0
    data = config_diagnose({"series": [{"data": [1, math.inf]}]})
    assert "non-finite numbers are refused" in data.filter(pl.col("path") == "series[0].data").get_column("reason").to_list()
    kept = config_diagnose({"customFutureOption": 1}, allow_unknown=True)
    assert kept.filter(pl.col("path") == "customFutureOption").get_column("reason").to_list() == [""]
    refused = config_diagnose({"customFutureOption": 1}, allow_unknown=False)
    assert refused.filter(pl.col("path") == "customFutureOption").get_column("reason").to_list() == ["unknown option"]
    span = config_diagnose({"yAxis": {"min": 5, "max": 1}})
    assert any("cannot exceed" in reason for reason in span.get_column("reason").to_list())


def test_invalid_native_is_refused_and_the_chart_stays():
    frame = pl.DataFrame({"x": [1, 2, 3, 4], "y": [1, 2, 3, 4]})
    chart = Lines(frame, x="x", y="y", title="Line")
    before = chart.option
    with pytest.raises(VIError, match="CONFIG_INVALID"):
        chart.customize(native={"title": {"text": ["a", "b"]}})
    assert chart.option["title"]["text"] == before["title"]["text"]


def test_inspect_summarizes_arrays():
    frame = pl.DataFrame({"x": [1, 2, 3, 4], "y": [1, 2, 3, 4]})
    chart = Lines(frame, x="x", y="y", title="Line")
    fields = config_inspect(chart)
    assert "title" in fields.get_column("path").to_list()
    series = config_inspect(chart, "dataset[0].source.x")
    assert series.get_column("resolved").to_list()[0] == "array(4)"
