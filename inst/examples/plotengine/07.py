import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

import inspect

print(inspect.signature(pe.Lines))
print(inspect.signature(pe.LineStyle))
print(inspect.signature(pe.AxisStyle))
print(inspect.signature(pe.SeriesStyle))
# Interactive help: help(pe.LegendStyle)
