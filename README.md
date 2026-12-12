# [![PlotEngine — Interactive charts for R and Python](docs-site/docs/images/showcase/hero.png)](docs-site/showcase.py)

[![Apache 2.0 license](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE)
[![Installed package tests](https://github.com/AdrianAntico/PlotEngine/actions/workflows/ci.yml/badge.svg)](https://github.com/AdrianAntico/PlotEngine/actions/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/docs-R%20%7C%20Python-indigo)](docs-site/docs/index.md)

Build the same interactive chart in R and Python, refresh it with new data and share it offline.

[Install](#install) · [Try the 30-second example](#a-line-chart-in-30-seconds) · [Explore real data](#real-world-examples)

<a href="docs-site/sculptures.py"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs-site/docs/images/showcase/sculptures.png"><img src="docs-site/docs/images/showcase/sculptures.webp" alt="Rotating 3D point clouds of a trefoil knot, a spiral galaxy and a folded shell"></picture></a>

[Build a trefoil, a spiral galaxy and a folded shell in WebGL](docs-site/sculptures.py) · [Still image](docs-site/docs/images/showcase/sculptures.png)

## Choose a chart

Select a chart to see the input columns, R and Python examples, and customization options.
[Recreate these illustrations with synthetic data](docs-site/showcase.py).

<table>
<tr>
<td align="center">
<a href="docs-site/docs/charts/lines.md">
<img src="docs-site/docs/images/showcase/lines.png" width="300" alt="Six overlapping signals">
<br><strong>Lines</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/bars.md">
<img src="docs-site/docs/images/showcase/bars.png" width="300" alt="Three stacked contributions">
<br><strong>Bars</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/points.md">
<img src="docs-site/docs/images/showcase/points.png" width="300" alt="Three spiral clusters">
<br><strong>Points</strong></a>
</td>
</tr>
<tr>
<td align="center">
<a href="docs-site/docs/charts/heatmap.md">
<img src="docs-site/docs/images/showcase/heatmap.png" width="300" alt="A grid of peaks and troughs">
<br><strong>Heatmap</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/pie.md">
<img src="docs-site/docs/images/showcase/pie.png" width="300" alt="A radial rose with varying sector radii">
<br><strong>Pie</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/sankey.md">
<img src="docs-site/docs/images/showcase/sankey.png" width="300" alt="Flow between three stages">
<br><strong>Sankey</strong></a>
</td>
</tr>
<tr>
<td align="center">
<a href="docs-site/docs/charts/network.md">
<img src="docs-site/docs/images/showcase/network.png" width="300" alt="Four connected communities">
<br><strong>Network</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/candles.md">
<img src="docs-site/docs/images/showcase/candles.png" width="300" alt="Rising and falling trading ranges">
<br><strong>Candles</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/surface3d.md">
<img src="docs-site/docs/images/showcase/surface3d.png" width="300" alt="A rippling three-dimensional surface">
<br><strong>Surface3D</strong></a>
</td>
</tr>
</table>

[Distribution](docs-site/docs/charts/distribution.md) · [Forest](docs-site/docs/charts/forest.md) · [Calendar](docs-site/docs/charts/calendar.md) · [Treemap](docs-site/docs/charts/treemap.md) · [Browse 33 chart families and native types](docs-site/docs/gallery/types.md) · [Explore the real-world gallery](docs-site/docs/gallery/real-world.md)

## Why PlotEngine?

- **Learn one API for two languages.** [R](docs-site/docs/reference/r.md) and [Python](docs-site/docs/reference/python.md) share 250 named `*Params` constructors.
- **Reuse last month’s design.** [Reopen a line chart and replace its rows](docs-site/docs/guides/refresh.md) to reproduce a fresh chart’s series.
- **Keep your table wide.** [Compare two years](https://github.com/AdrianAntico/PlotEngine/tree/main#a-line-chart-in-30-seconds) by naming both columns in a data.table or Polars frame.
- **Find settings as you work.** [`Discover("Lines")`](docs-site/docs/guides/params.md) lists typed controls for axes, titles and tooltips.
- **Share interactivity offline.** [`Export`](docs-site/docs/guides/lifecycle.md) bundles the chart and browser assets in a folder your reader can open locally.

<table>
<tr><th>R</th><th>Python</th></tr>
<tr>
<td valign="top">

```r
library(PlotEngine)
d <- data.table::data.table(
  day = 1:3, sales = c(8, 13, 11))
chart <- Lines(d, x="day", y="sales")
```

</td>
<td valign="top">

```python
import plotengine as pe
import polars as pl
d = pl.DataFrame(dict(day=[1,2,3], sales=[8,13,11]))
chart = pe.Lines(d, x="day", y="sales")
```

</td>
</tr>
</table>

## How it compares

| Library | Languages and frame input | Settings | Save, reopen and edit | Offline HTML |
|---|---|---|---|---|
| **PlotEngine** | R data.table · Python Polars | Named `*Params` | [`Save` → `Open` → `Update(data=…)`](docs-site/docs/guides/refresh.md) | Folder with local assets |
| [echarts4r](https://echarts4r.john-coene.com/) | R data frames | Pipeable helpers and lists | RDS round trip and widget helpers | [`saveWidget`](https://rdrr.io/cran/htmlwidgets/man/saveWidget.html) |
| [Plotly](https://plotly.com/python/px-arguments/) | [R](https://plotly.com/r/) data frames · Python includes Polars | R lists · Python graph objects | RDS in R · [figure JSON and updates](https://plotly.com/python/creating-and-updating-figures/) in Python | [Self-contained HTML](https://plotly.com/python/interactive-html-export/) |
| [pyecharts](https://github.com/pyecharts/pyecharts) | Python · [supply series](https://github.com/pyecharts/pyecharts/blob/master/pyecharts/charts/basic_charts/line.py) | Typed `opts` classes | [Dump options](https://github.com/pyecharts/pyecharts/blob/master/pyecharts/charts/base.py) and rebuild the chart | Embed JS or supply local assets |

Choose **echarts4r** for an R pipeline, **Plotly** for the [Dash ecosystem](https://dash.plotly.com/), or **pyecharts** for Python-first ECharts configuration.
PlotEngine fits a team maintaining the same recurring chart in both languages.

## Install

**R** · Install the GitHub package. On Windows, install [Rtools](https://cran.r-project.org/bin/windows/Rtools/) for your R version first.

```r
install.packages("remotes")
remotes::install_github("AdrianAntico/PlotEngine")
```

**Python** · The package name is `plotengine`. After the first PyPI release, install with:

```sh
pip install plotengine
```

To install the current source, run `python -m pip install ./python` from the repository checkout.

## A line chart in 30 seconds

When did this shop pull ahead of last year? Plot two years of monthly takings on the same axis.
The chart below comes from the Python example. Both examples use the same illustrative figures.

[![Monthly counter takings for two years, with the widest lead in July](docs-site/docs/images/showcase/counter.png)](docs-site/docs/charts/lines.md)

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
Export(chart, "counter-report")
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
    TitleParams=pe.TitleParams(
        text="Counter takings"
    ),
)

pe.Export(chart, "counter-report")
```

</td>
</tr>
</table>

Open `counter-report/index.html`. Hover over July to compare **74 this year against 46 last year**.
Drag the slider to isolate the autumn reversal. Share the whole export folder so the chart works offline.

## Real-world examples

**Can you spot the edges of tectonic plates without a basemap?** Each dot marks a USGS earthquake.
Larger dots mean higher magnitudes. Cyan marks depths below 70 km, violet 70 to under 300 km, and pink 300 km or deeper.

[![Earthquakes trace a horseshoe around the Pacific and a ridge through the Atlantic](docs-site/docs/images/showcase/epicenters.png)](docs-site/docs/gallery/real-world.md#earthquake-magnitude-and-depth)

| [![Planet radius versus orbital period on log scales](docs-site/docs/images/showcase/planets.png)](docs-site/docs/gallery/real-world.md#exoplanet-periods) | [![US Treasury yields across eleven maturities](docs-site/docs/images/showcase/yields.png)](docs-site/docs/gallery/real-world.md#treasury-yields-by-maturity) | [![Monthly global temperature anomalies, cool blue to warm pink](docs-site/docs/images/showcase/climate.png)](docs-site/docs/gallery/real-world.md#monthly-temperature-anomalies) |
|:---:|:---:|:---:|
| Compare discovery methods on two log scales. | Look for the years when long and short rates diverged. | Each column is a year, January at the top. |

[Explore all ten datasets](docs-site/docs/gallery/real-world.md) · [Data sources](docs-site/real-world-gallery/SOURCES.md) · [Recreate the previews](docs-site/showcase_data.py)

**Solar nearly caught nuclear in 2025.** Worldwide, solar generated 2,779 TWh and nuclear generated 2,812 TWh. Follow the bands to compare both with coal.

[![World generation by source, 57.4% fossil fuels, 33.8% renewables and 8.8% nuclear](docs-site/docs/images/showcase/power.png)](docs-site/power.py)

[Our World in Data and Ember](docs-site/real-world-gallery/SOURCES.md#electricity) · [Explore the historical series](docs-site/docs/gallery/real-world.md#electricity-generation-by-source)

## Choose a theme

Change `theme` in the example from `"nocturne"` to `"porcelain"` for light paper or `"blueprint"` for deep blue.
These six previews use identical data. [Browse all 32 themes](docs-site/docs/gallery/themes.md).

[![The same rose chart in aurora, porcelain, velvet, blueprint, ember and nocturne](docs-site/docs/images/showcase/themes.png)](docs-site/docs/gallery/themes.md)

## Continue with your chart

**Build** · [Supply your own data](docs-site/docs/guides/data.md) · [Split into panels](docs-site/docs/guides/groups.md) · [Customize with Params](docs-site/docs/guides/params.md)

**Explore** · [Plot Studio](docs-site/docs/guides/studio.md) · [3D and maps](docs-site/docs/guides/spatial.md) · [Live updates in Shiny](docs-site/docs/guides/live.md)

**Share** · [Save, reopen and embed](docs-site/docs/guides/lifecycle.md) · [Slides and documents](docs-site/docs/guides/office.md)

**Reference** · [R](docs-site/docs/reference/r.md) · [Python](docs-site/docs/reference/python.md) · [Host differences](docs-site/docs/guides/hosts.md) · [Limitations](docs-site/docs/guides/limits.md)

Try `Discover("Lines")` in R or `pe.Discover("Lines")` in Python to see the available settings.

## License

PlotEngine is available under the [Apache License, Version 2.0](LICENSE).
Bundled components retain their respective licenses. See [third-party notices](THIRD_PARTY_NOTICES).
