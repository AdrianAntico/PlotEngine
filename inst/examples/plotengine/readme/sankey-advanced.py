import polars as pl

import plotengine as pe

links = pl.DataFrame(
    {
        'source': [
            'dock',
            'storage',
            'storage',
            'storage',
            'roaster',
            'kitchen',
            'bar',
        ],
        'target': [
            'storage',
            'roaster',
            'kitchen',
            'retail',
            'bar',
            'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(links)

chart = pe.Sankey(
    data=links,
    source='source',
    target='target',
    value='value',
    TitleParams=pe.TitleParams(
        text='Crate flow',
    ),
)
