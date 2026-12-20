"""Author the expanded Live designs. The R/Python recipes remain unchanged."""

from __future__ import annotations

import argparse
from functools import lru_cache
import json
from pathlib import Path
import runpy

import plotengine as pe
from gallery_synthetic import DESIGNED

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
EX = ROOT / "inst/examples/plotengine"
NIGHT = "#071127"
INK = "#e4efff"
MUTED = "#a5bcdb"

# One design direction per collection. Marks, guides and captions are then
# authored for the geometry and data of the individual view.
PALETTES = {
    "Change over time": ("#65e4ff", "#9c8cff", "#6bf5c7", "#ffaf82"),
    "Compare values": ("#62f5cb", "#68acf9", "#c392ff", "#ffd277"),
    "Explore distributions": ("#71cbff", "#c29cff", "#ffba85", "#70edc3"),
    "Find relationships": ("#72deff", "#ff8ebd", "#a38bff", "#ffd489"),
    "Parts of a whole": ("#8aafff", "#67eccc", "#b999ff", "#ff9cc8", "#ffcc80"),
    "Connections & flow": ("#6ee6f7", "#b08fff", "#ff9bb5", "#7af3bb"),
    "Geography": ("#6ae8fa", "#ffca86", "#c5a1ff", "#67edc6"),
    "Explore in 3D": ("#6edffe", "#bf8fff", "#fbc184", "#82eed0"),
    "Real data": ("#79defd", "#ffca7e", "#ad9dff", "#71edc9", "#ff94b3"),
}

# Captions describe the encoding, not a result inferred from toy inputs.
ART = {
    "areas": ("The shape of the year", "Observed and planned profiles"),
    "bar3d": ("Twin Peaks", "Height encodes the supplied value"),
    "boxes": ("The spread matters", "Quartiles, median and endpoints"),
    "calendar": ("A year in cells", "One cell per supplied day"),
    "diagnostics": ("Signal or structure?", "Fitted values and residuals"),
    "distribution": ("Three Signals", "Supplied density curves"),
    "forest": ("Estimates with room to move", "Point estimates and supplied intervals"),
    "funnel": ("What makes it through", "Widths compare stage counts"),
    "gauge": ("One reading, in context", "Position on the supplied scale"),
    "histogram": ("Double Exposure", "Counts by value interval"),
    "parallel": ("Chromatic Fibers", "One trace per observation"),
    "path3d": ("Triple Helix", "Three ordered paths winding along a shared axis"),
    "points3d": ("Torus Knots", "Two interlaced point clouds • rotate to untangle them"),
    "radar": ("The profile has a shape", "Compare dimensions on their own spokes"),
    "scene": ("Relay Array", "Nodes and relationships"),
    "sunburst": ("The hierarchy unfolds", "Move from the center to the leaves"),
    "surfaceviews": ("Fault Lines", "A regular field and two cross-sections"),
    "ternary": ("Three parts, one point", "Each corner is a pure composition"),
    "transitions": ("How states connect", "Links show supplied transitions"),
    "tree": ("Follow the branches", "Relationships from root to leaf"),
    "treemap": ("A hierarchy of areas", "Larger cells carry larger values"),
    "vectors": ("A field of directions", "Each mark has a start and an endpoint"),
    "vectors3d": ("Directions in three dimensions", "Rotate to see the field from another side"),
    "choropleth": ("A map in color", "Synthetic index on Natural Earth boundaries"),
    "geopoints": ("Coordinates on a globe", "Supplied city centers on a world map"),
    "georoutes": ("World routes", "Direct segments between supplied city centers"),
    "themeriver": ("Streams over time", "Layers follow the supplied group values"),
    "pictorialbar": ("Values built from marks", "Repeated shapes encode magnitude"),
    "effectscatter": ("Points that pulse", "Marks locate supplied coordinates"),
    "matrixheatmap": ("A matrix in color", "Color encodes each supplied cell"),
    "polarlines": ("A radial trace", "Angle and radius encode coordinates"),
    "polarbars": ("Magnitude around the dial", "Bar length follows radial magnitude"),
    "polarscatter": ("A polar constellation", "Every dot has an angle and radius"),
    "groupedbars": ("Side-by-side comparisons", "Groups share the same baseline"),
    "stackedbars": ("Parts of a total", "See composition and total together"),
    "stackedareas": ("Layers across time", "Compare the stack and its changing mix"),
    "steplines": ("When levels change", "Each segment holds until the next step"),
    "smoothlines": ("Follow the moving profiles", "Curves pass through the supplied observations"),
    "geobubbles": ("Magnitude on the map", "Bubble size and color show a synthetic index"),
    "flowgl": ("A field in motion", "Particles follow the supplied vector field"),
    "chord": ("Flow around a circle", "Ribbons connect the supplied groups"),
    "earthquakes": ("Earthquakes in depth", "Magnitude by size • depth by color • USGS"),
    "temperature": ("A warming planet", "Monthly temperature anomalies • NASA GISTEMP"),
    "population": ("People, region by region", "Population hierarchy • World Bank"),
    "storms": ("Paths across the Atlantic", "Storm tracks and wind speeds • NOAA"),
    "carbon": ("The atmosphere, month by month", "Mauna Loa carbon dioxide • NOAA"),
    "electricity": ("Where power comes from", "Global electricity generation • OWID / Ember"),
    "longevity": ("Life expectancy across the world", "Country observations • World Bank"),
    "wellbeing": ("Income and well-being", "Published country observations"),
}


