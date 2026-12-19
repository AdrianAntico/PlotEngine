"""Compile the interactive examples using the installed PlotEngine host API."""
import contextlib
import io
import json
from pathlib import Path
import re
import runpy

import plotengine as pe
import polars as pl

from live_showcase import DESIGNS, OBSERVED, REFINED, chart_for
from gallery_expansion import ART, DESIGNED, authored_chart, world_chart

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
EX = ROOT / "inst/examples/plotengine"
GROUPS = {
    "Change over time": "lines smoothlines steplines areas stackedareas themeriver candles calendar",
    "Compare values": "bars groupedbars stackedbars pictorialbar radar gauge polarbars polarlines",
    "Explore distributions": "boxes distribution histogram diagnostics forest",
    "Find relationships": "points effectscatter heatmap matrixheatmap parallel ternary polarscatter vectors",
    "Parts of a whole": "pie sunburst treemap funnel",
    "Connections & flow": "sankey chord network tree scene transitions",
    "Geography": "choropleth geopoints geobubbles georoutes flowgl",
    "Explore in 3D": "surface3d points3d bar3d path3d vectors3d surfaceviews",
}
FEATURE_LABELS = {
    "sankey": ("Current Lines", "Follow the flow from source to destination"),
    "surface3d": ("Signal Terrain", "Orbit a field of interlocking waves"),
    "points": ("Orbital Drift", "A spiral traced in thousands of points"),
    "network": ("Constellation", "A network of hubs and their connections"),
    "heatmap": ("Signal Mosaic", "A field of values rendered as color"),
    "lines": ("Phase Shift", "Curves tracing oscillations in time"),
    "bars": ("Signal Stack", "Layers and their combined total"),
    "pie": ("Radial Spectrum", "Compare values around a ring"),
    "candles": ("After the Bell", "Price ranges and a seven-session mean · synthetic"),
    "planets": ("Distant Worlds", "Orbital periods and planetary mass"),
    "yields": ("The Yield Curve", "Treasury rates across eleven maturities"),
}

WORLD = [
    ("earthquakes", "Earthquake magnitude and depth", "earthquakes depth seismic USGS map", "earthquakes"),
    ("planets", "Exoplanet periods", "planets space astronomy scatter", "exoplanets"),
    ("temperature", "Monthly temperature anomalies", "warming climate heatmap NASA", "gistemp"),
    ("yields", "Treasury yields by maturity", "economics bonds rates heatmap", "yields"),
    ("population", "World population by region", "population sunburst hierarchy", "population"),
    ("storms", "North Atlantic storm tracks", "weather hurricanes map", "storms"),
    ("carbon", "Atmospheric carbon dioxide", "CO2 climate trend", "co2"),
    ("electricity", "Electricity generation by source", "energy power stacked areas", "electricity"),
    ("longevity", "Life expectancy by country", "health map", "life_expectancy"),
    ("wellbeing", "Income and well-being", "income happiness bubbles", "wellbeing"),
]


def read(path):
    return path.read_text(encoding="utf8")


def dump_js(path, obj):
    path.write_text("window.example = " + json.dumps(obj, ensure_ascii=True, separators=(",", ":")) + ";", encoding="utf8")


def compile_one(dest, name, source, image, native):
    key = name.lower()
    group, = [g for g, keys in GROUPS.items() if key in keys.split()]
    with contextlib.redirect_stdout(io.StringIO()):
        env = runpy.run_path(str(source))
    frame = next((x for x in env.values() if isinstance(x, pl.DataFrame)), None)
    samples = []
    for var, table in env.items():
        if isinstance(table, pl.DataFrame):
            csv_name = f"{key}-{var}.csv"
            table.write_csv(dest / csv_name)
            samples.append(csv_name)
    snippets = {}
    for host, ext in [("Python", ".py"), ("R", ".R")]:
        code = read(source.with_suffix(ext))
        code = re.split(r"\n(?:import inspect|print\(formals\(|customized\s*(?:=|<-))", code)[0]
        if key == "choropleth" and host == "R":
            # Match Natural Earth names even on Windows with a non-UTF-8 locale.
            code = code.replace("index <- fread(", 'index <- fread(encoding="UTF-8", ')
        snippets[host] = code.strip()
    resources = re.findall(r'"([\w.-]+\.(?:csv|geojson))"', snippets["Python"])
    if resources:
        samples = resources
        for file in samples:
            (dest/file).write_bytes((source.parent/file).read_bytes())
    folder = "native" if native else "charts"
    return dict(id=key, name=name, group=group, image="../"+image,
                columns=frame.columns if frame is not None else [],
                guide=f"../{folder}/{key}.html", samples=samples, code=snippets), env["chart"]


def embed_exports(output):
    """Size the actual R and Python exports to their frames without a nested scrollbar."""
    style = ('<style>body{margin:0!important;padding:0!important}'
             '.plotengine{height:100vh!important}</style>')
    for key, *_ in WORLD:
        for host in ("html", "r-html"):
            folder = output / "docs-site" / "real-world-gallery" / host / key
            html = read(folder/"index.html")
            # Use the current shared binding for previews only. Keep the
            # original standalone publication and its assets unmodified.
            html = re.sub(r'src="assets/(?:plotengine-binding-[^/"]+/)?plotengine\.js"',
                          'src="../../../../play/assets/plotengine.js"', html)
            if 'vi-table.js' not in html:
                html = html.replace('</head>', '<script src="../../../../play/assets/vi-table.js"></script></head>', 1)
            (folder/"embed.html").write_text(html.replace("</head>", style+"</head>", 1), encoding="utf8")


