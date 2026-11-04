# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Network as _engine_Network
from plotengine.advanced import Sankey as _engine_Sankey
import polars as pl



def test_sankey_keeps_supplied_weights_and_distinguishes_nodes():
    flows = pl.DataFrame({"source": ["Alpha", "Alpha", "Beta"], "target": ["Beta", "Gamma", "Gamma"], "weight": [7.25, 0.0, 4.0]})
    chart = _engine_Sankey(flows, "source", "target", "weight", title="Supplied flows")
    series = chart.option["series"][0]
    assert [link["value"] for link in series["links"]] == [7.25, 0.0, 4.0]
    assert series["nodeAlign"] == "left"
    assert series["lineStyle"]["color"] == "source"
    assert series["data"][0]["itemStyle"]["color"] != series["data"][1]["itemStyle"]["color"]
    assert chart.option["aria"]["decal"]["show"] is False
    native = _engine_Sankey(flows, "source", "target", "weight", native={"series": [{"itemStyle": {"color": "#112233"}, "nodeAlign": "right"}]})
    held = native.option["series"][0]
    assert held["itemStyle"]["color"] == "#112233"
    assert held["nodeAlign"] == "right"
    assert "itemStyle" not in held["data"][0] or "color" not in held["data"][0].get("itemStyle", {})
    assert held["links"][0]["value"] == 7.25


def test_network_keeps_coordinates_direction_and_supplied_weight():
    nodes = pl.DataFrame({"id": ["a", "b"], "label": ["Alpha", "Beta"], "x": [0.0, 1.0], "y": [1.0, 2.0]})
    edges = pl.DataFrame({"source": ["a"], "target": ["b"], "value": [0.0]})
    chart = _engine_Network(nodes, edges, x="x", y="y", value="value")
    series = chart.option["series"][0]
    assert series["layout"] == "none"
    assert series["data"][1]["x"] == 1.0
    assert series["links"][0]["value"] == 0.0
    assert series["edgeSymbol"] == ["none", "arrow"]
    assert series["emphasis"]["focus"] == "adjacency"
    assert series["edgeLabel"]["formatter"] == "{c}"
    assert series["edgeLabel"]["color"]
    assert series["selectedMode"] == "multiple"
    # Right-edge names point inward even when the label is short.
    assert series["data"][1]["label"]["position"] == "left"
    assert series["data"][1]["viInwardLabel"] is True
    long_nodes = pl.DataFrame({
        "id": ["a", "b"],
        "label": ["North Atlantic winter field station", "Coastal pilot notebook 2019 season"],
        "x": [10.0, 90.0],
        "y": [20.0, 80.0],
    })
    long_edges = pl.DataFrame({"source": ["a"], "target": ["b"], "value": [6.0]})
    long = _engine_Network(long_nodes, long_edges, x="x", y="y", value="value")
    long_series = long.option["series"][0]
    assert long_series["data"][0]["x"] == 10.0
    assert long_series["data"][1]["label"]["position"] == "left"
    assert long_series["label"]["width"] == 168
    assert long_series["links"][0]["value"] == 6.0
    held = _engine_Network(long_nodes, long_edges, x="x", y="y", native={"series": [{"label": {"position": "bottom"}}]})
    assert "label" not in held.option["series"][0]["data"][1]
    assert held.option["series"][0]["label"]["position"] == "bottom"


def test_circular_network_rotates_labels_without_inventing_weights():
    nodes = pl.DataFrame({"id": ["a", "b", "c"], "label": ["Alpha", "Beta", "Gamma"]})
    edges = pl.DataFrame({"source": ["a", "b"], "target": ["b", "c"]})
    chart = _engine_Network(nodes, edges, layout="circular")
    series = chart.option["series"][0]
    assert series["circular"]["rotateLabel"] is True
    assert "value" not in series["links"][0]
    assert "VIGraphRelations.tooltip" in chart.option["tooltip"]["formatter"].javascript
    assert series["links"][0]["source"] == "a" and series["links"][0]["target"] == "b"
