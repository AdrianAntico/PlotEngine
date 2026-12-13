import polars as pl
import plotengine as pe

d = pl.DataFrame({
    "Week": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
    "Tickets": [34, 42, 38, 55, 71, 89, 80, 58, 49, 39, 35, 28]})

chart = pe.NativeChart(
    XAxisParams=pe.XAxisParams(name="Week", nameLocation="middle", nameGap=32, type="value"),
    YAxisParams=pe.YAxisParams(name="Tickets", type="value"),
    SeriesParams=pe.SeriesParams(
        type="line",
        name="Tickets",
        data=d.select("Week", "Tickets").rows(),
        ItemStyleParams=pe.ItemStyleParams(color="#55e6cc"),
        LineStyleParams=pe.LineStyleParams(width=3),
        AreaStyleParams=pe.AreaStyleParams(opacity=0.28)),
    LegendParams=pe.LegendParams(show=False),
    animation=False,
    theme="nocturne",
    height=420,
    TitleParams=pe.TitleParams(text="Support backlog · open tickets at Friday close"),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "daily-work-native-python")