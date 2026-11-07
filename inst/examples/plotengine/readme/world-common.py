import polars as pl

import plotengine as pe

panel = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
            33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
            15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
            46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
        ],
        'plan': [
            20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
            32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
            16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
            42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
        ],
        'scenario': [
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt',
        ],
    },
)

print(panel)

chart = pe.World(
    panel,
    time='month',
    keys='region',
    scenario='scenario',
    columns=2,
    views=[
        pe.Lines(
            data=panel,
            x='region',
            y='amount',
            TitleParams=pe.TitleParams(
                text='Takings',
            ),
        ),
        pe.Bars(
            data=panel,
            x='region',
            y='plan',
            TitleParams=pe.TitleParams(
                text='Plan',
            ),
        ),
    ],
)