def merge(a, b):
    return "#" + "".join(f"{int(.48*int(a[i:i+2],16)+.52*int(b[i:i+2],16)):02x}" for i in (1, 3, 5))


def _targets(option, colors, observed):
    out = []
    for i, series in enumerate(option.get("series", [])):
        kind, c = series.get("type"), colors[i % len(colors)]
        edge = merge(c, NIGHT)
        target = series.get("id") or series.get("name")
        if not target:
            continue  # An untouched mark can still inherit the shared palette.
        p = {"target": target}
        # Preserve explicit legend/category encodings for published observations.
        if kind == "line" and not observed:
            p["LineStyleParams"] = pe.LineStyleParams(
                width=3.1, color=c, shadowBlur=9, shadowColor=c
            )
            if series.get("areaStyle") is not None:
                p["AreaStyleParams"] = pe.AreaStyleParams(
                    ColorParams=pe.ColorParams(
                        type="linear",
                        x=0,
                        y=0,
                        x2=0,
                        y2=1,
                        ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(
                            pe.ColorStopsParams(offset=0, color=c),
                            pe.ColorStopsParams(offset=1, color=edge),
                        )),
                    ),
                    opacity=0.50,
                )
            p["ItemStyleParams"] = pe.ItemStyleParams(color=c)
        elif kind in {"bar", "pictorialBar"} and not observed:
            p["ItemStyleParams"] = pe.ItemStyleParams(
                ColorParams=pe.ColorParams(
                    type="linear",
                    x=0,
                    y=0,
                    x2=0,
                    y2=1,
                    ColorStopsParams=pe.ColorStopsParams(ComponentsParams=pe.ComponentsParams(
                        pe.ColorStopsParams(offset=0, color=c),
                        pe.ColorStopsParams(offset=1, color=edge),
                    )),
                ),
                borderRadius=3,
                borderColor=edge,
                borderWidth=0.75,
                shadowBlur=4,
                shadowColor=edge,
            )
        elif (
            kind in {"scatter", "effectScatter"}
            and not series.get("coordinateSystem") in {"geo", "geo3D"}
            and not observed
        ):
            if target == "supplied-compositions":
                p["symbolSize"] = 5
            p["ItemStyleParams"] = pe.ItemStyleParams(
                color=c,
                opacity=0.86,
                borderColor=edge,
                borderWidth=0.75,
                shadowBlur=6,
                shadowColor=edge,
            )
        elif kind == "scatter3D":
            p["symbolSize"] = 4 if target.endswith("orbit") else 7
            p["ItemStyleParams"] = pe.ItemStyleParams(color=c, opacity=0.83)
        elif kind == "funnel":
            p["ItemStyleParams"] = pe.ItemStyleParams(borderWidth=2, borderColor=NIGHT)
            p["LabelParams"] = pe.LabelParams(color="#ebf5ff", fontSize=12)
        elif kind in {"boxplot", "candlestick"} and not observed:
            p["ItemStyleParams"] = pe.ItemStyleParams(color=edge, borderColor=c, borderWidth=1.5)
        elif kind == "sunburst":
            p.update(radius=["10%", "87%"], center=["50%", "50%"])
        elif kind == "gauge":
            p.update(radius="91%", center=["50%", "56%"])
        elif kind in {"graph", "tree"}:
            if kind == "tree":
                p.update(top=14, bottom=13, left=24, right=24)
            p["LineStyleParams"] = pe.LineStyleParams(width=1.6, opacity=0.66, color="#7f97d7")
            if not observed:
                p["ItemStyleParams"] = pe.ItemStyleParams(color=c, shadowBlur=10, shadowColor=edge)
        elif kind == "chord":
            p.update(
                radius=["72%", "84%"],
                center=["50%", "50%"],
                LineStyleParams=pe.LineStyleParams(opacity=0.74),
                LabelParams=pe.LabelParams(color=INK, fontSize=11),
            )
        elif kind == "treemap":
            p.update(
                top=11,
                left=11,
                right=11,
                bottom=31,
                squareRatio=1.15,
                LabelParams=pe.LabelParams(color=INK, fontSize=10, formatter="{b}"),
                UpperLabelParams=pe.UpperLabelParams(textBorderWidth=0, color=INK, height=14),
                ItemStyleParams=pe.ItemStyleParams(borderColor=NIGHT, borderWidth=1.5, gapWidth=2),
            )
        elif kind == "radar":
            p["LineStyleParams"] = pe.LineStyleParams(width=2.5)
            p["AreaStyleParams"] = pe.AreaStyleParams(opacity=0.23)
        elif kind == "parallel":
            p["LineStyleParams"] = pe.LineStyleParams(width=1.65, opacity=0.39, color=c)
        elif kind in {"line3D", "lines3D"}:
            p["LineStyleParams"] = pe.LineStyleParams(width=5.5, opacity=0.94, color=c)
        if len(p) > 1:
            out.append(pe.SeriesParams(**p))
    return out


