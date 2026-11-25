"""A derived theme's palette replaces the parent colors on the rendered option."""
import plotengine as pe
import polars as pl


def test_public_theme_colors_paint_series_and_a_light_ramp():
    theme = pe.Theme(
        "report-reader",
        extends="journal",
        colors=["#1F6AA5", "#C46B2C", "#2F7D6D", "#6B5B95"],
        background="#F6F7F8",
        foreground="#5E6A75",
        AreaStyleParams=pe.AreaStyleParams(opacity=0.16),
        LineStyleParams=pe.LineStyleParams(width=2.2, shadowBlur=0, shadowColor="#1F6AA5"),
    )
    frame = pl.DataFrame({"month": ["a", "b", "c"], "value": [1.0, 4.0, 2.0]})
    area = pe.PlotOption(pe.Areas(frame, x="month", y="value", theme=theme))
    series = area["series"][0]
    assert series["lineStyle"]["color"] == "#1F6AA5"
    assert series["lineStyle"]["shadowColor"] == "#1F6AA5"
    assert series["areaStyle"]["color"] == "#1F6AA5"
    assert series["areaStyle"]["opacity"] == 0.16
    assert area["color"][0] == "#1F6AA5"
    heat = pe.Heatmap(
        pl.DataFrame({"x": ["a", "b"], "y": ["row", "row"], "v": [1.0, 9.0]}),
        x="x", y="y", value="v", theme=theme, cell_contrast=True,
    )
    option = pe.PlotOption(heat)
    ramp = option["visualMap"]["inRange"]["color"]
    assert ramp[-1] == "#1F6AA5"
    assert int(ramp[0][1:3], 16) > int(ramp[-1][1:3], 16)
    assert "8d3038" not in "".join(ramp).lower()
    label = option["series"][0]["label"]
    assert label["color"] == "#1C2430"
    assert label["backgroundColor"] == "transparent"
    assert label["textBorderWidth"] >= 1
    plain = pe.PlotOption(pe.Heatmap(
        pl.DataFrame({"x": ["a", "b"], "y": ["row", "row"], "v": [1.0, 9.0]}),
        x="x", y="y", value="v", theme="editorial",
    ))
    assert plain["series"][0]["label"]["backgroundColor"] == plain["backgroundColor"]
