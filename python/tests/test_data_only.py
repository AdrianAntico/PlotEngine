# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
from plotengine.advanced import Forest as _engine_Forest
from plotengine._data import VIError as _engine_VIError
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.data_only import data_only_option as _engine_data_only_option
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.spec import spec as _engine_spec
import json
import math
import polars as pl



def _walk_keys(value):
    found = set()
    if isinstance(value, dict):
        found.update(value)
        for item in value.values():
            found.update(_walk_keys(item))
    elif isinstance(value, list):
        for item in value:
            found.update(_walk_keys(item))
    return found


def test_forest_interval_still_uses_a_custom_painter():
    data = pl.DataFrame({"label": ["Yield index"], "estimate": [1.25], "lower": [1.21], "upper": [1.29]})
    option = _engine_Forest(data, "label", "estimate", "lower", "upper").option
    assert option["series"][0]["type"] == "custom"
    assert "renderItem" in _walk_keys(option)


def test_interval_option_keeps_supplied_endpoints_without_executable_keys():
    before = pl.DataFrame({
        "label": ["Yield index", "Coverage"],
        "estimate": [1.25, -0.0],
        "lower": [1.29, 0.89],
        "upper": [1.21, 0.95],
    })
    data = before.clone()
    option = _engine_data_only_option(data, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", reference=1)
    assert data.equals(before)
    text = json.dumps(option, allow_nan=False)
    assert "formatter" not in text and "renderItem" not in text and "function" not in text
    loaded = json.loads(text)
    assert loaded["yAxis"][0]["data"] == ["Yield index", "Coverage"]
    assert loaded["legend"]["show"] is True
    assert loaded["series"][0]["type"] == "lines"
    assert loaded["series"][0]["data"][0]["coords"] == [[1.29, "Yield index"], [1.21, "Yield index"]]
    assert loaded["series"][1]["data"][0] == [1.25, "Yield index"]
    assert math.copysign(1.0, loaded["series"][1]["data"][1][0]) == -1
    assert loaded["series"][2]["markLine"]["data"] == [{"xAxis": 1}]
    chart = _engine_Chart(option)
    assert "renderItem" not in json.dumps(chart.option, allow_nan=False)


def test_null_endpoint_is_omitted_and_duplicates_are_refused():
    data = pl.DataFrame({"label": ["Yield index"], "estimate": [1.25], "lower": [None], "upper": [1.29]})
    option = _engine_data_only_option(data, label="label", estimate="estimate", lower="lower", upper="upper")
    assert option["series"][0]["data"] == []
    assert option["series"][1]["data"] == [[1.25, "Yield index"]]
    duplicated = pl.DataFrame({"label": ["A", "A"], "estimate": [1.0, 2.0], "lower": [0.5, 1.5], "upper": [1.5, 2.5]})
    try:
        _engine_data_only_option(duplicated, label="label", estimate="estimate", lower="lower", upper="upper")
    except _engine_VIError as error:
        assert "duplicate labels" in str(error)
    else:
        raise AssertionError("duplicate labels were accepted")


def test_diagnostic_pairs_stay_in_order_and_outside_the_unit_interval():
    data = pl.DataFrame({"x": [0.0, 1.0, -0.0], "y": [0.04, 1.0, 0.5]})
    residuals = _engine_data_only_option(data, kind="residuals", x="x", y="y")
    assert residuals["series"][0]["type"] == "scatter"
    assert residuals["series"][0]["data"][0] == [0.0, 0.04]
    assert "dataset" not in residuals
    assert math.copysign(1.0, residuals["series"][0]["data"][2][0]) == -1
    inside = pl.DataFrame({"x": [0.0, 1.0], "y": [0.25, 0.75]})
    roc = _engine_data_only_option(inside, kind="roc", x="x", y="y")
    assert roc["series"][0]["data"] == [[0.0, 0.25], [1.0, 0.75]]
    outside = pl.DataFrame({"x": [0.0, 1.2], "y": [0.25, 0.5]})
    calibration = _engine_data_only_option(outside, kind="calibration", x="x", y="y")
    assert calibration["series"][0]["data"] == [[0.0, 0.25], [1.2, 0.5]]
    try:
        _engine_data_only_option(inside, kind="roc", x="x", y="y", reference=0.5)
    except _engine_VIError as error:
        assert "reference" in str(error)
    else:
        raise AssertionError("a diagnostic reference was accepted")


def test_data_only_option_is_listed_by_the_public_catalog():
    rows = _engine_capabilities("data_only_option")
    hit = next(row for row in rows if row["id"] == "scientific.data_only_option")
    assert hit["python_available"] is True
    assert hit["python_constructors"] == ["data_only_option"]
    assert hit["python_bindings"][0]["route"] == "direct_call"
    assert hit["python_bindings"][0]["python"] == "data_only_option"
    assert "kind" in hit["python_bindings"][0]["signature"]
    supplied = pl.DataFrame({"label": ["Yield index"], "estimate": [1.25], "lower": [1.21], "upper": [1.29]})
    option = _engine_data_only_option(supplied, label="label", estimate="estimate", lower="lower", upper="upper")
    assert "formatter" not in _walk_keys(option) and "renderItem" not in _walk_keys(option)
    try:
        _engine_from_spec(_engine_spec("scientific.data_only_option", "supplied"), {"supplied": supplied})
    except _engine_VIError as error:
        assert "SPEC_FAMILY" in str(error)
    else:
        raise AssertionError("the catalog row was treated as a chart constructor")
