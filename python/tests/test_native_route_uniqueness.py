"""One public route per native union arm. The other arm stays reachable."""
import polars as pl
import pytest
import plotengine as pe


def frame():
    return pl.DataFrame({"x": [1, 2, 3], "y": [4.0, 5.0, 6.0]})


def gradient(start, end):
    return pe.ColorParams(
        type="linear", x=0, y=0, x2=0, y2=1,
        ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(
            pe.ColorStopsParams(offset=0, color=start),
            pe.ColorStopsParams(offset=1, color=end),
        )),
    )


def paper(start, end):
    return pe.BackgroundColorParams(
        type="linear", x=0, y=0, x2=1, y2=0,
        ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(
            pe.ColorStopsParams(offset=0, color=start),
            pe.ColorStopsParams(offset=1, color=end),
        )),
    )


def test_palette_and_gradient_are_mutually_exclusive_arms_of_color():
    d = frame()
    palette = pe.Lines(d, "x", "y", color=["#112233", "#445566"])
    assert palette.option["color"] == ["#112233", "#445566"]
    painted = pe.Lines(d, "x", "y", ColorParams=gradient("#112233", "#445566"))
    assert painted.option["color"]["type"] == "linear"
    assert painted.option["color"]["colorStops"][0]["color"] == "#112233"
    with pytest.raises(ValueError, match="mutually exclusive"):
        pe.Lines(d, "x", "y", color="#112233", ColorParams=gradient("#112233", "#445566"))


def test_background_string_and_object_are_mutually_exclusive():
    d = frame()
    solid = pe.Lines(d, "x", "y", backgroundColor="#101820")
    assert solid.option["backgroundColor"] == "#101820"
    painted = pe.Lines(d, "x", "y", BackgroundColorParams=paper("#101820", "#203040"))
    assert painted.option["backgroundColor"]["type"] == "linear"
    with pytest.raises(ValueError, match="mutually exclusive"):
        pe.Lines(d, "x", "y", backgroundColor="#101820", BackgroundColorParams=paper("#101820", "#203040"))


def test_series_color_stays_independent_of_palette_and_paper():
    d = frame()
    chart = pe.Lines(
        d, "x", "y",
        color=["#112233"],
        backgroundColor="#101820",
        SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(color="#abcdef")),
    )
    assert chart.option["color"] == ["#112233"]
    assert chart.option["backgroundColor"] == "#101820"
    assert chart.option["series"][0]["itemStyle"]["color"] == "#abcdef"