def compile_designs(dest, cards, originals):
    # Every entry has an independently authored dark design, served through
    # the normal PlotEngine mount. Recipes and their theme catalog stay intact.
    if set(DESIGNS) & ART.keys() or set(DESIGNS) | ART.keys() != {c["id"] for c in cards}:
        raise ValueError("The Live designs and recipe catalogs must have the same IDs")
    for card in cards:
        key, group = card["id"], card["group"]
        if key in DESIGNS:
            card["showcase"] = "observed" if key in OBSERVED else "synthetic"
            card["designSource"] = "gallery_illustrations.py" if key in REFINED else "showcase.py"
            card["designProgram"] = "live_showcase.py"
            card["designImage"] = "../images/showcase/" + key + ".png"
            opted = chart_for(key)
            from atlas_recipes import author
            stem = "studio-" + key
            card["recipeCode"] = {}
            card["recipeData"] = stem + ".json"
            for lang, ext in (("R", ".R"), ("Python", ".py")):
                code, inputs = author(stem, opted, lang == "R", inline_series=True)
                card["recipeCode"][lang] = code
                (dest / (stem + ext)).write_text(code + "\n", encoding="utf-8")
                payload = json.dumps(inputs, allow_nan=False, ensure_ascii=False)
                if lang == "R":
                    (dest / card["recipeData"]).write_text(payload, encoding="utf-8")
                elif payload != (dest / card["recipeData"]).read_text(encoding="utf-8"):
                    raise ValueError(f"Different recipe inputs for {key}")
        else:
            observed = group == "Real data"
            card["showcase"] = "observed" if observed else ("synthetic" if key in DESIGNED else "sample")
            card["designSource"] = card["designProgram"] = "gallery_expansion.py"
            card["designImage"] = "../images/gallery-designs/" + key + ".webp"
            opted = authored_chart(world_chart(key) if observed else originals[key], key, group)
        card["designTitle"], card["designCaption"] = ART.get(key, FEATURE_LABELS.get(key, (card["name"], "")))
        mount = json.loads(pe.Mount(opted)["json"])
        dump_js(dest / ("design" + key + ".js"), {"design": mount})


def compile_site(output):
    embed_exports(output)
    dest = output / "play"
    dest.mkdir(exist_ok=True)
    themes = list(json.loads(read(ROOT / "inst/designs/theme-catalog.json")))
    atlas = json.loads(read(EX / "atlas/BUILD-MANIFEST.json"))["images"]
    native = json.loads(read(EX / "domains/CAPABILITIES.json"))["types"]
    families = json.loads(read(ROOT / "inst/schema/echarts-option-6.1.0.json"))["public_api"]["charts"]
    inputs = []
    for name in sorted(families):
        if name.endswith("Layer"):
            continue
        row = next(r for r in atlas if r.get("family")==name.lower() and
                   r["stage"]=="customized" and r["language"]=="python")
        inputs.append((name, ROOT / row["source"], row["image"], False))
    for row in native:
        inputs.append((Path(row["python"]).stem, ROOT / row["python"], row["images"]["python"], True))
    cards = []
    originals = {}
    for args in inputs:
        card, chart = compile_one(dest, *args)
        key = card["id"]
        originals[key] = chart
        records = {}
        for theme in themes:
            styled = pe.Update(chart, theme=theme)
            records[theme] = json.loads(pe.Mount(styled)["json"])
        if key in ("bars", "lines", "areas"):
            card["values"] = records["nocturne"]["charts"][0]["value"]["option"]["dataset"][0]["source"]["amount"]
        dump_js(dest / (key+".js"), records)
        cards.append(card)
    for key, title, tags, data in WORLD:
        folder = SITE / "real-world-gallery"
        csv_name = data+".csv"
        (dest/csv_name).write_bytes((folder/"data"/csv_name).read_bytes())
        cards.append(dict(id=key, name=title, group="Real data", columns=tags.split(),
                          samples=[csv_name], guide="real-world.html#"+title.lower().replace(" ","-"),
                          image=f"../docs-site/real-world-gallery/screenshots/{key}.png"))
    compile_designs(dest, cards, originals)
    designs = json.loads(read(ROOT / "inst/designs/curated.json"))["entries"]
    modes = {name: designs[name]["settings"]["mode"] for name in themes}
    dump_js(dest/"catalog.js", dict(modes=modes, cards=cards, groups=list(GROUPS)+["Real data"], themes=themes))
    runtime = pe.Assets(dest/"assets")
    tags = "".join(f'<script src="assets/{name}"></script>' for name in runtime["scripts"])
    (dest/"preview.html").write_text('<!DOCTYPE html><meta charset="utf-8"><title>Chart preview</title>'
        '<style>body{margin:0;font-family:system-ui}*{box-sizing:border-box}</style>'
        +tags+'<body><script src="../explorer/preview.js"></script></body>', encoding="utf8")
