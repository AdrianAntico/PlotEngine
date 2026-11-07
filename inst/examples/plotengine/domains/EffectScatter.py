import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':[1.,2.,3.],'y':[3.,1.,4.]}
)
print(data)

chart = pe.EffectScatter(
    data=data,
    x='x',
    y='y',
    TitleParams=pe.TitleParams(text="EffectScatter"),
)
