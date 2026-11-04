import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Term': ['Input A', 'Input B', 'Input C', 'Input D'],
    'Estimate': [1.2, 0.75, 1.6, 0.95],
    'Lower': [0.8, 0.4, 1.1, 0.65],
    'Upper': [1.7, 1.2, 2.0, 1.3]
})
print(data)

chart = pe.Forest(
    data,
    label='Term',
    estimate='Estimate',
    lower='Lower',
    upper='Upper',
    reference=1.0,
    theme='editorial',
    TitleStyle=pe.TitleStyle(
        text='Supplied estimates and bounds',
        subtext='Illustrative supplied bounds; no confidence or coverage claim',
    ),
)
chart
