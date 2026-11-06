import polars as pl
import plotengine as pe
path_course = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0], "y": [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0], "z": [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5], "path": ["east", "east", "east", "east", "west", "west", "west"], "step": [3, 1, 2, 4, 2, 1, 3]})
print(path_course)
chart = pe.Path3D(
    data=path_course,
    x='x',
    y='y',
    z='z',
    path='path',
    order='step',
    theme='ink',
)

import inspect
print(inspect.signature(pe.Path3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleParams=pe.TitleParams(text='Paths', TextStyleParams=pe.TextStyleParams(fontSize=24)),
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
