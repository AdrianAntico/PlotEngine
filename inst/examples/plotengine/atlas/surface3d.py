import polars as pl
import plotengine as pe
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = pe.Surface3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Surface3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Brew temperature', TextStyleParams=pe.TextStyleParams(fontSize=24)),
    TooltipParams=pe.TooltipParams(confine=True),
    Grid3DParams=pe.Grid3DParams(
        ViewControlParams=pe.ViewControlParams(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
