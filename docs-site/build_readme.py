"""Generate the GitHub and PyPI pages with one shared quickstart."""
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
SITE="docs-site/docs/"
THUMBS=SITE+"images/showcase/"


def engine_credit(notices):
    assets = json.loads((ROOT / "python/src/plotengine/assets/shared-assets.json").read_text("utf8"))
    return (f"PlotEngine bundles [Apache ECharts {assets['echarts']}]({notices}) "
            f"as its JavaScript rendering engine and ECharts-GL {assets['echarts_gl']} for WebGL.")


FRAME_NOTE = ('PlotEngine accepts both **pandas and Polars DataFrames**. '
              'For pandas support, run `pip install "plotengine[pandas]"`.')


INTRO="""# [![PlotEngine — Interactive charts for R and Python](docs-site/docs/images/showcase/hero.png)](docs-site/showcase.py)

[![PyPI version](https://img.shields.io/pypi/v/plotengine)](https://pypi.org/project/plotengine/)
[![Python 3.10 through 3.15](https://img.shields.io/badge/Python-3.10%20to%203.15-3776ab)](python/pyproject.toml)
[![R 4.1 or newer](https://img.shields.io/badge/R-4.1%2B-276DC3)](DESCRIPTION)
[![Apache 2.0 license](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE)
[![Installed package tests](https://img.shields.io/badge/tests-6%20Python%20%2B%202%20R-087a68)](.github/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/docs-R%20%7C%20Python-indigo)](https://adrianantico.github.io/PlotEngine/)

PlotEngine is a charting library for R and Python. Build interactive charts from your tables, refresh them with new data and share them offline.

""" + engine_credit("THIRD_PARTY_NOTICES") + """

[Choose a chart](#choose-a-chart) · [Install](#install) · [Try the 30-second example](#a-line-chart-in-30-seconds) · [Explore real data](#real-world-examples)

<a href="docs-site/sculptures.py"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs-site/docs/images/showcase/sculptures.png"><img src="docs-site/docs/images/showcase/sculptures.webp" alt="Rotating 3D point clouds of a trefoil knot, a spiral galaxy and a folded shell"></picture></a>

[Build a trefoil, a spiral galaxy and a folded shell in WebGL](docs-site/sculptures.py) · [Still image](docs-site/docs/images/showcase/sculptures.png)

## Choose a chart

Build the NYC delay ridge with `Surface3D`. Map hour, month and delay rate straight from your table. [R](docs-site/atlas-components/card-surface3d.R) · [Python](docs-site/atlas-components/card-surface3d.py) · [Download the inputs](docs-site/atlas-components/card-surface3d.json)

Select a chart to open its interactive view, data and code in the Atlas. [Build these twelve views in Python](docs-site/cards.py) · [Data sources](docs-site/field-data/README.md)

<table>
"""
GRID = [
    [("Lines","Solar nearly catches nuclear power in 2025"),("Sankey","Fossil fuels still supply 57.4% of global electricity"),("Candles","10-year Treasury yields jumped in 2022")],
    [("Bars","52% of July departures at 7 pm were delayed"),("Network","New York departures to six destinations"),("Surface3D","New York delays by hour and month")],
    [("Calendar","Central Park daily highs in 2025"),("Distribution","Winter and summer temperatures in Central Park"),("Heatmap","NASA monthly temperature anomalies from 2000 through 2025")],
    [("Points","Earthquake magnitude and depth"),("Pie","How astronomers found 6,063 planets"),("Treemap","Population across World Bank regions")],
]
def positioning(base=""):
    copy = (ROOT / "docs-site/why.md").read_text(encoding="utf8")
    for folder in ("guides/", "reference/", "gallery/"):
        copy = copy.replace("](" + folder, "](" + base + folder)
    return copy.strip()


