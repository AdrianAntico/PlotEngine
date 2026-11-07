import polars as pl

import plotengine as pe

par_dense = pl.DataFrame(
    {
        'id': [
            'r01', 'r02', 'r03', 'r04', 'r05', 'r06', 'r07', 'r08', 'r09',
            'r10', 'r11', 'r12', 'r13', 'r14', 'r15', 'r16', 'r17', 'r18',
            'r19', 'r20', 'r21', 'r22', 'r23', 'r24',
        ],
        'density': [
            14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23,
            18, 33, 29, 16, 25, 22, 30, 19,
        ],
        'roast': [
            11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15,
            9, 16, 13, 8, 11, 12, 15, 10,
        ],
        'crema': [
            4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6,
            4, 7, 3,
        ],
        'acidity': [
            6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4,
            5, 3, 6,
        ],
        'soluble': [
            19.0, 21.0, 18.0, 22.0, 20.0, 23.0, 17.0, 21.0, 19.0, 24.0,
            16.0, 22.0, 20.0, 18.0, 23.0, 21.0, 19.0, 22.0, 0.004, 24.0,
            18.0, 21.0, 14000.0, 20.0,
        ],
        'cohort': [
            'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekday',
            'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekday',
            'Weekday', 'Weekday', 'Weekend', 'Weekend', 'Weekend',
            'Weekend', 'Weekend', 'Weekend', 'Weekend', 'Weekend',
            'Weekend', 'Weekend', 'Weekend', 'Weekend',
        ],
    },
)

print(par_dense)

labeled = par_dense.rename(
    {
        'density': 'Bean density',
        'roast': 'Roast minutes',
        'crema': 'Crema depth',
        'acidity': 'Cup acidity',
        'soluble': 'Soluble yield percent',
    },
)

chart = pe.Parallel(
    labeled,
    variables=[
        'Bean density', 'Roast minutes', 'Crema depth', 'Cup acidity',
        'Soluble yield percent',
    ],
    id='id',
    group='cohort',
    TitleParams=pe.TitleParams(
        text='Cup profiles',
    ),
)
