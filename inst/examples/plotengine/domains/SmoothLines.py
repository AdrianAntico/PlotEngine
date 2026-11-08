import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.Lines(
    data=data,
    x='x',
    y='value',
    group='group',
    smooth=True,
    TitleParams=pe.TitleParams(text="SmoothLines"),
)
