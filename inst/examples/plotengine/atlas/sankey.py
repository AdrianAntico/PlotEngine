import polars as pl
import plotengine as pe
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(links)
chart = pe.Sankey(
    data=links,
    source='source',
    target='target',
    value='value',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Sankey))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleStyle=pe.TitleStyle(
        text='Crate flow',
        fontSize=24,
    ),
    TooltipStyle=pe.TooltipStyle(confine=True),
)
