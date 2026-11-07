import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Revenue',
        LineStyleParams=pe.LineStyleParams(
            width=4,
        ),
    ),
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Costs',
        LineStyleParams=pe.LineStyleParams(
            width=2,
        ),
    ),
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Costs',
        LineStyleParams=pe.LineStyleParams(
            type='dashed',
        ),
    ),
)

print(pe.PlotOption(chart))
