import polars as pl

import plotengine as pe

bars3d = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
        'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
        'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
        'name': ['a', 'b', 'c', 'd', 'e', 'f'],
    },
)

print(bars3d)

chart = pe.Bar3D(
    data=bars3d,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(
        text='Heights',
    ),
    theme='editorial',
)
