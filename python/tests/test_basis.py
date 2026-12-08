# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines
from plotengine._data import VIError
from plotengine.basis import config_diagnose
from plotengine.basis import config_inspect
from plotengine.basis import config_parameter
from plotengine.basis import config_parameters
from plotengine.core import open_chart
import math

import polars as pl
import pytest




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
    data = config_diagnose({"series": [{"data": [1, math.inf, None]}]})
    assert data.filter(pl.col("reason") != "").height == 0
    assert not any(path.startswith("series[0].data[") for path in data.get_column("path").to_list())
    source = config_diagnose({"dataset": {"source": [{"y": math.inf}, {"y": 1}]}})
    assert source.filter(pl.col("reason") != "").height == 0
    zoom = config_diagnose({"dataZoom": [{"xAxisIndex": [0, math.inf]}]})
    assert zoom.filter(pl.col("path") == "dataZoom[0].xAxisIndex").get_column("reason").to_list() == ["non-finite numbers are refused"]

    assert "representation boundary" in config_parameter("common:series.data")["diagnostic"]
    kept = config_diagnose({"customFutureOption": 1}, allow_unknown=True)
    row = kept.filter(pl.col("path") == "customFutureOption")
    assert row.get_column("status").to_list() == ["unverified"]
    assert row.get_column("reason").to_list() == [""]
    also_kept = config_diagnose({"customFutureOption": 1}, allow_unknown=False)
    assert also_kept.filter(pl.col("path") == "customFutureOption").get_column("status").to_list() == ["unverified"]
    nested = config_diagnose({"title": {"textStyle": {"fontSize": [1, 2], "futureFlag": True}}})
    assert nested.filter(pl.col("path") == "title.textStyle.fontSize").get_column("status").to_list() == ["invalid"]
    assert nested.filter(pl.col("path") == "title.textStyle.futureFlag").get_column("status").to_list() == ["unverified"]
    span = config_diagnose({"yAxis": {"min": 5, "max": 1}})
    assert any("cannot exceed" in reason for reason in span.get_column("reason").to_list())


def test_toolbox_icon_unions_admit_native_strings():
    admitted = config_diagnose({
        "toolbox": {"feature": {
            "magicType": {"type": ["line", "bar", "stack"]},
            "brush": {"type": ["rect", "polygon", "lineX", "lineY", "keep", "clear"]},
            "dataZoom": {"type": ["zoom", "back"]},
        }}
    })
    assert admitted.filter(pl.col("reason") != "").height == 0
    scalar = config_diagnose({"toolbox": {"feature": {"magicType": {"type": "line"}}}})
    assert scalar.filter(pl.col("reason") != "").height == 0
    unknown = config_diagnose({"toolbox": {"feature": {"magicType": {"type": "future"}}}})
    assert unknown.filter(pl.col("reason") != "").height == 0
    number = config_diagnose({"toolbox": {"feature": {"magicType": {"type": 1}}}})
    assert number.filter(pl.col("path") == "toolbox.feature.magicType.type").get_column("reason").to_list() == [
        "value does not match the option schema"
    ]
    row = config_parameter("common:toolbox.feature.magicType.type")
    assert set(row["accepted_types"]) == {"string", "array"}


