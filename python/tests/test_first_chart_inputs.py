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


def test_lines_keep_partial_gaps():
    table = pl.DataFrame({"day": [1, 2, 3], "sales": [3, None, 4]})
    option = pe.PlotOption(pe.Lines(table, x="day", y="sales"))
    assert option["dataset"][0]["source"]["sales"] == [3, None, 4]