def showcase(images, scripts):
    pictures = [
        ("story-terrain", "The yield curve turned upside down", "In June 2023, two-year Treasuries yielded 1.06 percentage points more than ten-year Treasuries.", "fieldnotes.py", "WebGL surface of 84 monthly yield curves across 11 maturities"),
        ("story-ocean", "Across the Atlantic", "Follow the 2025 storm tracks to see where Melissa reached 165 knots.", "fieldnotes.py", "Atlantic hurricane tracks with peak winds marked for Melissa, Erin and Humberto"),
        ("power", "Where the world’s electricity came from", "In 2025, solar generation came within 33 TWh of nuclear power, while fossil fuels still supplied 57.4% of the total.", "power.py", "Electricity flows from nine sources into three groups"),
        ("story-climate", "A century of warming, month by month", "Read 1,752 monthly temperature anomalies alongside the annual record to see how 2024 reached 1.28 °C above the 1951–1980 average.", "fieldnotes.py", "Annual global temperatures and a heatmap of monthly anomalies from 1880 through 2025"),
    ]
    return "## Chart showcase\n\n" + "\n\n".join(
        f"### {heading}\n\n[![{alt}]({images}{slug}.png)]({scripts}{script})\n\n{caption} [Build this chart]({scripts}{script})"
        for slug, heading, caption, script, alt in pictures
    ) + "\n\n"

