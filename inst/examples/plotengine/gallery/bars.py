import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Category': ['North', 'East', 'West', 'South'],
    'Value': [34.0, 58.0, 47.0, 71.0]
})
print(data)

chart = pe.Bars(
    data,
    x='Category',
    y='Value',
    theme='studio',
    TitleParams=pe.TitleParams(
        text='Compare supplied categories',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
chart
