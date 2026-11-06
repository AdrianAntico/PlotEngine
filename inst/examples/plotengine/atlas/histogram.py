import polars as pl
import plotengine as pe
hist = pl.DataFrame({"lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0], "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], "count": [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0]})
print(hist)
chart = pe.Histogram(
    data=hist,
    lower='lower',
    upper='upper',
    count='count',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Histogram))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Counts', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
