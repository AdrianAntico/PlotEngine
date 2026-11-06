import polars as pl
import plotengine as pe
plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
print(plane)
chart = pe.Vectors(
    data=plane,
    x='x',
    y='y',
    xend='xend',
    yend='yend',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Vectors))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Vectors', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
