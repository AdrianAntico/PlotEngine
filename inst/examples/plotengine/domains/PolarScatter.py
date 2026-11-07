import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
)
print(data)

chart = pe.PolarScatter(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=pe.TitleParams(text="PolarScatter"),
)
