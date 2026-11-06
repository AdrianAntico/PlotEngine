import polars as pl
import plotengine as pe
calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
print(calendar_days)
chart = pe.Calendar(
    data=calendar_days,
    date='day',
    value='n',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Calendar))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='January', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
