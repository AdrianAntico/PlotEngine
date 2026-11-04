# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.charts import Lines as _engine_Lines
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
import polars as pl
import pytest



def bars():
    return pl.DataFrame({"month": ["Jan", "Feb", "Mar"], "value": [4.0, 7.0, 6.0]})


def test_explicit_directions_do_not_depend_on_row_count():
    y = _engine_Bars(bars(), "month", "value", zoom="y")
    assert all(z.get("filterMode") == "none" for z in y.option["dataZoom"])
    view = y.viewport()
    assert view["y"]["enabled"] and not view["x"]["enabled"]
    assert view["filterMode"] == "none" and view["displayOnly"] is True
    assert any(z.get("type") == "slider" and "yAxisIndex" in z for z in y.option["dataZoom"])
    assert y.option["toolbox"]["feature"]["restore"]["title"] == "Reset view"
    assert list(y.option["toolbox"]["feature"])[-1] == "restore"
    short = _engine_Lines(pl.DataFrame({"x": [1, 2, 3], "y": [4.0, 7.0, 6.0]}), "x", "y", zoom="x")
    assert list(short.option["toolbox"]["feature"])[-1] == "restore"
    assert y.data().equals(bars())
    both = _engine_Lines(pl.DataFrame({"x": [1, 2, 3], "y": [1.0, 2.0, 4.0]}), "x", "y", zoom="both")
    assert len(both.option["dataZoom"]) == 4
    assert both.viewport()["x"]["enabled"] and both.viewport()["y"]["enabled"]
    assert all(z.get("filterMode") == "none" for z in both.option["dataZoom"])
    assert _engine_Bars(bars(), "month", "value", zoom="none").option["dataZoom"] == []
    with pytest.raises(_engine_VIError, match="VI_ZOOM"):
        _engine_Lines(pl.DataFrame({"x": [1, 2, 3], "y": [1.0, 2.0, 3.0]}), "x", "y", zoom="sideways")


def test_true_stays_horizontal_and_literal_x_follows_the_displayed_axis():
    dense = pl.DataFrame({"x": list(range(300)), "value": [float(i) for i in range(300)]})
    forced = _engine_Lines(dense, "x", "value", zoom=True)
    assert len(forced.option["dataZoom"]) == 2
    assert all(z.get("filterMode") == "none" for z in forced.option["dataZoom"])
    assert all("yAxisIndex" not in z for z in forced.option["dataZoom"])
    turned = _engine_Bars(bars(), "month", "value", horizontal=True, zoom=True)
    assert turned.viewport()["y"]["enabled"] and not turned.viewport()["x"]["enabled"]
    assert all("yAxisIndex" in z for z in turned.option["dataZoom"])
    literal = _engine_Bars(bars(), "month", "value", horizontal=True, zoom="x")
    assert any("xAxisIndex" in z for z in literal.option["dataZoom"])
    assert all("yAxisIndex" not in z for z in literal.option["dataZoom"])


def test_thin_bands_open_vertical_navigation_without_rewriting_rows():
    thin = pl.DataFrame({"x": list(range(8)), "y": [float(v) for v in range(90, 98)]})
    chart = _engine_Lines(thin, "x", "y")
    assert chart.viewport()["y"]["enabled"]
    assert chart.data().equals(thin)
    wide = pl.DataFrame({"x": list(range(20)), "y": [float(v) for v in range(20)]})
    assert not _engine_Lines(wide, "x", "y").viewport()["y"]["enabled"]
    mixed = pl.DataFrame({"x": list(range(8)), "y": [-40.0, -20.0, -10.0, 5.0, 10.0, 20.0, 40.0, 60.0]})
    assert not _engine_Lines(mixed, "x", "y").viewport()["y"]["enabled"]
    tail = pl.DataFrame({"x": list(range(8)), "y": [-1.0, 20.0, 40.0, 60.0, 80.0, 90.0, 95.0, 100.0]})
    assert _engine_Lines(tail, "x", "y").viewport()["y"]["enabled"]
    neg = pl.DataFrame({"x": list(range(8)), "y": [float(v) for v in range(-97, -89)]})
    assert _engine_Lines(neg, "x", "y").viewport()["y"]["enabled"]
    assert chart.option["yAxis"].get("scale") is True
    assert _engine_Lines(tail, "x", "y").option["yAxis"].get("scale") is not True
    assert chart.option["toolbox"]["feature"]["dataZoom"]["filterMode"] == "none"
    assert list(chart.option["toolbox"]["feature"])[-1] == "restore"
    locked = _engine_Lines(thin, "x", "y", ylim=(80, 100))
    assert not locked.viewport()["y"]["enabled"]
    asked = _engine_Lines(thin, "x", "y", zoom="y", ylim=(80, 100))
    axis = asked.option["yAxis"]
    assert axis["min"] == 80 and axis["max"] == 100
    assert asked.viewport()["y"]["enabled"]
    assert not _engine_Bars(thin, "x", "y").viewport()["y"]["enabled"]


def test_authored_window_survives_save_theme_and_native_color(tmp_path):
    d = pl.DataFrame({"x": list(range(12)), "y": [float(v) for v in range(90, 102)]})
    c = _engine_Lines(d, "x", "y", zoom="both")._navigate(x=(10, 40), y=(20, 70))
    view = c.viewport()
    assert view["x"]["start"] == 10 and view["x"]["end"] == 40
    assert view["y"]["start"] == 20 and view["y"]["end"] == 70
    assert c.data().equals(d)
    c.save(tmp_path / "window.vi")
    opened = _engine_open_chart(tmp_path / "window.vi")
    assert opened.viewport()["x"]["start"] == 10 and opened.viewport()["y"]["end"] == 70
    assert opened.data().equals(d)
    studio = _engine_Lines(d, "x", "y", zoom="y", design="studio").option
    nocturne = _engine_Lines(d, "x", "y", zoom="y", design="nocturne").option
    sb = next(z["borderColor"] for z in studio["dataZoom"] if z["type"] == "slider")
    nb = next(z["borderColor"] for z in nocturne["dataZoom"] if z["type"] == "slider")
    assert sb != nb
    native = _engine_Lines(d, "x", "y", zoom="y", native={"dataZoom": [{"id": "vi-nav-y-slider", "fillerColor": "#ABCDEF"}]})
    hit = [z for z in native.option["dataZoom"] if z.get("fillerColor") == "#ABCDEF"]
    assert len(hit) == 1 and hit[0].get("filterMode") == "none"
    with pytest.raises(_engine_VIError, match="VI_NAVIGATE"):
        c._navigate(y=(80, 20))
    cleared = c._customize(zoom="none")
    assert cleared.option["dataZoom"] == []
    assert not cleared.viewport()["y"]["enabled"]
