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

board = pe.Display(
    {
        'main': pe.Lines(
            sales,
            x='month',
            y='amount',
        ),
        'side': pe.Bars(
            sales,
            x='month',
            y='plan',
        ),
    },
    layout=['main main side'],
    widths=[1, 1, 1],
)

chart = pe.Update(
    board,
    layout=['main', 'side'],
    widths=None,
)
