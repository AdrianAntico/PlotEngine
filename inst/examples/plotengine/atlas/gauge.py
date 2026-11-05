import polars as pl
import plotengine as pe
gauge = pl.DataFrame({"name": ["Roaster"], "reading": [72.0]})
print(gauge)
chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    theme='ink',
)

import inspect
print(inspect.signature(pe.Gauge))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Roaster',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
