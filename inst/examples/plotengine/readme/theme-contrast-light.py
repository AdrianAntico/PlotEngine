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

theme = pe.Theme(
    'contrast-light',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints={700: ['main', 'bars', 'points']},
    row_height=460,
)
