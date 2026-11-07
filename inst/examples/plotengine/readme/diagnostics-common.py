import polars as pl

import plotengine as pe

diag = pl.DataFrame(
    {
        'fitted': [
            8.0,
            14.0,
            18.0,
            22.0,
            27.0,
            31.0,
            36.0,
            40.0,
            45.0,
            49.0,
            54.0,
            58.0,
            63.0,
            68.0,
            72.0,
            78.0,
        ],
        'residual': [
            1.2,
            -0.8,
            2.1,
            -1.4,
            0.6,
            -2.2,
            1.8,
            -0.4,
            2.6,
            -1.1,
            0.3,
            -2.5,
            1.5,
            -0.7,
            2.0,
            -1.6,
        ],
    },
)

print(diag)

chart = pe.Update(
    pe.Diagnostics(
        data=diag,
        x='fitted',
        y='residual',
        kind='residuals',
        TitleParams=pe.TitleParams(
            text='Residuals',
        ),
    ),
    AxisParams=[
        pe.AxisParams(
            axis='x',
            name='Fitted',
        ),
        pe.AxisParams(
            axis='y',
            name='Residual',
        ),
    ],
)
