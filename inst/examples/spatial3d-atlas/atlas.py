"""Installed public VI. The tables are illustrative 3D fixtures.

Surfaces, points, paths, and vectors are supplied. Nothing is estimated.
Python Path3D draws one trajectory in input order. It has no path-id column.
"""
from __future__ import annotations
import math
import sys
import time
from pathlib import Path
import polars as pl
import plotengine as vi

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
themes = ("studio", "nocturne", "editorial", "aurora", "copper", "ink")

surface = pl.DataFrame({
    "x": [x for y in range(4) for x in range(5)],
    "y": [y for y in range(4) for x in range(5)],
    "z": [round(((x - 2) * (y - 1.5)) / 3, 4) for y in range(4) for x in range(5)],
})
points = pl.DataFrame({
    "name": [f"p{i:02d}" for i in range(1, 13)],
    "x": [math.copysign(0.0, -1.0), 0.4, 1.1, 1.8, 2.4, 3.0, 3.6, 4.2, 0.8, 2.1, 3.3, 4.6],
    "y": [0.0, 0.6, 0.2, 1.4, 0.8, 1.8, 1.1, 2.4, 2.2, 2.8, 0.4, 1.6],
    "z": [0.2, 1.1, 0.4, 2.2, 1.4, 2.8, 0.7, 3.1, 1.8, 0.9, 2.4, 1.2],
    "mass": [1.0, 2, 1, 4, 3, 5, 2, 4, 3, 1, 5, 2],
})
path = pl.DataFrame({
    "x": [0.0, 0.6, 1.2, 1.8, 2.4, 3.0, 3.6, 4.2],
    "y": [0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2],
    "z": [0.0, 0.8, 1.4, 0.6, 1.8, 2.2, 1.0, 0.4],
})
vectors = pl.DataFrame({
    "name": ["short", "east", "up", "diagonal", "west", "tall"],
    "x": [0.0, 1, 2, 3, 4, 1.5],
    "y": [0.0, 0.2, 1, 0.4, 1.6, 2],
    "z": [0.0, 0.2, 0.4, 0.2, 0.8, 0.2],
    "xe": [0.4, 3.2, 2, 4.2, 2.2, 1.5],
    "ye": [0.1, 0.2, 1, 1.8, 1.6, 2],
    "ze": [0.2, 0.6, 2.4, 1.6, 0.2, 3.2],
})
dense_points = pl.DataFrame({
    "x": [x for y in range(40) for x in range(40)],
    "y": [y for y in range(40) for x in range(40)],
}).with_columns(
    (pl.col("x") / 39 * 4).alias("x"),
    (pl.col("y") / 39 * 3).alias("y"),
)
dense_points = dense_points.with_columns((((pl.col("x") - 2) ** 2) / 8 + pl.col("y") / 5).round(4).alias("z"))
dense_vectors = pl.DataFrame({
    "x": [x / 4 for y in range(12) for x in range(20)],
    "y": [y * 2.2 / 11 for y in range(12) for x in range(20)],
    "z": [0.0 for y in range(12) for x in range(20)],
}).with_columns(
    (pl.col("x") + 0.12).alias("xe"),
    (pl.col("y") + 0.04).alias("ye"),
    (0.35 + (pl.col("x") * 4 % 5) * 0.05).alias("ze"),
)


def save_open(chart, name):
    chart.save(out / f"{name}.vi")
    opened = vi.open_chart(out / f"{name}.vi", trust_javascript=True)
    (out / f"{name}.html").write_text(opened.to_html(), encoding="utf-8")
    return opened


charts = {
    "surface-minimal": vi.Surface3D(surface, "x", "y", "z"),
    "points-minimal": vi.Points3D(points, "x", "y", "z"),
    "path-minimal": vi.Path3D(path, "x", "y", "z"),
    "vectors-minimal": vi.Vectors3D(vectors, "x", "y", "z", "xe", "ye", "ze"),
}
for theme in themes:
    charts[f"surface-{theme}"] = vi.Surface3D(surface, "x", "y", "z", theme=theme)
    charts[f"points-{theme}"] = vi.Points3D(points, "x", "y", "z", theme=theme)
    charts[f"path-{theme}"] = vi.Path3D(path, "x", "y", "z", theme=theme)
    charts[f"vectors-{theme}"] = vi.Vectors3D(vectors, "x", "y", "z", "xe", "ye", "ze", theme=theme)
