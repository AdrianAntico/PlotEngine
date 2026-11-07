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

import tempfile

from pathlib import Path

chart = pe.Lines(
    sales,
    x='month',
    y='amount',
    keys='month',
)

chart = pe.Update(
    chart,
    TitleParams=pe.TitleParams(
        text='Revised takings',
    ),
    DataZoomParams=[
        pe.DataZoomParams(
            type='inside',
            start=0,
            end=60,
        ),
        pe.DataZoomParams(
            type='slider',
            start=0,
            end=60,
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

folder = Path(
    tempfile.mkdtemp(),
)

pe.Save(
    chart,
    folder / 'amounts.json',
)

chart = pe.Open(
    folder / 'amounts.json',
)

chart = pe.Update(
    chart,
    TitleParams=pe.TitleParams(
        text='After reopen',
    ),
)

pe.Export(
    chart,
    folder / 'amounts',
)
