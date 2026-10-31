"""Installed public VI. Forest rows are supplied intervals. No interval is estimated."""
from pathlib import Path
import math
import sys
import polars as pl
import visualization_intelligence as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)


def read_forest(name):
    frame = pl.read_csv(HERE / name, schema_overrides={
        "label": pl.Utf8, "estimate": pl.Float64, "lower": pl.Float64, "upper": pl.Float64,
    })
    return frame


sparse = read_forest("forest-sparse.csv").with_columns(
    pl.when(pl.col("label") == "beta").then(pl.lit(-0.0)).otherwise(pl.col("estimate")).alias("estimate")
)
# A text table cannot retain a signed zero. The row is supplied here as -0.0.
long = read_forest("forest-long.csv")
many = pl.DataFrame({
    "label": [f"row {i:02d}" for i in range(100)],
    "estimate": [i / 10 for i in range(100)],
    "lower": [i / 10 - 0.15 for i in range(100)],
    "upper": [i / 10 + 0.2 for i in range(100)],
})

charts = {
    "forest-sparse-studio": vi.Forest(
        sparse, "label", "estimate", "lower", "upper", reference=0,
        title="Supplied intervals", theme="studio", height=520,
    ),
    "forest-long-editorial": vi.Forest(
        long, "label", "estimate", "lower", "upper", reference=0,
        title="Supplied long labels", theme="editorial", height=520,
    ),
    "forest-dense-nocturne": vi.Forest(
        many, "label", "estimate", "lower", "upper", reference=0,
        title="Supplied dense intervals", theme="nocturne", height=560,
    ),
}


def rows(chart):
    series = next(item for item in chart.option["series"] if item.get("id") == "vi:interval")
    return series["data"]


for stem, chart in charts.items():
    path = OUT / (stem + ".vi")
    chart.save(path)
    restored = vi.open_chart(path)
    assert rows(chart) == rows(restored), stem
    restored.export(OUT / (stem + ".html"))

studio = vi.open_chart(OUT / "forest-sparse-studio.vi")
data = rows(studio)
assert data[0][:4] == [1.25, "alpha", 0.8, 1.7]
assert math.copysign(1.0, data[1][0]) == -1.0
assert data[1][1] == "beta"
assert studio.option["yAxis"]["data"][0] == "alpha"
assert studio.option["yAxis"]["inverse"] is True
assert studio.option["animation"] is False
reference = next(item for item in studio.option["series"] if item.get("id") == "vi:reference")
assert reference["markLine"]["data"] == [{"xAxis": 0}]
assert "confidence" not in str(studio.option.get("title", {})).lower()
assert studio.option["series"][0]["itemStyle"]["color"].lower() == "#2458a6"

editorial = vi.open_chart(OUT / "forest-long-editorial.vi")
assert editorial.option["yAxis"]["data"][0] == "North Atlantic winter station"
assert "\n" not in editorial.option["yAxis"]["data"][0]
assert editorial.option["grid"]["left"] <= 24
assert editorial.option["grid"]["containLabel"] is True
assert editorial.option["yAxis"]["axisLabel"]["overflow"] == "break"
assert editorial.option["yAxis"]["axisLabel"]["width"] == 132
assert editorial.option["series"][1]["markLine"]["label"]["show"] is False
assert "Reference" in str(editorial.option.get("title", {}).get("subtext", ""))

dense = vi.open_chart(OUT / "forest-dense-nocturne.vi")
assert len(rows(dense)) == 100
assert rows(dense)[0][0] == 0
assert rows(dense)[99][0] == 9.9
print("Public Python forest create/save/reopen/export; supplied intervals exact")
