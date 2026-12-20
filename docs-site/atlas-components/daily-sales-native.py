import polars as pl
import plotengine as pe

d = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "Sales": [38, 41, 46, 43, 54, 61, 67, 72, 60, 52, 65, 78],
    "Plan": [40, 42, 44, 46, 49, 52, 55, 58, 58, 58, 63, 70]})

chart = pe.NativeChart(
    XAxisParams=pe.XAxisParams(name="Month", nameLocation="middle", nameGap=32, type="category", data=d["Month"].to_list()),
    YAxisParams=pe.YAxisParams(name="USD thousands", type="value"),
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
    pe.SeriesParams(
        type="line",
        name="Sales",
        data=d["Sales"].to_list(),
        ItemStyleParams=pe.ItemStyleParams(color="#55e6cc"),
        LineStyleParams=pe.LineStyleParams(width=3)),
    pe.SeriesParams(
        type="line",
        name="Plan",
        data=d["Plan"].to_list(),
        ItemStyleParams=pe.ItemStyleParams(color="#bf9bff"),
        LineStyleParams=pe.LineStyleParams(width=3, type="dashed")))),
    animation=False,
    theme="nocturne",
    height=420,
    TitleParams=pe.TitleParams(text="Monthly sales and plan · USD thousands"),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "daily-sales-native-python")