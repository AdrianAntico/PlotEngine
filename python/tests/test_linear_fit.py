"""OLS endpoints and density curves are display geometry."""
import math

import plotengine as pe


def test_linear_fit_names_the_line_and_passes_through_the_endpoints():
    fit = pe.linear_fit([0, 1, 2, 3], [1, 3, 5, 7])
    assert fit["name"] == "OLS"
    assert fit["n"] == 4
    assert abs(fit["slope"] - 2) < 1e-9
    assert abs(fit["intercept"] - 1) < 1e-9
    assert fit["x"] == [0.0, 3.0]
    assert abs(fit["y"][0] - 1) < 1e-9
    assert abs(fit["y"][1] - 7) < 1e-9


def test_density_curves_share_a_grid_and_keep_each_group():
    curves = pe.density_curves([1, 2, 3, 8, 9, 10], group=["low", "low", "low", "high", "high", "high"], points=16)
    assert curves["group"].unique().sort().to_list() == ["high", "low"]
    low = curves.filter(curves["group"] == "low")
    assert low.height == 16
    high = curves.filter(curves["group"] == "high")
    assert low["x"].to_list() == high["x"].to_list()
    assert max(low["density"].to_list()) > 0
    assert abs(sum(low["density"].to_list()) * (low["x"][1] - low["x"][0]) - 1) < 0.15
    assert math.isfinite(high["density"][0])
