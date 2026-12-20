import polars as pl

import plotengine as pe

gauge = pl.DataFrame(
    {'name': ['Roaster'], 'reading': [72.0]},
)

print(gauge)

chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    TitleParams=pe.TitleParams(
        text='Roaster',
    ),
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
        pe.SeriesParams(
            AxisLineParams=pe.AxisLineParams(
                LineStyleParams=pe.LineStyleParams(
                    width=14,
                ),
            ),
        ),
    )),
)
