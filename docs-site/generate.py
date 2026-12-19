"""Generate the browsable example pages from the shipped programs and their manifests."""
from __future__ import annotations

import ast
import html
import inspect
import json
import os
import re
import sys
import textwrap
from pathlib import Path

import yaml

from build_readme import FRAME_NOTE, engine_credit, positioning, showcase

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
DOCS = SITE / "docs"
EX = ROOT / "inst/examples/plotengine"
REPO = "https://github.com/AdrianAntico/PlotEngine/blob/main/"
RAW = "https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/"
nav = []

def read(path):
    return path.read_text(encoding="utf-8")

def load(path):
    return json.loads(read(path))

def page(path, title, body):
    path = DOCS / (path + ".md")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("# " + title + "\n\n" + body.strip() + "\n", encoding="utf-8", newline="\n")
    return path.relative_to(DOCS).as_posix()

def tabs(entries):
    blocks = []
    for host, source, caption, image in entries:
        path = ROOT / source
        language = "r" if host == "R" else "python"
        code = read(path).strip()
        picture = f"\n\n![{caption}]({RAW}{image})" if image else ""
        body = f"```{language}\n{code}\n```\n\n[Download the {host} program]({REPO}{source}){picture}"
        blocks.append(f'=== "{host}"\n\n' + textwrap.indent(body, "    "))
    return "\n\n".join(blocks)

def embed(url, title):
    return f'<iframe src="{url}" title="{title}" loading="lazy" width="100%" height="490"></iframe>'

def index(links):
    return "\n".join(f"- [{label}]({target})" for label,target in links)

