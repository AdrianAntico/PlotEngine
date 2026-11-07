import polars as pl

import plotengine as pe

funnel_a = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [120.0, 74.0, 41.0, 28.0, 16.0],
    },
)

funnel_b = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [90.0, 60.0, 33.0, 20.0, 11.0],
    },
)

print(funnel_a)

print(funnel_b)

chart = pe.Display(
    [
        pe.Funnel(
            data=funnel_a,
            label='stage',
            value='n',
            TitleParams=pe.TitleParams(
                text='Front',
            ),
        ),
        pe.Funnel(
            data=funnel_b,
            label='stage',
            value='n',
            TitleParams=pe.TitleParams(
                text='Patio',
            ),
        ),
    ],
    columns=2,
    titles=['Front', 'Patio'],
)
