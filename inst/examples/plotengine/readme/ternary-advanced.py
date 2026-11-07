import polars as pl

import plotengine as pe

tern = pl.DataFrame(
    {
        'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
        'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
        'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
        'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
    },
)

print(tern)

chart = pe.Ternary(
    data=tern,
    a='a',
    b='b',
    c='c',
    labels=['Roast', 'Water', 'Milk'],
    TitleParams=pe.TitleParams(
        text='Compositions',
    ),
    theme='editorial',
)
