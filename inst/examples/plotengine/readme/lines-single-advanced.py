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

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='editorial',
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
    DataZoomParams=[
        pe.DataZoomParams(
            type='inside',
            filterMode='none',
        ),
        pe.DataZoomParams(
            type='slider',
            filterMode='none',
            bottom=38,
        ),
    ],
    AxisParams=[
        pe.AxisParams(
            axis='x',
            name='Month',
        ),
        pe.AxisParams(
            axis='y',
            name='Takings',
        ),
    ],
)

chart = pe.Update(
    chart,
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
