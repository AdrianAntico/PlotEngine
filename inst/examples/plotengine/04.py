import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],
    title=pe.title(
        text="Supplied observations",
        fontSize=22,
    ),
    lineStyle=pe.lineStyle(
        width=3,
        type="solid",
        shadowBlur=6,
    ),
    legend=pe.legend(
        orient="horizontal",
        itemGap=28,
    ),
    tooltip=pe.tooltip(
        trigger="axis",
        confine=True,
    ),
)
chart
