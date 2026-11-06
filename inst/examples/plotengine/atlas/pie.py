import polars as pl
import plotengine as pe
pie = pl.DataFrame({"name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"], "n": [86.0, 54.0, 41.0, 63.0, 22.0, 14.0]})
print(pie)
chart = pe.Pie(
    data=pie,
    label='name',
    value='n',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Pie))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Counter mix', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
