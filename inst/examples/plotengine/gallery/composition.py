import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0, 54.0, 72.0, 68.0, 83.0, 91.0, 104.0],
    'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0, 61.0, 64.0, 76.0, 79.0, 94.0, 98.0]
})
print(data)

chart = pe.Areas(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme='nocturne',
    TitleParams=pe.TitleParams(
        text='Supplied series',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
support = pe.Bars(
    data,
    x="Month",
    y="Observed",
)
chart = pe.Display(
    {"main": chart, "support": support},
    layout=["main main support"],
    breakpoints={700: ["main", "support"]},
    row_height=340,
)
chart
