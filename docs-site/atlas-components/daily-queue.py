import polars as pl
import plotengine as pe

d = pl.DataFrame({
    "Orders": [18, 21, 23, 24, 29, 32, 35, 37, 38, 42, 42, 45, 49, 53, 56, 61],
    "Minutes": [3, 4, 3, 5, 6, 5, 7, 8, 6, 6, 14, 9, 10, 9, 12, 13]})

chart = pe.Points(
    d, x="Orders", y="Minutes",
    LegendParams=pe.LegendParams(show=False),
    SeriesParams=pe.SeriesParams(symbolSize=13),
    animation=False,
    theme="nocturne",
    height=420,
    TitleParams=pe.TitleParams(text="Lunch orders and average wait · 16 shifts"),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "daily-queue-python")