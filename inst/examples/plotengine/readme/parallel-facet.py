import polars as pl

import plotengine as pe

par_group = pl.DataFrame(
    {
        'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
        'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
        'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
        'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
        'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
        'cohort': [
            'Weekday',
            'Weekday',
            'Weekday',
            'Weekday',
            'Weekend',
            'Weekend',
            'Weekend',
            'Weekend',
        ],
    },
)

print(par_group)

chart = pe.Parallel(
    data=par_group,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    TitleParams=pe.TitleParams(
        text='Service measures',
    ),
    group='cohort',
    display='grid',
)
