import polars as pl

import plotengine as pe

gauges = pl.DataFrame(
    {'name': ['Roaster', 'Bar'], 'reading': [72.0, 64.0]},
)

print(gauges)

chart = pe.Gauge(
    data=gauges,
    value='reading',
    label='name',
    min=0,
    max=100,
    TitleParams=pe.TitleParams(
        text='Stations',
    ),
)
