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
MANY = pe.ComponentsParams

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
    "Explore in 3D": ("#66edfc", "#9b8bff", "#8cf4c6", "#ff9fbe"),
    "Real data": ("#79defd", "#ffca7e", "#ad9dff", "#71edc9", "#ff94b3"),
}

# Captions describe the encoding, not a result inferred from toy inputs.
ART = {
    "areas": ("The shape of the year", "Observed and planned profiles"),
    "bar3d": ("A skyline of values", "Height encodes the supplied value"),
    "boxes": ("The spread matters", "Quartiles, median and endpoints"),
    "calendar": ("A year in cells", "One cell per supplied day"),
    "diagnostics": ("Signal or structure?", "Fitted values and residuals"),
    "distribution": ("Where values gather", "Supplied density curves"),
    "forest": ("Estimates with room to move", "Point estimates and supplied intervals"),
    "funnel": ("What makes it through", "Widths compare stage counts"),
    "gauge": ("One reading, in context", "Position on the supplied scale"),
    "histogram": ("The distribution in bins", "Counts by value interval"),
    "parallel": ("Profiles across dimensions", "One trace per observation"),
    "path3d": ("Trajectories in space", "Follow ordered positions in 3D"),
    "points3d": ("A cloud you can orbit", "Points in three coordinates"),
    "radar": ("The profile has a shape", "Compare dimensions on their own spokes"),
    "scene": ("A system in one view", "Nodes and relationships"),
    "sunburst": ("The hierarchy unfolds", "Move from the center to the leaves"),
    "surfaceviews": ("One surface, two views", "Compare the shape and its projection"),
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


def paint(c0, c1):
    return pe.ColorParams(type="linear", x=0, y=0, x2=0, y2=1,
        ColorStopsParams=MANY(pe.ColorStopsParams(offset=0, color=c0),
                              pe.ColorStopsParams(offset=1, color=c1)))


def merge(a, b):
    return "#" + "".join(f"{int(.48*int(a[i:i+2],16)+.52*int(b[i:i+2],16)):02x}"
                         for i in (1, 3, 5))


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
            p["LineStyleParams"] = pe.LineStyleParams(width=2.8, color=c, shadowBlur=7, shadowColor=c)
            if series.get("areaStyle") is not None:
                p["AreaStyleParams"] = pe.AreaStyleParams(ColorParams=paint(edge, NIGHT), opacity=.65)
            p["ItemStyleParams"] = pe.ItemStyleParams(color=c)
        elif kind in {"bar", "pictorialBar"} and not observed:
            p["ItemStyleParams"] = pe.ItemStyleParams(ColorParams=paint(c, edge),
                borderRadius=3, borderColor=edge, borderWidth=.75, shadowBlur=4, shadowColor=edge)
        elif kind in {"scatter", "effectScatter"} and not series.get("coordinateSystem") in {"geo","geo3D"} and not observed:
            p["ItemStyleParams"] = pe.ItemStyleParams(color=c, opacity=.86,
                borderColor=edge, borderWidth=.75, shadowBlur=6, shadowColor=edge)
        elif kind == "funnel":
            p["ItemStyleParams"] = pe.ItemStyleParams(borderWidth=2, borderColor=NIGHT)
            p["LabelParams"] = pe.LabelParams(color="#ebf5ff", fontSize=12)
        elif kind in {"boxplot", "candlestick"} and not observed:
            p["ItemStyleParams"] = pe.ItemStyleParams(color=edge, borderColor=c, borderWidth=1.5)
        elif kind in {"graph", "tree"}:
            p["LineStyleParams"] = pe.LineStyleParams(width=1.6, opacity=.66, color="#7f97d7")
            if not observed:
                p["ItemStyleParams"] = pe.ItemStyleParams(color=c, shadowBlur=10, shadowColor=edge)
        elif kind == "chord":
            p.update(radius=["58%","69%"], center=["50%","58%"],
                     LineStyleParams=pe.LineStyleParams(opacity=.74),
                     LabelParams=pe.LabelParams(color=INK,fontSize=11))
        elif kind == "treemap":
            p["LabelParams"] = pe.LabelParams(color="#091a2d", fontWeight=700, fontSize=12)
            p["ItemStyleParams"] = pe.ItemStyleParams(borderColor=NIGHT, borderWidth=2, gapWidth=3)
        elif kind == "radar":
            p["LineStyleParams"] = pe.LineStyleParams(width=2.5)
            p["AreaStyleParams"] = pe.AreaStyleParams(opacity=.23)
        elif kind == "parallel":
            p["LineStyleParams"] = pe.LineStyleParams(width=2, opacity=.78)
        elif kind in {"line3D", "lines3D"}:
            p["LineStyleParams"] = pe.LineStyleParams(width=4, opacity=.9)
        if len(p) > 1:
            out.append(pe.SeriesParams(**p))
    return out


def _leaf(chart, key, group, observed, *, header=True):
    option = pe.PlotOption(chart)
    colors = PALETTES[group]
    headline, caption = ART[key]
    if key in DESIGNED:
        caption += "  •  Illustration"
    zoom = option.get("dataZoom") or []
    if isinstance(zoom, dict):
        zoom = [zoom]
    has_slider = any(z.get("type") == "slider" for z in zoom)
    kwargs = {
        "width": "100%",
        "height": 520 if observed else 420,
        "backgroundColor": NIGHT,
        "darkMode": True,
        "animation": False,
        "ToolboxParams": pe.ToolboxParams(show=False),
        "TextStyleParams": pe.TextStyleParams(color=INK, fontFamily="Segoe UI, Arial, sans-serif"),
    }
    if header:
        kwargs["TitleParams"] = pe.TitleParams(text=headline, subtext=caption, top=13, left=19,
            itemGap=7, TextStyleParams=pe.TextStyleParams(
                color=INK, fontSize=21, fontWeight=700, textShadowColor=colors[0], textShadowBlur=4),
            SubtextStyleParams=pe.SubtextStyleParams(color=MUTED, fontSize=11))
    grid = option.get("grid")
    if grid and (isinstance(grid, dict) or len(grid)==1):
        kwargs["GridParams"] = pe.GridParams(top=(105 if observed else 85) if header else 48, bottom=70 if has_slider else 48,
            left=65 if observed or key in {"forest","boxes","distribution"} else 48, right=25,
            containLabel=True)
    legend = option.get("legend")
    if legend and (isinstance(legend, dict) or len(legend)==1):
        kwargs["LegendParams"] = pe.LegendParams(top=(79 if observed else 62) if header else 26, left="center",
            TextStyleParams=pe.TextStyleParams(color=MUTED, fontSize=10), itemWidth=12)
    if key in {"path3d","bar3d","points3d","vectors3d"} and option.get("grid3D"):
        kwargs["Grid3DParams"] = pe.Grid3DParams(top=47, bottom=4,
            ViewControlParams=pe.ViewControlParams(alpha=24,beta=37,distance=117))
    if key == "forest":
        kwargs["GraphicParams"] = MANY()
    if key == "calendar":
        kwargs["CalendarParams"] = pe.CalendarParams(
            orient="horizontal",top=132,bottom=95,left=46,right=18,
            cellSize=["auto","auto"])
    if key in {"matrixheatmap","calendar","bar3d"} and (option.get("visualMap") or key=="bar3d"):
        kwargs["VisualMapParams"] = pe.VisualMapParams(
            **({"show":False,"min":0,"max":22,"dimension":2} if key=="bar3d" else {}),
            InRangeParams=pe.InRangeParams(color=["#244398","#7955e7","#39c9f8","#a3ffdb"]))
    if option.get("geo"):
        kwargs["GeoParams"] = pe.GeoParams(top=102 if observed else 87, bottom=25,
            ItemStyleParams=pe.ItemStyleParams(areaColor="#17264a", borderColor="#586f9a", borderWidth=.6),
            EmphasisParams=pe.EmphasisParams(ItemStyleParams=pe.ItemStyleParams(areaColor="#375c82")))
    mark = _targets(option, colors, observed)
    if mark:
        kwargs["SeriesParams"] = MANY(*mark)
    # World charts already carry named colors and meaningful scales. Keep them,
    # while giving the demo samples a coordinated dark presentation palette.
    if not observed:
        kwargs["theme"] = pe.Theme("gallery-"+key, extends="nocturne", background=NIGHT,
                                   foreground=INK, colors=list(colors), grid_color="#243753")
    return pe.Update(chart, **kwargs)


def authored_chart(chart, key, group):
    if key in DESIGNED:
        chart = DESIGNED[key]()
    option = pe.PlotOption(chart)
    is_world = group=="Real data"
    if isinstance(option, list):
        # Retain panel structure and spatial bindings. Style panels individually.
        for index, child in enumerate(chart.charts):
            chart = pe.Update(chart, view=index, replacement=_leaf(
                child, key, group, is_world, header=index==0))
        return chart
    return _leaf(chart, key, group, is_world)


@lru_cache(maxsize=1)
def world_programs():
    return runpy.run_path(str(SITE/"real-world-gallery/gallery.py"))


def world_chart(key):
    env = world_programs()
    fn = env[key]
    if key in {"earthquakes", "storms", "longevity"}:
        path = EX / "domains/ne_110m_admin_0_countries.geojson"
        atlas = pe.MapDefinition("Natural Earth 1:110m countries", json.loads(path.read_text(encoding="utf8")))
        return fn(atlas)
    return fn()


def example_sources():
    atlas = json.loads((EX/"atlas/BUILD-MANIFEST.json").read_text(encoding="utf8"))["images"]
    native = json.loads((EX/"domains/CAPABILITIES.json").read_text(encoding="utf8"))["types"]
    sources = {r["family"]: ROOT/r["source"] for r in atlas if r.get("family") and
               r.get("stage")=="customized" and r.get("language")=="python"}
    sources.update({Path(r["python"]).stem.lower():ROOT/r["python"] for r in native})
    return sources


if __name__ == "__main__":
    from explorer_build import GROUPS, WORLD
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("design", choices=ART)
    parser.add_argument("output", type=Path)
    args=parser.parse_args()
    if args.design in {w[0] for w in WORLD}:
        chart=authored_chart(world_chart(args.design), args.design, "Real data")
    else:
        group, = [g for g,names in GROUPS.items() if args.design in names.split()]
        chart=authored_chart(runpy.run_path(str(example_sources()[args.design]))["chart"], args.design, group)
    pe.Export(chart,args.output)
