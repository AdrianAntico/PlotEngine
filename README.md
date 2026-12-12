# PlotEngine

[![Apache 2.0 license](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE)
[![Installed package tests](https://github.com/AdrianAntico/PlotEngine/actions/workflows/ci.yml/badge.svg)](https://github.com/AdrianAntico/PlotEngine/actions/workflows/ci.yml)
[![Documentation](https://img.shields.io/badge/docs-R%20%7C%20Python-indigo)](docs-site/docs/index.md)

Turn a data.table or Polars frame into an interactive chart you can edit, reopen and share as HTML.

| Earthquake depth | Treasury yields | Atmospheric CO₂ |
|:---:|:---:|:---:|
| [![Earthquake map](docs-site/real-world-gallery/screenshots/earthquakes.png)](docs-site/docs/gallery/real-world.md#earthquake-magnitude-and-depth) | [![Yield curves](docs-site/real-world-gallery/screenshots/yields.png)](docs-site/docs/gallery/real-world.md#treasury-yields-by-maturity) | [![Carbon dioxide series](docs-site/real-world-gallery/screenshots/carbon.png)](docs-site/docs/gallery/real-world.md#atmospheric-carbon-dioxide) |

## Why PlotEngine?

- Start with a table and column names. A line uses the values you supply; a forest plot uses your estimates and interval endpoints.
- Choose among 33 chart families, with additional native ECharts types for maps, polar coordinates and flows.
- Split groups into panels, tabs or sections, or overlay them as separate series.
- Change the title, axes, tooltip or another component through a matching typed `*Params` constructor.
- Choose from 32 installed themes and see each one applied to the same example.
- Keep an editable chart with `Save` and `Open`. Give readers a browser version with `Export`.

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

A shop records its monthly counter takings. Map the month to the horizontal axis
and the amount to the vertical axis. Each example starts with the twelve observations
and writes an interactive page you can open in your browser.

<table>
<tr><th>R · data.table</th><th>Python · Polars</th></tr>
<tr>
<td valign="top">

```r
library(PlotEngine)
library(data.table)

sales <- data.table(
  month = month.abb,
  amount = c(42, 39, 48, 55, 61, 68,
             74, 71, 63, 58, 52, 70)
)

chart <- Lines(
  sales, x = "month", y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  )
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
    "amount": [42, 39, 48, 55, 61, 68,
               74, 71, 63, 58, 52, 70],
})

chart = pe.Lines(
    sales, x="month", y="amount",
    TitleParams=pe.TitleParams(
        text="Counter takings"
    ),
)

pe.Export(chart, "counter-report")
```

</td>
</tr>
</table>

Open `counter-report/index.html`. Hover over July to read its value, **74**.
Share the directory with its assets when someone else needs to open the exported page.

[![Counter takings from January through December](man/figures/readme-14/lines-single-minimal-python.png)](docs-site/docs/charts/lines.md)

## Choose a chart

Follow a thumbnail for its input columns, complete R and Python programs, and examples of changes you can make.

<table>
<tr>
<td align="center">
<a href="docs-site/docs/charts/lines.md">
<img src="man/figures/plotengine-atlas/thumbs/lines-minimal-python.png" width="240" alt="Lines chart">
<br><strong>Lines</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/bars.md">
<img src="man/figures/plotengine-atlas/thumbs/bars-minimal-python.png" width="240" alt="Bars chart">
<br><strong>Bars</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/distribution.md">
<img src="man/figures/plotengine-atlas/thumbs/distribution-minimal-python.png" width="240" alt="Distribution chart">
<br><strong>Distribution</strong></a>
</td>
</tr>
<tr>
<td align="center">
<a href="docs-site/docs/charts/forest.md">
<img src="man/figures/plotengine-atlas/thumbs/forest-minimal-python.png" width="240" alt="Forest chart">
<br><strong>Forest</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/heatmap.md">
<img src="man/figures/plotengine-atlas/thumbs/heatmap-minimal-python.png" width="240" alt="Heatmap chart">
<br><strong>Heatmap</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/calendar.md">
<img src="man/figures/plotengine-atlas/thumbs/calendar-minimal-python.png" width="240" alt="Calendar chart">
<br><strong>Calendar</strong></a>
</td>
</tr>
<tr>
<td align="center">
<a href="docs-site/docs/charts/treemap.md">
<img src="man/figures/plotengine-atlas/thumbs/treemap-minimal-python.png" width="240" alt="Treemap chart">
<br><strong>Treemap</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/sankey.md">
<img src="man/figures/plotengine-atlas/thumbs/sankey-minimal-python.png" width="240" alt="Sankey chart">
<br><strong>Sankey</strong></a>
</td>
<td align="center">
<a href="docs-site/docs/charts/surface3d.md">
<img src="man/figures/plotengine-atlas/thumbs/surface3d-minimal-python.png" width="240" alt="Surface3D chart">
<br><strong>Surface3D</strong></a>
</td>
</tr>
</table>

[Browse all chart families and native types](docs-site/docs/gallery/types.md) · [Explore the real-world gallery](docs-site/docs/gallery/real-world.md)

## Choose a theme

Compare six themes on the same chart composition. Open the gallery for the full set and the code behind each appearance.

[![Six PlotEngine themes on the same supplied data](docs-site/docs/images/theme-sheet.png)](docs-site/docs/gallery/themes.md)

## Continue with your chart

| If you want to… | Open |
|---|---|
| Start with your own columns | [Getting started in R](docs-site/docs/start/r.md) or [Python](docs-site/docs/start/python.md) |
| Keep groups on separate panels | [Grouping and display](docs-site/docs/guides/groups.md) |
| Find a setting or change an existing chart | [Typed customization](docs-site/docs/guides/params.md) |
| Store an editable chart or embed one in an application | [Chart lifecycle](docs-site/docs/guides/lifecycle.md) |
| Update a mounted chart in Shiny | [Live updates](docs-site/docs/guides/live.md) |
| Display geographic regions, routes or a 3D scene | [3D and maps](docs-site/docs/guides/spatial.md) |
| Explore a table interactively | [Plot Studio](docs-site/docs/guides/studio.md) |
| Place the chart in an Office file | [Slides and documents](docs-site/docs/guides/office.md) |

### Find a public call

Use `Discover("Lines")` in R or `pe.Discover("Lines")` in Python to inspect the accepted arguments for a line chart.
The [R function reference](docs-site/docs/reference/r.md) and [Python API reference](docs-site/docs/reference/python.md)
cover the other constructors and operations.

### Know what the chart represents

Supply the observations, estimates and intervals you intend to show. For example, a density chart takes the coordinates of an existing density estimate.
A smoother changes the drawn curve between those coordinates.
[Supplied data](docs-site/docs/guides/data.md) · [Host differences](docs-site/docs/guides/hosts.md) · [Limitations](docs-site/docs/guides/limits.md)

## License

PlotEngine is available under the [Apache License, Version 2.0](LICENSE).
Bundled components retain their respective licenses. See [third-party notices](THIRD_PARTY_NOTICES).
