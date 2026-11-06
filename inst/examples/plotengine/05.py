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
    LineStyleParams=pe.LineStyleParams(width=3),
    SeriesParams=pe.SeriesParams(target="Forecast",
        LineStyleParams=pe.LineStyleParams(
            width=5,
            type="dashed",
        ),
    ),
)
chart
