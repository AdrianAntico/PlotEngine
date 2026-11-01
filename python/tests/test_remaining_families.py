import json
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
from visualization_intelligence.core import dumps


def test_funnel_keeps_supplied_order_and_hides_a_share():
    stages = pl.DataFrame({"stage": ["Seen", "Qualified", "Committed"], "n": [40, 18, 7]})
    chart = vi.Funnel(stages, "stage", "n", title="Pipeline")
    assert [row["value"] for row in chart.option["series"][0]["data"]] == [40, 18, 7]
    assert chart.option["series"][0]["sort"] == "none"
    assert "{d}" not in json.dumps(chart.option["tooltip"])
    ordered = vi.Funnel(stages, "stage", "n", sort="ascending")
    assert [row["name"] for row in ordered.option["series"][0]["data"]] == ["Seen", "Qualified", "Committed"]
    assert ordered.option["series"][0]["sort"] == "ascending"
    try:
        vi.Funnel(pl.DataFrame({"stage": ["A", "A"], "n": [1, 2]}), "stage", "n")
    except vi.VIError as error:
        assert "unique" in str(error)
    else:
        raise AssertionError("duplicate stages should be refused")


def test_gauge_contains_the_value_and_splits_rows():
    one = vi.Gauge(pl.DataFrame({"name": ["Yield"], "value": [62.5]}), "value", 0, 100, "name")
    assert one.option["series"][0]["data"] == [{"name": "Yield", "value": 62.5}]
    assert one.option["series"][0]["detail"]["valueAnimation"] is False
    board = vi.Gauge(pl.DataFrame({"name": ["A", "B"], "value": [1, 2]}), "value", 0, 3, "name", columns=2)
    assert len(board.charts) == 2
    assert board.charts[1].option["series"][0]["data"][0]["value"] == 2
    try:
        vi.Gauge(pl.DataFrame({"value": [120]}), "value", 0, 100)
    except vi.VIError as error:
        assert "contain" in str(error)
    else:
        raise AssertionError("an indicator outside its bounds should be refused")


def test_gauge_draws_the_supplied_domain_and_sunburst_names_stay_upright():
    gauge = vi.Gauge(pl.DataFrame({"name": ["Temperature"], "value": [-12.0]}), "value", -40, 60, "name")
    track = gauge.option["series"][0]["axisLine"]["lineStyle"]["color"]
    assert track[0][0] == 1 and isinstance(track[0][1], str) and track[0][1].startswith("#")
    assert gauge.option["series"][0]["anchor"]["itemStyle"]["borderColor"].startswith("#")
    nodes = pl.DataFrame({
        "id": ["all", "a", "b"],
        "parent": [None, "all", "all"],
        "value": [10.0, 6.0, 4.0],
        "name": ["All", "Alpha", "Beta"],
    })
    sun = vi.Sunburst(nodes, ["all"], label="name")
    assert sun.option["series"][0]["levels"][1]["label"]["rotate"] == 0
    assert sun.option["series"][0]["data"][0]["children"][0]["name"] == "Alpha"


def test_histogram_uses_supplied_widths_and_keeps_zero():
    bins = pl.DataFrame({"lo": [0.0, 1.5], "hi": [1.5, 4.0], "count": [2.0, 0.0]})
    chart = vi.Histogram(bins, "lo", "hi", "count", closure="[)")
    assert chart.option["series"][0]["data"] == [[0.0, 1.5, 2.0, "[)"], [1.5, 4.0, 0.0, "[)"]]
    assert chart.option["yAxis"]["min"] == 0
    wire = json.loads(dumps(chart.option))
    assert wire["series"][0]["data"][1][2] == 0
    assert "renderItem" in chart.option["series"][0]
    try:
        vi.Histogram(pl.DataFrame({"lo": [1], "hi": [1], "count": [1]}), "lo", "hi", "count")
    except vi.VIError:
        pass
    else:
        raise AssertionError("a zero-width bin should be refused")


def test_parallel_refuses_gaps_and_does_not_normalize():
    table = pl.DataFrame({"a": [1.0, 10.0], "b": [1000.0, 2.0], "cohort": ["x", "y"]})
    chart = vi.Parallel(table, ["a", "b"], group="cohort", title="Ensemble")
    assert chart.option["series"][0]["datasetIndex"] == 1
    assert chart.option["dataset"][0]["source"]["a"] == [1.0, 10.0]
    assert chart.option["dataset"][0]["source"]["b"] == [1000.0, 2.0]
    assert chart.option["parallelAxis"][0]["scale"] is True
    assert "min" not in chart.option["parallelAxis"][0] and "max" not in chart.option["parallelAxis"][0]
    try:
        vi.Parallel(pl.DataFrame({"a": [1.0, None], "b": [2.0, 3.0]}), ["a", "b"])
    except vi.VIError as error:
        assert "missing" in str(error).lower() or "bridged" in str(error).lower()
    else:
        raise AssertionError("a missing parallel coordinate should be refused")


def test_hierarchy_keeps_order_mass_and_reopens(tmp_path: Path):
    nodes = pl.DataFrame({
        "id": ["All", "A", "B", "A1"],
        "parent": [None, "All", "All", "A"],
        "value": [10, 6, 4, 6],
        "name": ["All", "Alpha", "Beta", "Alpha child"],
    })
    tree = vi.Treemap(nodes, ["All"], label="name", title="Mass")
    assert tree.option["series"][0]["sort"] is None
    assert [child["name"] for child in tree.option["series"][0]["data"][0]["children"]] == ["Alpha", "Beta"]
    assert tree.option["series"][0]["data"][0]["value"] == 10
    sun = vi.Sunburst(nodes, ["All"], label="name", theme="nocturne")
    assert sun.option["series"][0]["nodeClick"] == "rootToNode"
    opened = vi.open_chart(tree.save(tmp_path / "tree.vi"))
    assert opened.option["series"][0]["data"][0]["children"][1]["value"] == 4
    try:
        vi.Treemap(nodes.with_columns((pl.col("value") + pl.when(pl.col("id") == "A").then(1).otherwise(0)).alias("value")), ["All"])
    except vi.VIError as error:
        assert "exceed" in str(error)
    else:
        raise AssertionError("child mass above the parent should be refused")


def test_transition_board_keeps_self_moves_out_of_the_arcs():
    states = pl.DataFrame({"id": ["s", "t"], "label": ["Start", "Later"]})
    edges = pl.DataFrame({"source": ["s", "s", "t"], "target": ["s", "t", "s"], "value": [1, 4, 2]})
    board = vi.TransitionBoard(states, edges, focus="s")
    matrix = board.charts[0].option["series"][0]["data"]
    assert len(matrix) == 3
    assert [cell["value"][2] for cell in matrix] == [1, 4, 2]
    links = board.charts[1].option["series"][0]["links"]
    assert len(links) == 2
    assert all(link["source"] != link["target"] for link in links)
    single = vi.Transitions(states, edges, value="value")
    assert len(single.option["series"][0]["links"]) == 3


def test_six_themes_change_the_funnel_paper():
    stages = pl.DataFrame({"stage": ["One", "Two"], "n": [3, 1]})
    papers = [vi.Funnel(stages, "stage", "n", theme=name).option["backgroundColor"] for name in ("studio", "nocturne", "editorial", "aurora", "copper", "ink")]
    assert len(set(papers)) >= 4