def _leaf(chart, key, group, observed):
    option = pe.PlotOption(chart)
    colors = PALETTES[group]
    zoom = option.get("dataZoom") or []
    if isinstance(zoom, dict):
        zoom = [zoom]
    has_slider = any(z.get("type") == "slider" for z in zoom)
    kwargs = {
        "width": "100%",
        "height": 360,
        "TitleParams": pe.TitleParams(show=False),
        "backgroundColor": NIGHT,
        "darkMode": True,
        "animation": False,
        "ToolboxParams": pe.ToolboxParams(show=False),
        "TextStyleParams": pe.TextStyleParams(color=INK, fontFamily="Segoe UI, Arial, sans-serif"),
    }
    # Let the marks occupy the image. The gallery supplies the headline and
    # caption in HTML; axes, native tooltips and meaningful scales stay live.
    if option.get("grid"):
        grids = option["grid"] if isinstance(option["grid"], list) else [option["grid"]]
        if len(grids) == 1:
            kwargs["GridParams"] = pe.GridParams(
                top=20, bottom=57 if has_slider else 24, left=24, right=22, containLabel=True
            )
    legend = option.get("legend")
    if legend and (isinstance(legend, dict) or len(legend) == 1):
        kwargs["LegendParams"] = pe.LegendParams(
            bottom=1,
            top="auto",
            left="center",
            type="scroll",
            TextStyleParams=pe.TextStyleParams(color=MUTED, fontSize=10),
            itemWidth=11,
            itemHeight=7,
        )
    if option.get("grid3D") and key in {"path3d", "bar3d", "points3d", "vectors3d", "surfaceviews"}:
        camera = {
            "bar3d": (32, -31, 132, 124, 76, 51),
            "path3d": (17, -24, 125, 114, 80, 74),
            "points3d": (31, 24, 125, 117, 96, 57),
            "vectors3d": (25, -32, 130, 100, 91, 73),
            "surfaceviews": (35, -28, 135, 117, 89, 59),
        }[key]
        alpha, beta, size, width, depth, height = camera
        kwargs["Grid3DParams"] = pe.Grid3DParams(
            top=0,
            bottom=0,
            left=0,
            right=0,
            width="100%",
            height="100%",
            boxWidth=width,
            boxDepth=depth,
            boxHeight=height,
            AxisTickParams=pe.AxisTickParams(show=False),
            AxisLabelParams=pe.AxisLabelParams(color=MUTED, fontSize=10),
            SplitLineParams=pe.SplitLineParams(LineStyleParams=pe.LineStyleParams(color="#253654")),
            ViewControlParams=pe.ViewControlParams(
                alpha=alpha,
                beta=beta,
                projection="orthographic",
                orthographicSize=size,
                minOrthographicSize=35,
                maxOrthographicSize=260,
                rotateMouseButton="left",
            ),
        )
    if option.get("polar"):
        kwargs["PolarParams"] = pe.PolarParams(radius="81%", center=["50%", "50%"])
    if option.get("radar"):
        kwargs["RadarParams"] = pe.RadarParams(radius="70%", center=["50%", "49%"])
    if option.get("parallel"):
        kwargs["ParallelParams"] = pe.ParallelParams(top=38, bottom=35, left=40, right=36)
    if option.get("singleAxis"):
        kwargs["SingleAxisParams"] = pe.SingleAxisParams(top=20, bottom=28, left=18, right=18)
    if key == "ternary":

        kwargs["GridParams"] = pe.GridParams(
            top=22,
            left="center",
            right="auto",
            bottom="auto",
            width=364,
            height=round(364 / 1.18),
            containLabel=False,
            outerBoundsMode="none",
        )
        kwargs["MediaParams"] = pe.MediaParams(ComponentsParams=pe.ComponentsParams(
            pe.MediaParams(
                QueryParams=pe.QueryParams(maxWidth=430),
                OptionParams=pe.OptionParams(
                    GridParams=pe.GridParams(
                        top=22,
                        left="center",
                        right="auto",
                        bottom="auto",
                        width=270,
                        height=round(270 / 1.18),
                        containLabel=False,
                        outerBoundsMode="none",
                    )
                ),
            )
        ))
    if key in {"treemap", "sunburst"} and not observed:
        kwargs["MediaParams"] = None
    if key == "surfaceviews" and any(
        v.get("id") == "supplied-section" for v in option.get("series", [])
    ):
        kwargs["TitleParams"] = pe.TitleParams(
            show=True,
            left=12,
            top=0,
            TextStyleParams=pe.TextStyleParams(fontSize=13, color=INK),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=10, color=MUTED),
        )
        kwargs["GridParams"] = pe.GridParams(
            top=50, left=25, right=20, bottom=24, containLabel=True
        )
    if key == "forest":
        kwargs["GraphicParams"] = pe.GraphicParams(ComponentsParams=pe.ComponentsParams())
    if key == "calendar":
        kwargs["CalendarParams"] = pe.CalendarParams(
            orient="horizontal", top=47, bottom=78, left=45, right=22, cellSize=["auto", "auto"]
        )
    if key in {"matrixheatmap", "calendar", "bar3d", "surfaceviews"} and (
        option.get("visualMap") or key == "bar3d"
    ):
        kwargs["VisualMapParams"] = pe.VisualMapParams(
            **({"show": False, "min": 0, "max": 22, "dimension": 2} if key == "bar3d" else {}),
            InRangeParams=pe.InRangeParams(
                color=(
                    ["#502092", "#864be8", "#122a55", "#25a5dc", "#94fff0"]
                    if key == "surfaceviews"
                    else ["#253180", "#7854f1", "#39c9f8", "#a3ffdb"]
                )
            ),
        )
    if option.get("geo"):
        zoom = {
            "geopoints": 1.21,
            "geobubbles": 1.21,
            "georoutes": 1.21,
            "choropleth": 1.18,
            "earthquakes": 1.12,
            "longevity": 1.12,
        }
        kwargs["GeoParams"] = pe.GeoParams(
            top=13,
            bottom=18,
            left=12,
            right=12,
            **(
                {"layoutCenter": ["50%", "48%"], "layoutSize": "100%", "zoom": zoom[key]}
                if key in zoom
                else {}
            ),
            ItemStyleParams=pe.ItemStyleParams(
                areaColor="#17264a", borderColor="#586f9a", borderWidth=0.6
            ),
            EmphasisParams=pe.EmphasisParams(
                ItemStyleParams=pe.ItemStyleParams(areaColor="#375c82")
            ),
        )
    if key == "carbon":
        kwargs["GridParams"] = pe.GridParams(
            top=18, bottom=58, left=45, right=20, containLabel=True
        )
    if key == "transitions":
        kwargs["LineStyleParams"] = pe.LineStyleParams(
            width=2.8, color="#b18cff", opacity=0.8, curveness=0.19
        )
    mark = _targets(option, colors, observed)
    if mark:
        kwargs["SeriesParams"] = pe.SeriesParams(ComponentsParams=pe.ComponentsParams(*mark))
    # World charts already carry named colors and meaningful scales. Keep them,
    # while giving the demo samples a coordinated dark presentation palette.
    if not observed:
        kwargs["theme"] = pe.Theme(
            "gallery-" + key,
            extends="nocturne",
            background=NIGHT,
            foreground=INK,
            colors=list(colors),
            grid_color="#243753",
        )
    return pe.Update(chart, **kwargs)


