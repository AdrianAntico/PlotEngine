import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target=["Revenue", "Costs", "Profit"],
        LineStyleParams=pe.LineStyleParams(
            width={"Costs": 2},
            type={"Revenue": "solid", "Profit": "dashed"},
        ),
    ),
)
with TemporaryDirectory() as directory:
    path = Path(directory) / "revenue.json"
    pe.Save(
        chart=chart,
        path=path,
    )
    chart = pe.Open(
        path=path,
    )
chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target="Costs",
        LineStyleParams=pe.LineStyleParams(
            opacity=0.7,
        ),
    ),
)

print(pe.PlotOption(chart))
