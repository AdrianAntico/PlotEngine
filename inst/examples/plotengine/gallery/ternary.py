import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'id': ['a', 'b', 'c', 'd', 'e'],
    'a': [0.2, 0.4, 0.6, 0.15, 0.25],
    'b': [0.3, 0.2, 0.1, 0.6, 0.5],
    'c': [0.5, 0.4, 0.3, 0.25, 0.25]
})
print(data)

chart = pe.Ternary(
    data,
    a='a',
    b='b',
    c='c',
    id='id',
    labels=['Alpha', 'Beta', 'Gamma'],
    theme='copper',
    TitleParams=pe.TitleParams(
        text='Supplied compositions',
        subtext='Supplied components; geometry is not stretched to fill the panel',
    ),
)
chart
