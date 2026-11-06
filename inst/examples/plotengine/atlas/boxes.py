import polars as pl
import plotengine as pe
boxes = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "lower": [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
    "q1": [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
    "median": [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
    "q3": [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
    "upper": [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
})
print(boxes)
chart = pe.Boxes(
    data=boxes,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Boxes))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Summaries', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
