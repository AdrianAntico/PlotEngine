import polars as pl
import plotengine as pe
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022", "Ford 2023"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
})
print(forest)
chart = pe.Forest(
    data=forest,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Forest))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleStyle=pe.TitleStyle(
        text='Supplied effects',
        fontSize=24,
    ),
    TooltipStyle=pe.TooltipStyle(confine=True),
    AxisStyle=pe.AxisStyle(
        axis='x',
        index=0,
        min=-1,
        max=2.5,
        scale=True,
    ),
)
