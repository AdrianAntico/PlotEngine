import polars as pl
import plotengine as pe

d = pl.DataFrame({
    "Category": ["Rent", "Food", "Travel", "Utilities", "Health", "Other"],
    "Dollars": [1560, 530, 315, 235, 190, 150]})

chart = pe.NativeChart(
    XAxisParams=pe.XAxisParams(name="Category", nameLocation="middle", nameGap=32, type="category", data=d["Category"].to_list()),
    YAxisParams=pe.YAxisParams(name="Dollars", type="value"),
    SeriesParams=pe.SeriesParams(
        type="bar",
        name="Dollars",
        data=d["Dollars"].to_list(),
        ItemStyleParams=pe.ItemStyleParams(color="#55e6cc")),
    LegendParams=pe.LegendParams(show=False),
    animation=False,
    theme="nocturne",
    height=420,
    TitleParams=pe.TitleParams(text="Household expenses · USD per month"),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "daily-spend-native-python")