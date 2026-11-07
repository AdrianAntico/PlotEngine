import polars as pl

import plotengine as pe

forest = pl.DataFrame(
    {
        'label': ['Adams 2019', 'Berg 2020'],
        'estimate': [1.4, 0.8],
        'lower': [0.6, 0.1],
        'upper': [2.2, 1.5],
    },
)

print(forest)

option = pe.DataOnlyOption(
    forest,
    kind='interval',
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    title='Intervals',
)
