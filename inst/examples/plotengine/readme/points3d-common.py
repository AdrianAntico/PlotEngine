import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0,
            1.0,
            2.0,
            3.0,
            0.0,
            1.0,
            2.0,
            3.0,
            0.0,
            1.0,
            2.0,
            3.0,
            0.0,
            1.0,
            2.0,
            3.0,
        ],
        'y': [
            0.0,
            0.0,
            0.0,
            0.0,
            1.0,
            1.0,
            1.0,
            1.0,
            2.0,
            2.0,
            2.0,
            2.0,
            3.0,
            3.0,
            3.0,
            3.0,
        ],
        'z': [
            0.0,
            2.0,
            2.0,
            0.0,
            2.0,
            4.0,
            4.0,
            2.0,
            2.0,
            4.0,
            4.0,
            2.0,
            0.0,
            2.0,
            2.0,
            0.0,
        ],
    },
)

print(surf)

chart = pe.Points3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(
        text='Points',
    ),
)
