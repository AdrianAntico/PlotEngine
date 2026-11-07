import polars as pl

import plotengine as pe

vecs = pl.DataFrame(
    {
        'x': [0.0, 0.0, 0.0],
        'y': [0.0, 0.0, 0.0],
        'z': [0.0, 0.0, 0.0],
        'xend': [2.0, 1.0, 1.2],
        'yend': [1.0, 2.0, 0.4],
        'zend': [0.4, 0.2, 1.5],
    },
)

print(vecs)

chart = pe.Vectors3D(
    data=vecs,
    x='x',
    y='y',
    z='z',
    xend='xend',
    yend='yend',
    zend='zend',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
)
