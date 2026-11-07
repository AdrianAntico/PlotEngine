import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':[0.,0.,1.,1.,2.,2.],'value':[1.,2.,2.,3.,1.,4.],'group':['A','B']*3}
)
print(data)

chart = pe.ThemeRiver(
    data=data,
    x='x',
    value='value',
    group='group',
    TitleParams=pe.TitleParams(text="ThemeRiver"),
)
