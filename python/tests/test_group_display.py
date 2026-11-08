# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Bars as _engine_Bars
from plotengine.advanced import Boxes as _engine_Boxes
from plotengine.advanced import Candles as _engine_Candles
from plotengine.experience import Display as _engine_Display
from plotengine.advanced import Forest as _engine_Forest
from plotengine.remaining import Funnel as _engine_Funnel
from plotengine.remaining import Gauge as _engine_Gauge
from plotengine.advanced import Heatmap as _engine_Heatmap
from plotengine.remaining import Histogram as _engine_Histogram
from plotengine.charts import Lines as _engine_Lines
from plotengine.remaining import Parallel as _engine_Parallel
from plotengine.advanced import Pie as _engine_Pie
from plotengine.charts import Points as _engine_Points
from plotengine.remaining import Treemap as _engine_Treemap
from plotengine._data import VIError as _engine_VIError
from plotengine.discovery import discover as _engine_discover
from plotengine.core import open_chart as _engine_open_chart
import plotengine as vi
import polars as pl
import pytest

from plotengine.experience import Composition


def ledger():
    return pl.DataFrame({
        "Date": [1, 2, 3, 4] * 3,
        "Revenue": [1, 2, 3, 4, 10, 20, 30, 40, 5, 6, 7, 8],
        "Region": ["North"] * 4 + ["East"] * 4 + ["West"] * 4,
    })


def test_group_without_display_stays_one_chart_and_keeps_supplied_rows():
    d = ledger()
    held = d.clone()
    plain = _engine_Lines(pl.DataFrame({"Date": [1, 2, 3, 4], "Revenue": [1, 2, 3, 4]}), x="Date", y="Revenue")
    assert not isinstance(plain, Composition)
    assert [z["type"] for z in plain.option["dataZoom"]] == ["inside", "slider"]
    one = _engine_Lines(d, x="Date", y="Revenue", group="Region")
    named = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="single")
    assert [s["name"] for s in one.option["series"]] == ["North", "East", "West"]
    assert [s["name"] for s in named.option["series"]] == [s["name"] for s in one.option["series"]]
    assert one.data()["Revenue"].to_list() == d["Revenue"].to_list()
    assert one.data()["Date"].to_list() == d["Date"].to_list()
    assert d.equals(held)


def test_grid_tabs_and_sections_are_independent_charts_in_appearance_order():
    d = ledger()
    grid = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="grid")
    alias = _engine_Lines(data=d, x="Date", y="Revenue", group="Region", display="board")
    assert grid.kind == "board" and alias.kind == "board"
    assert grid.columns is None
    assert list(grid.ids) == ["North", "East", "West"]
    assert grid.charts[0].data()["Revenue"].to_list() == [1, 2, 3, 4]
    assert grid.charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]
    assert grid.charts[2].data()["Revenue"].to_list() == [5, 6, 7, 8]
    assert grid.charts[1].data()["Date"].to_list() == [1, 2, 3, 4]
    assert grid.titles[1] == "East" and grid.partitioned
    assert grid.charts[0] is not grid.charts[1]
    assert all(item["filterMode"] == "none" for chart in grid.charts for item in chart.option["dataZoom"])
    assert "auto-fit" in grid.to_html()
    tabs = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="tabs")
    assert tabs.kind == "tabs" and list(tabs.titles) == ["North", "East", "West"]
    assert tabs.charts[2].data()["Revenue"].to_list() == [5, 6, 7, 8]
    page = tabs.to_html()
    assert "data-vi-tabs" in page and "function show" in page
    sections = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="sections")
    assert sections.kind == "sections" and list(sections.titles) == ["North", "East", "West"]
    assert sections.charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]
    assert sections.to_html().count("<details") == 3


