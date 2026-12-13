# [![PlotEngine — Interactive charts for R and Python](docs-site/docs/images/showcase/hero.png)](docs-site/showcase.py)
[![PyPI target 0.1.0](https://img.shields.io/badge/PyPI%20target-0.1.0-3776ab)](python/pyproject.toml)
[![Python 3.10 through 3.15](https://img.shields.io/badge/Python-3.10%20to%203.15-3776ab)](python/pyproject.toml)
[![R 4.1 or newer](https://img.shields.io/badge/R-4.1%2B-276DC3)](DESCRIPTION)
[![Apache 2.0 license](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE)
[![Installed package tests](https://img.shields.io/badge/tests-6%20Python%20%2B%202%20R-087a68)](.github/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/docs-R%20%7C%20Python-indigo)](docs-site/docs/index.md)

Build the same interactive chart in R and Python, refresh it with new data and share it offline.

[Install](#install) · [Try the 30-second example](#a-line-chart-in-30-seconds) · [Explore real data](#real-world-examples)

<a href="docs-site/docs/guides/studio.md"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs-site/docs/images/showcase/tour.png"><img src="docs-site/docs/images/showcase/tour.webp" alt="In Plot Studio, inspect July sales, drag the time slider to zoom and switch from Nocturne to Porcelain."></picture></a>

[Plot Studio guide](docs-site/docs/guides/studio.md) · `python -m plotengine.studio` · [Recreate this tour](docs-site/tour.py) · [Still image](docs-site/docs/images/showcase/tour.png)

## Why PlotEngine?

- **Move between R and Python without relearning the chart.** The [R](docs-site/docs/reference/r.md) and [Python](docs-site/docs/reference/python.md) APIs share chart names and 250 named `*Params` constructors.
- **Choose the view that fits the question.** Explore [33 chart families](docs-site/docs/gallery/types.md), [32 themes](docs-site/docs/gallery/themes.md) and [WebGL surfaces and 3D points](docs-site/docs/guides/spatial.md) with runnable examples.
- **Fine-tune a chart without another coding cycle.** [Plot Studio](docs-site/docs/guides/studio.md) opens saved Python charts locally so you can edit mappings and styling against a live preview.
- **Refresh a recurring report without rebuilding it.** [Save, reopen and update](docs-site/docs/guides/refresh.md) the chart with new rows, then check the result against a fresh build.
- **Keep a Shiny chart live.** [Send updates from a reactive observer](docs-site/docs/guides/live.md) to the chart already mounted in the app.
- **Deliver the format your audience needs.** [Offline HTML](docs-site/docs/guides/lifecycle.md) keeps interactivity, while [PowerPoint and Word](docs-site/docs/guides/office.md) support editable charts or image fallbacks by chart type.

## Install

**R** · Install the GitHub package. On Windows, install [Rtools](https://cran.r-project.org/bin/windows/Rtools/) for your R version first.

```r
install.packages("remotes", repos="https://cloud.r-project.org")
remotes::install_github("AdrianAntico/PlotEngine")
```

**Python 3.10+** · Install the current GitHub version with Git and access to this repository.

```sh
python -m pip install "git+https://github.com/AdrianAntico/PlotEngine.git#subdirectory=python"
```

From a checkout, use `python -m pip install ./python`.

<details><summary>PyPI installation after the first release</summary>

`pip install plotengine`

</details>

Preview a chart in your interactive session.

<table><tr><th>R</th><th>Python</th></tr><tr><td valign="top">

```r
library(PlotEngine)
d <- data.table::data.table(
  day = 1:3, sales = c(8, 13, 11))
chart <- Lines(d, x="day", y="sales")
if (interactive()) print(chart)
```
</td><td valign="top">

```python
import plotengine as pe
import polars as pl
d = pl.DataFrame(dict(day=[1,2,3], sales=[8,13,11]))
chart = pe.Lines(d, x="day", y="sales")
chart.show()
```
</td></tr></table>

## A line chart in 30 seconds

**July and August accounted for 56 of the shop’s 65 extra units.** November was 16 units below last year. The bars show what each month contributed to the year’s net gain.
[Build the full comparison in R](docs-site/counter.R) · [Build it in Python](docs-site/counter.py)<br>
[![Monthly counter takings for two years, with the widest lead in July and August](docs-site/docs/images/showcase/counter-comparison.png)](docs-site/docs/images/showcase/counter-comparison.png)

Start with the two lines below using the same illustrative data. [Preview the basic chart](docs-site/docs/images/showcase/counter.png).

<table><tr><th>R · data.table</th><th>Python · Polars</th></tr><tr><td valign="top">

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
</td><td valign="top">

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
</td></tr></table>

Open the printed `index.html` path. R and Python use separate folders and each rerun preserves earlier charts. Hover over July to compare **74 this year against 46 last year**. August ties July’s 28-unit lead.
Drag the slider to isolate the autumn reversal. Share the whole export folder so the chart works offline.

## Real-world examples

**Explore all 27 views offline.** From a checkout with PlotEngine installed, run `python docs-site/yield_lab.py` and open the printed path.
Change airports, follow a storm, find a planet or rotate the surface and slide through seven years of yields.

**Would you take the morning flight?** For Chicago Midway, 122 of 1,298 morning departures left at least 15 minutes late. In the evening it was 541 of 1,114. The gap was smaller for Austin, but the direction held across every qualifying destination.

[![New York departure delay differences for 37 destinations with at least 500 departures per window](docs-site/docs/images/showcase/story-corridors.png)](docs-site/field-data/README.md)
[![Compare departure delays by local hour and month across Newark, JFK and LaGuardia](docs-site/docs/images/showcase/story-flight.png)](docs-site/fieldnotes.py)

[Export your own map](docs-site/field-data/README.md) · [Route counts](docs-site/field-data/routes.csv) · [Hourly departures](docs-site/field-data/flights.csv) · [Explorer source](docs-site/yield_lab.py)
[![The largest fireball in the 1990–2025 sample released nine times the energy of the next largest](docs-site/docs/images/showcase/story-entry.png)](docs-site/fieldnotes.py)
[![Three decades of monthly NOAA sunspot numbers on a shared radial scale](docs-site/docs/images/showcase/story-solar.png)](docs-site/fieldnotes.py)
[![Annual temperatures and 1,752 monthly anomalies show the 2024 peak of +1.28°C](docs-site/docs/images/showcase/story-climate.png)](docs-site/docs/gallery/real-world.md#monthly-temperature-anomalies)
[![North Atlantic hurricane tracks with the peak winds of Melissa, Erin and Humberto](docs-site/docs/images/showcase/story-ocean.png)](docs-site/docs/gallery/real-world.md#north-atlantic-storm-tracks)

| [![Which exoplanets have years shorter than ten days?](docs-site/docs/images/showcase/story-worlds.png)](docs-site/docs/gallery/real-world.md#exoplanet-periods) | [![Two-year Treasuries yielded 106 basis points more than ten-year Treasuries in June 2023](docs-site/docs/images/showcase/story-spread.png)](docs-site/docs/gallery/real-world.md#treasury-yields-by-maturity) |
|:---:|:---:|
| The white line marks a ten-day orbit. Discovery methods favor different parts of this sample. | Each red bar marks a month when the shorter Treasury paid a higher yield. |

[![84 monthly yield curves across 11 maturities, rendered as a WebGL surface](docs-site/docs/images/showcase/story-terrain.png)](docs-site/yield_lab.py)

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

**Solar nearly caught nuclear in 2025.** Worldwide, solar generated 2,779 TWh and nuclear generated 2,812 TWh. Follow the bands to compare both with coal.

[![World generation by source, 57.4% fossil fuels, 33.8% renewables and 8.8% nuclear](docs-site/docs/images/showcase/power.png)](docs-site/power.py)

[Our World in Data and Ember](docs-site/real-world-gallery/SOURCES.md#electricity) · [Explore the historical series](docs-site/docs/gallery/real-world.md#electricity-generation-by-source)

<a href="docs-site/sculptures.py"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs-site/docs/images/showcase/sculptures.png"><img src="docs-site/docs/images/showcase/sculptures.webp" alt="Rotating 3D point clouds of a trefoil knot, a spiral galaxy and a folded shell"></picture></a>

[Build a trefoil, a spiral galaxy and a folded shell in WebGL](docs-site/sculptures.py) · [Still image](docs-site/docs/images/showcase/sculptures.png)

## Choose a chart

Select a chart for examples in R and Python. [Build these twelve views in Python](docs-site/cards.py) · [Data sources](docs-site/field-data/README.md)

<table><tr><td align="center"><a href="docs-site/docs/charts/lines.md"><img src="docs-site/docs/images/showcase/card-lines.png" width="300" alt="Solar nearly catches nuclear power in 2025"><br><strong>Lines</strong></a></td><td align="center"><a href="docs-site/docs/charts/sankey.md"><img src="docs-site/docs/images/showcase/card-sankey.png" width="300" alt="Fossil fuels still supply 57.4% of global electricity"><br><strong>Sankey</strong></a></td><td align="center"><a href="docs-site/docs/charts/candles.md"><img src="docs-site/docs/images/showcase/card-candles.png" width="300" alt="10-year Treasury yields jumped in 2022"><br><strong>Candles</strong></a></td></tr><tr><td align="center"><a href="docs-site/docs/charts/bars.md"><img src="docs-site/docs/images/showcase/card-bars.png" width="300" alt="52% of July departures at 7 pm were delayed"><br><strong>Bars</strong></a></td><td align="center"><a href="docs-site/docs/charts/network.md"><img src="docs-site/docs/images/showcase/card-network.png" width="300" alt="New York departures to six destinations"><br><strong>Network</strong></a></td><td align="center"><a href="docs-site/docs/charts/surface3d.md"><img src="docs-site/docs/images/showcase/card-surface3d.png" width="300" alt="New York delays by hour and month"><br><strong>Surface3D</strong></a></td></tr><tr><td align="center"><a href="docs-site/docs/charts/calendar.md"><img src="docs-site/docs/images/showcase/card-calendar.png" width="300" alt="Central Park daily highs in 2025"><br><strong>Calendar</strong></a></td><td align="center"><a href="docs-site/docs/charts/distribution.md"><img src="docs-site/docs/images/showcase/card-distribution.png" width="300" alt="Winter and summer temperatures in Central Park"><br><strong>Distribution</strong></a></td><td align="center"><a href="docs-site/docs/charts/heatmap.md"><img src="docs-site/docs/images/showcase/card-heatmap.png" width="300" alt="NASA monthly temperature anomalies from 2000 through 2025"><br><strong>Heatmap</strong></a></td></tr><tr><td align="center"><a href="docs-site/docs/charts/points.md"><img src="docs-site/docs/images/showcase/card-points.png" width="300" alt="Earthquake magnitude versus depth"><br><strong>Points</strong></a></td><td align="center"><a href="docs-site/docs/charts/pie.md"><img src="docs-site/docs/images/showcase/card-pie.png" width="300" alt="How astronomers found 6,063 planets"><br><strong>Pie</strong></a></td><td align="center"><a href="docs-site/docs/charts/treemap.md"><img src="docs-site/docs/images/showcase/card-treemap.png" width="300" alt="Population across World Bank regions"><br><strong>Treemap</strong></a></td></tr></table>

[Forest plots](docs-site/docs/charts/forest.md) · [Browse 33 chart families and native types](docs-site/docs/gallery/types.md) · [Explore the real-world gallery](docs-site/docs/gallery/real-world.md)

## How it compares

**Choose PlotEngine for recurring reports, especially when your team works in both R and Python.** Use the same chart and settings names in either language. When next month’s numbers arrive, [reopen the chart and refresh its data](docs-site/docs/guides/refresh.md), then share an [interactive offline copy](docs-site/docs/guides/lifecycle.md) or put it in [PowerPoint or Word](docs-site/docs/guides/office.md).

| Library | Language and settings | Chart range and 3D | Themes | Sharing and editing |
|---|---|---|---|---|
| **PlotEngine** | R data.table and Python Polars, matching `*Params` | 33 families plus native variants, WebGL | 32 named designs | Editable [archives](docs-site/docs/guides/refresh.md), offline folder, slides and documents |
| [echarts4r](https://echarts4r.john-coene.com/reference/) | R data frames and pipes | ECharts, maps and GL series | Built-ins and custom themes | RDS, [HTML widgets](https://rdrr.io/cran/htmlwidgets/man/saveWidget.html), Shiny |
| [Plotly](https://plotly.com/python/) | R lists and Python graph objects, different APIs | Statistical, scientific and [3D](https://plotly.com/python/3d-charts/) | Templates | Figure JSON, [single HTML file](https://plotly.com/python/interactive-html-export/), static images |
| [pyecharts](https://github.com/pyecharts/pyecharts) | Python series and typed `opts` | ECharts and 3D chart classes | Named and custom themes | HTML templates and option JSON, local assets for offline use |

**When does another library fit better?** For a pipe-first R workflow, echarts4r fits naturally. Plotly is a good fit for [Dash](https://dash.plotly.com/) or delivery as a single HTML file. For direct control of ECharts options and HTML templates in Python, consider pyecharts.

### Opening a large line chart

At one million points, **PlotEngine Python produced the smallest folder** and **pyecharts opened first**. If opening time matters most, check the size you actually use.

Median offline render time in seconds / complete export in decimal MB.

| Export | 10,000 | 100,000 | 1,000,000 |
|---|---:|---:|---:|
| PlotEngine Python | 0.385 / 1.58 | 0.817 / 2.45 | 8.816 / 12.05 |
| PlotEngine R | 0.405 / 2.28 | 0.803 / 3.15 | 9.165 / 12.75 |
| echarts4r | 0.250 / 3.82 | 0.487 / 5.77 | 3.186 / 26.17 |
| pyecharts | 0.201 / 2.26 | 0.452 / 12.67 | 2.866 / 118.57 |
| Plotly Python (Scattergl) | 1.338 / 4.91 | 2.937 / 5.78 | 19.353 / 15.38 |

Three new pages per size in one running headless Chromium on Windows. The clock runs from local navigation through the supplied point count, chart axes and two animation frames. It excludes construction, export and browser launch. The same signal uses each library’s own styling and controls. PlotEngine includes a zoom slider. Pyecharts uses a local ECharts script. WebGL performance depends on the machine.

[Python harness](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/line_benchmark.py) · [R exports](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/line_benchmark.R) · [Versions, bytes and all runs](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/line-results.json)

## Choose a theme

Change `theme` in the example from `"nocturne"` to `"porcelain"` for light paper or `"blueprint"` for deep blue.
These six previews use identical data. [Browse all 32 themes](docs-site/docs/gallery/themes.md).

[![The same rose chart in aurora, porcelain, velvet, blueprint, ember and nocturne](docs-site/docs/images/showcase/themes.png)](docs-site/docs/gallery/themes.md)

## Continue with your chart

**Build** · [Supply your own data](docs-site/docs/guides/data.md) · [Split into panels](docs-site/docs/guides/groups.md) · [Customize with Params](docs-site/docs/guides/params.md)<br>
**Explore** · [Plot Studio](docs-site/docs/guides/studio.md) · [3D and maps](docs-site/docs/guides/spatial.md) · [Live updates in Shiny](docs-site/docs/guides/live.md)<br>
**Share** · [Save, reopen and embed](docs-site/docs/guides/lifecycle.md) · [Slides and documents](docs-site/docs/guides/office.md)<br>
**Reference** · [R](docs-site/docs/reference/r.md) · [Python](docs-site/docs/reference/python.md) · [Host differences](docs-site/docs/guides/hosts.md) · [Limitations](docs-site/docs/guides/limits.md)

Try `Discover("Lines")` in R or `pe.Discover("Lines")` in Python to see the available settings.

## License

PlotEngine is available under the [Apache License, Version 2.0](LICENSE).
Bundled components retain their respective licenses. See [third-party notices](THIRD_PARTY_NOTICES).
