import polars as pl

import plotengine as pe

chart = pe.NativeChart(
    series=[
        pe.series(
            type='line',
            data=[42.0, 39.0, 48.0],
        )
    ],
    axis=[
        pe.axis(
            axis='x',
            type='category',
            data=['Jan', 'Feb', 'Mar'],
        ),
        pe.axis(
            axis='y',
            type='value',
        )
    ],
)

chart = pe.Update(
    chart,
    axis=[
        pe.axis(
            axis='y',
            name='Takings',
        )
    ],
)
