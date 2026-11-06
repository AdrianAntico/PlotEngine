import plotengine as pe
import polars as pl
data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
})
print(data)
base = pe.Theme("nocturne")
research = pe.Theme(
    "research",
    extends=base,
    LineStyleParams=pe.LineStyleParams(width=4),
    TitleParams=pe.TitleParams(TextStyleParams=pe.TextStyleParams(fontSize=22)),
)
chart = pe.Lines(
    data,
    x="Month",
    y="Revenue",
    theme=research,
)
print(research.inspect())
from tempfile import TemporaryDirectory
from pathlib import Path
with TemporaryDirectory() as directory:
    path = Path(directory) / "research.json"
    pe.Save(research, path)
    reopened = pe.Open(path)
