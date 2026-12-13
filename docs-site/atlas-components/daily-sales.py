import polars as pl
import plotengine as pe

d = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "Sales": [38, 41, 46, 43, 54, 61, 67, 72, 60, 52, 65, 78],
    "Plan": [40, 42, 44, 46, 49, 52, 55, 58, 58, 58, 63, 70]})

chart = pe.Lines(
    d, x="Month", y=["Sales", "Plan"],
    LegendParams=pe.LegendParams(show=False),
    animation=False,
    theme="nocturne",
    height=420,
    TitleParams=pe.TitleParams(text="Monthly sales and plan · USD thousands"),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "daily-sales-python")