def main():
    import plotengine as pe
    rows = load(EX/"readme/MANIFEST.json")["examples"]
    content = load(EX/"readme/CONTENT.json")
    metadata = {e["id"]: e for f in content["families"] for e in f["examples"]}
    pairs = {}
    for r in rows:
        pairs.setdefault(r["id"],{})[r["language"]]=r
    def example(key):
        title = metadata.get(key,{}).get("title",key.replace("-"," ").capitalize())
        return tabs([(host, pairs[key][lang]["source"],title, pairs[key][lang].get("artifact")) for host,lang in [("R","r"),("Python","python")]])
    charts = sorted(n for n in load(ROOT/"inst/schema/echarts-option-6.1.0.json")["public_api"]["charts"] if not n.endswith("Layer"))
    atlas = load(EX/"atlas/BUILD-MANIFEST.json")["images"]
    represented = set()
    family_nav = []
    cards = []
    for name in charts:
        slug = name.lower()
        images = [x for x in atlas if x.get("family")==slug]
        minimal = next(x for x in images if x["language"]=="python" and x["stage"]=="minimal")
        cards.append(f'[![{name}]({RAW}{minimal["image"]}) **{name}**](../charts/{slug}.md)')
        entries = []
        for host,lang in [("R","r"),("Python","python")]:
            row = next(x for x in images if x["language"].lower()==lang and x["stage"]=="customized")
            entries.append((host,row["source"],name,row["image"]))
        sections=[]
        for key,pair in pairs.items():
            if key.startswith("theme-"):continue
            tree=ast.parse(read(ROOT/pair["python"]["source"]))
            if any(isinstance(n,ast.Call) and isinstance(n.func,ast.Attribute) and n.func.attr==name for n in ast.walk(tree)):
                sections.append(key)
        order={"minimal":0,"common":1,"advanced":2}
        sections.sort(key=lambda k:order.get(metadata.get(k,{}).get("level"),1))
        intro = next((f["blurb"] for f in content["families"] if f["family"]==slug), f"Draw supplied observations with `{name}`. The examples show the required columns and how to customize the chart.")
        parts=[intro]
        for k in sections:
            entry=metadata.get(k,{})
            parts.extend(["## "+entry.get("title",k.replace("-"," ").capitalize()),entry.get("note",""),example(k)])
        parts.extend(["## From the first chart to a customized view",tabs(entries)])
        represented.update(sections)
        family_nav.append({name:page("charts/"+slug,name,"\n\n".join(parts))})
    native_nav=[]
    for row in load(EX/"domains/CAPABILITIES.json")["types"]:
        title=row["name"]; slug=Path(row["python"]).stem.lower()
        body=row["purpose"]+"\n\n"+tabs([(h,row[l],title,row["images"][l]) for h,l in [("R","r"),("Python","python")]])
        native_nav.append({title:page("native/"+slug,title,body)})
    themes=load(ROOT/"inst/designs/theme-catalog.json")
    designs=load(ROOT/"inst/designs/curated.json")["entries"]
    labels={n:designs[n]["settings"]["mode"]+"-"+n.split("-")[0] for n in themes}
    theme_nav=[]
    for name in sorted(themes,key=labels.get):
        k="theme-"+name
        theme_nav.append({labels[name]:page("themes/"+name,labels[name],f"Use `{name}` in R and Python.\n\n"+example(k))})
        represented.add(k)
    remaining=sorted(pairs.keys()-represented)
    recipes=page("guides/recipes","Composition and editing recipes","\n\n".join("## "+metadata.get(k,{}).get("title",k.replace("-"," ").capitalize())+"\n\n"+example(k) for k in remaining))
    benefits = positioning()
    intro=page("index","PlotEngine",
               "Build the same interactive chart in R and Python, refresh it with new data and share it offline."
               + "\n\n" + engine_credit(REPO + "THIRD_PARTY_NOTICES") +
               "\n\n## Why PlotEngine?\n\n"+benefits+"\n\n## Connected Analytics\n\n"
               "[![Select two regions and two products to see 49 orders](images/showcase/connected.png)](live/connected/index.html)\n\n"
               "[Try the dispatch board](live/connected/index.html) · [Build it in R or Python](guides/groups.md#connected-analytics)\n\n"
               "Select North and South, then Books and Games. Four records account for 49 orders. "
               "Search the table to narrow the selection across all panels.\n\n[Build a seven-page demand analysis](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/decomposition) with your own layout, linked charts and a searchable record explorer.\n\n## Try the chart\n\n"
               "**Which months paid for the year’s growth?** This illustrative shop gained 65 units. "
               "Hover over July and November to compare takings with last year and see the monthly difference.\n\n"
               '<iframe src="live/comparison/index.html" title="Counter takings and monthly changes" width="100%" height="660"></iframe>\n\n'
               '[Full width](live/comparison/index.html) · [R recipe](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.R) · [Python recipe](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.py)\n\n'
               "### Start with a single line\n\nHover over a month or drag the navigator to inspect a shorter period.\n\n"
               +embed("live/counter/index.html","Monthly counter takings")
               +"\n\n[Build this chart in R](start/r.md) · [Build it in Python](start/python.md) · "
               "[Choose a chart](gallery/types.md)\n\n"+showcase("images/showcase/",REPO+"docs-site/"))
    start=[]
    for host,lang in [("R","r"),("Python","python")]:
        install = ('```r\ninstall.packages("remotes")\nremotes::install_github("AdrianAntico/PlotEngine")\n```\n\n'
                   'This package compiles C code. On Windows install [Rtools](https://cran.r-project.org/bin/windows/Rtools/) for your version of R first.'
                   if lang == "r" else
                   'Use Python 3.10 or newer. Install from PyPI.\n\n```sh\npip install plotengine\n```\n\n'
                   + FRAME_NOTE + ' If your x-axis uses a pandas index, call `df.reset_index()` first to make it a column.\n\n'
                   'For a source checkout, run `python -m pip install ./python` from the repository root.')
        # Keep construction and export together, even with a saved language preference.
        examples = []
        for label, language in [(host, lang), ("R", "r") if lang == "python" else ("Python", "python")]:
            row = pairs["lines-single-minimal"][language]
            code = read(ROOT / row["source"]).strip()
            # The Polars preview uses Unicode box drawing, which can fail on
            # Windows when stdout is redirected through a legacy code page.
            code = code.replace("print(sales)\n\n", "")
            if language == "r":
                code = code.replace("chart <- Lines(", 'chart <- Lines(\n  theme = Theme("arctic"),')
                code += '\n\nExport(chart, "counter-report")'
            else:
                code = code.replace("chart = pe.Lines(", 'chart = pe.Lines(\n    theme=pe.Theme("arctic"),')
                code += '\n\npe.Export(chart, "counter-report")'
            examples.append(f'=== "{label}"\n\n' + textwrap.indent(f'```{language}\n{code}\n```', "    "))
        guide = (install + "\n\n## Plot twelve months of counter takings\n\n"
                 "Choose the tab for your installation. This example uses the light `arctic` theme. "
                 "Change it to `nocturne` for a dark chart or [browse all themes](../gallery/themes.md).\n\n"
                 + "\n\n".join(examples) + "\n\n## Check the result\n\n"
                 "Open `counter-report/index.html` in a browser. Hover over July to check the peak of 74. "
                 "For another export, choose a new folder name. Share the directory with its assets. [Save and reopen an editable chart](../guides/lifecycle.md).")
        start.append({host: page("start/"+lang, "Getting started in "+host, guide)})
    type_index=page("gallery/types","Chart types","Hover the example, then choose a family by its data shape.\n\n"+embed("../live/density/index.html","Grouped supplied densities")+"\n\n<div class=\"grid cards\" markdown>\n\n"+index_cards(cards)+"\n\n</div>\n\n## Native chart types and variants\n\n"+index([(next(iter(n)), "../"+next(iter(n.values()))) for n in native_nav]))
    theme_index=page("gallery/themes","Theme gallery","Compare the same observations across 32 themes. Open a theme for both host programs.\n\n"+embed("../live/theme/index.html","Theme example")+"\n\n<div class=\"grid cards\" markdown>\n\n"+index_cards([f"[![{n}]({RAW}man/figures/plotengine-atlas/thumbs/{n}-theme-python.png) **{labels[n]}**](../themes/{n}.md)" for n in sorted(themes,key=labels.get)])+"\n\n</div>")
    real=[]
    labels={"earthquakes":"Earthquake magnitude and depth","storms":"North Atlantic storm tracks","yields":"Treasury yields by maturity","temperature":"Monthly temperature anomalies","carbon":"Atmospheric carbon dioxide","electricity":"Electricity generation by source","planets":"Exoplanet periods","wellbeing":"Income and well-being","longevity":"Life expectancy by country","population":"World population by region"}
    for k,label in labels.items():
        parts=[]
        for host,directory,ext in [("R","r-html","R"),("Python","html","py")]:
            chart=f"../docs-site/real-world-gallery/{directory}/{k}/index.html"
            body=embed(chart,label+" in "+host)+f"\n\n[Open full size]({chart}) · [Gallery program]({REPO}docs-site/real-world-gallery/gallery.{ext})"
            source = read(ROOT/f"docs-site/real-world-gallery/gallery.{ext}")
            if ext=="R":
                code=re.search(rf"^{k} <- function.*?^}}",source,re.M|re.S)[0]
            else:
                fn=next(n for n in ast.parse(source).body if getattr(n,"name",None)==k)
                code=ast.get_source_segment(source,fn)
            # Keep the actual public constructors visible in both code tabs.
            for setting in ("TitleParams", "GridParams", "DataZoomParams",
                            "InsideZoomParams", "SliderZoomParams"):
                prefix = r"pe\." if ext == "py" else ""
                if re.search(rf"\b{setting}\s*=\s*(?!\s*{prefix}{setting}\()", code):
                    raise ValueError(f"{k} ({host}): show {setting} directly with named arguments")
            body += "\n\n```"+("r" if ext=="R" else "python")+"\n"+code+"\n```"
            parts.append(f'=== "{host}"\n\n'+textwrap.indent(body,"    "))
        real.extend(["## "+label,*parts])
    world=page("gallery/real-world","Real-world gallery","Ten interactive charts use published measurements. [Data sources and display choices]("+REPO+"docs-site/real-world-gallery/SOURCES.md).\n\n"+"\n\n".join(real))
    guides=[]
    for slug,title,description,source in GUIDES:
        if slug == "groups":
            description += "\n\n" + read(SITE/"source/docs/MIXED-DISPLAY.md").strip()
        guides.append({title:page("guides/"+slug,title,description+"\n\n"+f"[Detailed guide]({REPO}{source})")})
    guides.append({"Refresh a saved chart":"guides/refresh.md"})
    guides.append({"More recipes":recipes})
    rr=[]
    for p in sorted((ROOT/"man").glob("*.Rd"), key=lambda path: path.name.casefold()):
        title=re.search(r"\\title\{(.*?)\}",read(p),re.S)
        rr.append(f"- [{p.stem}](../rd/{p.stem}.html) — {' '.join(title[1].split()) if title else p.stem}")
    rref=page("reference/r","R function reference","Help topics from the package manual. Each topic includes its usage and arguments.\n\n"+"\n".join(rr))
    pyref={}
    for name in sorted(n for n in dir(pe) if not n.startswith("_")):
        obj=getattr(pe,name)
        if not callable(obj) or not getattr(obj,"__module__","").startswith("plotengine"):continue
        try: sig=str(inspect.signature(obj))
        except (TypeError,ValueError):continue
        doc=inspect.getdoc(obj) or "See the signature and parameter defaults below."
        # Avoid transient memory addresses in signature representations.
        sig=re.sub(r"<object object at 0x[0-9A-Fa-f]+>","UNSET",sig)
        pyref.setdefault(name[0].upper(), []).append("## "+name+"\n\n"+ "<div class=\"api-doc\">"+html.escape(doc)+"</div>" +"\n\n```python\n"+name+sig+"\n```")
    python_letters=[]
    for initial, sections in sorted(pyref.items()):
        slug="python-"+initial.lower()
        page("reference/"+slug,"Python API · "+initial,"\n\n".join(sections))
        python_letters.append((initial,slug+".md"))
    pref=page("reference/python","Python API reference","Find a public operation or typed parameter by its first letter. Entries use the installed package’s docstrings and signatures.\n\n"+index(python_letters))
    license_page=page("license","License","PlotEngine is distributed under the Apache License, Version 2.0. [Third-party notices]("+REPO+"THIRD_PARTY_NOTICES).\n\n```text\n"+read(ROOT/"LICENSE").strip()+"\n```")
    nav=[{"Home":intro},{"Getting started":start},{"Gallery":[{"Chart types":type_index},{"Real-world data":world},{"Themes":theme_index}]},{"Chart families":family_nav},{"Native types and variants":native_nav},{"Guides":guides},{"Themes":theme_nav},{"Reference":[{"R":rref},{"Python":pref},{"Complete example handbook":"handbook.md"}]},{"License":license_page}]
    (SITE/"nav.yml").write_text(yaml.safe_dump(nav,sort_keys=False,allow_unicode=True),encoding="utf8",newline="\n")