WHY = positioning(SITE)
END="""</table>

[Explore the interactive gallery](https://adrianantico.github.io/PlotEngine/gallery/types.html) · [Explore the real-world gallery](docs-site/docs/gallery/real-world.md)

## Why PlotEngine?

""" + WHY + """

<table>
<tr><th>R</th><th>Python</th></tr>
<tr>
<td valign="top">

```r
library(PlotEngine)
d <- data.table::data.table(
  day = 1:3, sales = c(8, 13, 11))
chart <- Lines(d, x="day", y="sales")
if (interactive()) print(chart)
```

</td>
<td valign="top">

```python
import plotengine as pe
import polars as pl
d = pl.DataFrame(dict(day=[1,2,3], sales=[8,13,11]))
chart = pe.Lines(d, x="day", y="sales")
chart.show()
```

</td>
</tr>
</table>

## Install

**R** · Install the GitHub package. On Windows, install [Rtools](https://cran.r-project.org/bin/windows/Rtools/) for your R version first.

```r
install.packages("remotes", repos="https://cloud.r-project.org")
remotes::install_github("AdrianAntico/PlotEngine")
```

**Python 3.10+** · Install from PyPI.

```sh
pip install plotengine
```

""" + FRAME_NOTE + """

<details><summary>Install from a source checkout</summary>

From the repository root, run `python -m pip install ./python`.

</details>

## A line chart in 30 seconds

**July and August accounted for 56 of the shop’s 65 extra units.** November was 16 units below last year. The bars show what each month contributed to the year’s net gain.
[Build the full comparison in R](docs-site/counter.R) · [Build it in Python](docs-site/counter.py)<br>
[![Monthly counter takings for two years, with the widest lead in July and August](docs-site/docs/images/showcase/counter-comparison.png)](docs-site/docs/images/showcase/counter-comparison.png)

Start with the two lines below using the same illustrative data. [Preview the basic chart](docs-site/docs/images/showcase/counter.png).

<table>
<tr><th>R · data.table</th><th>Python · Polars</th></tr>
<tr>
<td valign="top">

```r
library(PlotEngine)
library(data.table)
sales <- data.table(
  month = month.abb,
  prior = c(36, 48, 54, 63, 59, 52,
            46, 43, 47, 62, 68, 58),
  current = c(42, 39, 48, 55, 61, 68,
             74, 71, 63, 58, 52, 70)
)

chart <- Lines(
  sales, x = "month", y = c("current", "prior"),
  theme = "nocturne", smooth = TRUE,
  height = 350,
  ToolboxParams = ToolboxParams(show = FALSE),
  TitleParams = TitleParams(text = "Counter takings")
)
out <- "counter-r"
if (file.exists(out)) out <- tempfile("counter-r-", tmpdir = ".")
Export(chart, out)
print(file.path(out, "index.html"))
```

</td>
<td valign="top">

```python
import calendar
import polars as pl
import plotengine as pe

sales = pl.DataFrame({
    "month": list(calendar.month_abbr)[1:],
    "prior": [36, 48, 54, 63, 59, 52,
              46, 43, 47, 62, 68, 58],
    "current": [42, 39, 48, 55, 61, 68,
               74, 71, 63, 58, 52, 70],
})

chart = pe.Lines(
    sales, x="month",
    y=["current", "prior"],
    theme="nocturne", height=350,
    smooth=True,
    ToolboxParams=pe.ToolboxParams(show=False),
    TitleParams=pe.TitleParams(text="Counter takings"),
)

from pathlib import Path
from uuid import uuid4
out = Path("counter-report")
if out.exists():
    out = Path(f"counter-{uuid4().hex[:8]}")
pe.Export(chart, out)
print(out / "index.html")
```

</td>
</tr>
</table>

Open the printed `index.html` path. R and Python use separate folders and each rerun preserves earlier charts. Hover over July to compare **74 this year against 46 last year**. August ties July’s 28-unit lead.
Drag the slider to isolate the autumn reversal. Share the whole export folder so the chart works offline.

## Real-world examples

**[Explore the Atlas →](https://adrianantico.github.io/PlotEngine/live/atlas.html)** Compare flight delays, inspect the underlying data and download the R or Python program for each view.

[![July departures in the interactive data grid below the flight delay chart](docs-site/docs/images/showcase/atlas-data.png)](https://adrianantico.github.io/PlotEngine/live/atlas.html)

<details><summary>Run the Atlas offline</summary>

[Get the data](docs-site/field-data/README.md). From a checkout with PlotEngine installed, run `python docs-site/yield_lab.py` and open the printed path.

[View R code](docs-site/docs/images/showcase/atlas-r.png) · [View Python code](docs-site/docs/images/showcase/atlas-python.png) · [Chart data](docs-site/atlas-components/card-bars.json)

</details>

**Would you take the morning flight?** For Chicago Midway, 122 of 1,298 morning departures left at least 15 minutes late. In the evening it was 541 of 1,114. The gap was smaller for Austin, but the direction held across every qualifying destination.

[![New York departure delay differences for 37 destinations with at least 500 departures per window](docs-site/docs/images/showcase/story-corridors.png)](docs-site/field-data/README.md)

[![Compare departure delays by local hour and month across Newark, JFK and LaGuardia](docs-site/docs/images/showcase/story-flight.png)](docs-site/fieldnotes.py)

[Export your own map](docs-site/field-data/README.md) · [Route counts](docs-site/field-data/routes.csv) · [Hourly departures](docs-site/field-data/flights.csv) · [Explorer source](docs-site/yield_lab.py)

[![The largest fireball in the 1990–2025 sample released nine times the energy of the next largest](docs-site/docs/images/showcase/story-entry.png)](docs-site/fieldnotes.py)

[![Three decades of monthly NOAA sunspot numbers on a shared radial scale](docs-site/docs/images/showcase/story-solar.png)](docs-site/fieldnotes.py)

| [![Which exoplanets have years shorter than ten days?](docs-site/docs/images/showcase/story-worlds.png)](docs-site/docs/gallery/real-world.md#exoplanet-periods) | [![Two-year Treasuries yielded 106 basis points more than ten-year Treasuries in June 2023](docs-site/docs/images/showcase/story-spread.png)](docs-site/docs/gallery/real-world.md#treasury-yields-by-maturity) |
|:---:|:---:|
| The white line marks a ten-day orbit. Discovery methods favor different parts of this sample. | Each red bar marks a month when the shorter Treasury paid a higher yield. |

[Recreate the annotated charts](docs-site/fieldnotes.py) · [Inspect the sources](docs-site/real-world-gallery/SOURCES.md)

<details><summary>Four more investigations · seasonal CO₂, population, income and longevity</summary>

[![Comparing the same months across decades reveals the annual carbon cycle](docs-site/docs/images/showcase/story-carbon.png)](docs-site/docs/gallery/real-world.md#atmospheric-carbon-dioxide)

[![East Asia and Pacific plus South Asia account for half the population in the sample](docs-site/docs/images/showcase/story-people.png)](docs-site/docs/gallery/real-world.md#world-population-by-region)

[![Life expectancy against GDP per capita for 197 economies](docs-site/docs/images/showcase/story-income.png)](docs-site/docs/gallery/real-world.md#income-and-well-being)

[![Country life expectancy ranges within each region](docs-site/docs/images/showcase/story-longevity.png)](docs-site/docs/gallery/real-world.md#life-expectancy-by-country)

</details>

**Can you spot the edges of tectonic plates without a basemap?** Each dot marks a USGS earthquake.
Larger dots mean higher magnitudes. Cyan marks depths below 70 km, violet 70 to under 300 km, and pink 300 km or deeper.

[![Earthquakes trace a horseshoe around the Pacific and a ridge through the Atlantic](docs-site/docs/images/showcase/epicenters.png)](docs-site/docs/gallery/real-world.md#earthquake-magnitude-and-depth)

[Explore the ten original datasets](docs-site/docs/gallery/real-world.md) · [Data sources](docs-site/real-world-gallery/SOURCES.md) · [Recreate the previews](docs-site/showcase_data.py)

## Choose a theme

Change `theme` in the example from `"nocturne"` to `"porcelain"` for light paper or `"blueprint"` for deep blue.
These six previews use identical data. [Browse all 32 themes](docs-site/docs/gallery/themes.md).

[![The same rose chart in aurora, porcelain, velvet, blueprint, ember and nocturne](docs-site/docs/images/showcase/themes.png)](docs-site/docs/gallery/themes.md)

## Optional Python editor

Plot Studio edits one chart at a time in a local browser. Build Lines, Areas, Bars, Points, Heatmap, Candles or Forest charts visually, or open a saved Python chart. Use the R or Python API for multi-panel layouts and the full set of chart families.

<a href="docs-site/docs/guides/studio.md"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs-site/docs/images/showcase/tour.png"><img src="docs-site/docs/images/showcase/tour.webp" alt="In Plot Studio, inspect July sales, drag the time slider to zoom and switch from Nocturne to Porcelain."></picture></a>

[Plot Studio guide](docs-site/docs/guides/studio.md) · `python -m plotengine.studio` · [Recreate this tour](docs-site/tour.py) · [Still image](docs-site/docs/images/showcase/tour.png)

## Continue with your chart

**Build** · [Supply your own data](docs-site/docs/guides/data.md) · [Split into panels](docs-site/docs/guides/groups.md) · [Customize with Params](docs-site/docs/guides/params.md)

**Explore** · [3D and maps](docs-site/docs/guides/spatial.md) · [Live updates in Shiny](docs-site/docs/guides/live.md)

**Share** · [Save, reopen and embed](docs-site/docs/guides/lifecycle.md) · [Slides and documents](docs-site/docs/guides/office.md)

**Reference** · [R](docs-site/docs/reference/r.md) · [Python](docs-site/docs/reference/python.md) · [Host differences](docs-site/docs/guides/hosts.md) · [Limitations](docs-site/docs/guides/limits.md)

Try `Discover("Lines")` in R or `pe.Discover("Lines")` in Python to see the available settings.

## License

PlotEngine is available under the [Apache License, Version 2.0](LICENSE).
Bundled components retain their respective licenses. See [third-party notices](THIRD_PARTY_NOTICES).
"""
def render():
    rows=[]
    for group in GRID:
        rows.append("<tr>")
        for name, description in group:
            slug=name.lower()
            if not (ROOT / THUMBS / f"card-{slug}.png").is_file():
                raise FileNotFoundError(f"Run docs-site/cards.py to generate card-{slug}.png")
            rows.append("".join(["<td align=\"center\">",f'<a href="https://adrianantico.github.io/PlotEngine/live/atlas.html#card-{slug}">',f'<img src="{THUMBS}card-{slug}.png" width="300" alt="{description}">',f'<br><strong>{name}</strong></a>',"</td>"]))
        rows.append("</tr>")
    page=INTRO+"\n".join(rows)+"\n"+END
    # Lead with the chart gallery rather than connected applications.
    intro, rest=page.split('## Choose a chart',1)
    grid, rest=rest.split('## Why PlotEngine?',1)
    why, rest=rest.split('## Install',1)
    start, tail=rest.split('## Real-world examples',1)
    before, sculptures=intro.split('<a href="docs-site/sculptures.py">')
    benefits, preview=why.split("<table>",1)
    commands, example=start.split("## A line chart in 30 seconds",1)
    connected = """## Connected Analytics

[![Select North and South, then Books and Games to see 49 orders across four records](docs-site/docs/images/showcase/connected.png)](https://adrianantico.github.io/PlotEngine/live/connected/index.html)

**[Try the interactive display](https://adrianantico.github.io/PlotEngine/live/connected/index.html)** · [Python](dev/tools/cross_filter.py) · [R](dev/tools/cross_filter.R) · [Installation and more examples](https://adrianantico.github.io/PlotEngine/guides/groups.html)

Click North and South, then Books and Games. Four records account for 49 orders. Search the table to narrow the charts, text and dispatch plan together. Everything runs in the browser, even offline.

[Explore the seven-page bike demand example](examples/decomposition/README.md) to trace a model error from the executive summary to the daily records.

[Build your own offline application](examples/applications/README.md) with a custom page, shared filters and a live decision calculator. Explore flight delays, campaign costs, inventory, bond yields and model errors.

"""
    real_world, theme_and_after = tail.split('## Choose a theme', 1)
    theme_and_after = theme_and_after.replace('## Continue with your chart', connected+'## Continue with your chart', 1)
    return (before+'## Choose a chart'+grid+'## Why PlotEngine?' +benefits+'## Install'+commands+
            'Preview a chart in your interactive session.\n\n<table>'+preview+
            '## A line chart in 30 seconds'+example+
            '## Real-world examples'+real_world+
            '<a href="docs-site/sculptures.py">'+sculptures+
            showcase(THUMBS,'docs-site/')+'## Choose a theme'+theme_and_after).replace('</td>\n<td valign=', '</td><td valign=').replace('<table>\n<tr><th>', '<table><tr><th>').replace('</th></tr>\n<tr>', '</th></tr><tr>').replace('</td>\n</tr>\n</table>', '</td></tr></table>')

