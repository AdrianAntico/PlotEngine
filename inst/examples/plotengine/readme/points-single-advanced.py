import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    TitleParams=pe.TitleParams(
        text='Tickets and plan',
    ),
    theme='editorial',
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
    DataZoomParams=pe.DataZoomParams(
        inside=pe.InsideZoomParams(
            filterMode='none',
        ),
        slider=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.ComponentsParams(
        pe.AxisParams(
            axis='x',
            name='Ticket',
        ),
        pe.AxisParams(
            axis='y',
            name='Plan',
        ),
    ),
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