def index_cards(cards):
    return "\n\n".join("- "+card for card in cards)

GUIDES=[
("data","Supplied data","Put one observation on each row. Map the existing columns to chart roles. For a density, supply its x coordinates and ordinates. For an interval, supply its endpoints. Dates on a time axis retain their elapsed spacing.","docs-site/source/GALLERY.md"),
("groups","Grouping and display","Use a group column to distinguish series. Use `DisplayParams(type=\"grid\")` to place groups in separate panels. Set common axis bounds when comparing magnitudes across panels.","docs-site/source/docs/DISPLAY-PARAMS.md"),
("params","Typed customization","Discover a constructor’s arguments, then change a single component with its matching Params constructor. Omission inherits existing settings. Use the parameter reference for accepted nested types.","docs-site/source/docs/PARAMS-REFERENCE.md"),
("themes","Choosing a theme","Open the [theme gallery](../gallery/themes.md) to compare light and dark treatments of the same data. Select a theme by its installed name.","docs-site/source/THEMES.md"),
("lifecycle","Save, open, export and mount","Save the editable chart to continue working. Export an HTML publication for a reader. To embed a chart in a host application, use Assets and Mount. [Executable lifecycle examples](recipes.md)." + (SITE / "data-view.md").read_text("utf8")+"\n","docs-site/source/docs/PUBLIC-API-WORKFLOWS.md"),
("live","Live updates and Shiny","In a Shiny application, create the output with Output and Render. Use Live and Update inside a reactive observer to change the mounted chart. [Worked examples](../handbook.md#interaction-and-lifecycle).","docs-site/source/docs/PUBLIC-API-WORKFLOWS.md"),
("spatial","3D and maps","Use a [surface](../charts/surface3d.md) for a supplied grid, or [geographic routes](../native/georoutes.md) for paired coordinates. Geographic maps accept local GeoJSON.","docs-site/source/docs/NATIVE-DOMAINS.md"),
("studio","Plot Studio","Plot Studio is an optional local editor for one chart at a time. Its visual builder supports Lines, Areas, Bars, Points, Heatmap, Candles and Forest. For multi-panel layouts and the full catalog, use the R or Python API. With PlotEngine installed, run `python -m plotengine.studio` to open the editor in your browser. Load your table in **Data & mapping**, choose a chart, then use **Download chart** to keep an editable copy.","docs-site/source/docs/PLOT-STUDIO.md"),
("office","Slides and documents","Use [slide capabilities]("+REPO+"docs-site/source/docs/SLIDES.md) to inspect which charts become editable Office objects. The document guide describes native Word charts, supplied-value tables, and image fallbacks.","docs-site/source/docs/DOCUMENTS.md"),
("hosts","R and Python differences","Choose the host native to your table. Dates, group encoding, portable export and live updates have host-specific behavior. Read the [language comparison](../handbook.md#language-differences) before exchanging artifacts.","docs-site/source/API.md"),
("limits","Limitations","PlotEngine draws supplied quantities. Statistical fitting, interval estimation and geographic aggregation belong upstream. Save/Open retains authored settings; transient camera or pointer state has separate limits. [Full limitations](../handbook.md#limitations).","inst/CONTRACT.md")]
if __name__=="__main__":
    main()
