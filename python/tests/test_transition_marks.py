# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Network as _engine_Network
from plotengine.advanced import Transitions as _engine_Transitions
from plotengine.core import open_chart as _engine_open_chart
import polars as pl



def test_transitions_keep_supplied_weights_self_loops_and_zero():
    states = pl.DataFrame({"id": ["a", "b"], "label": ["Field", "Report"]})
    edges = pl.DataFrame({"source": ["a", "a", "b"], "target": ["b", "a", "b"], "value": [4.0, 0.0, 1.0 + 2**-52]})
    chart = _engine_Transitions(states, edges, value="value", theme="studio", title="Supplied transitions")
    series = chart.option["series"][0]
    assert series["id"] == "vi:transitions"
    assert series["symbol"] == "roundRect"
    assert series["layout"] == "circular"
    assert series["selectedMode"] == "single"
    assert series["circular"]["rotateLabel"] is False
    assert [link["value"] for link in series["links"]] == [4.0, 0.0, 1.0 + 2**-52]
    assert series["links"][1]["lineStyle"]["curveness"] > series["links"][0]["lineStyle"]["curveness"]
    assert "width" not in series["links"][0]["lineStyle"]
    assert series["links"][0]["lineStyle"].get("width") == series["links"][2]["lineStyle"].get("width")
    assert series["edgeLabel"]["formatter"] == "{c}"
    network = _engine_Network(states, edges, value="value")
    assert network.option["series"][0]["id"] == "vi:process"
    assert network.option["series"][0]["selectedMode"] == "multiple"
    assert network.option["series"][0].get("symbol") in (None, "circle")
    held = _engine_Transitions(states, edges, value="value", native={"series": [{"symbol": "circle", "selectedMode": "multiple"}]})
    assert held.option["series"][0]["symbol"] == "circle"
    assert held.option["series"][0]["selectedMode"] == "multiple"
    assert held.option["series"][0]["links"][1]["value"] == 0.0


def test_transitions_keep_coordinates_and_reopen(tmp_path):
    states = pl.DataFrame({"id": ["a", "b"], "label": ["North Atlantic winter field station", "Coastal pilot notebook"], "x": [10.0, 90.0], "y": [20.0, 80.0]})
    edges = pl.DataFrame({"source": ["a"], "target": ["b"], "value": [0.0]})
    chart = _engine_Transitions(states, edges, x="x", y="y", value="value", title="Placed states")
    series = chart.option["series"][0]
    assert series["layout"] == "none"
    assert series["data"][0]["x"] == 10.0
    assert series["data"][1]["x"] == 90.0
    assert series["data"][1]["label"]["position"] == "left"
    assert series["links"][0]["value"] == 0.0
    chart.save(tmp_path / "states.vi")
    opened = _engine_open_chart(tmp_path / "states.vi")
    assert opened.option["series"][0]["links"][0]["value"] == 0.0
    assert opened.option["series"][0]["symbol"] == "roundRect"
    assert opened.option["series"][0]["data"][0]["x"] == 10.0