if __name__=="__main__":
    readme=render()
    for token in ("<td","<tr>","</tr>","</table>"):
        readme=readme.replace(">\n"+token,">"+token)
    readme=readme.replace(")\n\n[![",")\n[![").replace("```\n\n</td>","```\n</td>")
    for section in ("Explore","Share","Reference"):
        readme=readme.replace("\n\n**"+section+"**","<br>\n**"+section+"**")
    readme=readme.replace("\n\n[Recreate these illustrations", "\n[Recreate these illustrations")
    (ROOT/"README.md").write_text(readme,encoding="utf8",newline="\n")
    base = "https://github.com/AdrianAntico/PlotEngine"
    images = "https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/" + THUMBS
    pitch = positioning(base + "/blob/main/" + SITE)
    code = readme.rsplit("```python\n", 1)[1].split("```")[0]
    package = f"""# PlotEngine

Build an interactive chart from your data, refresh it with new data and share it offline.

{engine_credit(base + "/blob/main/THIRD_PARTY_NOTICES")}

![PlotEngine for R and Python]({images}hero.png)

```sh
pip install plotengine
```

{FRAME_NOTE}

## Connected Analytics

Click a region, narrow the results by product and export the matching orders. The charts, table, text and diagram update together offline.

On Python 3.11–3.14, install `python -m pip install "plotengine[connected]"` to author all four panels. The chart library alone supports Python 3.10 and newer.

[Build a seven-page demand analysis]({base}/tree/main/examples/decomposition) with a custom HTML layout, linked filters and a record explorer. The offline file contains all embedded rows.

[Run the linked example]({base}/blob/main/dev/tools/cross_filter.py) · [Explore the chart showcase]({base}#chart-showcase)

## Plot two years of sales in 30 seconds

```python
{code}```

Open the printed `index.html` path and hover over July to compare 74 this year against 46 last year.
Share the whole folder so the chart can load its local assets.

[Add monthly gains and losses]({base}/blob/main/docs-site/counter.py) to see how July and August supplied 56 of the 65 extra units.

![Counter takings with changes relative to last year]({images}counter-comparison.png)

## Explore real data

Follow 13 storms across the North Atlantic. The brightest pink segments mark winds of at least 137 knots.

![Atlantic storms in 2025 with peak winds annotated]({images}story-ocean.png)

[Explore the gallery]({base}/blob/main/docs-site/docs/gallery/real-world.md) · [PlotEngine on GitHub]({base}) · [Apache License 2.0]({base}/blob/main/LICENSE)
"""
    (ROOT/"python/README.md").write_text(package, encoding="utf8", newline="\n")
