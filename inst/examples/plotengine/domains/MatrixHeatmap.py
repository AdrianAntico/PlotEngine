import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'column':['A','B','A','B'],'row':['p','p','q','q'],'value':[1.,2.,3.,4.]}
)
print(data)

chart = pe.MatrixHeatmap(
    data=data,
    x='column',
    y='row',
    value='value',
    TitleParams=pe.TitleParams(text="MatrixHeatmap"),
)