def test_advanced_layout_edits_native_options_and_nesting():
    d = ledger()
    advanced = _engine_Lines(
        d, x="Date", y="Revenue", group="Region", title="Revenue",
        native={"toolbox": {"show": False}},
        display={
            "type": "grid",
            "layout": ["North North", "East West"],
            "breakpoints": {"700": ["North", "East", "West"]},
            "widths": [2, 1],
            "aspects": {"East": 1.5},
        },
    )
    assert list(advanced.ids) == ["North", "East", "West"]
    assert advanced.inspect()["layout"]["breakpoints"]["700"] == ["North", "East", "West"]
    assert advanced.charts[0].option["title"]["text"] == "Revenue"
    assert advanced.partitioned and advanced.titles==["North","East","West"]
    assert advanced.charts[0].option["toolbox"]["show"] is False
    assert advanced.charts[2].option["toolbox"]["show"] is False
    assert advanced.charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]
    html = advanced.to_html()
    assert "max-width:700px" in html and "max-width:560px" in html and "span 2" in html
    edited = advanced._edit_view("East", title="East desk")
    assert edited.charts[1].option["title"]["text"] == "East desk"
    assert edited.charts[0] is advanced.charts[0]
    assert edited.charts[2] is advanced.charts[2]
    assert edited.charts[0].data()["Revenue"].to_list() == [1, 2, 3, 4]
    assert list(edited.ids) == ["North", "East", "West"]
    counted = _engine_Lines(d, x="Date", y="Revenue", group="Region", display={"type": "grid", "columns": 3})
    assert counted.columns == 3
    side = _engine_Lines(pl.DataFrame({"Date": [1, 2, 3], "Revenue": [8, 8, 8]}), x="Date", y="Revenue", title="Side")
    nested = _engine_Display(regions=edited, side=side)
    assert list(nested.ids) == ["regions", "side"]
    assert nested.charts[0].kind == "board"
    assert nested.charts[0].charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]


def test_save_and_reopen_keeps_identities_and_exact_values(tmp_path):
    d = ledger()
    grid = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="grid")
    opened = _engine_open_chart(grid.save(tmp_path / "regions.vi"))
    assert list(opened.ids) == ["North", "East", "West"]
    assert opened.charts[0].data()["Revenue"].to_list() == [1, 2, 3, 4]
    assert opened.charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]
    assert opened.charts[1].data()["Date"].to_list() == [1, 2, 3, 4]
    assert opened.charts[1].data()["Region"].to_list() == ["East"] * 4
    assert [s["id"] for s in opened.charts[0].option["series"]] == [s["id"] for s in grid.charts[0].option["series"]]
    tabs = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="tabs")
    restored = _engine_open_chart(tabs.save(tmp_path / "tabs.vi"))
    assert restored.kind == "tabs"
    assert list(restored.titles) == ["North", "East", "West"]
    assert restored.charts[2].data()["Revenue"].to_list() == [5, 6, 7, 8]


def test_interleaved_rows_and_unsafe_ids_keep_group_identity():
    mixed = pl.DataFrame({
        "Date": [1, 1, 2, 2],
        "Revenue": [1, 10, 2, 20],
        "Region": ["North", "East", "North", "East"],
    })
    parts = _engine_Lines(mixed, x="Date", y="Revenue", group="Region", display="grid")
    assert list(parts.ids) == ["North", "East"]
    assert parts.charts[0].data()["Revenue"].to_list() == [1, 2]
    assert parts.charts[0].data()["Date"].to_list() == [1, 2]
    assert parts.charts[1].data()["Revenue"].to_list() == [10, 20]
    spaced = pl.DataFrame({"Date": [1, 1], "Revenue": [4, 9], "Region": ["North East", "West"]})
    named = _engine_Lines(spaced, x="Date", y="Revenue", group="Region", display="grid")
    assert list(named.ids) == ["North_East", "West"]
    assert named.titles == ["North East", "West"]


