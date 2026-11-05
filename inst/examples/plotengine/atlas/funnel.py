import polars as pl
import plotengine as pe
funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
print(funnel_a)
chart = pe.Funnel(
    data=funnel_a,
    label='stage',
    value='n',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Funnel))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleStyle=pe.TitleStyle(
        text='Visits to commits',
        fontSize=24,
    ),
    TooltipStyle=pe.TooltipStyle(confine=True),
    top=118,
    bottom=28,
)
