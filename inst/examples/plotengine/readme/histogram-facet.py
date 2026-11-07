import polars as pl

import plotengine as pe

hist_site = pl.DataFrame(
    {
        'lower': [
            0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 0.0, 10.0, 20.0,
            30.0, 40.0, 50.0, 60.0, 70.0,
        ],
        'upper': [
            10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 10.0, 20.0,
            30.0, 40.0, 50.0, 60.0, 70.0, 80.0,
        ],
        'count': [
            4.0, 11.0, 22.0, 30.0, 24.0, 14.0, 7.0, 3.0, 8.0, 16.0, 26.0,
            28.0, 22.0, 12.0, 6.0, 2.0,
        ],
        'site': [
            'North', 'North', 'North', 'North', 'North', 'North', 'North',
            'North', 'South', 'South', 'South', 'South', 'South', 'South',
            'South', 'South',
        ],
    },
)

print(hist_site)

chart = pe.Histogram(
    data=hist_site,
    lower='lower',
    upper='upper',
    count='count',
    TitleParams=pe.TitleParams(
        text='Counts',
    ),
    group='site',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
