import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'category':['A','B','C'],'value':[20.,40.,30.]}
)
print(data)

chart = pe.PictorialBar(
    data=data,
    x='category',
    y='value',
    TitleParams=pe.TitleParams(text="PictorialBar"),
)
