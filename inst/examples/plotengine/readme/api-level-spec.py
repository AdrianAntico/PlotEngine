import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
        ],
        'amount': [
            42.0,
            39.0,
            48.0,
            55.0,
            61.0,
            68.0,
            74.0,
            71.0,
            63.0,
            58.0,
            52.0,
            70.0,
        ],
        'plan': [
            44.0,
            44.0,
            50.0,
            54.0,
            60.0,
            66.0,
            70.0,
            70.0,
            64.0,
            58.0,
            54.0,
            66.0,
        ],
    },
)

print(sales)

chart = pe.NativeChart(
    SeriesParams=[pe.SeriesParams(type='line', data=sales['amount'].to_list())],
    AxisParams=[
        pe.AxisParams(
            axis='x',
            type='category',
            data=sales['month'].to_list(),
        ),
        pe.AxisParams(
            axis='y',
            type='value',
        ),
    ],
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)

chart = pe.Update(
    chart,
    AxisParams=pe.AxisParams(
        axis='y',
        name='Takings',
    ),
)
