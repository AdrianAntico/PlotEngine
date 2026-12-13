import polars as pl
import plotengine as pe

d = pl.DataFrame({
    "Category": ["Rent", "Food", "Travel", "Utilities", "Health", "Other"],
    "Dollars": [1560, 530, 315, 235, 190, 150]})

chart = pe.Bars(
    d, x="Category", y="Dollars",
    LegendParams=pe.LegendParams(show=False),
    animation=False,
    theme="nocturne",
    height=420,
    TitleParams=pe.TitleParams(text="Household expenses · USD per month"),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "daily-spend-python")