import polars as pl
import plotengine as pe
vecs = pl.DataFrame({"x": [0.0, 0.0, 0.0], "y": [0.0, 0.0, 0.0], "z": [0.0, 0.0, 0.0], "xend": [2.0, 1.0, 1.2], "yend": [1.0, 2.0, 0.4], "zend": [0.4, 0.2, 1.5]})
print(vecs)
chart = pe.Vectors3D(
    data=vecs,
    x='x',
    y='y',
    z='z',
    xend='xend',
    yend='yend',
    zend='zend',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.Vectors3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    TitleStyle=pe.TitleStyle(
        text='Vectors',
        fontSize=24,
    ),
    TooltipStyle=pe.TooltipStyle(confine=True),
    Grid3DStyle=pe.Grid3DStyle(
        viewControl=pe.ViewControlStyle(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
