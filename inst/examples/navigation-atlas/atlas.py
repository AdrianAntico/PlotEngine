"""Installed public VI. These tables are display fixtures, not estimates.

Navigation changes the visible window. It does not drop or recompute rows.
"""
from __future__ import annotations
import math
import sys
from pathlib import Path
import polars as pl
import plotengine as vi

out = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
out.mkdir(parents=True, exist_ok=True)

def wave(n, center, amp, period):
    return [center + amp * math.sin(i / period) + (i % 7) * 0.4 for i in range(1, n + 1)]

long = pl.DataFrame({"x": list(range(1, 401)), "y": wave(400, 50, 15, 18)})
thin = pl.DataFrame({"x": list(range(1, 9)), "y": [float(v) for v in range(90, 98)]})
negative = pl.DataFrame({"x": list(range(1, 9)), "y": [float(v) for v in range(-97, -89)]})
mixed = pl.DataFrame({
    "x": list(range(1, 49)),
    "a": [math.sin(i / 5) * 40 for i in range(1, 49)],
    "b": [math.cos(i / 7) * 25 for i in range(1, 49)],
})
short = pl.DataFrame({"x": [1, 2, 3], "y": [4.0, 7.0, 6.0]})
windowed = pl.DataFrame({"x": list(range(1, 13)), "y": [float(v) for v in range(90, 102)]})

charts = {
    "long_adaptive": vi.Lines(long, "x", "y", TitleParams=vi.TitleParams(text="Supplied series")),
    "thin_band": vi.Lines(thin, "x", "y", TitleParams=vi.TitleParams(text="Thin band")),
    "negative_band": vi.Lines(negative, "x", "y", TitleParams=vi.TitleParams(text="Negative band")),
    "both": vi.Lines(mixed, "x", ["a", "b"], zoom="both", TitleParams=vi.TitleParams(text="Both axes")),
    "short_x": vi.Lines(short, "x", "y", zoom="x", TitleParams=vi.TitleParams(text="Explicit horizontal")),
    "short_clean": vi.Lines(short, "x", "y", TitleParams=vi.TitleParams(text="Short series")),
    "authored": vi.Lines(windowed, "x", "y", zoom="both", TitleParams=vi.TitleParams(text="Authored window")).navigate(x=(10, 40), y=(20, 70)),
}

assert charts["long_adaptive"].viewport()["x"]["enabled"]
assert charts["short_clean"].viewport()["x"]["enabled"]
assert charts["thin_band"].viewport()["y"]["enabled"]
assert charts["thin_band"].option["yAxis"].get("scale") is True
assert charts["both"].viewport()["x"]["enabled"] and charts["both"].viewport()["y"]["enabled"]
assert charts["both"].viewport()["filterMode"] == "none" and charts["both"].viewport()["displayOnly"] is True
assert list(charts["short_x"].option["toolbox"]["feature"])[-1] == "restore"
assert list(charts["thin_band"].option["toolbox"]["feature"])[-1] == "restore"
view = charts["authored"].viewport()
assert view["x"]["start"] == 10 and view["x"]["end"] == 40
assert view["y"]["start"] == 20 and view["y"]["end"] == 70
assert charts["long_adaptive"].data().equals(long)
assert charts["thin_band"].data().equals(thin)
assert charts["authored"].data().equals(windowed)

for name, chart in charts.items():
    (out / f"{name}.html").write_text(chart.to_html(), encoding="utf-8")
charts["authored"].save(out / "authored.vi")
reopened = vi.open_chart(out / "authored.vi")
assert reopened.viewport()["x"]["start"] == 10
print("navigation atlas wrote", out)
