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
    y="Revenue",

)
chart
from pathlib import Path
from tempfile import TemporaryDirectory

with TemporaryDirectory() as directory:
    directory = Path(directory)
    pe.Save(chart, directory / "chart.json")
    reopened = pe.Open(directory / "chart.json")
    reopened = pe.Update(
        reopened,
        LineStyleParams=pe.LineStyleParams(width=5),
    )
    html = pe.Export(reopened, directory / "html")
    print(html)