def test_other_families_and_legacy_facet_partition():
    d = ledger()
    bars = _engine_Bars(d, x="Date", y="Revenue", group="Region", display="grid")
    assert bars.charts[0].option["series"][0]["type"] == "bar"
    assert bars.charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]
    areas = _engine_Areas(d, x="Date", y="Revenue", group="Region", display="sections")
    assert areas.charts[0].option["series"][0].get("areaStyle")
    assert areas.charts[1].data()["Revenue"].to_list() == [10, 20, 30, 40]
    points = _engine_Points(d, x="Date", y="Revenue", group="Region", display="tabs")
    assert points.charts[0].option["series"][0]["type"] == "scatter"
    assert points.charts[2].data()["Revenue"].to_list() == [5, 6, 7, 8]
    assert list(bars.ids) == ["North", "East", "West"]
    assert not hasattr(vi, "Facet")
    assert "Facet" not in vi.__all__
    cards = _engine_discover("line chart", limit=5)
    assert any("DisplayParams=" in (card.get("workflow") or {}).get("layout", "") for card in cards)


def test_partition_display_requires_one_group_and_one_known_layout():
    d = ledger()
    with pytest.raises(_engine_VIError, match="name one group column"):
        _engine_Lines(d, x="Date", y="Revenue", display="grid")
    with pytest.raises(_engine_VIError, match="display requires"):
        _engine_Lines(d, x="Date", y="Revenue", group="Region", display="mosaic")
    with pytest.raises(_engine_VIError, match="spatial layout"):
        _engine_Lines(d, x="Date", y="Revenue", group="Region", display={"type": "tabs", "layout": ["North"]})
    with pytest.raises(_engine_VIError, match="unknown layout field"):
        _engine_Lines(d, x="Date", y="Revenue", group="Region", display={"type": "grid", "mosaic": True})
    empty = pl.DataFrame({"Date": [1], "Revenue": [1], "Region": [""]})
    with pytest.raises(_engine_VIError, match="group values must be present"):
        _engine_Lines(empty, x="Date", y="Revenue", group="Region", display="grid")
    assert not isinstance(_engine_Lines(d, x="Date", y="Revenue", group="Region", display={"type": "single"}), Composition)
    single = _engine_Lines(d, x="Date", y="Revenue", group="Region")
    again = _engine_Lines(d, x="Date", y="Revenue", group="Region", display="grid")
    assert not isinstance(single, Composition)
    assert again.kind == "board"


