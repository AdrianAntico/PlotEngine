import plotengine as pe
import polars as pl

# Supplied synthetic constant vectors, not an estimated scientific field.
data = pl.DataFrame(
    {
        'x': [0., 1., 0., 1.],
        'y': [0., 0., 1., 1.],
        'u': [1., 1., 1., 1.],
        'v': [.5, .5, .5, .5],
    }
)
print(data)
chart = pe.FlowGL(
    data=data,
    x='x',
    y='y',
    u='u',
    v='v',
    TitleParams=pe.TitleParams(text='FlowGL'),
)
