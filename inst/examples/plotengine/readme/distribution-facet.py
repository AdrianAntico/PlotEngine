import polars as pl

import plotengine as pe

dens_series = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
            12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0,
            11.0, 12.0,
        ],
        'y': [
            0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
            0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36,
            0.22, 0.12, 0.08, 0.06, 0.04, 0.03,
        ],
        'series': [
            'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
            'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
            'Morning', 'Morning', 'Morning', 'Evening', 'Evening',
            'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
            'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
            'Evening',
        ],
    },
)

print(dens_series)

chart = pe.Distribution(
    data=dens_series,
    x='x',
    y='y',
    kind='density',
    TitleParams=pe.TitleParams(
        text='Curve',
    ),
    group='series',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
