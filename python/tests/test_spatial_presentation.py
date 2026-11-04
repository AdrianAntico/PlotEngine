"""First-call Cartesian 3D presentation. Supplied coordinates stay put."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Path3D as _engine_Path3D
from plotengine.advanced import Points3D as _engine_Points3D
from plotengine.advanced import Surface3D as _engine_Surface3D
from plotengine.advanced import Vectors3D as _engine_Vectors3D
import math
import polars as pl


THEMES = ("studio", "nocturne", "editorial", "aurora", "copper", "ink")


def _scale(option):
    vm = option.get("visualMap")
    if isinstance(vm, list):
        return vm[0]
    return vm


def test_points_path_and_vectors_keep_coordinates_across_themes():
    neg = math.copysign(0.0, -1.0)
    pts = pl.DataFrame({"x": [neg, 2.0], "y": [0.0, 1.0], "z": [3.0, 4.0]})
    minimal = _engine_Points3D(pts, "x", "y", "z")
    assert minimal.option["series"][0]["symbolSize"] == 18
    assert minimal.option["series"][0]["data"][0][0] == 0.0
    assert math.copysign(1.0, minimal.option["series"][0]["data"][0][0]) == -1.0
    assert minimal.option["animation"] is False
    assert minimal.option["toolbox"]["show"] is False
    assert minimal.option["grid3D"]["viewControl"]["projection"] == "perspective"
    assert minimal.option["grid3D"]["viewControl"]["alpha"] == 24
    assert minimal.option["grid3D"]["viewControl"]["distance"] == 180
    assert "not rescaled" in minimal.metadata["display"]["rule"]
    studio = _engine_Points3D(pts, "x", "y", "z", theme="studio")
    assert studio.option["series"][0]["data"] == minimal.option["series"][0]["data"]
    night = _engine_Points3D(pts, "x", "y", "z", theme="nocturne")
    assert night.option["series"][0]["data"] == minimal.option["series"][0]["data"]
    assert night.option["grid3D"]["environment"] == minimal.option["grid3D"]["environment"]
    assert night.option["grid3D"]["environment"] != studio.option["grid3D"]["environment"]
    for theme in THEMES:
        themed = _engine_Points3D(pts, "x", "y", "z", theme=theme)
        assert themed.option["series"][0]["data"] == minimal.option["series"][0]["data"]
        assert themed.option["grid3D"]["environment"]
    explicit = _engine_Points3D(
        pts, "x", "y", "z", symbol_size=9,
        native={"grid3D": {"viewControl": {"alpha": 12, "distance": 300}}, "series": [{"id": "vi:geometry", "itemStyle": {"color": "#aa0000"}}]},
    )
    assert explicit.option["series"][0]["symbolSize"] == 9
    assert explicit.option["series"][0]["itemStyle"]["color"] == "#aa0000"
    assert explicit.option["grid3D"]["viewControl"]["alpha"] == 12
    assert explicit.option["grid3D"]["viewControl"]["distance"] == 300
    assert explicit.option["series"][0]["data"] == minimal.option["series"][0]["data"]

    path = pl.DataFrame({"x": [0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0], "z": [0.0, 1.0, 0.0]})
    drawn = _engine_Path3D(path, "x", "y", "z")
    assert drawn.option["series"][0]["data"] == [[0.0, 0.0, 0.0], [1.0, 0.0, 1.0], [2.0, 0.0, 0.0]]
    ids = [s["id"] for s in drawn.option["series"]]
    assert ids[0] == "vi:geometry"
    assert "supplied-path-starts" in ids and "supplied-path-ends" in ids
    starts = next(s for s in drawn.option["series"] if s["id"] == "supplied-path-starts")
    ends = next(s for s in drawn.option["series"] if s["id"] == "supplied-path-ends")
    assert starts["data"] == [[0.0, 0.0, 0.0]]
    assert ends["data"] == [[2.0, 0.0, 0.0]]
    for theme in THEMES:
        themed = _engine_Path3D(path, "x", "y", "z", theme=theme)
        assert themed.option["series"][0]["data"] == drawn.option["series"][0]["data"]
        assert next(s for s in themed.option["series"] if s["id"] == "supplied-path-ends")["data"] == [[2.0, 0.0, 0.0]]
    held = _engine_Path3D(path, "x", "y", "z", theme="ink", native={"series": [{"id": "vi:geometry", "lineStyle": {"color": "#aa0000", "width": 4}}]})
    assert held.option["series"][0]["lineStyle"]["color"] == "#aa0000"
    assert held.option["series"][0]["lineStyle"]["width"] == 4
    assert held.option["series"][0]["data"] == drawn.option["series"][0]["data"]

    vectors = pl.DataFrame({"x": [0.0], "y": [0.0], "z": [0.0], "xe": [10.0], "ye": [0.0], "ze": [0.0]})
    shaft = _engine_Vectors3D(vectors, "x", "y", "z", "xe", "ye", "ze")
    assert shaft.option["series"][0]["data"] == [[0.0, 0.0, 0.0], [10.0, 0.0, 0.0]]
    assert shaft.option["series"][1]["data"] == [[10.0, 0.0, 0.0]]
    assert shaft.option["series"][2]["data"] == [[0.0, 0.0, 0.0]]
    assert shaft.metadata["geometry"]["magnitude"] == "supplied endpoint difference; not normalized"
    assert shaft.option["series"][0]["lineStyle"]["width"] == 2.4
    for theme in THEMES:
        themed = _engine_Vectors3D(vectors, "x", "y", "z", "xe", "ye", "ze", theme=theme)
        assert [s["data"] for s in themed.option["series"]] == [s["data"] for s in shaft.option["series"]]
    colored = _engine_Vectors3D(
        vectors, "x", "y", "z", "xe", "ye", "ze", theme="aurora",
        native={"series": [{"id": "vector-1", "lineStyle": {"color": "#aa0000", "width": 5}}]},
    )
    assert colored.option["series"][0]["lineStyle"]["color"] == "#aa0000"
    assert colored.option["series"][0]["lineStyle"]["width"] == 5
    assert colored.option["series"][0]["data"] == shaft.option["series"][0]["data"]


def test_surface_theme_camera_and_incomplete_grid_do_not_invent_cells():
    d = pl.DataFrame({"x": [0.0, 1.0, 0.0, 1.0], "y": [0.0, 0.0, 1.0, 1.0], "z": [0.0, 0.25, 0.5, 1.0]})
    plain = _engine_Surface3D(d, "x", "y", "z")
    assert plain.option["series"][0]["dataShape"] == [2, 2]
    assert plain.option["series"][0]["shading"] == "realistic"
    assert plain.option["series"][0]["realisticMaterial"]["metalness"] == 0
    assert plain.option["viSpatialPlate"] is True
    held_layout = _engine_Surface3D(d, "x", "y", "z", native={"grid3D": {"left": 40}})
    assert held_layout.option["viSpatialPlate"] is False
    assert held_layout.option["grid3D"]["left"] == 40
    held_size = _engine_Surface3D(d, "x", "y", "z", native={"grid3D": {"width": 640, "height": 480}})
    assert held_size.option["viSpatialPlate"] is False
    assert held_size.option["grid3D"]["width"] == 640
    assert held_size.option["grid3D"]["height"] == 480
    assert held_layout.option["series"][0]["data"] == plain.option["series"][0]["data"]
    assert held_size.option["series"][0]["data"] == plain.option["series"][0]["data"]
    assert plain.option["grid3D"]["viewControl"]["distance"] == 180
    assert plain.option["animation"] is False
    assert plain.option["toolbox"]["show"] is False
    assert _scale(plain.option)["min"] == 0.0
    assert _scale(plain.option)["max"] == 1.0
    assert len(plain.option["series"][0]["data"]) == 4
    for theme in THEMES:
        themed = _engine_Surface3D(d, "x", "y", "z", theme=theme)
        assert themed.option["series"][0]["data"] == plain.option["series"][0]["data"]
        assert themed.option["series"][0]["dataShape"] == [2, 2]
        assert themed.option["grid3D"]["viewControl"]["distance"] == 180
        assert _scale(themed.option)["min"] == 0.0 and _scale(themed.option)["max"] == 1.0
    saddle = pl.DataFrame({"x": [0.0, 1.0, 0.0, 1.0], "y": [0.0, 0.0, 1.0, 1.0], "z": [-1.0, 0.5, 0.25, 1.0]})
    signed = _engine_Surface3D(saddle, "x", "y", "z")
    signed_scale = _scale(signed.option)
    assert signed_scale["min"] == -1.0 and signed_scale["max"] == 1.0
    assert [row[2] for row in signed.option["series"][0]["data"]] == [-1.0, 0.5, 0.25, 1.0]
    assert "#e7e1d6" in [c.lower() for c in signed_scale["inRange"]["color"]]
    assert "#e7e1d6" not in [c.lower() for c in _scale(plain.option)["inRange"]["color"]]
    assert signed.option["viScaleName"] == "z"
    assert signed.option["grid3D"]["light"]["main"]["shadow"] is False
    ink = _engine_Surface3D(saddle, "x", "y", "z", theme="ink")
    assert "#fbfbfb" in [c.lower() for c in _scale(ink.option)["inRange"]["color"]]
    assert [c.lower() for c in _scale(ink.option)["inRange"]["color"]] != [c.lower() for c in signed_scale["inRange"]["color"]]
    assert ink.option["series"][0]["data"] == signed.option["series"][0]["data"]

    night = _engine_Surface3D(d, "x", "y", "z", theme="nocturne")
    assert night.option["grid3D"]["environment"] == plain.option["grid3D"]["environment"]
    assert night.option["grid3D"]["environment"] != _engine_Surface3D(d,"x","y","z",theme="studio").option["grid3D"]["environment"]
    custom = _engine_Surface3D(
        d, "x", "y", "z",
        native={"grid3D": {"viewControl": {"alpha": 12, "beta": 18, "distance": 300}}},
    )
    assert custom.option["grid3D"]["viewControl"]["alpha"] == 12
    assert custom.option["grid3D"]["viewControl"]["beta"] == 18
    assert custom.option["grid3D"]["viewControl"]["distance"] == 300
    assert custom.option["series"][0]["data"] == plain.option["series"][0]["data"]

    hole = pl.DataFrame({"x": [0.0, 1.0], "y": [0.0, 1.0], "z": [1.0, 2.0]})
    incomplete = _engine_Surface3D(hole, "x", "y", "z")
    assert "dataShape" not in incomplete.option["series"][0]
    assert incomplete.option["series"][0]["data"] == [[0.0, 0.0, 1.0], [1.0, 1.0, 2.0]]

    quiet = pl.DataFrame({"x": [0.0, 1.0, 0.0, 1.0], "y": [0.0, 0.0, 1.0, 1.0], "z": [1.0, 1.0, 1.0, 1.0 + 1e-4]})
    flat = _engine_Surface3D(quiet, "x", "y", "z")
    assert flat.option["grid3D"]["boxHeight"] == 48
    assert sorted(row[2] for row in flat.option["series"][0]["data"]) == sorted(quiet["z"].to_list())
