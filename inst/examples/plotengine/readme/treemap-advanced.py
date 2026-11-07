import polars as pl

import plotengine as pe

tree = pl.DataFrame(
    {
        'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
        'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
        'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
    },
)

print(tree)

chart = pe.Treemap(
    data=tree,
    roots=['root'],
    label='label',
    TitleParams=pe.TitleParams(
        text='Tree',
    ),
    TooltipParams=pe.TooltipParams(
        formatter='{b}: {c}',
    ),
)
