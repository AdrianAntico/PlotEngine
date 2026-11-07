import polars as pl

import plotengine as pe

org = pl.DataFrame(
    {
        'id': [
            'owner',
            'drinks',
            'food',
            'espresso',
            'tea',
            'pastry',
            'lunch',
        ],
        'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
        'label': [
            'Owner',
            'Drinks lead',
            'Food lead',
            'Espresso bar',
            'Tea station',
            'Pastry bench',
            'Lunch line',
        ],
        'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
    },
)

print(org)

chart = pe.Tree(
    data=org,
    id='id',
    parent='parent',
    label='label',
    value='value',
    TitleParams=pe.TitleParams(
        text='Cafe roles',
    ),
    theme='editorial',
    layout='radial',
)
