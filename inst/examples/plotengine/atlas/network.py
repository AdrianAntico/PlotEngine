import polars as pl
import plotengine as pe
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = pe.Network(
    data=nodes,
    relationships=links,
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Network))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Cafe routes', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
