# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines
from plotengine._data import VIError
from plotengine.basis import data_checks
from plotengine.data_only import data_only_option
from plotengine.basis import representation_policy
import math
from decimal import Decimal

import polars as pl
import pytest


from plotengine._data import scalar
from plotengine.core import dumps


def test_policy_tables_name_the_three_layers_and_the_removed_checks():
    policy = representation_policy()
    assert {"authoritative", "transmitted", "display"} <= set(policy.get_column("layer").to_list())
    signed = policy.filter((pl.col("topic") == "signed_zero") & (pl.col("layer") == "transmitted"))
    assert "-0" in signed.get_column("policy").to_list()[0]
    assert policy.filter((pl.col("topic") == "datetime") & (pl.col("language") == "r")).height == 1
    assert policy.filter((pl.col("topic") == "datetime") & (pl.col("language") == "python")).height == 1
    checks = data_checks()
    removed = set(checks.filter(pl.col("action") == "removed").get_column("check_id").to_list())
    assert {"interval_level_range", "calibration_unit_interval", "nonfinite_series_data_diagnose"} <= removed
    kept = set(checks.filter(pl.col("action") == "keep").get_column("check_id").to_list())
    assert {"nonfinite_transport", "interval_bounds", "decimal_exactness"} <= kept


def test_prepared_values_stay_and_nonfinite_transmission_is_refused():
    gap = pl.DataFrame({"x": [1, 2, 3], "y": [1.0, None, -0.0]})
    chart = Lines(gap, x="x", y="y", title="Gap policy")
    assert math.copysign(1.0, gap["y"][2]) == -1.0
    assert "-0" in dumps({"y": -0.0})
    bad = pl.DataFrame({"x": [1, 2], "y": [1.0, float("inf")]})
    held = Lines(bad, x="x", y="y", title="Inf policy")
    assert math.isinf(bad["y"][1])
    assert math.isinf(held.option["dataset"][0]["source"]["y"][1])
    with pytest.raises(VIError, match="VI_NONFINITE"):
        held.to_html()
    with pytest.raises(VIError, match="VI_NONFINITE"):
        dumps({"series": [{"data": [1, math.inf]}]})
    edited = chart._customize(native={"series": [{"data": [1, math.inf]}]})
    with pytest.raises(VIError, match="VI_NONFINITE"):
        dumps(edited.option)
    assert chart.option["title"]["text"] == "Gap policy"
    drawn = data_only_option(pl.DataFrame({"x": [0.0, 1.2], "y": [0.25, 0.5]}), kind="calibration", x="x", y="y")
    assert drawn["series"][0]["data"] == [[0.0, 0.25], [1.2, 0.5]]
    with pytest.raises(VIError, match="VI_DECIMAL"):
        scalar(Decimal("0.1"))
    with pytest.raises(VIError, match="VI_INTEGER"):
        scalar(2**53)