def authored_chart(chart, key, group):
    if key in DESIGNED:
        chart = DESIGNED[key]()
    option = pe.PlotOption(chart)
    is_world = group == "Real data"
    if isinstance(option, list):
        # Retain panel structure and spatial bindings. Style panels individually.
        for index, child in enumerate(chart.charts):
            chart = pe.Update(chart, view=index, replacement=_leaf(child, key, group, is_world))
        return chart
    return _leaf(chart, key, group, is_world)


@lru_cache(maxsize=1)
def world_programs():
    return runpy.run_path(str(SITE / "real-world-gallery/gallery.py"))


def world_chart(key):
    env = world_programs()
    fn = env[key]
    if key in {"earthquakes", "storms", "longevity"}:
        path = EX / "domains/ne_110m_admin_0_countries.geojson"
        atlas = pe.MapDefinition(
            "Natural Earth 1:110m countries", json.loads(path.read_text(encoding="utf8"))
        )
        return fn(atlas)
    return fn()


def example_sources():
    atlas = json.loads((EX / "atlas/BUILD-MANIFEST.json").read_text(encoding="utf8"))["images"]
    native = json.loads((EX / "domains/CAPABILITIES.json").read_text(encoding="utf8"))["types"]
    sources = {
        r["family"]: ROOT / r["source"]
        for r in atlas
        if r.get("family") and r.get("stage") == "customized" and r.get("language") == "python"
    }
    sources.update({Path(r["python"]).stem.lower(): ROOT / r["python"] for r in native})
    return sources


if __name__ == "__main__":
    from explorer_build import GROUPS, WORLD

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("design", choices=ART)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.design in {w[0] for w in WORLD}:
        chart = authored_chart(world_chart(args.design), args.design, "Real data")
    else:
        (group,) = [g for g, names in GROUPS.items() if args.design in names.split()]
        chart = authored_chart(
            runpy.run_path(str(example_sources()[args.design]))["chart"], args.design, group
        )
    pe.Export(chart, args.output)
