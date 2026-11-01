"""Short public names match the original constructors and survive save/open."""
import polars as pl
import pytest
import visualization_intelligence as vi


def test_part_and_interval_names_match_and_reopen(tmp_path):
    stages = pl.DataFrame({"stage": ["Seen", "Kept"], "n": [8.0, 3.0]})
    named = vi.Funnel(data=stages, label="stage", value="n", title="Pipeline")
    positional = vi.Funnel(stages, "stage", "n", title="Pipeline")
    assert named.option["series"][0]["data"] == positional.option["series"][0]["data"]
    edited = named.customize(title="Revised pipeline")
    edited.save(tmp_path / "funnel.vi")
    assert vi.open_chart(tmp_path / "funnel.vi").option == edited.option
    with pytest.raises(vi.VIError, match="supply label once"):
        vi.Funnel(stages, "stage", "n", label="stage")
    with pytest.raises(vi.VIError, match="supply data"):
        vi.Funnel(label="stage", value="n")

    slices = pl.DataFrame({"name": ["A", "B"], "n": [1.0, 2.0]})
    assert vi.Pie(data=slices, label="name", value="n").option["series"][0]["data"] == vi.Pie(slices, "name", "n").option["series"][0]["data"]
    bins = pl.DataFrame({"lo": [0.0, 1.0], "hi": [1.0, 2.0], "n": [4.0, 1.0]})
    assert vi.Histogram(data=bins, lower="lo", upper="hi", count="n").option["series"][0]["data"] == vi.Histogram(bins, "lo", "hi", "n").option["series"][0]["data"]
    boxes = pl.DataFrame({"item": ["A"], "lo": [0.0], "q1": [1.0], "mid": [2.0], "q3": [3.0], "hi": [4.0]})
    assert vi.Boxes(data=boxes, label="item", lower="lo", q1="q1", median="mid", q3="q3", upper="hi").option["series"][0]["data"] == vi.Boxes(boxes, "item", "lo", "q1", "mid", "q3", "hi").option["series"][0]["data"]


def test_evolution_and_gauge_accept_the_short_roles():
    states = pl.DataFrame({"t": [0, 1], "id": ["a", "a"], "x": [1.0, 1.0], "y": [2.0, 5.0]})
    named = vi.Evolution(data=states, x="x", y="y", time="t", keys="id")
    positional = vi.Evolution(states, "x", "y", time="t", keys="id")
    assert named.option["series"][0]["encode"] == positional.option["series"][0]["encode"]
    assert named.data().equals(positional.data())
    gauge = pl.DataFrame({"name": ["Yield"], "value": [62.5]})
    assert vi.Gauge(data=gauge, value="value", min=0, max=100, label="name").option["series"][0]["data"] == vi.Gauge(gauge, "value", 0, 100, "name").option["series"][0]["data"]
    with pytest.raises(vi.VIError, match="supply min and max"):
        vi.Gauge(data=gauge, value="value")


def test_lines_and_sankey_use_the_short_table_name(tmp_path):
    points = pl.DataFrame({"when": ["a", "b"], "amount": [1.0, 2.0]})
    named = vi.Lines(data=points, x="when", y="amount")
    positional = vi.Lines(points, "when", "amount")
    assert named.option["series"][0]["encode"] == positional.option["series"][0]["encode"]
    assert named.option["dataset"][0]["source"] == positional.option["dataset"][0]["source"]
    flows = pl.DataFrame({"src": ["a"], "dst": ["b"], "n": [3.0]})
    sankey = vi.Sankey(data=flows, source="src", target="dst", value="n")
    assert sankey.option["series"][0]["links"] == vi.Sankey(flows, "src", "dst", "n").option["series"][0]["links"]
    edited = sankey.customize(title="Flows")
    edited.save(tmp_path / "sankey.vi")
    assert vi.open_chart(tmp_path / "sankey.vi").option == edited.option
    with pytest.raises(vi.VIError, match="supply data once"):
        vi.Sankey(flows, data=flows, source="src", target="dst", value="n")
    with pytest.raises(vi.VIError, match="supply source"):
        vi.Sankey(data=flows)


def test_discovery_shows_the_public_call():
    cards = vi.discover("pie", limit=8)
    pie = next(card for card in cards if card["id"] == "echarts.pie")
    signature = pie["routes"][0]["signature"]
    assert "data" in signature and "label" in signature and "value" in signature
    funnel = next(card for card in vi.discover("funnel", limit=8) if card["id"] == "echarts.funnel")
    assert "label" in funnel["routes"][0]["signature"] and "value" in funnel["routes"][0]["signature"]
    boxes = next(card for card in vi.discover("boxplot", limit=8) if card["id"] == "echarts.boxplot")
    assert boxes["routes"][0]["signature"].startswith("(data, label, lower, q1, median, q3, upper")
