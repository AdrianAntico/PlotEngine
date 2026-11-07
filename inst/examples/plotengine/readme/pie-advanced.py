import polars as pl

import plotengine as pe

pie_desk = pl.DataFrame(
    {
        'name': [
            'Espresso',
            'Tea',
            'Pastry',
            'Lunch',
            'Retail',
            'Other',
            'Espresso',
            'Tea',
            'Pastry',
            'Lunch',
            'Retail',
            'Other',
        ],
        'n': [
            40.0,
            28.0,
            18.0,
            32.0,
            10.0,
            6.0,
            46.0,
            26.0,
            23.0,
            31.0,
            12.0,
            8.0,
        ],
        'desk': [
            'Front',
            'Front',
            'Front',
            'Front',
            'Front',
            'Front',
            'Patio',
            'Patio',
            'Patio',
            'Patio',
            'Patio',
            'Patio',
        ],
    },
)

print(pie_desk)

chart = pe.Pie(
    data=pie_desk,
    label='name',
    value='n',
    TitleParams=pe.TitleParams(
        text='Counter mix',
    ),
    group='desk',
    display='grid',
    roseType='area',
)
