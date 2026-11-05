import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({'Month': ['Jan','Feb','Mar','Apr','May','Jun'], 'Observed': [24.,32.,29.,45.,48.,58.], 'Comparison': [27.,29.,36.,39.,47.,52.]})
print(data)
base = pe.Theme(
    'studio',
)
research = pe.Theme(
    'research',
    extends=base,
    LineStyle=pe.LineStyle(width=4),
    TitleStyle=pe.TitleStyle(
        fontSize=24,
        fontFamily='Georgia, serif',
    ),
)
print(research.inspect())
with TemporaryDirectory() as directory:
    path = Path(directory) / 'research.json'
    pe.Save(research, path)
    restored = pe.Open(path)
chart = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=base,
)
customized = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=restored,
)
customized = pe.Update(
    customized,
    SeriesStyle=pe.SeriesStyle(
        series='Comparison',
        LineStyle=pe.LineStyle(
            type='dashed',
            width=2,
        ),
    ),
)
