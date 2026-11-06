import polars as pl
import plotengine as pe
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = pe.Scene(
    data=nodes,
    relationships=links,
    layout='layered',
    theme='ink',
)

import inspect
print(inspect.signature(pe.Scene))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Scene', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