def test_other_chart_families_partition_or_refuse():
    pie = pl.DataFrame({"name": ["A", "B", "A", "B"], "n": [1, 2, 3, 4], "desk": ["Front", "Front", "Patio", "Patio"]})
    pies = _engine_Pie(pie, label="name", value="n", group="desk", display="grid")
    assert pies.charts[0].data()["n"].to_list() == [1, 2]
    assert pies.charts[1].data()["n"].to_list() == [3, 4]
    with pytest.raises(_engine_VIError, match="keeps each group"):
        _engine_Pie(pie, label="name", value="n", group="desk")
    hist = pl.DataFrame({"lower": [0, 1, 0, 1], "upper": [1, 2, 1, 2], "count": [4, 9, 2, 3], "site": ["North", "North", "East", "East"]})
    bins = _engine_Histogram(hist, lower="lower", upper="upper", count="count", group="site", display="tabs")
    assert bins.kind == "tabs" and list(bins.titles) == ["North", "East"]
    boxes = pl.DataFrame({"label": ["A", "B", "A", "B"], "lower": [1, 2, 3, 4], "q1": [2, 3, 4, 5], "median": [3, 4, 5, 6], "q3": [4, 5, 6, 7], "upper": [5, 6, 7, 8], "lab": ["One", "One", "Two", "Two"]})
    drawn = _engine_Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", group="lab", display="grid")
    assert drawn.charts[1].data()["median"].to_list() == [5, 6]
    heat = pl.DataFrame({"x": ["A", "B", "A", "B"], "y": ["P", "P", "Q", "Q"], "value": [1, 2, 3, 4], "block": ["North", "North", "East", "East"]})
    cells = _engine_Heatmap(heat, x="x", y="y", value="value", group="block", display="grid")
    assert cells.charts[1].data()["value"].to_list() == [3, 4]
    candles = pl.DataFrame({"day": ["Mon", "Tue", "Mon", "Tue"], "open": [1, 2, 5, 6], "close": [2, 1, 6, 5], "low": [0, 1, 4, 5], "high": [3, 3, 7, 7], "book": ["House", "House", "Guest", "Guest"]})
    books = _engine_Candles(candles, x="day", group="book", display="sections")
    assert books.kind == "sections"
    assert books.charts[1].data()["open"].to_list() == [5, 6]
    forest = pl.DataFrame({"label": ["A", "B", "A", "B"], "estimate": [1.5, -0.25, 2.0, 0.5], "lower": [1.0, -1.0, 1.5, 0.0], "upper": [2.0, 0.5, 2.5, 1.0], "set": ["One", "One", "Two", "Two"]})
    intervals = _engine_Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", group="set", display="grid")
    assert intervals.charts[0].data()["estimate"].to_list() == [1.5, -0.25]
    assert intervals.charts[1].data()["lower"].to_list() == [1.5, 0]
    funnel = pl.DataFrame({"stage": ["Visit", "Buy", "Visit", "Buy"], "n": [8, 3, 5, 1], "desk": ["Front", "Front", "Patio", "Patio"]})
    stages = _engine_Funnel(funnel, label="stage", value="n", group="desk", display="grid")
    assert stages.charts[1].data()["n"].to_list() == [5, 1]
    parallel = pl.DataFrame({"id": ["a", "b", "c", "d"], "alpha": [1, 2, 3, 4], "beta": [4, 3, 2, 1], "cohort": ["Week", "Week", "End", "End"]})
    one = _engine_Parallel(parallel, variables=["alpha", "beta"], id="id", group="cohort")
    assert not isinstance(one, Composition)
    panels = _engine_Parallel(parallel, variables=["alpha", "beta"], id="id", group="cohort", display="grid")
    assert panels.charts[1].data()["alpha"].to_list() == [3, 4]
    edited = pies._edit_view("Front", title="Front only")
    assert edited.charts[0].option["title"]["text"] == "Front only"
    assert edited.charts[1].data()["n"].to_list() == [3, 4]
    with pytest.raises(_engine_VIError, match="does not partition"):
        _engine_Gauge(pl.DataFrame({"name": ["Roaster"], "reading": [40]}), value="reading", label="name", min=0, max=100, group="name")
    with pytest.raises(_engine_VIError, match="does not partition"):
        _engine_Treemap(pl.DataFrame({"id": ["root"], "parent": [None], "value": [1]}), roots=["root"], group="id")


def test_typed_breakpoints_match_the_named_width_layout():
    d = ledger()
    advanced = _engine_Lines(
        d, x="Date", y="Revenue", group="Region", title="Revenue",
        display={
            "type": "grid",
            "layout": ["North North", "East West"],
            "breakpoints": vi.ComponentsParams(vi.DisplayBreakpointParams(700, ["North", "East", "West"])),
            "widths": [2, 1],
            "aspects": vi.ComponentsParams(vi.DisplayAspectParams("East", 1.5)),
        },
    )
    assert advanced.inspect()["layout"]["breakpoints"]["700"] == ["North", "East", "West"]
    assert advanced.charts[0].option["title"]["text"] == "Revenue"
    html = advanced.to_html()
    assert "max-width:700px" in html and "span 2" in html
    assert ">North</h3>" in html and ">East</h3>" in html and ">West</h3>" in html


def test_long_group_labels_remain_in_the_partition_header():
    label = "Northwest planning desk \u2014 primary series"
    d = pl.DataFrame({"Date": [1, 2, 3, 4], "Revenue": [1, 2, 3, 4], "Desk": [label] * 4})
    board = _engine_Lines(d, x="Date", y="Revenue", group="Desk", display="grid")
    html = board.to_html()
    assert label in html
    assert 'class="vi-partition-header"' in html
    assert "overflow-wrap:anywhere" in html
    assert ".vi-partition-header{display:none" not in html
    assert board.titles == [label]
    assert board.ids != [label]
