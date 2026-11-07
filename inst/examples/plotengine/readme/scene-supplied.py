import polars as pl

import plotengine as pe

scene_nodes = pl.DataFrame(
    {
        'id': [
            'dock',
            'storage',
            'roaster',
            'kitchen',
            'bar',
            'counter',
            'retail',
        ],
        'label': [
            'Dock',
            'Storage',
            'Roaster',
            'Kitchen',
            'Bar',
            'Counter',
            'Retail',
        ],
        'x': [0.0, 1.0, 2.0, 2.0, 3.0, 4.0, 4.0],
        'y': [0.0, 0.0, 1.0, -1.0, 1.0, -1.0, 0.0],
    },
)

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

print(scene_nodes)

print(links)

chart = pe.Scene(
    scene_nodes,
    links,
    layout='supplied',
    TitleParams=pe.TitleParams(
        text='Scene',
    ),
)
