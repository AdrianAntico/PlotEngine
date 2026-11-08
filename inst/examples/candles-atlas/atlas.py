"""Installed public VI. These tables are supplied fixtures, not estimates.

The chart does not fill a skipped day, add a candle, or compute a return.
"""
from __future__ import annotations
import math
import sys
import time
from datetime import date, timedelta
from pathlib import Path
import polars as pl
import plotengine as vi


def readings(n: int) -> pl.DataFrame:
    i = list(range(1, n + 1))
    open_ = [40 + 14 * math.sin(k / 2.7) + k * 0.35 for k in i]
    close = [v + 3.2 * math.cos(k / 2.1) for v, k in zip(open_, i)]
    low = [min(a, b) - (0.6 + 0.4 * abs(math.sin(k))) for a, b, k in zip(open_, close, i)]
    high = [max(a, b) + (0.5 + 0.5 * abs(math.cos(k / 2))) for a, b, k in zip(open_, close, i)]
    days = [date(2026, 3, 2) + timedelta(days=k - 1) for k in i]
    return pl.DataFrame({"day": days, "open": open_, "close": close, "low": low, "high": high})


def axis_one(axis):
    return axis[0] if isinstance(axis, list) else axis


out = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
out.mkdir(parents=True, exist_ok=True)
base = readings(18)
dense_dt = readings(96)
sparse_dt = readings(5)
thin_dt = pl.DataFrame({
    "day": [date(2026, 3, 2) + timedelta(days=k) for k in range(12)],
    "open": [100 + (k + 1) * 0.04 for k in range(12)],
    "close": [100.02 + (k + 1) * 0.04 for k in range(12)],
    "low": [99.98 + (k + 1) * 0.04 for k in range(12)],
    "high": [100.06 + (k + 1) * 0.04 for k in range(12)],
})
gap_dt = readings(14)
gap_days = gap_dt["day"].to_list()
gap_close = gap_dt["close"].to_list()
for i in range(9, len(gap_days)):
    gap_days[i] = gap_days[i] + timedelta(days=3)
gap_close[5] = None
gap_dt = gap_dt.with_columns(pl.Series("day", gap_days), pl.Series("close", gap_close, dtype=pl.Float64))
values = base.select(["low", "high"]).to_numpy().ravel()
if (float(values.max()) - float(values.min())) / max(abs(float(values.min())), abs(float(values.max()))) < 0.25:
    raise SystemExit("minimal fixture became a thin band; widen it")

charts = {"minimal": vi.Candles(base, "day")}
for theme in ("studio", "nocturne", "editorial", "aurora", "copper", "ink"):
    charts[f"theme-{theme}"] = vi.Candles(base, "day", theme=theme)
charts["dense"] = vi.Candles(dense_dt, "day")
charts["sparse"] = vi.Candles(sparse_dt, "day")
charts["gap"] = vi.Candles(gap_dt, "day")
charts["thin"] = vi.Candles(thin_dt, "day")
low = float(min(dense_dt["low"].min(), dense_dt["high"].min()))
high = float(max(dense_dt["low"].max(), dense_dt["high"].max()))
charts["custom"] = vi.Candles(
    dense_dt, "day",
    TitleParams=vi.TitleParams(text="Supplied readings"),
    zoom="both",
    font_family="Georgia",
    viewport={"x": (30, 70)},
    ylim=(math.floor(low) - 1, math.ceil(high) + 1),
    native={"series": [{"itemStyle": {
        "color": "#145C4A", "color0": "#8C3A4E",
        "borderColor": "#145C4A", "borderColor0": "#8C3A4E",
    }}]},
)
charts["authored"] = vi.Candles(dense_dt, "day", zoom="x", TitleParams=vi.TitleParams(text="Authored window")).navigate(x=(30, 70))

minimal = charts["minimal"].option
assert axis_one(minimal["yAxis"]).get("scale") is True
assert minimal["series"][0]["itemStyle"]["color"] == "#128C83"
assert minimal["series"][0]["itemStyle"]["color0"] == "#E58B42"
assert minimal["series"][0]["barMaxWidth"] == "58%"
assert charts["minimal"].height == 580
assert charts["sparse"].height == 520
assert not charts["minimal"].viewport()["y"]["enabled"]
assert charts["dense"].viewport()["x"]["enabled"]
assert not charts["dense"].viewport()["y"]["enabled"]
dense = charts["dense"].option
assert dense["aria"]["decal"]["show"] is False
assert dense["xAxis"]["nameLocation"] == "middle" and dense["xAxis"]["nameGap"] >= 56
assert any(
    isinstance((branch.get("query") or {}).get("maxWidth"), (int, float))
    and branch["query"]["maxWidth"] >= 1440
    and any(z.get("id") == "vi-adaptive-slider" and z.get("show") is True for z in (branch.get("option") or {}).get("dataZoom") or [])
    for branch in dense.get("media") or []
)
assert not charts["sparse"].viewport()["x"]["enabled"]
assert charts["thin"].viewport()["y"]["enabled"]
assert charts["theme-nocturne"].option["series"][0]["itemStyle"]["color"] == "#5DE4C7"
assert charts["theme-ink"].option["series"][0]["itemStyle"]["color"] == "#FFFFFF"
assert charts["custom"].option["series"][0]["itemStyle"]["color"] == "#145C4A"
assert axis_one(charts["custom"].option["yAxis"])["min"] == math.floor(low) - 1
assert charts["custom"].viewport()["x"]["start"] == 30 and charts["custom"].viewport()["x"]["end"] == 70
assert charts["custom"].viewport()["filterMode"] == "none"
assert len(charts["gap"].option["series"][0]["data"]) == 14
assert charts["gap"].option["series"][0]["data"][5] == [None, None, None, None]
assert charts["gap"].data().select("open").equals(gap_dt.select("open"))
assert charts["authored"].viewport()["x"]["start"] == 30
assert charts["minimal"].data().equals(base)
assert charts["dense"].data().equals(dense_dt)
other = vi.Candles(base, "day", TitleParams=vi.TitleParams(text="Other"))
changed = charts["minimal"].customize(title="Retitled")
assert other.option["title"]["text"] == "Other"
assert changed.option["series"][0]["data"][0][0] == minimal["series"][0]["data"][0][0]

started = time.perf_counter()
vi.Candles(readings(2000), "day").option
print("2000-row construct+option seconds:", round(time.perf_counter() - started, 3))

for name, chart in charts.items():
    (out / f"{name}.html").write_text(chart.to_html(), encoding="utf-8")
charts["authored"].save(out / "authored.vi")
reopened = vi.open_chart(out / "authored.vi")
assert reopened.viewport()["x"]["start"] == 30
assert reopened.data().select("open").equals(dense_dt.select("open"))
print("candles atlas wrote", out)
