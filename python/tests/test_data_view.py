"""Exercise the public chart and portable asset contract."""

import polars as pl
import plotengine as pe


def test_data_view_defaults_and_shared_asset(tmp_path):
    d = pl.DataFrame({"month": ["May", "Jun"], "store": ["A", "B"], "sales": [8, 13]})
    plots = [f(d, x="month", y="sales") for f in (pe.Lines, pe.Bars)]
    plots += [
        pe.Points(d, x="sales", y="sales"),
        pe.Heatmap(d, x="month", y="store", value="sales"),
    ]
    for chart in plots:
        view = pe.PlotOption(chart)["toolbox"]["feature"]["dataView"]
        assert view["show"] and view["readOnly"]
    off = pe.Lines(
        d,
        x="month",
        y="sales",
        ToolboxParams=pe.ToolboxParams(
            FeatureParams=pe.FeatureParams(DataViewParams=pe.DataViewParams(show=False))
        ),
    )
    assert pe.PlotOption(off)["toolbox"]["feature"]["dataView"]["show"] is False
    target = tmp_path / "board"
    pe.Export(pe.Display(plots, columns=2), target)
    assert (target / "index.html").read_text("utf8").count(
        'src="assets/vi-table.js"'
    ) == 1
    assert "TableEngineGrid" in (target / "assets/vi-table.js").read_text("utf8")
