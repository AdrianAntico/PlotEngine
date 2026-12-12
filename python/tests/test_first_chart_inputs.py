import polars as pl
import pytest
import plotengine as pe


@pytest.mark.parametrize("values,reason", [
    ([], "no rows"),
    ([None, None], "no observed values"),
    (["low", "high"], "must be numeric"),
])
def test_lines_diagnose_blank_value_axis(values, reason):
    with pytest.raises(ValueError, match=reason):
        pe.Lines(pl.DataFrame({"day": list(range(len(values))), "sales": values}),
                 x="day", y="sales")


def test_numeric_placeholder_remains_editable():
    table = pl.DataFrame({"day": [1, 2], "sales": pl.Series([None, None], dtype=pl.Float64)})
    with pytest.warns(UserWarning, match="no observed values"):
        placeholder = pe.Lines(table, x="day", y="sales")
    assert pe.PlotOption(placeholder)["dataset"][0]["source"]["sales"] == [None, None]
    fresh = table.with_columns(sales=pl.Series([2., 4.]))
    assert pe.PlotOption(pe.Update(placeholder, data=fresh)) == pe.PlotOption(pe.Lines(fresh, x="day", y="sales"))


def test_lines_keep_partial_gaps():
    table = pl.DataFrame({"day": [1, 2, 3], "sales": [3, None, 4]})
    option = pe.PlotOption(pe.Lines(table, x="day", y="sales"))
    assert option["dataset"][0]["source"]["sales"] == [3, None, 4]