def test_flat_primitive_array_members_match_accepted_types():
    icons = config_diagnose({
        "toolbox": {"feature": {
            "magicType": {"type": ["line", "bar", "stack"]},
            "brush": {"type": ["rect", "polygon", "keep", "clear"]},
            "dataZoom": {"type": ["zoom", "back"]},
        }}
    })
    assert icons.filter(pl.col("reason") != "").height == 0
    mixed = config_diagnose({"toolbox": {"feature": {"magicType": {"type": ["line", 1]}}}})
    assert mixed.filter(pl.col("path") == "toolbox.feature.magicType.type").get_column("reason").to_list() == [
        "value does not match the option schema"
    ]
    brush = config_diagnose({"toolbox": {"feature": {"brush": {"type": [1]}}}})
    assert brush.filter(pl.col("path") == "toolbox.feature.brush.type").get_column("reason").to_list() == [
        "value does not match the option schema"
    ]
    padding = config_diagnose({"title": {"padding": [8, 12, 8, 12]}})
    assert padding.filter(pl.col("path") == "title.padding").height == 0
    bad_padding = config_diagnose({"title": {"padding": [8, "12"]}})
    assert bad_padding.filter(pl.col("path") == "title.padding").get_column("reason").to_list() == [
        "value does not match the option schema"
    ]
    names = config_diagnose({"brush": {"yAxisName": ["price", 1]}})
    assert names.filter(pl.col("reason") != "").height == 0
    bad_names = config_diagnose({"brush": {"yAxisName": ["price", True]}})
    assert bad_names.filter(pl.col("path") == "brush.yAxisName").get_column("reason").to_list() == [
        "value does not match the option schema"
    ]
    wide = config_diagnose({"series": [{"symbolSize": [1, "native"]}]})
    assert wide.filter(pl.col("path").str.contains("symbolSize") & (pl.col("reason") != "")).height == 0
    nested = config_diagnose({"toolbox": {"feature": {"magicType": {"type": [["line"]]}}}})
    assert nested.filter(pl.col("reason") != "").height == 0
    empty = config_diagnose({"toolbox": {"feature": {"magicType": {"type": []}}}})
    assert empty.filter(pl.col("reason") != "").height == 0
    data = config_diagnose({"series": [{"data": [1, math.inf, None]}]})
    assert data.filter(pl.col("reason") != "").height == 0
    assert not any(path.startswith("series[0].data[") for path in data.get_column("path").to_list())
    frame = pl.DataFrame({"x": [1, 2], "y": [1, 2]})
    chart = Lines(frame, x="x", y="y", title="Line")
    before = chart.option
    with pytest.raises(VIError, match="toolbox.feature.magicType.type value does not match the option schema"):
        chart._customize(native={"toolbox": {"feature": {"magicType": {"type": ["line", 1]}}}})
    assert chart.option == before
    kept = chart._customize(native={"toolbox": {"feature": {"magicType": {"type": ["line", "bar"]}}}})
    assert kept.option["toolbox"]["feature"]["magicType"]["type"] == ["line", "bar"]
    padded = chart._customize(native={"title": {"padding": [8, 12, 8, 12]}})
    assert padded.option["title"]["padding"] == [8, 12, 8, 12]


def test_unknown_native_passes_through_and_known_mistakes_refuse(tmp_path):
    frame = pl.DataFrame({"x": [1, 2, 3, 4], "y": [1, 2, 3, 4]})
    with pytest.raises(TypeError):
        Lines(frame, x="x", y="y", not_a_parameter=1)
    chart = Lines(frame, x="x", y="y", title="Line")
    chart = chart._customize(native={
        "customFutureOption": {"enabled": True},
        "title": {"textStyle": {"fontSize": 18, "futureFlag": 1}},
        "series": [{"itemStyle": {"color": "#112233", "futureGlow": 2}}],
    })
    option = chart.option
    assert option["customFutureOption"]["enabled"] is True
    assert option["title"]["textStyle"]["fontSize"] == 18
    assert option["title"]["textStyle"]["futureFlag"] == 1
    assert option["series"][0]["itemStyle"]["color"] == "#112233"
    assert option["series"][0]["itemStyle"]["futureGlow"] == 2
    assert option["title"]["text"] == "Line"
    before = chart.option
    with pytest.raises(VIError, match="CONFIG_INVALID"):
        chart._customize(native={"title": {"text": ["a", "b"]}})
    assert chart.option["title"]["text"] == before["title"]["text"]
    path = tmp_path / "chart.vi"
    chart.save(path)

    restored = open_chart(path)
    assert restored.option["customFutureOption"]["enabled"] is True
    assert restored.option["title"]["textStyle"]["futureFlag"] == 1
    assert restored.option["series"][0]["itemStyle"]["futureGlow"] == 2


def test_invalid_native_is_refused_and_the_chart_stays():
    frame = pl.DataFrame({"x": [1, 2, 3, 4], "y": [1, 2, 3, 4]})
    chart = Lines(frame, x="x", y="y", title="Line")
    before = chart.option
    with pytest.raises(VIError, match="CONFIG_INVALID"):
        chart._customize(native={"title": {"text": ["a", "b"]}})
    assert chart.option["title"]["text"] == before["title"]["text"]


def test_inspect_summarizes_arrays():
    frame = pl.DataFrame({"x": [1, 2, 3, 4], "y": [1, 2, 3, 4]})
    chart = Lines(frame, x="x", y="y", title="Line")
    fields = config_inspect(chart)
    assert "title" in fields.get_column("path").to_list()
    series = config_inspect(chart, "dataset[0].source.x")
    assert series.get_column("resolved").to_list()[0] == "array(4)"


def test_refuse_reports_the_same_ordered_failures_as_diagnose():
    from plotengine.basis import refuse

    refuse({"extensionField": 7})
    option = {"textStyle": {"fontSize": float("nan")}, "extensionField": 7,
              "toolbox": {"feature": {"magicType": {"type": ["line", 1]}}}}
    findings = config_diagnose(option)
    invalid = findings.filter(pl.col("reason") != "").to_dicts()
    assert len(invalid) == 2
    with pytest.raises(VIError) as error:
        refuse(option)
    assert str(error.value) == "CONFIG_INVALID: " + "; ".join(
        f"{row['path']} {row['reason']}" for row in invalid
    )
