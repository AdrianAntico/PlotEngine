import polars as pl
import plotengine as pe
par = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
})
print(par)
chart = pe.Parallel(
    data=par,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Parallel))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Service measures', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
)
