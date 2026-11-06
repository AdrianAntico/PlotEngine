import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'x': ['A', 'B', 'C', 'D', 'A', 'B', 'C', 'D', 'A', 'B', 'C', 'D'],
    'y': ['P1', 'P1', 'P1', 'P1', 'P2', 'P2', 'P2', 'P2', 'P3', 'P3', 'P3', 'P3'],
    'value': [-0.0, 1.0000000000000002, 4.0, 2.0, 3.0, 7.0, 5.0, 1.0, 6.0, 2.0, 8.0, 4.0]
})
print(data)

chart = pe.Heatmap(
    data,
    x='x',
    y='y',
    value='value',
    domain=[-1.0, 9.0],
    theme='aurora',
    TitleParams=pe.TitleParams(
        text='Read every supplied cell',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
chart
