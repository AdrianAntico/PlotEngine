import polars as pl

import plotengine as pe

funnel_a = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [120.0, 74.0, 41.0, 28.0, 16.0],
    },
)

print(funnel_a)

chart = pe.Funnel(
    data=funnel_a,
    label='stage',
    value='n',
    TitleParams=pe.TitleParams(
        text='Visits to commits',
    ),
    SeriesParams=pe.SeriesParams(sort='descending'),
)
