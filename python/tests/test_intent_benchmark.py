"""Original 15-intent first-choice benchmark from the 130d3d3 discovery CSV."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.discovery import discover as _engine_discover



PROMPTS = (
    ("bar chart of revenue by month", "echarts.bar"),
    ("line and bar on two axes", "compose.mixed_axes"),
    ("forest plot of effect sizes with confidence intervals", "analytical.effect_intervals"),
    ("3d surface", "echarts.surface"),
    ("sankey flow between stages", "echarts.sankey"),
    ("animate supplied frames over time", "compose.timeline"),
    ("linked charts that highlight together", "interaction.linked"),
    ("save chart as editable file and reopen", "workflow.editable_archive"),
    ("uncertainty band around forecast", "compose.interval_band"),
    ("heatmap of correlation matrix", "echarts.heatmap"),
    ("process diagram with nodes and arrows", "echarts.custom"),
    ("dark theme report", "config.theme"),
    ("transition matrix between states", "echarts.graph"),
    ("distribution histogram", "analytical.histogram"),
    ("box plot by group", "echarts.boxplot"),
)


def test_original_fifteen_intents_rank_the_declared_card_first():
    ids = [_engine_discover(prompt, limit=1)[0]["id"] for prompt, _expected in PROMPTS]
    assert ids == [expected for _prompt, expected in PROMPTS]


def test_corrected_cards_name_the_callable_and_the_link_contract():
    mixed = _engine_discover("line and bar on two axes", limit=1)[0]
    assert mixed["call"] == 'Bars(data, x, y, layers=[layer(other, type="line", axis=1)])'

    linked = _engine_discover("linked charts that highlight together", limit=1)[0]
    assert linked["call"] == "Display(chart_a, chart_b). Python Display has no link argument; charts that accept selection_group share that group id."
    assert "link=TRUE is refused" in linked["contract"]

    graph = _engine_discover("transition matrix between states", limit=1)[0]
    assert graph["call"] == "Transitions(states, transitions); TransitionGraph(states, transitions)"

    boxes = _engine_discover("box plot by group", limit=1)[0]
    assert boxes["call"] == "Boxes(data, label, lower, q1, median, q3, upper, group=group)"

    world = _engine_discover("world board of supplied charts", limit=1)[0]
    assert world["id"] == "compose.timeline"
    assert any(route["callable"] == "World" for route in world["routes"])
    assert all(route["callable"] != "vi_world" for route in world["routes"])


# Novel prompts recovered from VI_FINAL_INDEPENDENT_EVAL_1_0, checkpoint 2.
# The first eight were already first-choice. The next five were the misses.
NOVEL = (
    ("candlestick", "echarts.candlestick"),
    ("calendar", "echarts.calendar"),
    ("treemap", "echarts.treemap"),
    ("network", "echarts.graph"),
    ("gauge", "echarts.gauge"),
    ("funnel", "echarts.funnel"),
    ("radar", "echarts.radar"),
    ("facets", "compose.facets"),
    ("donut", "echarts.pie"),
    ("kaplan meier survival curve", "analytical.event_time"),
    ("control chart with limits", "echarts.line"),
    ("compare many numeric columns", "echarts.parallel"),
    ("correlation with trend", "echarts.scatter"),
)


def test_novel_intents_rank_the_public_card_first():
    ids = [_engine_discover(prompt, limit=1)[0]["id"] for prompt, _expected in NOVEL]
    assert ids == [expected for _prompt, expected in NOVEL]


def test_unimplemented_map_and_word_cloud_stay_empty():
    assert _engine_discover("word cloud", limit=1) == []
    assert _engine_discover("map", limit=1) == []
