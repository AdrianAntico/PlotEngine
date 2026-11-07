import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
        'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0],
        'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0],
    },
)

print(data)

base = pe.Theme(
    'studio',
)

research = pe.Theme(
    'research',
    extends=base,
    LineStyleParams=pe.LineStyleParams(
        width=4,
    ),
    TitleParams=pe.TitleParams(
        TextStyleParams=pe.TextStyleParams(
            fontSize=24,
            fontFamily='Georgia, serif',
        ),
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
    SeriesParams=pe.SeriesParams(
        target='Comparison',
        LineStyleParams=pe.LineStyleParams(
            type='dashed',
            width=2,
        ),
    ),
)

chart = pe.Display(
    {'Inherited': chart, 'Targeted': customized},
    columns=2,
)
