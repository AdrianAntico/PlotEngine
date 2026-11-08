import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=1,
        gap=12,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='aurora',
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
)