charts["surface-custom"] = vi.Surface3D(
    surface, "x", "y", "z", TitleParams=vi.TitleParams(text="Supplied elevation"),
    x_label="easting", y_label="northing", z_label="elevation, m", height=640,
    native={"grid3D": {"viewControl": {"alpha": 32, "beta": 50, "distance": 260}}},
)
charts["points-custom"] = vi.Points3D(
    points, "x", "y", "z", TitleParams=vi.TitleParams(text="Supplied observations"), theme="editorial", symbol_size=12,
    native={"grid3D": {"viewControl": {"alpha": 28, "beta": 46, "distance": 210}}},
)
charts["path-custom"] = vi.Path3D(
    path, "x", "y", "z", TitleParams=vi.TitleParams(text="Supplied trajectory"), theme="copper",
    native={
        "grid3D": {"viewControl": {"alpha": 36, "beta": 24, "distance": 220}},
        "series": [{"id": "vi:geometry", "lineStyle": {"color": "#aa0000", "width": 4}}],
    },
)
charts["vectors-custom"] = vi.Vectors3D(
    vectors, "x", "y", "z", "xe", "ye", "ze", id="name", TitleParams=vi.TitleParams(text="Supplied vectors"), theme="aurora",
    native={"series": [{"id": "vector:short", "lineStyle": {"color": "#7c3aed", "width": 3}}], "grid3D": {"viewControl": {"alpha": 20, "beta": 55, "distance": 200}}},
)
started = time.perf_counter()
charts["points-dense"] = vi.Points3D(dense_points, "x", "y", "z", theme="studio")
points_sec = time.perf_counter() - started
started = time.perf_counter()
charts["vectors-dense"] = vi.Vectors3D(dense_vectors, "x", "y", "z", "xe", "ye", "ze", theme="nocturne")
vectors_sec = time.perf_counter() - started
hole = surface.head(2)
charts["surface-incomplete"] = vi.Surface3D(hole, "x", "y", "z", TitleParams=vi.TitleParams(text="Incomplete grid, no invented cells"))

opened = {name: save_open(chart, name) for name, chart in charts.items()}
assert opened["surface-minimal"].option["series"][0]["data"] == opened["surface-studio"].option["series"][0]["data"]
for theme in themes:
    assert opened["surface-minimal"].option["series"][0]["data"] == opened[f"surface-{theme}"].option["series"][0]["data"]
assert opened["surface-custom"].option["series"][0]["data"] == opened["surface-minimal"].option["series"][0]["data"]
assert opened["surface-minimal"].option["grid3D"]["viewControl"]["distance"] == 180
assert opened["surface-custom"].option["grid3D"]["viewControl"]["distance"] == 260
assert opened["surface-custom"].option["grid3D"]["viewControl"]["alpha"] == 32
assert math.copysign(1.0, opened["points-minimal"].option["series"][0]["data"][0][0]) == -1.0
assert len(opened["points-dense"].option["series"][0]["data"]) == 1600
assert "dataShape" not in opened["surface-incomplete"].option["series"][0]
assert len(opened["surface-incomplete"].option["series"][0]["data"]) == 2
assert opened["path-custom"].option["series"][0]["lineStyle"]["color"] == "#aa0000"
assert opened["vectors-custom"].option["series"][0]["lineStyle"]["color"] == "#7c3aed"
(out / "timings.txt").write_text(
    f"points-dense-constructor-seconds {points_sec}\nvectors-dense-constructor-seconds {vectors_sec}\nrows-points-dense 1600\nrows-vectors-dense 240\n",
    encoding="utf-8",
)
print("atlas-py", len(opened), "points", round(points_sec, 4), "vectors", round(vectors_sec, 4))
