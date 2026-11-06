import polars as pl

import plotengine as pe

gauge = pl.DataFrame({'name': ['Roaster'], 'reading': [72.0]})

print(gauge)

chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    title=pe.title(
        text='Roaster',
    ),
    series=[
        pe.series(
            axisLine=pe.axisLine(
                lineStyle=pe.lineStyle(
                    width=14,
                ),
            ),
        )
    ],
)
