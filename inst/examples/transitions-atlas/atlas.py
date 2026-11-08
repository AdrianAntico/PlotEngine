"""Installed public VI. The CSVs are illustrative state fixtures, not estimated probabilities."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi

HERE = Path(__file__).parent
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)


def read_states(name, placed=False):
    schema = {"id": pl.Utf8, "label": pl.Utf8}
    if placed:
        schema["x"] = pl.Float64
        schema["y"] = pl.Float64
    return pl.read_csv(HERE / name, schema_overrides=schema)


def read_edges(name):
    frame = pl.read_csv(HERE / name, schema_overrides={"from": pl.Utf8, "to": pl.Utf8, "value": pl.Float64})
    return frame.rename({"from": "source", "to": "target"})


states = read_states("states.csv")
edges = read_edges("transitions.csv")
long_states = read_states("long-states.csv", placed=True)
long_edges = read_edges("long-transitions.csv")
many_states = read_states("many-states.csv")
many_edges = read_edges("many-transitions.csv")
charts = {
    "states-circular": vi.Transitions(
        states, edges, label="label", value="value", layout="circular", theme="studio", height=560,
        TitleParams=vi.TitleParams(text="Supplied state changes"),
    ),
    "states-long": vi.Transitions(
        long_states, long_edges, label="label", x="x", y="y", value="value", theme="copper", height=560,
        TitleParams=vi.TitleParams(text="Supplied placed states"),
    ),
    "states-many": vi.Transitions(
        many_states, many_edges, label="label", value="value", layout="circular", theme="ink", height=560,
        TitleParams=vi.TitleParams(text="Supplied state changes"),
    ),
    "states-native": vi.Transitions(
        states, edges, label="label", value="value", theme="editorial", height=560, TitleParams=vi.TitleParams(text="Native state symbol"),
        native={"series": [{"symbol": "circle", "selectedMode": "multiple"}]},
    ),
}


def link_values(chart):
    return [link.get("value") for link in chart.option["series"][0]["links"]]


for stem, chart in charts.items():
    path = OUT / (stem + ".vi")
    chart.save(path)
    restored = vi.open_chart(path)
    assert link_values(chart) == link_values(restored), stem
    restored.export(OUT / (stem + ".html"))

circular = vi.open_chart(OUT / "states-circular.vi")
series = circular.option["series"][0]
assert series["id"] == "vi:transitions"
assert series["symbol"] == "roundRect"
assert series["layout"] == "circular"
assert series["selectedMode"] == "single"
assert series["circular"]["rotateLabel"] is False
assert link_values(circular) == [6.0, 0.0, 4.0, 2.0, 1.0]
assert series["links"][3]["source"] == series["links"][3]["target"]
assert series["links"][3]["lineStyle"]["curveness"] > series["links"][0]["lineStyle"]["curveness"]
assert "width" not in series["links"][0]["lineStyle"]
assert series["edgeLabel"]["formatter"] == "{c}"
assert series["links"][1]["value"] == 0.0
assert circular.option["aria"]["decal"]["show"] is False
tip = circular.option["tooltip"]["formatter"].javascript
assert "dataType==='edge'" in tip and "sum" not in tip
placed = vi.open_chart(OUT / "states-long.vi")
placed_series = placed.option["series"][0]
assert placed_series["layout"] == "none"
assert placed_series["data"][0]["x"] == 12
assert placed_series["data"][1]["x"] == 88
assert placed_series["data"][1]["label"]["position"] == "left"
assert placed_series["links"][1]["value"] == 0.0
assert placed_series["symbol"] == "roundRect"
many = vi.open_chart(OUT / "states-many.vi")
assert len(many.option["series"][0]["data"]) == 6
assert link_values(many) == [8.0, 5.0, 3.0, 2.0, 0.0, 4.0, 6.0]
assert many.option["series"][0]["links"][4]["value"] == 0.0
native = vi.open_chart(OUT / "states-native.vi")
assert native.option["series"][0]["symbol"] == "circle"
assert native.option["series"][0]["selectedMode"] == "multiple"
assert native.option["series"][0]["links"][1]["value"] == 0.0
network = vi.Network(states, edges, label="label", value="value", layout="circular")
assert network.option["series"][0]["id"] == "vi:process"
assert network.option["series"][0]["selectedMode"] == "multiple"
print("Public Python transitions create/save/reopen/export; supplied states and weights exact")
