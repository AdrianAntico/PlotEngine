import polars as pl

import plotengine as pe

evo = pl.DataFrame(
    {
        't': [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
        'id': [
            'Harbor',
            'Market',
            'Garden',
            'Harbor',
            'Market',
            'Garden',
            'Harbor',
            'Market',
            'Garden',
            'Harbor',
            'Market',
            'Garden',
        ],
        'x': [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
        'y': [
            12.0,
            18.0,
            9.0,
            20.0,
            16.0,
            14.0,
            28.0,
            22.0,
            18.0,
            24.0,
            30.0,
            21.0,
        ],
    },
)

print(evo)

chart = pe.World(
    evo,
    time='t',
    keys='id',
    interval=1500,
    emphasize='none',
    views=[
        pe.Bars(
            data=evo,
            x='x',
            y='y',
            TitleParams=pe.TitleParams(
                text='States',
            ),
        ),
    ],
    columns=1,
)
