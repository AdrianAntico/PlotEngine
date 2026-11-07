import polars as pl

import plotengine as pe

boxes_lab = pl.DataFrame(
    {
        'label': [
            'Espresso',
            'Tea',
            'Pastry',
            'Lunch',
            'Espresso',
            'Tea',
            'Pastry',
            'Lunch',
        ],
        'lower': [2.0, 2.0, 3.0, 8.0, 2.2, 1.8, 3.4, 7.5],
        'q1': [3.5, 3.0, 4.0, 11.0, 3.8, 2.8, 4.4, 10.5],
        'median': [4.5, 3.5, 5.5, 13.0, 4.8, 3.6, 5.8, 12.4],
        'q3': [6.0, 4.5, 7.0, 16.0, 6.4, 4.6, 7.4, 15.2],
        'upper': [9.0, 7.0, 11.0, 22.0, 9.2, 6.8, 11.5, 21.0],
        'lab': [
            'Morning',
            'Morning',
            'Morning',
            'Morning',
            'Evening',
            'Evening',
            'Evening',
            'Evening',
        ],
    },
)

print(boxes_lab)

chart = pe.Boxes(
    data=boxes_lab,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    TitleParams=pe.TitleParams(
        text='Summaries',
    ),
    group='lab',
    display='grid',
)
