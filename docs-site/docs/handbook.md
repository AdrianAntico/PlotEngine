# PlotEngine

[![PlotEngine architecture: prepared values to living visualizations](man/figures/plotengine-architecture.png)](docs-site/source/docs/architecture/plotengine.svg)

**Prepared values. Intelligent presentation. Native ECharts power.**

PlotEngine turns a prepared table into an interactive chart in R and Python. Name the columns. The values on the chart are the values you supplied.

- 33 chart families, 12 geographic and native variants, and 32 themes.
- R uses data.table. Python uses Polars.
- Lines, Bars, Forest, Choropleth, Surface3D, and the other family constructors draw the chart.
- TitleParams, AxisParams, SeriesParams, LegendParams, TooltipParams, and VisualMapParams customize it. The parameter name is the constructor name. Update edits the chart you hold.
- Display and DisplayParams place charts and grouped panels. Save and Open keep an editable object. Export writes a browser page. Assets and Mount place that same chart in a host page. Nocturne is the default theme.

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations) / [Plot Studio](docs-site/source/docs/PLOT-STUDIO.md)

Regenerate with `python dev/tools/build_readme_m6.py`. [Build and verification instructions](docs-site/source/docs/BUILD-VISUAL-ATLAS.md).

## Visual gallery

Ten interactive charts drawn from public measurements retrieved 8 November 2026. Each picture links to its interactive HTML. GitHub shows that file. A clone opens `docs-site/real-world-gallery/index.html`, where zoom, hover, and filtering run in the browser. Licenses, filters, and display encodings are in [SOURCES.md](docs-site/real-world-gallery/SOURCES.md). The programs are `docs-site/real-world-gallery/gallery.py` and `docs-site/real-world-gallery/gallery.R`.

| Chart | What it shows |
| --- | --- |
| <a href="docs-site/real-world-gallery/html/earthquakes/index.html"><img src="docs-site/real-world-gallery/screenshots/earthquakes.png" width="520" alt="Earthquakes of magnitude 5 and larger"></a> | **[Earthquakes of magnitude 5 and larger](docs-site/real-world-gallery/html/earthquakes/index.html)**<br>A year of magnitude 5 and larger earthquakes traces the plate boundaries, with the deepest events concentrated along the subduction zones of the western Pacific.<br>USGS, 1 Nov 2025 through 31 Oct 2026. Public domain. |
| <a href="docs-site/real-world-gallery/html/storms/index.html"><img src="docs-site/real-world-gallery/screenshots/storms.png" width="520" alt="North Atlantic named storms, 2025"></a> | **[North Atlantic named storms, 2025](docs-site/real-world-gallery/html/storms/index.html)**<br>The 2025 named storms arc from the eastern Atlantic into the Caribbean, the Gulf, and the higher latitudes. Color identifies the storm.<br>NOAA IBTrACS. Public domain. |
| <a href="docs-site/real-world-gallery/html/yields/index.html"><img src="docs-site/real-world-gallery/screenshots/yields.png" width="520" alt="US Treasury yields, month by month"></a> | **[US Treasury yields, month by month](docs-site/real-world-gallery/html/yields/index.html)**<br>The curve month-end shape from 1990 through October 2026, including the long stretch of near-zero short rates and the 2022-2023 rise.<br>FRED constant maturity. |
| <a href="docs-site/real-world-gallery/html/temperature/index.html"><img src="docs-site/real-world-gallery/screenshots/temperature.png" width="520" alt="Global temperature anomaly, month by month"></a> | **[Global temperature anomaly, month by month](docs-site/real-world-gallery/html/temperature/index.html)**<br>Monthly global temperature anomalies shift from the cool blues of the early record to a nearly unbroken run of warm months after the 1990s.<br>NASA GISTEMP. Public domain. |
| <a href="docs-site/real-world-gallery/html/carbon/index.html"><img src="docs-site/real-world-gallery/screenshots/carbon.png" width="520" alt="Mauna Loa carbon dioxide"></a> | **[Mauna Loa carbon dioxide](docs-site/real-world-gallery/html/carbon/index.html)**<br>The monthly record keeps its seasonal breath while the published trend climbs past 400 ppm and on toward 430.<br>NOAA Global Monitoring Laboratory. Public domain. |
| <a href="docs-site/real-world-gallery/html/electricity/index.html"><img src="docs-site/real-world-gallery/screenshots/electricity.png" width="520" alt="World electricity by source"></a> | **[World electricity by source](docs-site/real-world-gallery/html/electricity/index.html)**<br>Generation grows by orders of magnitude after 1950. Coal is still the thick base, and wind and solar become visible wedges only in the last two decades.<br>Our World in Data and Ember. CC BY. |
| <a href="docs-site/real-world-gallery/html/planets/index.html"><img src="docs-site/real-world-gallery/screenshots/planets.png" width="520" alt="Confirmed planets"></a> | **[Confirmed planets](docs-site/real-world-gallery/html/planets/index.html)**<br>Confirmed planets pile up at short periods and a few Earth radii. Color shows when each world was reported.<br>NASA Exoplanet Archive. Public domain. |
| <a href="docs-site/real-world-gallery/html/wellbeing/index.html"><img src="docs-site/real-world-gallery/screenshots/wellbeing.png" width="520" alt="Income and length of life, 2023"></a> | **[Income and length of life, 2023](docs-site/real-world-gallery/html/wellbeing/index.html)**<br>In 2023, higher income still accompanies longer lives, and the largest populations sit in Asia. Python sizes each bubble from the square root of population. The R export colors each region and uses one bubble size.<br>World Bank. CC BY 4.0. |
| <a href="docs-site/real-world-gallery/html/longevity/index.html"><img src="docs-site/real-world-gallery/screenshots/longevity.png" width="520" alt="Life expectancy, 2023"></a> | **[Life expectancy, 2023](docs-site/real-world-gallery/html/longevity/index.html)**<br>National life expectancy in 2023 still differs by more than twenty years, with the longest lives concentrated in Europe, East Asia, and Australia.<br>World Bank. CC BY 4.0. |
| <a href="docs-site/real-world-gallery/html/population/index.html"><img src="docs-site/real-world-gallery/screenshots/population.png" width="520" alt="Where the world lived, 2023"></a> | **[Where the world lived, 2023](docs-site/real-world-gallery/html/population/index.html)**<br>Most of the people counted by the World Bank in 2023 live in Asia. Click a region to open it.<br>World Bank. CC BY 4.0. |

## Quick start

<a id="start-here"></a>

Install R with `remotes::install_github("AdrianAntico/PlotEngine")`. Install the Python package with `pip install plotengine` from PyPI or `python -m pip install ./python` from a source checkout. [Apache License 2.0](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES). The R examples also attach data.table. htmltools is the widget dependency. Omit `theme` to use Nocturne.

A line needs a prepared table, an x column and a y column. This example constructs and prints its own year of counter takings.

![Start here - Python](man/figures/readme-14/lines-single-minimal-python.png)

<details>
<summary>Start here - Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```


</details>

<details>
<summary>Start here - R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```

![Start here - R](man/figures/readme-14/lines-single-minimal-r.png)

</details>

## Core concepts

<a id="three-levels"></a>

1. **Construct** a supplied-data chart with `Lines`, `Bars`, `Forest`, or another family. `group` and `display` arrange supplied series or independent panels; they do not aggregate.
2. **Customize and continue** with typed parameters such as `TitleParams=TitleParams(...)`, `LineStyleParams=LineStyleParams(...)`, and `AxisParams=AxisParams(axis=["y", "y", "x"], name=["Revenue", "Margin", "Month"], position=["left", "right", "bottom"], nameGap=25)`. One axis can also use `YAxisParams=YAxisParams(name="Revenue")`. `Update` applies incremental configuration, data replacements and targeted panel edits. Omission inherits; explicit `None`/`NULL` clears.
3. **Compose native configuration** with nested constructors or `NativeChart`. Native arrays remain arrays; incompatible fields and unsupported values refuse rather than being silently dropped. Python reserved words alone receive `_`, for example `global_`.

Typed configuration parameters and their constructors share the same PascalCase `Params` name, recursively. Ordinary values keep native descriptive names; callbacks use explicit `JS`-suffixed arguments and still require Trust. Axes use the explicit `axis` selector to route an x/y axis or secondary index. There is no `native` dictionary escape hatch or retired `customize` method in these programs.

A chart type is the geometry: a line, a map, a tree. A display type is the placement: one chart, a grid, tabs, sections, or a board. [Display types](#display-types) shows every placement. Chart families follow.

<details>
<summary>How PlotEngine treats supplied values, scientific context and provenance</summary>

PlotEngine draws a chart from a table you have already prepared. It is for R and Python analysts who want the scientific numbers to stay the numbers they supplied, and who still want a chart they can title, zoom, group, save, and reopen.

A forest interval, histogram count, survival curve, and node annotation are supplied columns. PlotEngine does not estimate, bin, smooth analytical data, or roll a hierarchy up. Computing those values stays with you or the analytical package that produced them. Native line smoothing is a drawing choice, not new observations.

The same idea is available in R with data.table and Python with Polars. Name your table and columns, apply typed native configuration, and edit with `Update`. `Display` composes independently constructed charts. Within grouped constructors, use `DisplayParams=DisplayParams(...)`; [typed display settings](docs-site/source/docs/DISPLAY-PARAMS.md) expose grids, tabs, sections and responsive layouts. `World` walks supplied states. `Save` and `Open` preserve an editable object; `Export` creates browser HTML. `Assets(path)` copies the runtime scripts, and `Mount(chart)` returns the record a host page passes to `VIR.mount` in R or `VIPython.mount` in Python. The chart stays in the host document, with its toolbox, zoom, selection, theme, and resize frame. Nocturne is the first-call default, with 32 installed themes.

This comprehensive learning interface restores the original [PlotEngine README](https://github.com/AdrianAntico/PlotEngine/blob/bb42b5f25b908d25706591798ade181985b570a1/README.md). Every migrated program constructs and prints its own inputs. Full-size current-package images sit beside the corresponding R/Python code. [Coverage and provenance](inst/examples/plotengine/readme/COVERAGE.json) record every original example, including changed or unsupported interfaces.

</details>

Axis fitting, straight connections, legend names, and provenance captions are stated in [Default presentation contracts](#default-presentation-contracts).

## Chart types

<a id="chart-gallery"></a>

Each full-sized picture introduces a family. Follow its link to minimal, labeled, grouped, themed and advanced examples in this README. These are actual installed outputs, not decorative concepts.

Find a family below, or expand one category for visual previews. Every preview links to its full-size image. Family links land on a labeled disclosure; individual examples and themes also have direct anchors. Browser Find can reveal text inside disclosures.

| See the result | Find your task and chart family |
| --- | --- |
| <a href="man/figures/readme-14/lines-single-minimal-python.png"><img src="man/figures/readme-14/lines-single-minimal-python.png" width="176" alt="Foundational visualizations - full-size native chart"></a> | **[Foundational visualizations](#gallery-foundational)**<br>Lines, bars, areas, points, pies, funnels, and gauges. These are the ordinary first calls: a table, the columns, and a title.<br>[Areas](#areas) / [Bars](#bars) / [Funnel](#funnel) / [Gauge](#gauge) / [Lines](#lines) / [Pie](#pie) / [Points](#points) |
| <a href="man/figures/readme-14/histogram-minimal-python.png"><img src="man/figures/readme-14/histogram-minimal-python.png" width="176" alt="Statistical and distribution visualizations - full-size native chart"></a> | **[Statistical and distribution visualizations](#gallery-statistical)**<br>Histograms, supplied curves, boxes, forests, and diagnostics. The numbers are the ones you supply. The chart does not bin, estimate, or recalculate an interval.<br>[Boxes](#boxes) / [Diagnostics](#diagnostics) / [Distribution](#distribution) / [Forest](#forest) / [Histogram](#histogram) |
| <a href="man/figures/readme-14/heatmap-minimal-python.png"><img src="man/figures/readme-14/heatmap-minimal-python.png" width="176" alt="Multivariate and scientific visualizations - full-size native chart"></a> | **[Multivariate and scientific visualizations](#gallery-scientific)**<br>Heatmaps, parallel axes, candles, radar profiles, ternary components, planar and spatial vectors, surfaces, and 3D bars. Geometry stays on the supplied coordinates.<br>[Bar3D](#bar3d) / [Candles](#candles) / [Heatmap](#heatmap) / [Parallel](#parallel) / [Path3D](#surface) / [Points3D](#surface) / [Radar](#radar) / [Surface3D](#surface) / [SurfaceViews](#surface) / [Ternary](#ternary) / [Vectors](#vectors) / [Vectors3D](#surface) |
| <a href="#geographic-and-native-charts"><img src="man/figures/domains/Choropleth-python.png" width="176" alt="Geographic and native charts"></a> | **[Geographic and native charts](#geographic-and-native-charts)**<br>Maps, streams, polar geometry, matrix cells, and grouped, stacked, stepped, and smoothed drawings on the shared engines.<br>[Choropleth](docs-site/source/docs/NATIVE-DOMAINS.md#choropleth) / [GeoPoints](docs-site/source/docs/NATIVE-DOMAINS.md#geopoints) / [GeoBubbles](docs-site/source/docs/NATIVE-DOMAINS.md#geobubbles) / [GeoRoutes](docs-site/source/docs/NATIVE-DOMAINS.md#georoutes) / [Open the set](#geographic-and-native-charts) |
| <a href="man/figures/readme-14/calendar-minimal-python.png"><img src="man/figures/readme-14/calendar-minimal-python.png" width="176" alt="Temporal and dynamic visualization - full-size native chart"></a> | **[Temporal and dynamic visualization](#gallery-temporal)**<br>Calendars, transition graphs and boards, evolution players, and worlds. Playback walks supplied states. It does not invent a new observation.<br>[Calendar](#calendar) / [Transitions](#transitions) / [Evolution](#evolution) / [World](#world) |
| <a href="man/figures/readme-14/network-minimal-python.png"><img src="man/figures/readme-14/network-minimal-python.png" width="176" alt="Relationships and hierarchies - full-size native chart"></a> | **[Relationships and hierarchies](#gallery-relationships)**<br>Networks, chords, Sankey flows, trees, treemaps, sunbursts, and process scenes. Parents, endpoints, and values come from the tables.<br>[Chord](#chord) / [Network](#network) / [Sankey](#network) / [Scene](#scene) / [Sunburst](#hierarchy) / [Tree](#tree) / [Treemap](#hierarchy) |
| <a href="man/figures/readme-14/display-minimal-python.png"><img src="man/figures/readme-14/display-minimal-python.png" width="176" alt="Composition and display - full-size native chart"></a> | **[Composition and display](#gallery-composition)**<br>group and DisplayParams on a constructor build series or one chart per group. Display, tabs, and sections place charts you already built, including different families.<br>[Display, tabs, and sections](#composition) |
| <a href="man/figures/readme-14/lifecycle-python.png"><img src="man/figures/readme-14/lifecycle-python.png" width="176" alt="Customization and advanced APIs - full-size native chart"></a> | **[Customization and advanced APIs](#gallery-advanced)**<br>Themes, parameter discovery, the editable archive, and replacing the table on a chart you already hold.<br>[Lifecycle, discovery, parameters, and themes](#lifecycle-examples) |

<a id="gallery-foundational"></a>
<details>
<summary>Foundational visualizations - visual previews</summary>

Lines, bars, areas, points, pies, funnels, and gauges. These are the ordinary first calls: a table, the columns, and a title.

| Preview | Preview |
| --- | --- |
| **[Lines](#lines)**<br>[![Lines](man/figures/readme-14/lines-single-minimal-python.png)](man/figures/readme-14/lines-single-minimal-python.png)<br>A line keeps every supplied point. A missing y stays missing. | **[Bars](#bars)**<br>[![Bars](man/figures/readme-14/bars-single-minimal-python.png)](man/figures/readme-14/bars-single-minimal-python.png)<br>Bars keep the supplied category order. Nothing is ranked unless you order the rows. |
| **[Areas](#areas)**<br>[![Areas](man/figures/readme-14/areas-single-minimal-python.png)](man/figures/readme-14/areas-single-minimal-python.png)<br>An area is a line with a fill. The y values stay the values you supplied. | **[Points](#points)**<br>[![Points](man/figures/readme-14/points-single-minimal-python.png)](man/figures/readme-14/points-single-minimal-python.png)<br>Points plot supplied coordinates. The examples use group for series colors and the ordinary symbolSize value for marker sizing; no score is estimated. |
| **[Pie](#pie)**<br>[![Pie](man/figures/readme-14/pie-minimal-python.png)](man/figures/readme-14/pie-minimal-python.png)<br>Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you. | **[Funnel](#funnel)**<br>[![Funnel](man/figures/readme-14/funnel-minimal-python.png)](man/figures/readme-14/funnel-minimal-python.png)<br>Stage names are unique inside one funnel. The examples order the supplied rows before construction; native sorting after admission is protected as geometry. Grouped stages can form independent charts, and separately constructed funnels compose with Display. |
| **[Gauge](#gauge)**<br>[![Gauge](man/figures/readme-14/gauge-minimal-python.png)](man/figures/readme-14/gauge-minimal-python.png)<br>One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent. | [Explore Foundational visualizations](#foundational) |

</details>

<a id="gallery-statistical"></a>
<details>
<summary>Statistical and distribution visualizations - visual previews</summary>

Histograms, supplied curves, boxes, forests, and diagnostics. The numbers are the ones you supply. The chart does not bin, estimate, or recalculate an interval.

| Preview | Preview |
| --- | --- |
| **[Histogram](#histogram)**<br>[![Histogram](man/figures/readme-14/histogram-minimal-python.png)](man/figures/readme-14/histogram-minimal-python.png)<br>Bins are the lower, upper, and count you supply. The chart does not bin raw observations. | **[Distribution](#distribution)**<br>[![Distribution](man/figures/readme-14/distribution-minimal-python.png)](man/figures/readme-14/distribution-minimal-python.png)<br>A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. DisplayParams=DisplayParams(type="grid") builds one chart per series. |
| **[Boxes](#boxes)**<br>[![Boxes](man/figures/readme-14/boxes-minimal-python.png)](man/figures/readme-14/boxes-minimal-python.png)<br>Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers. | **[Forest](#forest)**<br>[![Forest](man/figures/readme-14/forest-minimal-python.png)](man/figures/readme-14/forest-minimal-python.png)<br>Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated. |
| **[Diagnostics](#diagnostics)**<br>[![Diagnostics](man/figures/readme-14/diagnostics-minimal-python.png)](man/figures/readme-14/diagnostics-minimal-python.png)<br>Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model. | [Explore Statistical and distribution visualizations](#statistical) |

</details>

<a id="gallery-scientific"></a>
<details>
<summary>Multivariate and scientific visualizations - visual previews</summary>

Heatmaps, parallel axes, candles, radar profiles, ternary components, planar and spatial vectors, surfaces, and 3D bars. Geometry stays on the supplied coordinates.

| Preview | Preview |
| --- | --- |
| **[Heatmap](#heatmap)**<br>[![Heatmap](man/figures/readme-14/heatmap-minimal-python.png)](man/figures/readme-14/heatmap-minimal-python.png)<br>Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers. | **[Parallel coordinates](#parallel)**<br>[![Parallel coordinates](man/figures/readme-14/parallel-minimal-python.png)](man/figures/readme-14/parallel-minimal-python.png)<br>Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page. |
| **[Candles](#candles)**<br>[![Candles](man/figures/readme-14/candles-minimal-python.png)](man/figures/readme-14/candles-minimal-python.png)<br>Each category has one open, close, low, and high. The chart does not repair an incomplete session. | **[Radar](#radar)**<br>[![Radar](man/figures/readme-14/radar-minimal-python.png)](man/figures/readme-14/radar-minimal-python.png)<br>One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized. |
| **[Ternary](#ternary)**<br>[![Ternary](man/figures/readme-14/ternary-python.png)](man/figures/readme-14/ternary-python.png)<br>a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them. | **[Planar vectors](#vectors)**<br>[![Planar vectors](man/figures/readme-14/vectors-planar-python.png)](man/figures/readme-14/vectors-planar-python.png)<br>Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated. |
| **[Surface, points, and paths](#surface)**<br>[![Surface, points, and paths](man/figures/readme-14/surface-minimal-python.png)](man/figures/readme-14/surface-minimal-python.png)<br>Scientific geometry uses the coordinates you supply. The Path3D examples explicitly name trajectory and vertex-order columns in both languages. SurfaceViews composes the supplied grid and two supplied sections. | **[Bar3D](#bar3d)**<br>[![Bar3D](man/figures/readme-14/bar3d-minimal-python.png)](man/figures/readme-14/bar3d-minimal-python.png)<br>Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned. |

</details>

<a id="gallery-temporal"></a>
<details>
<summary>Temporal and dynamic visualization - visual previews</summary>

Calendars, transition graphs and boards, evolution players, and worlds. Playback walks supplied states. It does not invent a new observation.

| Preview | Preview |
| --- | --- |
| **[Calendar](#calendar)**<br>[![Calendar](man/figures/readme-14/calendar-minimal-python.png)](man/figures/readme-14/calendar-minimal-python.png)<br>Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day. | **[Transitions](#transitions)**<br>[![Transitions](man/figures/readme-14/transitions-minimal-python.png)](man/figures/readme-14/transitions-minimal-python.png)<br>The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart. |
| **[Evolution](#evolution)**<br>[![Evolution](man/figures/readme-14/evolution-minimal-python.png)](man/figures/readme-14/evolution-minimal-python.png)<br>Playback walks supplied states. time and keys are required. The player does not interpolate a new observation. | **[World](#world)**<br>[![World](man/figures/readme-14/world-minimal-python.png)](man/figures/readme-14/world-minimal-python.png)<br>A world binds one supplied table to ordinary chart templates and returns a display. Templates must be retained charts, not displays. |

</details>

<a id="gallery-relationships"></a>
<details>
<summary>Relationships and hierarchies - visual previews</summary>

Networks, chords, Sankey flows, trees, treemaps, sunbursts, and process scenes. Parents, endpoints, and values come from the tables.

| Preview | Preview |
| --- | --- |
| **[Network and Sankey](#network)**<br>[![Network and Sankey](man/figures/readme-14/network-minimal-python.png)](man/figures/readme-14/network-minimal-python.png)<br>Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated. | **[Chord](#chord)**<br>[![Chord](man/figures/readme-14/chord-minimal-python.png)](man/figures/readme-14/chord-minimal-python.png)<br>Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total. |
| **[Treemap and sunburst](#hierarchy)**<br>[![Treemap and sunburst](man/figures/readme-14/treemap-minimal-python.png)](man/figures/readme-14/treemap-minimal-python.png)<br>id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents. | **[Tree](#tree)**<br>[![Tree](man/figures/readme-14/tree-minimal-python.png)](man/figures/readme-14/tree-minimal-python.png)<br>id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial. |
| **[Scene](#scene)**<br>[![Scene](man/figures/readme-14/scene-minimal-python.png)](man/figures/readme-14/scene-minimal-python.png)<br>A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes. | [Explore Relationships and hierarchies](#relationships) |

</details>

<a id="gallery-composition"></a>
<details>
<summary>Composition and display - visual previews</summary>

group and DisplayParams on a constructor build series or one chart per group. Display, tabs, and sections place charts you already built, including different families.

| Preview | Preview |
| --- | --- |
| **[Display, tabs, and sections](#composition)**<br>[![Display, tabs, and sections](man/figures/readme-14/display-minimal-python.png)](man/figures/readme-14/display-minimal-python.png)<br>Display places charts you already built, including boards, tabs, and sections. Update changes retained placement through layout and sizing parameters; the relayout example below shows the resulting retained composition. | [Explore Composition and display](#composition) |

</details>

<a id="gallery-advanced"></a>
<details>
<summary>Customization and advanced APIs - visual previews</summary>

Themes, parameter discovery, the editable archive, and replacing the table on a chart you already hold.

| Preview | Preview |
| --- | --- |
| **[Lifecycle, discovery, parameters, and themes](#lifecycle)**<br>[![Lifecycle, discovery, parameters, and themes](man/figures/readme-14/lifecycle-python.png)](man/figures/readme-14/lifecycle-python.png)<br>The same chart object is what you customize, save, and reopen. | [Explore Customization and advanced APIs](#advanced) |

</details>

## Foundational visualizations

<a id="foundational"></a>

Lines, bars, areas, points, pies, funnels, and gauges. These are the ordinary first calls: a table, the columns, and a title.

[Lines](#lines) / [Bars](#bars) / [Areas](#areas) / [Points](#points) / [Pie](#pie) / [Funnel](#funnel) / [Gauge](#gauge)

<a id="lines"></a>

### Lines <a href="man/figures/readme-14/lines-single-minimal-python.png"><img src="man/figures/readme-14/lines-single-minimal-python.png" align="right" width="160" alt="Lines - open full-size rendered example"></a>

A line keeps every supplied point. A missing y stays missing.

<details>
<summary>Explore Lines - 7 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-lines-single-minimal"></a>Single series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```

![Single series, minimal - Python / Polars](man/figures/readme-14/lines-single-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```

![Single series, minimal - R / data.table](man/figures/readme-14/lines-single-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-single-minimal.R)

</details>

</details>

<details>
<summary><a id="example-lines-single-common"></a>Single series, labeled</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    LabelParams=pe.LabelParams(
        show=True,
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)
```

![Single series, labeled - Python / Polars](man/figures/readme-14/lines-single-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-single-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  LabelParams = LabelParams(
    show = TRUE
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)
```

![Single series, labeled - R / data.table](man/figures/readme-14/lines-single-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-single-common.R)

</details>

</details>

<details>
<summary><a id="example-lines-single-advanced"></a>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. Update then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='editorial',
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)

chart = pe.Update(
    chart,
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Theme, zoom, and a native legend gap - Python / Polars](man/figures/readme-14/lines-single-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-single-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "editorial",
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  ),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Theme, zoom, and a native legend gap - R / data.table](man/figures/readme-14/lines-single-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-single-advanced.R)

</details>

</details>

<details>
<summary><a id="example-lines-grouped-minimal"></a>Grouped series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    TitleParams=pe.TitleParams(text='By counter'),
)
```

![Grouped series, minimal - Python / Polars](man/figures/readme-14/lines-grouped-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-grouped-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(text = "By counter")
)
```

![Grouped series, minimal - R / data.table](man/figures/readme-14/lines-grouped-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-grouped-minimal.R)

</details>

</details>

<details>
<summary><a id="example-lines-grouped-common"></a>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y=['amount', 'plan'],
    TitleParams=pe.TitleParams(
        text='Takings and plan',
    ),
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Several measures, or a grouped legend - Python / Polars](man/figures/readme-14/lines-grouped-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-grouped-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = c("amount", "plan"),
  TitleParams = TitleParams(
    text = "Takings and plan"
  ),
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Several measures, or a grouped legend - R / data.table](man/figures/readme-14/lines-grouped-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-grouped-common.R)

</details>

</details>

<details>
<summary><a id="example-lines-grouped-advanced"></a>Grouped series, stacked or layered</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    theme='editorial',
    TitleParams=pe.TitleParams(
        text='By counter',
    ),
    LineStyleParams=pe.LineStyleParams(
        width=4,
    ),
    smooth=True,
)
```

![Grouped series, stacked or layered - Python / Polars](man/figures/readme-14/lines-grouped-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-grouped-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  theme = "editorial",
  TitleParams = TitleParams(
    text = "By counter"
  ),
  LineStyleParams = LineStyleParams(
    width = 4
  ),
  smooth = TRUE
)
```

![Grouped series, stacked or layered - R / data.table](man/figures/readme-14/lines-grouped-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-grouped-advanced.R)

</details>

</details>

<details>
<summary><a id="example-lines-layer"></a>A second measure as a layer</summary>

A layer adds a measure. R refuses layers on a long grouped chart. Group the counters in the grouped example, or add the layer on one series as shown here.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    layers=[
        pe.LineLayer(
            y='plan',
            LineStyleParams=pe.LineStyleParams(
                type='dashed',
            ),
            name='Plan',
        ),
    ],
    TitleParams=pe.TitleParams(
        text='Takings and plan',
    ),
)
```

![A second measure as a layer - Python / Polars](man/figures/readme-14/lines-layer-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-layer.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  layers = list(
    LineLayer(
      y = "plan",
      LineStyleParams = LineStyleParams(
        type = "dashed"
      ),
      name = "Plan"
    )
  ),
  TitleParams = TitleParams(
    text = "Takings and plan"
  )
)
```

![A second measure as a layer - R / data.table](man/figures/readme-14/lines-layer-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-layer.R)

</details>

</details>

</details>
<br clear="all">

<a id="bars"></a>

### Bars <a href="man/figures/readme-14/bars-single-minimal-python.png"><img src="man/figures/readme-14/bars-single-minimal-python.png" align="right" width="160" alt="Bars - open full-size rendered example"></a>

Bars keep the supplied category order. Nothing is ranked unless you order the rows.

<details>
<summary>Explore Bars - 9 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-bars-single-minimal"></a>Single series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Bars(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```

![Single series, minimal - Python / Polars](man/figures/readme-14/bars-single-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Bars(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```

![Single series, minimal - R / data.table](man/figures/readme-14/bars-single-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-single-minimal.R)

</details>

</details>

<details>
<summary><a id="example-bars-single-common"></a>Single series, labeled</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Bars(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    LabelParams=pe.LabelParams(
        show=True,
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)
```

![Single series, labeled - Python / Polars](man/figures/readme-14/bars-single-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-single-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Bars(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  LabelParams = LabelParams(
    show = TRUE
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)
```

![Single series, labeled - R / data.table](man/figures/readme-14/bars-single-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-single-common.R)

</details>

</details>

<details>
<summary><a id="example-bars-single-advanced"></a>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. Update then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Bars(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='editorial',
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)

chart = pe.Update(
    chart,
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Theme, zoom, and a native legend gap - Python / Polars](man/figures/readme-14/bars-single-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-single-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Bars(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "editorial",
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  ),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Theme, zoom, and a native legend gap - R / data.table](man/figures/readme-14/bars-single-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-single-advanced.R)

</details>

</details>

<details>
<summary><a id="example-bars-grouped-minimal"></a>Grouped series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Bars(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    TitleParams=pe.TitleParams(text='By counter'),
)
```

![Grouped series, minimal - Python / Polars](man/figures/readme-14/bars-grouped-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-grouped-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Bars(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(text = "By counter")
)
```

![Grouped series, minimal - R / data.table](man/figures/readme-14/bars-grouped-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-grouped-minimal.R)

</details>

</details>

<details>
<summary><a id="example-bars-grouped-common"></a>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Bars(
    data=sales,
    x='month',
    y=['amount', 'plan'],
    TitleParams=pe.TitleParams(
        text='Takings and plan',
    ),
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Several measures, or a grouped legend - Python / Polars](man/figures/readme-14/bars-grouped-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-grouped-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Bars(
  data = sales,
  x = "month",
  y = c("amount", "plan"),
  TitleParams = TitleParams(
    text = "Takings and plan"
  ),
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Several measures, or a grouped legend - R / data.table](man/figures/readme-14/bars-grouped-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-grouped-common.R)

</details>

</details>

<details>
<summary><a id="example-bars-grouped-advanced"></a>Grouped series, stacked or layered</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Bars(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    TitleParams=pe.TitleParams(
        text='Stacked counters',
    ),
    theme='ink',
    SeriesParams=pe.SeriesParams(stack='total'),
)
```

![Grouped series, stacked or layered - Python / Polars](man/figures/readme-14/bars-grouped-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-grouped-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Bars(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(
    text = "Stacked counters"
  ),
  theme = "ink",
  SeriesParams = SeriesParams(stack = "total")
)
```

![Grouped series, stacked or layered - R / data.table](man/figures/readme-14/bars-grouped-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-grouped-advanced.R)

</details>

</details>

<details>
<summary><a id="example-bars-facet-minimal"></a>One chart per counter</summary>

group names the column. DisplayParams=DisplayParams(type="grid") builds one independent chart per observed level. It does not aggregate. The container identifies each group outside the plot; authored titles and subtitles remain separate.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Bars(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```

![One chart per counter - Python / Polars](man/figures/readme-14/bars-facet-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-facet-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Bars(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid"
  ),
  TitleParams = TitleParams(text = "Counter takings")
)
```

![One chart per counter - R / data.table](man/figures/readme-14/bars-facet-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-facet-minimal.R)

</details>

</details>

<details>
<summary><a id="example-bars-facet-common"></a>Two columns of independent charts</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Bars(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=2,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    AxisParams=pe.AxisParams(axis='y', name='Takings'),
)
```

![Two columns of independent charts - Python / Polars](man/figures/readme-14/bars-facet-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-facet-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Bars(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 2
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  AxisParams = AxisParams(axis = "y", name = "Takings")
)
```

![Two columns of independent charts - R / data.table](man/figures/readme-14/bars-facet-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-facet-common.R)

</details>

</details>

<details>
<summary><a id="example-bars-facet-advanced"></a>Independent charts, one column</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Bars(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=1,
        gap=12,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='aurora',
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
)
```

![Independent charts, one column - Python / Polars](man/figures/readme-14/bars-facet-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bars-facet-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Bars(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 1,
    gap = 12
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "aurora",
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  )
)
```

![Independent charts, one column - R / data.table](man/figures/readme-14/bars-facet-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bars-facet-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="areas"></a>

### Areas <a href="man/figures/readme-14/areas-single-minimal-python.png"><img src="man/figures/readme-14/areas-single-minimal-python.png" align="right" width="160" alt="Areas - open full-size rendered example"></a>

An area is a line with a fill. The y values stay the values you supplied.

<details>
<summary>Explore Areas - 9 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-areas-single-minimal"></a>Single series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Areas(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```

![Single series, minimal - Python / Polars](man/figures/readme-14/areas-single-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Areas(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```

![Single series, minimal - R / data.table](man/figures/readme-14/areas-single-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-single-minimal.R)

</details>

</details>

<details>
<summary><a id="example-areas-single-common"></a>Single series, labeled</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Areas(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    LabelParams=pe.LabelParams(
        show=True,
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)
```

![Single series, labeled - Python / Polars](man/figures/readme-14/areas-single-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-single-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Areas(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  LabelParams = LabelParams(
    show = TRUE
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)
```

![Single series, labeled - R / data.table](man/figures/readme-14/areas-single-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-single-common.R)

</details>

</details>

<details>
<summary><a id="example-areas-single-advanced"></a>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. Update then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Areas(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='editorial',
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)

chart = pe.Update(
    chart,
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Theme, zoom, and a native legend gap - Python / Polars](man/figures/readme-14/areas-single-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-single-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Areas(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "editorial",
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  ),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Theme, zoom, and a native legend gap - R / data.table](man/figures/readme-14/areas-single-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-single-advanced.R)

</details>

</details>

<details>
<summary><a id="example-areas-grouped-minimal"></a>Grouped series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Areas(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    TitleParams=pe.TitleParams(text='By counter'),
)
```

![Grouped series, minimal - Python / Polars](man/figures/readme-14/areas-grouped-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-grouped-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Areas(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(text = "By counter")
)
```

![Grouped series, minimal - R / data.table](man/figures/readme-14/areas-grouped-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-grouped-minimal.R)

</details>

</details>

<details>
<summary><a id="example-areas-grouped-common"></a>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Areas(
    data=sales,
    x='month',
    y=['amount', 'plan'],
    TitleParams=pe.TitleParams(
        text='Takings and plan',
    ),
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Several measures, or a grouped legend - Python / Polars](man/figures/readme-14/areas-grouped-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-grouped-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Areas(
  data = sales,
  x = "month",
  y = c("amount", "plan"),
  TitleParams = TitleParams(
    text = "Takings and plan"
  ),
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Several measures, or a grouped legend - R / data.table](man/figures/readme-14/areas-grouped-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-grouped-common.R)

</details>

</details>

<details>
<summary><a id="example-areas-grouped-advanced"></a>Grouped series, stacked or layered</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Areas(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    TitleParams=pe.TitleParams(
        text='Stacked counters',
    ),
    theme='ink',
    SeriesParams=pe.SeriesParams(stack='total'),
    AreaStyleParams=pe.AreaStyleParams(
        opacity=0.45,
    ),
)
```

![Grouped series, stacked or layered - Python / Polars](man/figures/readme-14/areas-grouped-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-grouped-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Areas(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(
    text = "Stacked counters"
  ),
  theme = "ink",
  SeriesParams = SeriesParams(stack = "total"),
  AreaStyleParams = AreaStyleParams(
    opacity = 0.45
  )
)
```

![Grouped series, stacked or layered - R / data.table](man/figures/readme-14/areas-grouped-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-grouped-advanced.R)

</details>

</details>

<details>
<summary><a id="example-areas-facet-minimal"></a>One chart per counter</summary>

group names the column. DisplayParams=DisplayParams(type="grid") builds one independent chart per observed level. It does not aggregate. The container identifies each group outside the plot; authored titles and subtitles remain separate.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Areas(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```

![One chart per counter - Python / Polars](man/figures/readme-14/areas-facet-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-facet-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Areas(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid"
  ),
  TitleParams = TitleParams(text = "Counter takings")
)
```

![One chart per counter - R / data.table](man/figures/readme-14/areas-facet-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-facet-minimal.R)

</details>

</details>

<details>
<summary><a id="example-areas-facet-common"></a>Two columns of independent charts</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Areas(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=2,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    AxisParams=pe.AxisParams(axis='y', name='Takings'),
)
```

![Two columns of independent charts - Python / Polars](man/figures/readme-14/areas-facet-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-facet-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Areas(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 2
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  AxisParams = AxisParams(axis = "y", name = "Takings")
)
```

![Two columns of independent charts - R / data.table](man/figures/readme-14/areas-facet-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-facet-common.R)

</details>

</details>

<details>
<summary><a id="example-areas-facet-advanced"></a>Independent charts, one column</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Areas(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=1,
        gap=12,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='aurora',
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
)
```

![Independent charts, one column - Python / Polars](man/figures/readme-14/areas-facet-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/areas-facet-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Areas(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 1,
    gap = 12
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "aurora",
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  )
)
```

![Independent charts, one column - R / data.table](man/figures/readme-14/areas-facet-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/areas-facet-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="points"></a>

### Points <a href="man/figures/readme-14/points-single-minimal-python.png"><img src="man/figures/readme-14/points-single-minimal-python.png" align="right" width="160" alt="Points - open full-size rendered example"></a>

Points plot supplied coordinates. The examples use group for series colors and the ordinary symbolSize value for marker sizing; no score is estimated.

<details>
<summary>Explore Points - 9 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-points-single-minimal"></a>Single series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    TitleParams=pe.TitleParams(text='Tickets and plan'),
)
```

![Single series, minimal - Python / Polars](man/figures/readme-14/points-single-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  TitleParams = TitleParams(text = "Tickets and plan")
)
```

![Single series, minimal - R / data.table](man/figures/readme-14/points-single-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-single-minimal.R)

</details>

</details>

<details>
<summary><a id="example-points-single-common"></a>Single series, labeled</summary>

Changed public contract: column-driven color_by/size_by are not exposed by the replacement Points API. This example uses explicit grouping for color and a supplied fixed marker size; it does not claim data-driven size equivalence.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    SeriesParams=pe.SeriesParams(symbolSize=16),
    TitleParams=pe.TitleParams(
        text='Tickets and plan',
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Ticket', 'Plan']),
)
```

![Single series, labeled - Python / Polars](man/figures/readme-14/points-single-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-single-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  SeriesParams = SeriesParams(symbolSize = 16),
  TitleParams = TitleParams(
    text = "Tickets and plan"
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Ticket", "Plan"))
)
```

![Single series, labeled - R / data.table](man/figures/readme-14/points-single-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-single-common.R)

</details>

</details>

<details>
<summary><a id="example-points-single-advanced"></a>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. Update then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    TitleParams=pe.TitleParams(
        text='Tickets and plan',
    ),
    theme='editorial',
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Ticket', 'Plan']),
)

chart = pe.Update(
    chart,
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
)
```

![Theme, zoom, and a native legend gap - Python / Polars](man/figures/readme-14/points-single-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-single-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  TitleParams = TitleParams(
    text = "Tickets and plan"
  ),
  theme = "editorial",
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  ),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Ticket", "Plan"))
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  )
)
```

![Theme, zoom, and a native legend gap - R / data.table](man/figures/readme-14/points-single-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-single-advanced.R)

</details>

</details>

<details>
<summary><a id="example-points-grouped-minimal"></a>Grouped series, minimal</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    TitleParams=pe.TitleParams(text='By counter'),
)
```

![Grouped series, minimal - Python / Polars](man/figures/readme-14/points-grouped-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-grouped-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  TitleParams = TitleParams(text = "By counter")
)
```

![Grouped series, minimal - R / data.table](man/figures/readme-14/points-grouped-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-grouped-minimal.R)

</details>

</details>

<details>
<summary><a id="example-points-grouped-common"></a>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    TitleParams=pe.TitleParams(
        text='By counter',
    ),
    LegendParams=pe.LegendParams(
        show=True,
        left='right',
        top='middle',
        orient='vertical',
    ),
    SeriesParams=pe.SeriesParams(symbolSize=16),
)
```

![Several measures, or a grouped legend - Python / Polars](man/figures/readme-14/points-grouped-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-grouped-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  TitleParams = TitleParams(
    text = "By counter"
  ),
  LegendParams = LegendParams(
    show = TRUE,
    left = "right",
    top = "middle",
    orient = "vertical"
  ),
  SeriesParams = SeriesParams(symbolSize = 16)
)
```

![Several measures, or a grouped legend - R / data.table](man/figures/readme-14/points-grouped-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-grouped-common.R)

</details>

</details>

<details>
<summary><a id="example-points-grouped-advanced"></a>Grouped series, stacked or layered</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    TitleParams=pe.TitleParams(
        text='By counter',
    ),
    theme='editorial',
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
)
```

![Grouped series, stacked or layered - Python / Polars](man/figures/readme-14/points-grouped-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-grouped-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  TitleParams = TitleParams(
    text = "By counter"
  ),
  theme = "editorial",
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  )
)
```

![Grouped series, stacked or layered - R / data.table](man/figures/readme-14/points-grouped-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-grouped-advanced.R)

</details>

</details>

<details>
<summary><a id="example-points-facet-minimal"></a>One chart per counter</summary>

group names the column. DisplayParams=DisplayParams(type="grid") builds one independent chart per observed level. It does not aggregate. The container identifies each group outside the plot; authored titles and subtitles remain separate.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
    TitleParams=pe.TitleParams(text='Tickets and plan'),
)
```

![One chart per counter - Python / Polars](man/figures/readme-14/points-facet-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-facet-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid"
  ),
  TitleParams = TitleParams(text = "Tickets and plan")
)
```

![One chart per counter - R / data.table](man/figures/readme-14/points-facet-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-facet-minimal.R)

</details>

</details>

<details>
<summary><a id="example-points-facet-common"></a>Two columns of independent charts</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=2,
    ),
    TitleParams=pe.TitleParams(
        text='Tickets and plan',
    ),
    AxisParams=pe.AxisParams(axis='y', name='Plan'),
)
```

![Two columns of independent charts - Python / Polars](man/figures/readme-14/points-facet-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-facet-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 2
  ),
  TitleParams = TitleParams(
    text = "Tickets and plan"
  ),
  AxisParams = AxisParams(axis = "y", name = "Plan")
)
```

![Two columns of independent charts - R / data.table](man/figures/readme-14/points-facet-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-facet-common.R)

</details>

</details>

<details>
<summary><a id="example-points-facet-advanced"></a>Independent charts, one column</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=1,
        gap=12,
    ),
    TitleParams=pe.TitleParams(
        text='Tickets and plan',
    ),
    theme='aurora',
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
)
```

![Independent charts, one column - Python / Polars](man/figures/readme-14/points-facet-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points-facet-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 1,
    gap = 12
  ),
  TitleParams = TitleParams(
    text = "Tickets and plan"
  ),
  theme = "aurora",
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  )
)
```

![Independent charts, one column - R / data.table](man/figures/readme-14/points-facet-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points-facet-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="pie"></a>

### Pie <a href="man/figures/readme-14/pie-minimal-python.png"><img src="man/figures/readme-14/pie-minimal-python.png" align="right" width="160" alt="Pie - open full-size rendered example"></a>

Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you.

<details>
<summary>Explore Pie - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-pie-minimal"></a>Slices</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

pie = pl.DataFrame(
    {
        'name': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
        'n': [86.0, 54.0, 41.0, 63.0, 22.0, 14.0],
    },
)

print(pie)

chart = pe.Pie(
    data=pie,
    label='name',
    value='n',
    TitleParams=pe.TitleParams(text='Counter mix'),
)
```

![Slices - Python / Polars](man/figures/readme-14/pie-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/pie-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

pie <- data.table(
  name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  n = c(86, 54, 41, 63, 22, 14)
)

print(pie)

chart <- Pie(
  data = pie,
  label = "name",
  value = "n",
  TitleParams = TitleParams(text = "Counter mix")
)
```

![Slices - R / data.table](man/figures/readme-14/pie-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/pie-minimal.R)

</details>

</details>

<details>
<summary><a id="example-pie-common"></a>Donut</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

pie = pl.DataFrame(
    {
        'name': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
        'n': [86.0, 54.0, 41.0, 63.0, 22.0, 14.0],
    },
)

print(pie)

chart = pe.Pie(
    data=pie,
    label='name',
    value='n',
    TitleParams=pe.TitleParams(
        text='Counter mix',
    ),
    SeriesParams=pe.SeriesParams(radius=['55%', '75%']),
)
```

![Donut - Python / Polars](man/figures/readme-14/pie-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/pie-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

pie <- data.table(
  name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  n = c(86, 54, 41, 63, 22, 14)
)

print(pie)

chart <- Pie(
  data = pie,
  label = "name",
  value = "n",
  TitleParams = TitleParams(
    text = "Counter mix"
  ),
  SeriesParams = SeriesParams(radius = c("55%", "75%"))
)
```

![Donut - R / data.table](man/figures/readme-14/pie-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/pie-common.R)

</details>

</details>

<details>
<summary><a id="example-pie-advanced"></a>Rose, one chart per desk</summary>

A pie keeps each group in its own chart. rose is area or radius. Slice names stay unique inside a desk.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

pie_desk = pl.DataFrame(
    {
        'name': [
            'Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other',
            'Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other',
        ],
        'n': [
            40.0, 28.0, 18.0, 32.0, 10.0, 6.0, 46.0, 26.0, 23.0, 31.0,
            12.0, 8.0,
        ],
        'desk': [
            'Front', 'Front', 'Front', 'Front', 'Front', 'Front', 'Patio',
            'Patio', 'Patio', 'Patio', 'Patio', 'Patio',
        ],
    },
)

print(pie_desk)

chart = pe.Pie(
    data=pie_desk,
    label='name',
    value='n',
    TitleParams=pe.TitleParams(
        text='Counter mix',
    ),
    group='desk',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
    SeriesParams=pe.SeriesParams(roseType='area'),
)
```

![Rose, one chart per desk - Python / Polars](man/figures/readme-14/pie-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/pie-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

pie_desk <- data.table(
  name = c(
    "Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other", "Espresso",
    "Tea", "Pastry", "Lunch", "Retail", "Other"
  ),
  n = c(40, 28, 18, 32, 10, 6, 46, 26, 23, 31, 12, 8),
  desk = c(
    "Front", "Front", "Front", "Front", "Front", "Front", "Patio", "Patio",
    "Patio", "Patio", "Patio", "Patio"
  )
)

print(pie_desk)

chart <- Pie(
  data = pie_desk,
  label = "name",
  value = "n",
  TitleParams = TitleParams(
    text = "Counter mix"
  ),
  group = "desk",
  DisplayParams = DisplayParams(
    type = "grid"
  ),
  SeriesParams = SeriesParams(roseType = "area")
)
```

![Rose, one chart per desk - R / data.table](man/figures/readme-14/pie-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/pie-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="funnel"></a>

### Funnel <a href="man/figures/readme-14/funnel-minimal-python.png"><img src="man/figures/readme-14/funnel-minimal-python.png" align="right" width="160" alt="Funnel - open full-size rendered example"></a>

Stage names are unique inside one funnel. The examples order the supplied rows before construction; native sorting after admission is protected as geometry. Grouped stages can form independent charts, and separately constructed funnels compose with Display.

<details>
<summary>Explore Funnel - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-funnel-minimal"></a>Supplied stage order</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

funnel_a = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [120.0, 74.0, 41.0, 28.0, 16.0],
    },
)

print(funnel_a)

chart = pe.Funnel(
    data=funnel_a,
    label='stage',
    value='n',
    TitleParams=pe.TitleParams(text='Visits to commits'),
)
```

![Supplied stage order - Python / Polars](man/figures/readme-14/funnel-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/funnel-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

print(funnel_a)

chart <- Funnel(
  data = funnel_a,
  label = "stage",
  value = "n",
  TitleParams = TitleParams(text = "Visits to commits")
)
```

![Supplied stage order - R / data.table](man/figures/readme-14/funnel-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/funnel-minimal.R)

</details>

</details>

<details>
<summary><a id="example-funnel-common"></a>Sort descending</summary>

R orders the supplied stage rows explicitly before construction; native sorting after admission is protected as geometry. Values are unchanged.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

funnel_a = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [120.0, 74.0, 41.0, 28.0, 16.0],
    },
)

print(funnel_a)

chart = pe.Funnel(
    data=funnel_a,
    label='stage',
    value='n',
    TitleParams=pe.TitleParams(
        text='Visits to commits',
    ),
    SeriesParams=pe.SeriesParams(sort='descending'),
)
```

![Sort descending - Python / Polars](man/figures/readme-14/funnel-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/funnel-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

print(funnel_a)

chart <- Funnel(
  data = funnel_a[order(-n)],
  label = "stage",
  value = "n",
  TitleParams = TitleParams(
    text = "Visits to commits"
  )
)
```

![Sort descending - R / data.table](man/figures/readme-14/funnel-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/funnel-common.R)

</details>

</details>

<details>
<summary><a id="example-funnel-advanced"></a>Two funnels in one display</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

funnel_a = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [120.0, 74.0, 41.0, 28.0, 16.0],
    },
)

funnel_b = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [90.0, 60.0, 33.0, 20.0, 11.0],
    },
)

print(funnel_a)

print(funnel_b)

chart = pe.Display(
    [
        pe.Funnel(
            data=funnel_a,
            label='stage',
            value='n',
            TitleParams=pe.TitleParams(
                text='Front',
            ),
        ),
        pe.Funnel(
            data=funnel_b,
            label='stage',
            value='n',
            TitleParams=pe.TitleParams(
                text='Patio',
            ),
        ),
    ],
    columns=2,
    titles=['Front', 'Patio'],
)
```

![Two funnels in one display - Python / Polars](man/figures/readme-14/funnel-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/funnel-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

funnel_b <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(90, 60, 33, 20, 11)
)

print(funnel_a)

print(funnel_b)

chart <- Display(
  list(
    Funnel(
      data = funnel_a,
      label = "stage",
      value = "n",
      TitleParams = TitleParams(
        text = "Front"
      )
    ),
    Funnel(
      data = funnel_b,
      label = "stage",
      value = "n",
      TitleParams = TitleParams(
        text = "Patio"
      )
    )
  ),
  columns = 2,
  titles = c("Front", "Patio")
)
```

![Two funnels in one display - R / data.table](man/figures/readme-14/funnel-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/funnel-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="gauge"></a>

### Gauge <a href="man/figures/readme-14/gauge-minimal-python.png"><img src="man/figures/readme-14/gauge-minimal-python.png" align="right" width="160" alt="Gauge - open full-size rendered example"></a>

One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent.

<details>
<summary>Explore Gauge - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-gauge-minimal"></a>One reading</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

gauge = pl.DataFrame(
    {'name': ['Roaster'], 'reading': [72.0]},
)

print(gauge)

chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    TitleParams=pe.TitleParams(text='Roaster'),
)
```

![One reading - Python / Polars](man/figures/readme-14/gauge-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/gauge-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

gauge <- data.table(
  name = "Roaster",
  reading = 72
)

print(gauge)

chart <- Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = TitleParams(text = "Roaster")
)
```

![One reading - R / data.table](man/figures/readme-14/gauge-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/gauge-minimal.R)

</details>

</details>

<details>
<summary><a id="example-gauge-common"></a>Two readings become two gauges</summary>

Several rows return a display of one gauge each.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

gauges = pl.DataFrame(
    {'name': ['Roaster', 'Bar'], 'reading': [72.0, 64.0]},
)

print(gauges)

chart = pe.Gauge(
    data=gauges,
    value='reading',
    label='name',
    min=0,
    max=100,
    TitleParams=pe.TitleParams(
        text='Stations',
    ),
)
```

![Two readings become two gauges - Python / Polars](man/figures/readme-14/gauge-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/gauge-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

gauges <- data.table(
  name = c("Roaster", "Bar"),
  reading = c(72, 64)
)

print(gauges)

chart <- Gauge(
  data = gauges,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = TitleParams(
    text = "Stations"
  )
)
```

![Two readings become two gauges - R / data.table](man/figures/readme-14/gauge-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/gauge-common.R)

</details>

</details>

<details>
<summary><a id="example-gauge-advanced"></a>Native axis detail on one gauge</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

gauge = pl.DataFrame(
    {'name': ['Roaster'], 'reading': [72.0]},
)

print(gauge)

chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    TitleParams=pe.TitleParams(
        text='Roaster',
    ),
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
        pe.SeriesParams(
            AxisLineParams=pe.AxisLineParams(
                LineStyleParams=pe.LineStyleParams(
                    width=14,
                ),
            ),
        ),
    )),
)
```

![Native axis detail on one gauge - Python / Polars](man/figures/readme-14/gauge-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/gauge-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

gauge <- data.table(
  name = "Roaster",
  reading = 72
)

print(gauge)

chart <- Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = TitleParams(
    text = "Roaster"
  ),
  SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(
    SeriesParams(
      AxisLineParams = AxisLineParams(
        LineStyleParams = LineStyleParams(
          width = 14
        )
      )
    )
  ))
)
```

![Native axis detail on one gauge - R / data.table](man/figures/readme-14/gauge-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/gauge-advanced.R)

</details>

</details>

</details>
<br clear="all">

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations)

## Statistical and distribution visualizations

<a id="statistical"></a>

Histograms, supplied curves, boxes, forests, and diagnostics. The numbers are the ones you supply. The chart does not bin, estimate, or recalculate an interval.

[Histogram](#histogram) / [Distribution](#distribution) / [Boxes](#boxes) / [Forest](#forest) / [Diagnostics](#diagnostics)

<a id="histogram"></a>

### Histogram <a href="man/figures/readme-14/histogram-minimal-python.png"><img src="man/figures/readme-14/histogram-minimal-python.png" align="right" width="160" alt="Histogram - open full-size rendered example"></a>

Bins are the lower, upper, and count you supply. The chart does not bin raw observations.

<details>
<summary>Explore Histogram - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-histogram-minimal"></a>Supplied bins</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

hist = pl.DataFrame(
    {
        'lower': [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
        'upper': [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
        'count': [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0],
    },
)

print(hist)

chart = pe.Histogram(
    data=hist,
    lower='lower',
    upper='upper',
    count='count',
    TitleParams=pe.TitleParams(text='Counts'),
)
```

![Supplied bins - Python / Polars](man/figures/readme-14/histogram-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/histogram-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

hist <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80),
  count = c(6, 14, 28, 36, 31, 18, 9, 4)
)

print(hist)

chart <- Histogram(
  data = hist,
  lower = "lower",
  upper = "upper",
  count = "count",
  TitleParams = TitleParams(text = "Counts")
)
```

![Supplied bins - R / data.table](man/figures/readme-14/histogram-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/histogram-minimal.R)

</details>

</details>

<details>
<summary><a id="example-histogram-common"></a>Title and axis names</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

hist = pl.DataFrame(
    {
        'lower': [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
        'upper': [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
        'count': [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0],
    },
)

print(hist)

chart = pe.Update(
    pe.Histogram(
        data=hist,
        lower='lower',
        upper='upper',
        count='count',
        TitleParams=pe.TitleParams(
            text='Counts',
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Bin', 'Count']),
)
```

![Title and axis names - Python / Polars](man/figures/readme-14/histogram-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/histogram-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

hist <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80),
  count = c(6, 14, 28, 36, 31, 18, 9, 4)
)

print(hist)

chart <- Update(
  Histogram(
    data = hist,
    lower = "lower",
    upper = "upper",
    count = "count",
    TitleParams = TitleParams(
      text = "Counts"
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Bin", "Count"))
)
```

![Title and axis names - R / data.table](man/figures/readme-14/histogram-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/histogram-common.R)

</details>

</details>

<details>
<summary><a id="example-histogram-facet"></a>One histogram per site</summary>

Bins stay the supplied edges and counts. Each site is its own chart.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

hist_site = pl.DataFrame(
    {
        'lower': [
            0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 0.0, 10.0, 20.0,
            30.0, 40.0, 50.0, 60.0, 70.0,
        ],
        'upper': [
            10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 10.0, 20.0,
            30.0, 40.0, 50.0, 60.0, 70.0, 80.0,
        ],
        'count': [
            4.0, 11.0, 22.0, 30.0, 24.0, 14.0, 7.0, 3.0, 8.0, 16.0, 26.0,
            28.0, 22.0, 12.0, 6.0, 2.0,
        ],
        'site': [
            'North', 'North', 'North', 'North', 'North', 'North', 'North',
            'North', 'South', 'South', 'South', 'South', 'South', 'South',
            'South', 'South',
        ],
    },
)

print(hist_site)

chart = pe.Histogram(
    data=hist_site,
    lower='lower',
    upper='upper',
    count='count',
    TitleParams=pe.TitleParams(
        text='Counts',
    ),
    group='site',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One histogram per site - Python / Polars](man/figures/readme-14/histogram-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/histogram-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

hist_site <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70, 0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80, 10, 20, 30, 40, 50, 60, 70, 80),
  count = c(4, 11, 22, 30, 24, 14, 7, 3, 8, 16, 26, 28, 22, 12, 6, 2),
  site = c(
    "North", "North", "North", "North", "North", "North", "North", "North",
    "South", "South", "South", "South", "South", "South", "South", "South"
  )
)

print(hist_site)

chart <- Histogram(
  data = hist_site,
  lower = "lower",
  upper = "upper",
  count = "count",
  TitleParams = TitleParams(
    text = "Counts"
  ),
  group = "site",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One histogram per site - R / data.table](man/figures/readme-14/histogram-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/histogram-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="distribution"></a>

### Distribution <a href="man/figures/readme-14/distribution-minimal-python.png"><img src="man/figures/readme-14/distribution-minimal-python.png" align="right" width="160" alt="Distribution - open full-size rendered example"></a>

A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. DisplayParams=DisplayParams(type="grid") builds one chart per series.

<details>
<summary>Explore Distribution - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-distribution-minimal"></a>One supplied curve</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

dens = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
            12.0,
        ],
        'y': [
            0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
            0.16, 0.08, 0.04,
        ],
    },
)

print(dens)

chart = pe.Distribution(
    data=dens,
    x='x',
    y='y',
    kind='density',
    TitleParams=pe.TitleParams(text='Curve'),
)
```

![One supplied curve - Python / Polars](man/figures/readme-14/distribution-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/distribution-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

dens <- data.table(
  x = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12),
  y = c(
    0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
    0.04
  )
)

print(dens)

chart <- Distribution(
  data = dens,
  x = "x",
  y = "y",
  kind = "density",
  TitleParams = TitleParams(text = "Curve")
)
```

![One supplied curve - R / data.table](man/figures/readme-14/distribution-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/distribution-minimal.R)

</details>

</details>

<details>
<summary><a id="example-distribution-group"></a>Overlaid curves</summary>

Both languages overlay the supplied series. Native monotone curves draw between the supplied points. No density values are estimated or observations added.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

dens_series = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
            12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0,
            11.0, 12.0,
        ],
        'y': [
            0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
            0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36,
            0.22, 0.12, 0.08, 0.06, 0.04, 0.03,
        ],
        'series': [
            'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
            'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
            'Morning', 'Morning', 'Morning', 'Evening', 'Evening',
            'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
            'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
            'Evening',
        ],
    },
)

print(dens_series)

chart = pe.Distribution(
    data=dens_series,
    x='x',
    y='y',
    group='series',
    kind='density',
    TitleParams=pe.TitleParams(
        text='Curves',
    ),
)
```

![Overlaid curves - Python / Polars](man/figures/readme-14/distribution-group-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/distribution-group.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

dens_series <- data.table(
  x = c(
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
    10, 11, 12
  ),
  y = c(
    0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
    0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06,
    0.04, 0.03
  ),
  series = c(
    "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
    "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
    "Morning", "Evening", "Evening", "Evening", "Evening", "Evening",
    "Evening", "Evening", "Evening", "Evening", "Evening", "Evening",
    "Evening", "Evening"
  )
)

print(dens_series)

chart <- Distribution(
  data = dens_series,
  x = "x",
  y = "y",
  group = "series",
  kind = "density",
  TitleParams = TitleParams(
    text = "Curves"
  )
)
```

![Overlaid curves - R / data.table](man/figures/readme-14/distribution-group-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/distribution-group.R)

</details>

</details>

<details>
<summary><a id="example-distribution-facet"></a>One curve per series</summary>

DisplayParams=DisplayParams(type="grid") builds one independent chart per series. A second measure on one curve uses layers on Lines, shown in the Lines section.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

dens_series = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
            12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0,
            11.0, 12.0,
        ],
        'y': [
            0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
            0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36,
            0.22, 0.12, 0.08, 0.06, 0.04, 0.03,
        ],
        'series': [
            'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
            'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
            'Morning', 'Morning', 'Morning', 'Evening', 'Evening',
            'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
            'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
            'Evening',
        ],
    },
)

print(dens_series)

chart = pe.Distribution(
    data=dens_series,
    x='x',
    y='y',
    kind='density',
    TitleParams=pe.TitleParams(
        text='Curve',
    ),
    group='series',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One curve per series - Python / Polars](man/figures/readme-14/distribution-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/distribution-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

dens_series <- data.table(
  x = c(
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
    10, 11, 12
  ),
  y = c(
    0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
    0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06,
    0.04, 0.03
  ),
  series = c(
    "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
    "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
    "Morning", "Evening", "Evening", "Evening", "Evening", "Evening",
    "Evening", "Evening", "Evening", "Evening", "Evening", "Evening",
    "Evening", "Evening"
  )
)

print(dens_series)

chart <- Distribution(
  data = dens_series,
  x = "x",
  y = "y",
  kind = "density",
  TitleParams = TitleParams(
    text = "Curve"
  ),
  group = "series",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One curve per series - R / data.table](man/figures/readme-14/distribution-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/distribution-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="boxes"></a>

### Boxes <a href="man/figures/readme-14/boxes-minimal-python.png"><img src="man/figures/readme-14/boxes-minimal-python.png" align="right" width="160" alt="Boxes - open full-size rendered example"></a>

Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers.

<details>
<summary>Explore Boxes - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-boxes-minimal"></a>Five supplied numbers</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

boxes = pl.DataFrame(
    {
        'label': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
        'lower': [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
        'q1': [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
        'median': [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
        'q3': [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
        'upper': [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
    },
)

print(boxes)

chart = pe.Boxes(
    data=boxes,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    TitleParams=pe.TitleParams(text='Summaries'),
)
```

![Five supplied numbers - Python / Polars](man/figures/readme-14/boxes-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/boxes-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

boxes <- data.table(
  label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  lower = c(2, 2, 3, 8, 4, 1),
  q1 = c(3.5, 3, 4, 11, 9, 2),
  median = c(4.5, 3.5, 5.5, 13, 14, 3),
  q3 = c(6, 4.5, 7, 16, 21, 5),
  upper = c(9, 7, 11, 22, 36, 8)
)

print(boxes)

chart <- Boxes(
  data = boxes,
  label = "label",
  lower = "lower",
  q1 = "q1",
  median = "median",
  q3 = "q3",
  upper = "upper",
  TitleParams = TitleParams(text = "Summaries")
)
```

![Five supplied numbers - R / data.table](man/figures/readme-14/boxes-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/boxes-minimal.R)

</details>

</details>

<details>
<summary><a id="example-boxes-common"></a>Supplied outliers</summary>

Each outlier row names a box label and a supplied value. Unmatched labels are refused.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

boxes = pl.DataFrame(
    {
        'label': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
        'lower': [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
        'q1': [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
        'median': [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
        'q3': [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
        'upper': [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
    },
)

outliers = pl.DataFrame(
    {'label': ['Espresso', 'Retail'], 'value': [12.0, 40.0]},
)

print(boxes)

print(outliers)

chart = pe.Boxes(
    data=boxes,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    outliers=outliers,
    TitleParams=pe.TitleParams(
        text='Summaries',
    ),
)
```

![Supplied outliers - Python / Polars](man/figures/readme-14/boxes-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/boxes-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

boxes <- data.table(
  label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  lower = c(2, 2, 3, 8, 4, 1),
  q1 = c(3.5, 3, 4, 11, 9, 2),
  median = c(4.5, 3.5, 5.5, 13, 14, 3),
  q3 = c(6, 4.5, 7, 16, 21, 5),
  upper = c(9, 7, 11, 22, 36, 8)
)

outliers <- data.table(
  label = c("Espresso", "Retail"),
  value = c(12, 40)
)

print(boxes)

print(outliers)

chart <- Boxes(
  data = boxes,
  label = "label",
  lower = "lower",
  q1 = "q1",
  median = "median",
  q3 = "q3",
  upper = "upper",
  outliers = outliers,
  TitleParams = TitleParams(
    text = "Summaries"
  )
)
```

![Supplied outliers - R / data.table](man/figures/readme-14/boxes-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/boxes-common.R)

</details>

</details>

<details>
<summary><a id="example-boxes-facet"></a>One panel per lab</summary>

Each lab keeps the five numbers supplied for that lab. group and an outlier table together are refused.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

boxes_lab = pl.DataFrame(
    {
        'label': [
            'Espresso', 'Tea', 'Pastry', 'Lunch', 'Espresso', 'Tea',
            'Pastry', 'Lunch',
        ],
        'lower': [2.0, 2.0, 3.0, 8.0, 2.2, 1.8, 3.4, 7.5],
        'q1': [3.5, 3.0, 4.0, 11.0, 3.8, 2.8, 4.4, 10.5],
        'median': [4.5, 3.5, 5.5, 13.0, 4.8, 3.6, 5.8, 12.4],
        'q3': [6.0, 4.5, 7.0, 16.0, 6.4, 4.6, 7.4, 15.2],
        'upper': [9.0, 7.0, 11.0, 22.0, 9.2, 6.8, 11.5, 21.0],
        'lab': [
            'Morning', 'Morning', 'Morning', 'Morning', 'Evening',
            'Evening', 'Evening', 'Evening',
        ],
    },
)

print(boxes_lab)

chart = pe.Boxes(
    data=boxes_lab,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    TitleParams=pe.TitleParams(
        text='Summaries',
    ),
    group='lab',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One panel per lab - Python / Polars](man/figures/readme-14/boxes-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/boxes-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

boxes_lab <- data.table(
  label = c(
    "Espresso", "Tea", "Pastry", "Lunch", "Espresso", "Tea", "Pastry",
    "Lunch"
  ),
  lower = c(2, 2, 3, 8, 2.2, 1.8, 3.4, 7.5),
  q1 = c(3.5, 3, 4, 11, 3.8, 2.8, 4.4, 10.5),
  median = c(4.5, 3.5, 5.5, 13, 4.8, 3.6, 5.8, 12.4),
  q3 = c(6, 4.5, 7, 16, 6.4, 4.6, 7.4, 15.2),
  upper = c(9, 7, 11, 22, 9.2, 6.8, 11.5, 21),
  lab = c(
    "Morning", "Morning", "Morning", "Morning", "Evening", "Evening",
    "Evening", "Evening"
  )
)

print(boxes_lab)

chart <- Boxes(
  data = boxes_lab,
  label = "label",
  lower = "lower",
  q1 = "q1",
  median = "median",
  q3 = "q3",
  upper = "upper",
  TitleParams = TitleParams(
    text = "Summaries"
  ),
  group = "lab",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One panel per lab - R / data.table](man/figures/readme-14/boxes-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/boxes-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="forest"></a>

### Forest <a href="man/figures/readme-14/forest-minimal-python.png"><img src="man/figures/readme-14/forest-minimal-python.png" align="right" width="160" alt="Forest - open full-size rendered example"></a>

Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated.

<details>
<summary>Explore Forest - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-forest-minimal"></a>Supplied intervals</summary>

label names the study. estimate, lower, and upper are the supplied interval. Nothing is pooled.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

forest = pl.DataFrame(
    {
        'label': [
            'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
            'Ellis 2022', 'Ford 2023',
        ],
        'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
        'lower': [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
        'upper': [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
    },
)

print(forest)

chart = pe.Forest(
    data=forest,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    TitleParams=pe.TitleParams(text='Supplied effects'),
)
```

![Supplied intervals - Python / Polars](man/figures/readme-14/forest-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/forest-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

forest <- data.table(
  label = c(
    "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022",
    "Ford 2023"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.4, -0.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.8, 1.1)
)

print(forest)

chart <- Forest(
  data = forest,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  TitleParams = TitleParams(text = "Supplied effects")
)
```

![Supplied intervals - R / data.table](man/figures/readme-14/forest-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/forest-minimal.R)

</details>

</details>

<details>
<summary><a id="example-forest-common"></a>A supplied reference</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

forest = pl.DataFrame(
    {
        'label': [
            'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
            'Ellis 2022', 'Ford 2023',
        ],
        'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
        'lower': [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
        'upper': [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
    },
)

print(forest)

chart = pe.Forest(
    data=forest,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    reference=0,
    TitleParams=pe.TitleParams(
        text='Intervals',
    ),
)
```

![A supplied reference - Python / Polars](man/figures/readme-14/forest-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/forest-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

forest <- data.table(
  label = c(
    "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022",
    "Ford 2023"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.4, -0.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.8, 1.1)
)

print(forest)

chart <- Forest(
  data = forest,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  reference = 0,
  TitleParams = TitleParams(
    text = "Intervals"
  )
)
```

![A supplied reference - R / data.table](man/figures/readme-14/forest-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/forest-common.R)

</details>

</details>

<details>
<summary><a id="example-forest-facet"></a>One forest per set</summary>

Each set keeps the estimates and intervals supplied for that set.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

forest_study = pl.DataFrame(
    {
        'label': [
            'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
            'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
        ],
        'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4],
        'lower': [0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1],
        'upper': [2.2, 1.5, 1.0, 0.5, 1.9, 1.1, 0.9, 0.3],
        'set': ['One', 'One', 'One', 'One', 'Two', 'Two', 'Two', 'Two'],
    },
)

print(forest_study)

chart = pe.Forest(
    data=forest_study,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    TitleParams=pe.TitleParams(
        text='Intervals',
    ),
    group='set',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One forest per set - Python / Polars](man/figures/readme-14/forest-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/forest-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

forest_study <- data.table(
  label = c(
    "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Adams 2019",
    "Berg 2020", "Chen 2021", "Diaz 2021"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.9, 1.1, 0.9, 0.3),
  set = c("One", "One", "One", "One", "Two", "Two", "Two", "Two")
)

print(forest_study)

chart <- Forest(
  data = forest_study,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  TitleParams = TitleParams(
    text = "Intervals"
  ),
  group = "set",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One forest per set - R / data.table](man/figures/readme-14/forest-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/forest-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="diagnostics"></a>

### Diagnostics <a href="man/figures/readme-14/diagnostics-minimal-python.png"><img src="man/figures/readme-14/diagnostics-minimal-python.png" align="right" width="160" alt="Diagnostics - open full-size rendered example"></a>

Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model.

<details>
<summary>Explore Diagnostics - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-diagnostics-minimal"></a>Residuals</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

diag = pl.DataFrame(
    {
        'fitted': [
            8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
            54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
        ],
        'residual': [
            1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
            -2.5, 1.5, -0.7, 2.0, -1.6,
        ],
    },
)

print(diag)

chart = pe.Diagnostics(
    data=diag,
    x='fitted',
    y='residual',
    TitleParams=pe.TitleParams(text='Residuals'),
)
```

![Residuals - Python / Polars](man/figures/readme-14/diagnostics-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/diagnostics-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

diag <- data.table(
  fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
  residual = c(
    1.2,
    -0.8,
    2.1,
    -1.4,
    0.6,
    -2.2,
    1.8,
    -0.4,
    2.6,
    -1.1,
    0.3,
    -2.5,
    1.5,
    -0.7,
    2,
    -1.6
  )
)

print(diag)

chart <- Diagnostics(
  data = diag,
  x = "fitted",
  y = "residual",
  TitleParams = TitleParams(text = "Residuals")
)
```

![Residuals - R / data.table](man/figures/readme-14/diagnostics-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/diagnostics-minimal.R)

</details>

</details>

<details>
<summary><a id="example-diagnostics-common"></a>Named residual axis</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

diag = pl.DataFrame(
    {
        'fitted': [
            8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
            54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
        ],
        'residual': [
            1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
            -2.5, 1.5, -0.7, 2.0, -1.6,
        ],
    },
)

print(diag)

chart = pe.Update(
    pe.Diagnostics(
        data=diag,
        x='fitted',
        y='residual',
        kind='residuals',
        TitleParams=pe.TitleParams(
            text='Residuals',
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Fitted', 'Residual']),
)
```

![Named residual axis - Python / Polars](man/figures/readme-14/diagnostics-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/diagnostics-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

diag <- data.table(
  fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
  residual = c(
    1.2,
    -0.8,
    2.1,
    -1.4,
    0.6,
    -2.2,
    1.8,
    -0.4,
    2.6,
    -1.1,
    0.3,
    -2.5,
    1.5,
    -0.7,
    2,
    -1.6
  )
)

print(diag)

chart <- Update(
  Diagnostics(
    data = diag,
    x = "fitted",
    y = "residual",
    kind = "residuals",
    TitleParams = TitleParams(
      text = "Residuals"
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Fitted", "Residual"))
)
```

![Named residual axis - R / data.table](man/figures/readme-14/diagnostics-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/diagnostics-common.R)

</details>

</details>

<details>
<summary><a id="example-diagnostics-advanced"></a>Native point size</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

diag = pl.DataFrame(
    {
        'fitted': [
            8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
            54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
        ],
        'residual': [
            1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
            -2.5, 1.5, -0.7, 2.0, -1.6,
        ],
    },
)

print(diag)

chart = pe.Diagnostics(
    data=diag,
    x='fitted',
    y='residual',
    TitleParams=pe.TitleParams(
        text='Residuals',
    ),
    SeriesParams=pe.SeriesParams(symbolSize=16),
)
```

![Native point size - Python / Polars](man/figures/readme-14/diagnostics-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/diagnostics-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

diag <- data.table(
  fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
  residual = c(
    1.2,
    -0.8,
    2.1,
    -1.4,
    0.6,
    -2.2,
    1.8,
    -0.4,
    2.6,
    -1.1,
    0.3,
    -2.5,
    1.5,
    -0.7,
    2,
    -1.6
  )
)

print(diag)

chart <- Diagnostics(
  data = diag,
  x = "fitted",
  y = "residual",
  TitleParams = TitleParams(
    text = "Residuals"
  ),
  SeriesParams = SeriesParams(symbolSize = 16)
)
```

![Native point size - R / data.table](man/figures/readme-14/diagnostics-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/diagnostics-advanced.R)

</details>

</details>

</details>
<br clear="all">

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations)

## Multivariate and scientific visualizations

<a id="scientific"></a>

Heatmaps, parallel axes, candles, radar profiles, ternary components, planar and spatial vectors, surfaces, and 3D bars. Geometry stays on the supplied coordinates.

[Heatmap](#heatmap) / [Parallel coordinates](#parallel) / [Candles](#candles) / [Radar](#radar) / [Ternary](#ternary) / [Planar vectors](#vectors) / [Surface, points, and paths](#surface) / [Bar3D](#bar3d)

<a id="heatmap"></a>

### Heatmap <a href="man/figures/readme-14/heatmap-minimal-python.png"><img src="man/figures/readme-14/heatmap-minimal-python.png" align="right" width="160" alt="Heatmap - open full-size rendered example"></a>

Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers.

<details>
<summary>Explore Heatmap - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-heatmap-minimal"></a>Supplied cells</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

heat = pl.DataFrame(
    {
        'x': [
            'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue',
            'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu',
            'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
            'Sun',
        ],
        'y': [
            'Open', 'Open', 'Open', 'Open', 'Open', 'Open', 'Open',
            'Midday', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
            'Midday', 'Afternoon', 'Afternoon', 'Afternoon', 'Afternoon',
            'Afternoon', 'Afternoon', 'Afternoon', 'Close', 'Close',
            'Close', 'Close', 'Close', 'Close', 'Close',
        ],
        'value': [
            22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0,
            46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0,
            36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0,
        ],
    },
)

print(heat)

chart = pe.Heatmap(
    data=heat,
    x='x',
    y='y',
    value='value',
    TitleParams=pe.TitleParams(text='Grid'),
)
```

![Supplied cells - Python / Polars](man/figures/readme-14/heatmap-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/heatmap-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

heat <- data.table(
  x = c(
    "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed",
    "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
    "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
  ),
  y = c(
    "Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday",
    "Midday", "Midday", "Midday", "Midday", "Midday", "Midday",
    "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon",
    "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close",
    "Close", "Close"
  ),
  value = c(
    22, 24, 26, 25, 28, 18, 12, 41, 44, 48, 46, 52, 49, 33, 36, 38, 40, 42,
    55, 58, 36, 18, 19, 21, 23, 34, 40, 22
  )
)

print(heat)

chart <- Heatmap(
  data = heat,
  x = "x",
  y = "y",
  value = "value",
  TitleParams = TitleParams(text = "Grid")
)
```

![Supplied cells - R / data.table](man/figures/readme-14/heatmap-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/heatmap-minimal.R)

</details>

</details>

<details>
<summary><a id="example-heatmap-common"></a>Axis names</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

heat = pl.DataFrame(
    {
        'x': [
            'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue',
            'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu',
            'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
            'Sun',
        ],
        'y': [
            'Open', 'Open', 'Open', 'Open', 'Open', 'Open', 'Open',
            'Midday', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
            'Midday', 'Afternoon', 'Afternoon', 'Afternoon', 'Afternoon',
            'Afternoon', 'Afternoon', 'Afternoon', 'Close', 'Close',
            'Close', 'Close', 'Close', 'Close', 'Close',
        ],
        'value': [
            22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0,
            46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0,
            36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0,
        ],
    },
)

print(heat)

chart = pe.Update(
    pe.Heatmap(
        data=heat,
        x='x',
        y='y',
        value='value',
        TitleParams=pe.TitleParams(
            text='Grid',
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Column', 'Row']),
)
```

![Axis names - Python / Polars](man/figures/readme-14/heatmap-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/heatmap-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

heat <- data.table(
  x = c(
    "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed",
    "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
    "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
  ),
  y = c(
    "Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday",
    "Midday", "Midday", "Midday", "Midday", "Midday", "Midday",
    "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon",
    "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close",
    "Close", "Close"
  ),
  value = c(
    22, 24, 26, 25, 28, 18, 12, 41, 44, 48, 46, 52, 49, 33, 36, 38, 40, 42,
    55, 58, 36, 18, 19, 21, 23, 34, 40, 22
  )
)

print(heat)

chart <- Update(
  Heatmap(
    data = heat,
    x = "x",
    y = "y",
    value = "value",
    TitleParams = TitleParams(
      text = "Grid"
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Column", "Row"))
)
```

![Axis names - R / data.table](man/figures/readme-14/heatmap-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/heatmap-common.R)

</details>

</details>

<details>
<summary><a id="example-heatmap-facet"></a>One grid per block</summary>

Each block is its own heatmap. Cell values are not rescaled across blocks.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

heat_block = pl.DataFrame(
    {
        'x': [
            'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Mon', 'Tue', 'Wed', 'Thu',
            'Fri', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Mon', 'Tue', 'Wed',
            'Thu', 'Fri',
        ],
        'y': [
            'Open', 'Open', 'Open', 'Open', 'Open', 'Midday', 'Midday',
            'Midday', 'Midday', 'Midday', 'Open', 'Open', 'Open', 'Open',
            'Open', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
        ],
        'value': [
            22.0, 24.0, 26.0, 25.0, 28.0, 41.0, 44.0, 48.0, 46.0, 52.0,
            14.0, 16.0, 18.0, 17.0, 30.0, 28.0, 31.0, 33.0, 36.0, 44.0,
        ],
        'block': [
            'Floor', 'Floor', 'Floor', 'Floor', 'Floor', 'Floor', 'Floor',
            'Floor', 'Floor', 'Floor', 'Patio', 'Patio', 'Patio', 'Patio',
            'Patio', 'Patio', 'Patio', 'Patio', 'Patio', 'Patio',
        ],
    },
)

print(heat_block)

chart = pe.Heatmap(
    data=heat_block,
    x='x',
    y='y',
    value='value',
    TitleParams=pe.TitleParams(
        text='Grid',
    ),
    group='block',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One grid per block - Python / Polars](man/figures/readme-14/heatmap-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/heatmap-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

heat_block <- data.table(
  x = c(
    "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri",
    "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri"
  ),
  y = c(
    "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday",
    "Midday", "Midday", "Open", "Open", "Open", "Open", "Open", "Midday",
    "Midday", "Midday", "Midday", "Midday"
  ),
  value = c(
    22, 24, 26, 25, 28, 41, 44, 48, 46, 52, 14, 16, 18, 17, 30, 28, 31, 33,
    36, 44
  ),
  block = c(
    "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor",
    "Floor", "Floor", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio",
    "Patio", "Patio", "Patio", "Patio"
  )
)

print(heat_block)

chart <- Heatmap(
  data = heat_block,
  x = "x",
  y = "y",
  value = "value",
  TitleParams = TitleParams(
    text = "Grid"
  ),
  group = "block",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One grid per block - R / data.table](man/figures/readme-14/heatmap-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/heatmap-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="parallel"></a>

### Parallel coordinates <a href="man/figures/readme-14/parallel-minimal-python.png"><img src="man/figures/readme-14/parallel-minimal-python.png" align="right" width="160" alt="Parallel coordinates - open full-size rendered example"></a>

Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page.

<details>
<summary>Explore Parallel coordinates - 4 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-parallel-minimal"></a>Four axes</summary>

id names the observation. ticket, wait, remake, and score are supplied. A wait of 48 and a score of 30 stay on different scales.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

par = pl.DataFrame(
    {
        'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
        'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
        'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
        'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
        'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    },
)

print(par)

chart = pe.Parallel(
    data=par,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    TitleParams=pe.TitleParams(text='Service measures'),
)
```

![Four axes - Python / Polars](man/figures/readme-14/parallel-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/parallel-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

par <- data.table(
  id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
  ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
  wait = c(48, 22, 36, 18, 44, 26, 40, 20),
  remake = c(8, 16, 24, 14, 30, 12, 22, 28),
  score = c(30, 42, 18, 36, 14, 38, 26, 16)
)

print(par)

chart <- Parallel(
  data = par,
  variables = c("ticket", "wait", "remake", "score"),
  id = "id",
  TitleParams = TitleParams(text = "Service measures")
)
```

![Four axes - R / data.table](man/figures/readme-14/parallel-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/parallel-minimal.R)

</details>

</details>

<details>
<summary><a id="example-parallel-group"></a>One series per cohort</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

par_group = pl.DataFrame(
    {
        'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
        'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
        'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
        'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
        'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
        'cohort': [
            'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekend',
            'Weekend', 'Weekend', 'Weekend',
        ],
    },
)

print(par_group)

chart = pe.Parallel(
    data=par_group,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    group='cohort',
    TitleParams=pe.TitleParams(
        text='Service measures',
    ),
)
```

![One series per cohort - Python / Polars](man/figures/readme-14/parallel-group-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/parallel-group.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

par_group <- data.table(
  id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
  ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
  wait = c(48, 22, 36, 18, 44, 26, 40, 20),
  remake = c(8, 16, 24, 14, 30, 12, 22, 28),
  score = c(30, 42, 18, 36, 14, 38, 26, 16),
  cohort = c(
    "Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend",
    "Weekend", "Weekend"
  )
)

print(par_group)

chart <- Parallel(
  data = par_group,
  variables = c("ticket", "wait", "remake", "score"),
  id = "id",
  group = "cohort",
  TitleParams = TitleParams(
    text = "Service measures"
  )
)
```

![One series per cohort - R / data.table](man/figures/readme-14/parallel-group-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/parallel-group.R)

</details>

</details>

<details>
<summary><a id="example-parallel-dense"></a>Five axes, two cohorts</summary>

Readable parallel-axis names are supplied column names. Explicitly renaming the prepared columns changes labels only; every observation and value is retained.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

par_dense = pl.DataFrame(
    {
        'id': [
            'r01', 'r02', 'r03', 'r04', 'r05', 'r06', 'r07', 'r08', 'r09',
            'r10', 'r11', 'r12', 'r13', 'r14', 'r15', 'r16', 'r17', 'r18',
            'r19', 'r20', 'r21', 'r22', 'r23', 'r24',
        ],
        'density': [
            14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23,
            18, 33, 29, 16, 25, 22, 30, 19,
        ],
        'roast': [
            11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15,
            9, 16, 13, 8, 11, 12, 15, 10,
        ],
        'crema': [
            4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6,
            4, 7, 3,
        ],
        'acidity': [
            6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4,
            5, 3, 6,
        ],
        'soluble': [
            19.0, 21.0, 18.0, 22.0, 20.0, 23.0, 17.0, 21.0, 19.0, 24.0,
            16.0, 22.0, 20.0, 18.0, 23.0, 21.0, 19.0, 22.0, 0.004, 24.0,
            18.0, 21.0, 14000.0, 20.0,
        ],
        'cohort': [
            'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekday',
            'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekday',
            'Weekday', 'Weekday', 'Weekend', 'Weekend', 'Weekend',
            'Weekend', 'Weekend', 'Weekend', 'Weekend', 'Weekend',
            'Weekend', 'Weekend', 'Weekend', 'Weekend',
        ],
    },
)

print(par_dense)

labeled = par_dense.rename(
    {
        'density': 'Bean density',
        'roast': 'Roast minutes',
        'crema': 'Crema depth',
        'acidity': 'Cup acidity',
        'soluble': 'Soluble yield percent',
    },
)

chart = pe.Parallel(
    labeled,
    variables=[
        'Bean density', 'Roast minutes', 'Crema depth', 'Cup acidity',
        'Soluble yield percent',
    ],
    id='id',
    group='cohort',
    TitleParams=pe.TitleParams(
        text='Cup profiles',
    ),
)
```

![Five axes, two cohorts - Python / Polars](man/figures/readme-14/parallel-dense-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/parallel-dense.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

par_dense <- data.table(
  id = c(
    "r01", "r02", "r03", "r04", "r05", "r06", "r07", "r08", "r09", "r10",
    "r11", "r12", "r13", "r14", "r15", "r16", "r17", "r18", "r19", "r20",
    "r21", "r22", "r23", "r24"
  ),
  density = c(
    14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23, 18, 33,
    29, 16, 25, 22, 30, 19
  ),
  roast = c(
    11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15, 9, 16,
    13, 8, 11, 12, 15, 10
  ),
  crema = c(
    4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6, 4, 7, 3
  ),
  acidity = c(
    6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4, 5, 3, 6
  ),
  soluble = c(
    19, 21, 18, 22, 20, 23, 17, 21, 19, 24, 16, 22, 20, 18, 23, 21, 19, 22,
    0.004, 24, 18, 21, 14000, 20
  ),
  cohort = c(rep("Weekday", 12), rep("Weekend", 12))
)

print(par_dense)

labeled <- setnames(
  copy(
    par_dense
  ),
  c("density", "roast", "crema", "acidity", "soluble"),
  c(
    "Bean density", "Roast minutes", "Crema depth", "Cup acidity",
    "Soluble yield percent"
  )
)

chart <- Parallel(
  labeled,
  variables = c(
    "Bean density", "Roast minutes", "Crema depth", "Cup acidity",
    "Soluble yield percent"
  ),
  id = "id",
  group = "cohort",
  TitleParams = TitleParams(
    text = "Cup profiles"
  )
)
```

![Five axes, two cohorts - R / data.table](man/figures/readme-14/parallel-dense-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/parallel-dense.R)

</details>

</details>

<details>
<summary><a id="example-parallel-facet"></a>One panel per cohort</summary>

DisplayParams=DisplayParams(type="grid") builds one chart per cohort. group without DisplayParams keeps those cohorts as series on one chart.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

par_group = pl.DataFrame(
    {
        'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
        'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
        'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
        'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
        'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
        'cohort': [
            'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekend',
            'Weekend', 'Weekend', 'Weekend',
        ],
    },
)

print(par_group)

chart = pe.Parallel(
    data=par_group,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    TitleParams=pe.TitleParams(
        text='Service measures',
    ),
    group='cohort',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One panel per cohort - Python / Polars](man/figures/readme-14/parallel-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/parallel-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

par_group <- data.table(
  id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
  ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
  wait = c(48, 22, 36, 18, 44, 26, 40, 20),
  remake = c(8, 16, 24, 14, 30, 12, 22, 28),
  score = c(30, 42, 18, 36, 14, 38, 26, 16),
  cohort = c(
    "Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend",
    "Weekend", "Weekend"
  )
)

print(par_group)

chart <- Parallel(
  data = par_group,
  variables = c("ticket", "wait", "remake", "score"),
  id = "id",
  TitleParams = TitleParams(
    text = "Service measures"
  ),
  group = "cohort",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One panel per cohort - R / data.table](man/figures/readme-14/parallel-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/parallel-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="candles"></a>

### Candles <a href="man/figures/readme-14/candles-minimal-python.png"><img src="man/figures/readme-14/candles-minimal-python.png" align="right" width="160" alt="Candles - open full-size rendered example"></a>

Each category has one open, close, low, and high. The chart does not repair an incomplete session.

<details>
<summary>Explore Candles - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-candles-minimal"></a>Supplied sessions</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

candles = pl.DataFrame(
    {
        'day': [
            'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
            'd10', 'd11', 'd12',
        ],
        'open': [
            10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
            13.6, 15.0,
        ],
        'close': [
            11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
            15.0, 14.4,
        ],
        'low': [
            9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
            13.4, 14.0,
        ],
        'high': [
            12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
            15.4, 15.6,
        ],
    },
)

print(candles)

chart = pe.Candles(
    data=candles,
    x='day',
    TitleParams=pe.TitleParams(text='Sessions'),
)
```

![Supplied sessions - Python / Polars](man/figures/readme-14/candles-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/candles-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

candles <- data.table(
  day = c(
    "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
    "d11", "d12"
  ),
  open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
  close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
  low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
  high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
)

print(candles)

chart <- Candles(
  data = candles,
  x = "day",
  TitleParams = TitleParams(text = "Sessions")
)
```

![Supplied sessions - R / data.table](man/figures/readme-14/candles-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/candles-minimal.R)

</details>

</details>

<details>
<summary><a id="example-candles-common"></a>Named axis</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

candles = pl.DataFrame(
    {
        'day': [
            'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
            'd10', 'd11', 'd12',
        ],
        'open': [
            10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
            13.6, 15.0,
        ],
        'close': [
            11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
            15.0, 14.4,
        ],
        'low': [
            9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
            13.4, 14.0,
        ],
        'high': [
            12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
            15.4, 15.6,
        ],
    },
)

print(candles)

chart = pe.Update(
    pe.Candles(
        data=candles,
        x='day',
        TitleParams=pe.TitleParams(
            text='Sessions',
        ),
    ),
    AxisParams=pe.AxisParams(axis='y', name='Price'),
)
```

![Named axis - Python / Polars](man/figures/readme-14/candles-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/candles-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

candles <- data.table(
  day = c(
    "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
    "d11", "d12"
  ),
  open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
  close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
  low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
  high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
)

print(candles)

chart <- Update(
  Candles(
    data = candles,
    x = "day",
    TitleParams = TitleParams(
      text = "Sessions"
    )
  ),
  AxisParams = AxisParams(axis = "y", name = "Price")
)
```

![Named axis - R / data.table](man/figures/readme-14/candles-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/candles-common.R)

</details>

</details>

<details>
<summary><a id="example-candles-facet"></a>One panel per book</summary>

Each book keeps its own open, close, low, and high. A repeated day inside one book is still refused.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

candles_book = pl.DataFrame(
    {
        'day': [
            'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
            'd10', 'd11', 'd12', 'd13', 'd14', 'd15', 'd16',
        ],
        'open': [
            10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
            13.6, 15.0, 14.4, 14.8, 15.2, 14.6,
        ],
        'close': [
            11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
            15.0, 14.4, 14.8, 15.2, 14.6, 15.4,
        ],
        'low': [
            9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
            13.4, 14.0, 14.1, 14.4, 14.2, 14.3,
        ],
        'high': [
            12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
            15.4, 15.6, 15.2, 15.8, 15.6, 16.0,
        ],
        'book': [
            'House', 'House', 'House', 'House', 'House', 'House', 'House',
            'House', 'Guest', 'Guest', 'Guest', 'Guest', 'Guest', 'Guest',
            'Guest', 'Guest',
        ],
    },
)

print(candles_book)

chart = pe.Candles(
    data=candles_book,
    x='day',
    TitleParams=pe.TitleParams(
        text='Sessions',
    ),
    group='book',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
)
```

![One panel per book - Python / Polars](man/figures/readme-14/candles-facet-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/candles-facet.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

candles_book <- data.table(
  day = c(
    "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
    "d11", "d12", "d13", "d14", "d15", "d16"
  ),
  open = c(
    10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4,
    14.8, 15.2, 14.6
  ),
  close = c(
    11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4, 14.8,
    15.2, 14.6, 15.4
  ),
  low = c(
    9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14, 14.1,
    14.4, 14.2, 14.3
  ),
  high = c(
    12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6, 15.2,
    15.8, 15.6, 16
  ),
  book = c(
    "House", "House", "House", "House", "House", "House", "House", "House",
    "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest"
  )
)

print(candles_book)

chart <- Candles(
  data = candles_book,
  x = "day",
  TitleParams = TitleParams(
    text = "Sessions"
  ),
  group = "book",
  DisplayParams = DisplayParams(
    type = "grid"
  )
)
```

![One panel per book - R / data.table](man/figures/readme-14/candles-facet-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/candles-facet.R)

</details>

</details>

</details>
<br clear="all">

<a id="radar"></a>

### Radar <a href="man/figures/readme-14/radar-minimal-python.png"><img src="man/figures/readme-14/radar-minimal-python.png" align="right" width="160" alt="Radar - open full-size rendered example"></a>

One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized.

<details>
<summary>Explore Radar - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-radar-minimal"></a>Two profiles</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

radar = pl.DataFrame(
    {
        'profile': ['Harbor', 'Market'],
        'clarity': [8.0, 6.0],
        'coverage': [7.0, 9.0],
        'stability': [6.0, 7.0],
        'speed': [9.0, 5.0],
    },
)

print(radar)

chart = pe.Radar(
    data=radar,
    variables=['clarity', 'coverage', 'stability', 'speed'],
    bounds={
        'clarity': [0, 10],
        'coverage': [0, 10],
        'stability': [0, 10],
        'speed': [0, 10],
    },
    label='profile',
    TitleParams=pe.TitleParams(text='Profiles'),
)
```

![Two profiles - Python / Polars](man/figures/readme-14/radar-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/radar-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

radar <- data.table(
  profile = c("Harbor", "Market"),
  clarity = c(8, 6),
  coverage = c(7, 9),
  stability = c(6, 7),
  speed = c(9, 5)
)

print(radar)

chart <- Radar(
  data = radar,
  variables = c("clarity", "coverage", "stability", "speed"),
  bounds = list(
    clarity = c(0, 10),
    coverage = c(0, 10),
    stability = c(0, 10),
    speed = c(0, 10)
  ),
  label = "profile",
  TitleParams = TitleParams(text = "Profiles")
)
```

![Two profiles - R / data.table](man/figures/readme-14/radar-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/radar-minimal.R)

</details>

</details>

<details>
<summary><a id="example-radar-common"></a>A named theme</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

radar = pl.DataFrame(
    {
        'profile': ['Harbor', 'Market'],
        'clarity': [8.0, 6.0],
        'coverage': [7.0, 9.0],
        'stability': [6.0, 7.0],
        'speed': [9.0, 5.0],
    },
)

print(radar)

chart = pe.Radar(
    data=radar,
    variables=['clarity', 'coverage', 'stability', 'speed'],
    bounds={
        'clarity': [0, 10],
        'coverage': [0, 10],
        'stability': [0, 10],
        'speed': [0, 10],
    },
    label='profile',
    TitleParams=pe.TitleParams(
        text='Profiles',
    ),
    theme='editorial',
)
```

![A named theme - Python / Polars](man/figures/readme-14/radar-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/radar-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

radar <- data.table(
  profile = c("Harbor", "Market"),
  clarity = c(8, 6),
  coverage = c(7, 9),
  stability = c(6, 7),
  speed = c(9, 5)
)

print(radar)

chart <- Radar(
  data = radar,
  variables = c("clarity", "coverage", "stability", "speed"),
  bounds = list(
    clarity = c(0, 10),
    coverage = c(0, 10),
    stability = c(0, 10),
    speed = c(0, 10)
  ),
  label = "profile",
  TitleParams = TitleParams(
    text = "Profiles"
  ),
  theme = "editorial"
)
```

![A named theme - R / data.table](man/figures/readme-14/radar-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/radar-common.R)

</details>

</details>

<details>
<summary><a id="example-radar-advanced"></a>A wider native radius</summary>

At least three distinct variables are required. group without DisplayParams is refused, because a radar is not a series split. Use DisplayParams=DisplayParams(type="grid") when each group should be its own chart.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

radar = pl.DataFrame(
    {
        'profile': ['Harbor', 'Market'],
        'clarity': [8.0, 6.0],
        'coverage': [7.0, 9.0],
        'stability': [6.0, 7.0],
        'speed': [9.0, 5.0],
    },
)

print(radar)

chart = pe.Radar(
    data=radar,
    variables=['clarity', 'coverage', 'stability', 'speed'],
    bounds={
        'clarity': [0, 10],
        'coverage': [0, 10],
        'stability': [0, 10],
        'speed': [0, 10],
    },
    label='profile',
    TitleParams=pe.TitleParams(
        text='Profiles',
    ),
    RadarParams=pe.RadarParams(
        radius='68%',
        center=['50%', '45%'],
    ),
)
```

![A wider native radius - Python / Polars](man/figures/readme-14/radar-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/radar-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

radar <- data.table(
  profile = c("Harbor", "Market"),
  clarity = c(8, 6),
  coverage = c(7, 9),
  stability = c(6, 7),
  speed = c(9, 5)
)

print(radar)

chart <- Radar(
  data = radar,
  variables = c("clarity", "coverage", "stability", "speed"),
  bounds = list(
    clarity = c(0, 10),
    coverage = c(0, 10),
    stability = c(0, 10),
    speed = c(0, 10)
  ),
  label = "profile",
  TitleParams = TitleParams(
    text = "Profiles"
  ),
  RadarParams = RadarParams(
    radius = "68%",
    center = c("50%", "45%")
  )
)
```

![A wider native radius - R / data.table](man/figures/readme-14/radar-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/radar-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="ternary"></a>

### Ternary <a href="man/figures/readme-14/ternary-python.png"><img src="man/figures/readme-14/ternary-python.png" align="right" width="160" alt="Ternary - open full-size rendered example"></a>

a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them.

<details>
<summary>Explore Ternary - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-ternary"></a>Supplied components</summary>

a, b, and c are roast, water, and milk as supplied fractions. Each of these six rows sums to 1. The chart does not check or normalize that sum.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tern = pl.DataFrame(
    {
        'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
        'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
        'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
        'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
    },
)

print(tern)

chart = pe.Ternary(
    data=tern,
    a='a',
    b='b',
    c='c',
    TitleParams=pe.TitleParams(
        text='Cup compositions',
    ),
)
```

![Supplied components - Python / Polars](man/figures/readme-14/ternary-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/ternary.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tern <- data.table(
  a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
  b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
  c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
  name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
)

print(tern)

chart <- Ternary(
  data = tern,
  a = "a",
  b = "b",
  c = "c",
  TitleParams = TitleParams(
    text = "Cup compositions"
  )
)
```

![Supplied components - R / data.table](man/figures/readme-14/ternary-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/ternary.R)

</details>

</details>

<details>
<summary><a id="example-ternary-common"></a>Named compositions</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tern = pl.DataFrame(
    {
        'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
        'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
        'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
        'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
    },
)

print(tern)

chart = pe.Ternary(
    data=tern,
    a='a',
    b='b',
    c='c',
    id='name',
    TitleParams=pe.TitleParams(
        text='Compositions',
    ),
)
```

![Named compositions - Python / Polars](man/figures/readme-14/ternary-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/ternary-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tern <- data.table(
  a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
  b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
  c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
  name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
)

print(tern)

chart <- Ternary(
  data = tern,
  a = "a",
  b = "b",
  c = "c",
  id = "name",
  TitleParams = TitleParams(
    text = "Compositions"
  )
)
```

![Named compositions - R / data.table](man/figures/readme-14/ternary-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/ternary-common.R)

</details>

</details>

<details>
<summary><a id="example-ternary-advanced"></a>Corner labels you choose</summary>

labels names the three corners. Both examples select Editorial with theme="editorial" and retain the supplied components.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tern = pl.DataFrame(
    {
        'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
        'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
        'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
        'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
    },
)

print(tern)

chart = pe.Ternary(
    data=tern,
    a='a',
    b='b',
    c='c',
    labels=['Roast', 'Water', 'Milk'],
    TitleParams=pe.TitleParams(
        text='Compositions',
    ),
    theme='editorial',
)
```

![Corner labels you choose - Python / Polars](man/figures/readme-14/ternary-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/ternary-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tern <- data.table(
  a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
  b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
  c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
  name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
)

print(tern)

chart <- Ternary(
  data = tern,
  a = "a",
  b = "b",
  c = "c",
  labels = c("Roast", "Water", "Milk"),
  TitleParams = TitleParams(
    text = "Compositions"
  ),
  theme = "editorial"
)
```

![Corner labels you choose - R / data.table](man/figures/readme-14/ternary-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/ternary-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="vectors"></a>

### Planar vectors <a href="man/figures/readme-14/vectors-planar-python.png"><img src="man/figures/readme-14/vectors-planar-python.png" align="right" width="160" alt="Planar vectors - open full-size rendered example"></a>

Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated.

<details>
<summary>Explore Planar vectors - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-vectors-planar"></a>Supplied endpoints</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

plane = pl.DataFrame(
    {
        'x': [0.0, 0.0, 1.0, 1.0],
        'y': [0.0, 1.0, 0.0, 1.0],
        'xend': [1.4, 0.8, 2.2, 1.6],
        'yend': [0.6, 2.0, 0.4, 1.8],
    },
)

print(plane)

chart = pe.Vectors(
    data=plane,
    x='x',
    y='y',
    xend='xend',
    yend='yend',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
)
```

![Supplied endpoints - Python / Polars](man/figures/readme-14/vectors-planar-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/vectors-planar.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

plane <- data.table(
  x = c(0, 0, 1, 1),
  y = c(0, 1, 0, 1),
  xend = c(1.4, 0.8, 2.2, 1.6),
  yend = c(0.6, 2, 0.4, 1.8)
)

print(plane)

chart <- Vectors(
  data = plane,
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  TitleParams = TitleParams(
    text = "Vectors"
  )
)
```

![Supplied endpoints - R / data.table](man/figures/readme-14/vectors-planar-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/vectors-planar.R)

</details>

</details>

<details>
<summary><a id="example-vectors-common"></a>Named vectors</summary>

id is a supplied name. It is not computed from the endpoints.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

plane = pl.DataFrame(
    {
        'x': [0.0, 0.0, 1.0, 1.0],
        'y': [0.0, 1.0, 0.0, 1.0],
        'xend': [1.4, 0.8, 2.2, 1.6],
        'yend': [0.6, 2.0, 0.4, 1.8],
    },
)

print(plane)

chart = pe.Vectors(
    plane.with_columns(
        id=pl.Series(
            ['a', 'b', 'c', 'd'],
        ),
    ),
    x='x',
    y='y',
    xend='xend',
    yend='yend',
    id='id',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
)
```

![Named vectors - Python / Polars](man/figures/readme-14/vectors-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/vectors-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

plane <- data.table(
  x = c(0, 0, 1, 1),
  y = c(0, 1, 0, 1),
  xend = c(1.4, 0.8, 2.2, 1.6),
  yend = c(0.6, 2, 0.4, 1.8)
)

print(plane)

chart <- Vectors(
  copy(plane)[, `:=`(id, c("a", "b", "c", "d"))],
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  id = "id",
  TitleParams = TitleParams(
    text = "Vectors"
  )
)
```

![Named vectors - R / data.table](man/figures/readme-14/vectors-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/vectors-common.R)

</details>

</details>

<details>
<summary><a id="example-vectors-theme"></a>An explicit theme</summary>

Both examples select the installed Editorial theme with theme="editorial". Omitting theme uses Nocturne in both R and Python.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

plane = pl.DataFrame(
    {
        'x': [0.0, 0.0, 1.0, 1.0],
        'y': [0.0, 1.0, 0.0, 1.0],
        'xend': [1.4, 0.8, 2.2, 1.6],
        'yend': [0.6, 2.0, 0.4, 1.8],
    },
)

print(plane)

chart = pe.Vectors(
    data=plane,
    x='x',
    y='y',
    xend='xend',
    yend='yend',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
    theme='editorial',
)
```

![An explicit theme - Python / Polars](man/figures/readme-14/vectors-theme-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/vectors-theme.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

plane <- data.table(
  x = c(0, 0, 1, 1),
  y = c(0, 1, 0, 1),
  xend = c(1.4, 0.8, 2.2, 1.6),
  yend = c(0.6, 2, 0.4, 1.8)
)

print(plane)

chart <- Vectors(
  data = plane,
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  TitleParams = TitleParams(
    text = "Vectors"
  ),
  theme = "editorial"
)
```

![An explicit theme - R / data.table](man/figures/readme-14/vectors-theme-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/vectors-theme.R)

</details>

</details>

</details>
<br clear="all">

<a id="surface"></a>

### Surface, points, and paths <a href="man/figures/readme-14/surface-minimal-python.png"><img src="man/figures/readme-14/surface-minimal-python.png" align="right" width="160" alt="Surface, points, and paths - open full-size rendered example"></a>

Scientific geometry uses the coordinates you supply. The Path3D examples explicitly name trajectory and vertex-order columns in both languages. SurfaceViews composes the supplied grid and two supplied sections.

<details>
<summary>Explore Surface, points, and paths - 5 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-surface-minimal"></a>Surface</summary>

x is the minute, y is the station, and z is the supplied temperature. The ridge in the middle is in the table. A missing cell would stay a gap.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
            0.0, 1.0, 2.0, 3.0,
        ],
        'y': [
            0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
            3.0, 3.0, 3.0, 3.0,
        ],
        'z': [
            0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
            0.0, 2.0, 2.0, 0.0,
        ],
    },
)

print(surf)

chart = pe.Surface3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(text='Brew temperature'),
)
```

![Surface - Python / Polars](man/figures/readme-14/surface-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/surface-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

print(surf)

chart <- Surface3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(text = "Brew temperature")
)
```

![Surface - R / data.table](man/figures/readme-14/surface-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/surface-minimal.R)

</details>

</details>

<details>
<summary><a id="example-points3d-common"></a>Points in three dimensions</summary>

Points3D uses theme="nocturne" by default in both R and Python. The example plots the supplied x, y, and z columns without changing their values.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
            0.0, 1.0, 2.0, 3.0,
        ],
        'y': [
            0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
            3.0, 3.0, 3.0, 3.0,
        ],
        'z': [
            0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
            0.0, 2.0, 2.0, 0.0,
        ],
    },
)

print(surf)

chart = pe.Points3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(
        text='Points',
    ),
)
```

![Points in three dimensions - Python / Polars](man/figures/readme-14/points3d-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/points3d-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

print(surf)

chart <- Points3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(
    text = "Points"
  )
)
```

![Points in three dimensions - R / data.table](man/figures/readme-14/points3d-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/points3d-common.R)

</details>

</details>

<details>
<summary><a id="example-path3d-advanced"></a>Named paths in a supplied order</summary>

path identifies each trajectory; order sorts its supplied vertices. Both examples name the path and step columns explicitly, so table row order does not determine the drawing order. Path3D defaults to theme="nocturne" in both languages.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

path_course = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0],
        'y': [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0],
        'z': [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5],
        'path': ['east', 'east', 'east', 'east', 'west', 'west', 'west'],
        'step': [3, 1, 2, 4, 2, 1, 3],
    },
)

print(path_course)

chart = pe.Path3D(
    data=path_course,
    x='x',
    y='y',
    z='z',
    path='path',
    order='step',
    TitleParams=pe.TitleParams(
        text='Paths',
    ),
)
```

![Named paths in a supplied order - Python / Polars](man/figures/readme-14/path3d-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/path3d-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

path_course <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2),
  y = c(0, 1, 1, 0, 2, 2, 3),
  z = c(0, 2, 1, 0.5, 1, 2.5, 1.5),
  path = c("east", "east", "east", "east", "west", "west", "west"),
  step = c(3, 1, 2, 4, 2, 1, 3)
)

print(path_course)

chart <- Path3D(
  data = path_course,
  x = "x",
  y = "y",
  z = "z",
  path = "path",
  order = "step",
  TitleParams = TitleParams(
    text = "Paths"
  )
)
```

![Named paths in a supplied order - R / data.table](man/figures/readme-14/path3d-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/path3d-advanced.R)

</details>

</details>

<details>
<summary><a id="example-vectors3d"></a>3D vectors</summary>

Vectors3D draws each supplied origin and endpoint. Both languages default to theme="nocturne"; this example supplies x, y, z, xend, yend, and zend explicitly.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

vecs = pl.DataFrame(
    {
        'x': [0.0, 0.0, 0.0],
        'y': [0.0, 0.0, 0.0],
        'z': [0.0, 0.0, 0.0],
        'xend': [2.0, 1.0, 1.2],
        'yend': [1.0, 2.0, 0.4],
        'zend': [0.4, 0.2, 1.5],
    },
)

print(vecs)

chart = pe.Vectors3D(
    data=vecs,
    x='x',
    y='y',
    z='z',
    xend='xend',
    yend='yend',
    zend='zend',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
)
```

![3D vectors - Python / Polars](man/figures/readme-14/vectors3d-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/vectors3d.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

vecs <- data.table(
  x = c(0, 0, 0),
  y = c(0, 0, 0),
  z = c(0, 0, 0),
  xend = c(2, 1, 1.2),
  yend = c(1, 2, 0.4),
  zend = c(0.4, 0.2, 1.5)
)

print(vecs)

chart <- Vectors3D(
  data = vecs,
  x = "x",
  y = "y",
  z = "z",
  xend = "xend",
  yend = "yend",
  zend = "zend",
  TitleParams = TitleParams(
    text = "Vectors"
  )
)
```

![3D vectors - R / data.table](man/figures/readme-14/vectors3d-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/vectors3d.R)

</details>

</details>

<details>
<summary><a id="example-surface-views"></a>Surface and two sections</summary>

The board is the supplied grid plus the cuts at the first x and the first y. Absent cells stay gaps.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
            0.0, 1.0, 2.0, 3.0,
        ],
        'y': [
            0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
            3.0, 3.0, 3.0, 3.0,
        ],
        'z': [
            0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
            0.0, 2.0, 2.0, 0.0,
        ],
    },
)

print(surf)

chart = pe.SurfaceViews(
    data=surf,
    x='x',
    y='y',
    z='z',
)
```

![Surface and two sections - Python / Polars](man/figures/readme-14/surface-views-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/surface-views.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

print(surf)

chart <- SurfaceViews(
  data = surf,
  x = "x",
  y = "y",
  z = "z"
)
```

![Surface and two sections - R / data.table](man/figures/readme-14/surface-views-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/surface-views.R)

</details>

</details>

</details>
<br clear="all">

<a id="bar3d"></a>

### Bar3D <a href="man/figures/readme-14/bar3d-minimal-python.png"><img src="man/figures/readme-14/bar3d-minimal-python.png" align="right" width="160" alt="Bar3D - open full-size rendered example"></a>

Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned.

<details>
<summary>Explore Bar3D - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-bar3d-minimal"></a>Supplied heights</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

bars3d = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
        'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
        'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
        'name': ['a', 'b', 'c', 'd', 'e', 'f'],
    },
)

print(bars3d)

chart = pe.Bar3D(
    data=bars3d,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(text='Heights'),
)
```

![Supplied heights - Python / Polars](man/figures/readme-14/bar3d-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bar3d-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

bars3d <- data.table(
  x = c(0, 1, 2, 0, 1, 2),
  y = c(0, 0, 0, 1, 1, 1),
  z = c(2, 5, 3, 4, 1, 6),
  name = c("a", "b", "c", "d", "e", "f")
)

print(bars3d)

chart <- Bar3D(
  data = bars3d,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(text = "Heights")
)
```

![Supplied heights - R / data.table](man/figures/readme-14/bar3d-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bar3d-minimal.R)

</details>

</details>

<details>
<summary><a id="example-bar3d-common"></a>Named bars</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

bars3d = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
        'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
        'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
        'name': ['a', 'b', 'c', 'd', 'e', 'f'],
    },
)

print(bars3d)

chart = pe.Bar3D(
    data=bars3d,
    x='x',
    y='y',
    z='z',
    id='name',
    TitleParams=pe.TitleParams(
        text='Heights',
    ),
)
```

![Named bars - Python / Polars](man/figures/readme-14/bar3d-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bar3d-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

bars3d <- data.table(
  x = c(0, 1, 2, 0, 1, 2),
  y = c(0, 0, 0, 1, 1, 1),
  z = c(2, 5, 3, 4, 1, 6),
  name = c("a", "b", "c", "d", "e", "f")
)

print(bars3d)

chart <- Bar3D(
  data = bars3d,
  x = "x",
  y = "y",
  z = "z",
  id = "name",
  TitleParams = TitleParams(
    text = "Heights"
  )
)
```

![Named bars - R / data.table](man/figures/readme-14/bar3d-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bar3d-common.R)

</details>

</details>

<details>
<summary><a id="example-bar3d-advanced"></a>An explicit theme</summary>

The picture is a WebGL view. A static image export of the GL layer can be blank in some browsers; the page itself is the chart.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

bars3d = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
        'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
        'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
        'name': ['a', 'b', 'c', 'd', 'e', 'f'],
    },
)

print(bars3d)

chart = pe.Bar3D(
    data=bars3d,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(
        text='Heights',
    ),
    theme='editorial',
)
```

![An explicit theme - Python / Polars](man/figures/readme-14/bar3d-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/bar3d-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

bars3d <- data.table(
  x = c(0, 1, 2, 0, 1, 2),
  y = c(0, 0, 0, 1, 1, 1),
  z = c(2, 5, 3, 4, 1, 6),
  name = c("a", "b", "c", "d", "e", "f")
)

print(bars3d)

chart <- Bar3D(
  data = bars3d,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(
    text = "Heights"
  ),
  theme = "editorial"
)
```

![An explicit theme - R / data.table](man/figures/readme-14/bar3d-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/bar3d-advanced.R)

</details>

</details>

</details>
<br clear="all">

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations)

## Geographic and native charts

12 additional named plot types use shared native engines. Grouped, stacked, stepped and smoothed charts are parameters of Bars, Areas and Lines. [Full-size views, complete R/Python programs and bounds](docs-site/source/docs/NATIVE-DOMAINS.md). Geographic examples use a locally bundled Natural Earth 110m country map. SVG maps are not accepted. No online map service is required.

| Geographic | Native flow and symbols | Matrix and polar | Grouped, stacked, stepped, smoothed |
| --- | --- | --- | --- |
| <a href="docs-site/source/docs/NATIVE-DOMAINS.md#choropleth"><img src="man/figures/domains/Choropleth-python.png" width="172" alt="Choropleth installed native preview"></a><br>[`Choropleth`](docs-site/source/docs/NATIVE-DOMAINS.md#choropleth) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#themeriver"><img src="man/figures/domains/ThemeRiver-python.png" width="172" alt="ThemeRiver installed native preview"></a><br>[`ThemeRiver`](docs-site/source/docs/NATIVE-DOMAINS.md#themeriver) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#matrixheatmap"><img src="man/figures/domains/MatrixHeatmap-python.png" width="172" alt="MatrixHeatmap installed native preview"></a><br>[`MatrixHeatmap`](docs-site/source/docs/NATIVE-DOMAINS.md#matrixheatmap) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#groupedbars"><img src="man/figures/domains/GroupedBars-python.png" width="172" alt="Grouped bars installed native preview"></a><br>[`Grouped bars`](docs-site/source/docs/NATIVE-DOMAINS.md#groupedbars) |
| <a href="docs-site/source/docs/NATIVE-DOMAINS.md#geopoints"><img src="man/figures/domains/GeoPoints-python.png" width="172" alt="GeoPoints installed native preview"></a><br>[`GeoPoints`](docs-site/source/docs/NATIVE-DOMAINS.md#geopoints) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#pictorialbar"><img src="man/figures/domains/PictorialBar-python.png" width="172" alt="PictorialBar installed native preview"></a><br>[`PictorialBar`](docs-site/source/docs/NATIVE-DOMAINS.md#pictorialbar) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#polarlines"><img src="man/figures/domains/PolarLines-python.png" width="172" alt="PolarLines installed native preview"></a><br>[`PolarLines`](docs-site/source/docs/NATIVE-DOMAINS.md#polarlines) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#stackedbars"><img src="man/figures/domains/StackedBars-python.png" width="172" alt="Stacked bars installed native preview"></a><br>[`Stacked bars`](docs-site/source/docs/NATIVE-DOMAINS.md#stackedbars) |
| <a href="docs-site/source/docs/NATIVE-DOMAINS.md#geobubbles"><img src="man/figures/domains/GeoBubbles-python.png" width="172" alt="GeoBubbles installed native preview"></a><br>[`GeoBubbles`](docs-site/source/docs/NATIVE-DOMAINS.md#geobubbles) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#effectscatter"><img src="man/figures/domains/EffectScatter-python.png" width="172" alt="EffectScatter installed native preview"></a><br>[`EffectScatter`](docs-site/source/docs/NATIVE-DOMAINS.md#effectscatter) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#polarbars"><img src="man/figures/domains/PolarBars-python.png" width="172" alt="PolarBars installed native preview"></a><br>[`PolarBars`](docs-site/source/docs/NATIVE-DOMAINS.md#polarbars) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#stackedareas"><img src="man/figures/domains/StackedAreas-python.png" width="172" alt="Stacked areas installed native preview"></a><br>[`Stacked areas`](docs-site/source/docs/NATIVE-DOMAINS.md#stackedareas) |
| <a href="docs-site/source/docs/NATIVE-DOMAINS.md#georoutes"><img src="man/figures/domains/GeoRoutes-python.png" width="172" alt="GeoRoutes installed native preview"></a><br>[`GeoRoutes`](docs-site/source/docs/NATIVE-DOMAINS.md#georoutes) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#flowgl"><img src="man/figures/domains/FlowGL-python.png" width="172" alt="FlowGL installed native preview"></a><br>[`FlowGL`](docs-site/source/docs/NATIVE-DOMAINS.md#flowgl) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#polarscatter"><img src="man/figures/domains/PolarScatter-python.png" width="172" alt="PolarScatter installed native preview"></a><br>[`PolarScatter`](docs-site/source/docs/NATIVE-DOMAINS.md#polarscatter) | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#steplines"><img src="man/figures/domains/StepLines-python.png" width="172" alt="Step lines installed native preview"></a><br>[`Step lines`](docs-site/source/docs/NATIVE-DOMAINS.md#steplines) |
|  |  |  | <a href="docs-site/source/docs/NATIVE-DOMAINS.md#smoothlines"><img src="man/figures/domains/SmoothLines-python.png" width="172" alt="Smooth lines installed native preview"></a><br>[`Smooth lines`](docs-site/source/docs/NATIVE-DOMAINS.md#smoothlines) |

[Capability ledger](inst/examples/plotengine/domains/CAPABILITIES.json): 28 distinct native series rendering types across the established adapters and this expansion; 45 named public plot constructors (33 families plus 12 domain constructors). Source-specific qualification and remaining outcomes are recorded separately.


## Temporal and dynamic visualization

<a id="temporal"></a>

Calendars, transition graphs and boards, evolution players, and worlds. Playback walks supplied states. It does not invent a new observation.

[Calendar](#calendar) / [Transitions](#transitions) / [Evolution](#evolution) / [World](#world)

<a id="calendar"></a>

### Calendar <a href="man/figures/readme-14/calendar-minimal-python.png"><img src="man/figures/readme-14/calendar-minimal-python.png" align="right" width="160" alt="Calendar - open full-size rendered example"></a>

Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day.

<details>
<summary>Explore Calendar - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-calendar-minimal"></a>Supplied days</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

calendar_days = pl.DataFrame(
    {
        'day': [
            '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
            '2026-01-20', '2026-01-27',
        ],
        'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
    },
)

print(calendar_days)

chart = pe.Calendar(
    data=calendar_days,
    date='day',
    value='n',
    TitleParams=pe.TitleParams(text='January'),
)
```

![Supplied days - Python / Polars](man/figures/readme-14/calendar-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/calendar-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

calendar_days <- data.table(
  day = c(
    "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
    "2026-01-27"
  ),
  n = c(12, 18, 9, 22, 15, 11)
)

print(calendar_days)

chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  TitleParams = TitleParams(text = "January")
)
```

![Supplied days - R / data.table](man/figures/readme-14/calendar-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/calendar-minimal.R)

</details>

</details>

<details>
<summary><a id="example-calendar-common"></a>An explicit month</summary>

date_range is the display window. Days outside it are refused. Days inside it that have no row stay empty.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

calendar_days = pl.DataFrame(
    {
        'day': [
            '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
            '2026-01-20', '2026-01-27',
        ],
        'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
    },
)

print(calendar_days)

chart = pe.Calendar(
    data=calendar_days,
    date='day',
    value='n',
    date_range=['2026-01-01', '2026-01-31'],
    TitleParams=pe.TitleParams(
        text='January',
    ),
    theme='editorial',
)
```

![An explicit month - Python / Polars](man/figures/readme-14/calendar-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/calendar-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

calendar_days <- data.table(
  day = c(
    "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
    "2026-01-27"
  ),
  n = c(12, 18, 9, 22, 15, 11)
)

print(calendar_days)

chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  date_range = c("2026-01-01", "2026-01-31"),
  TitleParams = TitleParams(
    text = "January"
  ),
  theme = "editorial"
)
```

![An explicit month - R / data.table](man/figures/readme-14/calendar-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/calendar-common.R)

</details>

</details>

<details>
<summary><a id="example-calendar-advanced"></a>A native cell size</summary>

ECharts resolves fixed opposite edges before cellSize. Clear the generated right/bottom and width/height constraints to author actual 18-pixel cells; the supplied dates and values stay unchanged.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

calendar_days = pl.DataFrame(
    {
        'day': [
            '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
            '2026-01-20', '2026-01-27',
        ],
        'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
    },
)

print(calendar_days)

chart = pe.Calendar(
    data=calendar_days,
    date='day',
    value='n',
    TitleParams=pe.TitleParams(
        text='January',
    ),
    CalendarParams=pe.CalendarParams(
        cellSize=[18, 18],
        right=None,
        bottom=None,
        width=None,
        height=None,
    ),
)
```

![A native cell size - Python / Polars](man/figures/readme-14/calendar-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/calendar-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

calendar_days <- data.table(
  day = c(
    "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
    "2026-01-27"
  ),
  n = c(12, 18, 9, 22, 15, 11)
)

print(calendar_days)

chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  TitleParams = TitleParams(
    text = "January"
  ),
  CalendarParams = CalendarParams(
    cellSize = c(18, 18),
    right = NULL,
    bottom = NULL,
    width = NULL,
    height = NULL
  )
)
```

![A native cell size - R / data.table](man/figures/readme-14/calendar-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/calendar-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="transitions"></a>

### Transitions <a href="man/figures/readme-14/transitions-minimal-python.png"><img src="man/figures/readme-14/transitions-minimal-python.png" align="right" width="160" alt="Transitions - open full-size rendered example"></a>

The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart.

<details>
<summary>Explore Transitions - 4 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-transitions-minimal"></a>One directed graph</summary>

Python source/target and R from/to name the supplied edge columns in these examples. Omitted DisplayParams selects the single directed graph; DisplayParams(type="grid") selects the existing state board.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

states = pl.DataFrame(
    {
        'id': ['a', 'b', 'c', 'd'],
        'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
    },
)

trans = pl.DataFrame(
    {
        'source': ['a', 'b', 'c', 'b', 'c'],
        'target': ['b', 'c', 'd', 'b', 'b'],
        'value': [8.0, 6.0, 5.0, 2.0, 1.0],
    },
)

print(states)

print(trans)

chart = pe.Transitions(
    states,
    trans,
    value='value',
    TitleParams=pe.TitleParams(text='States'),
)
```

![One directed graph - Python / Polars](man/figures/readme-14/transitions-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/transitions-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

print(states)

print(trans_r)

chart <- Transitions(
  states,
  trans_r,
  source = "from",
  target = "to",
  value = "value",
  TitleParams = TitleParams(text = "States")
)
```

![One directed graph - R / data.table](man/figures/readme-14/transitions-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/transitions-minimal.R)

</details>

</details>

<details>
<summary><a id="example-transitions-common"></a>Board</summary>

display is single, board, grid, tabs, or sections. board and grid are the matrix-and-graph board. tabs and sections place those same views.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

states = pl.DataFrame(
    {
        'id': ['a', 'b', 'c', 'd'],
        'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
    },
)

trans = pl.DataFrame(
    {
        'source': ['a', 'b', 'c', 'b', 'c'],
        'target': ['b', 'c', 'd', 'b', 'b'],
        'value': [8.0, 6.0, 5.0, 2.0, 1.0],
    },
)

print(states)

print(trans)

chart = pe.Transitions(
    states,
    trans,
    value='value',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
    TitleParams=pe.TitleParams(
        text='States',
    ),
)
```

![Board - Python / Polars](man/figures/readme-14/transitions-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/transitions-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

print(states)

print(trans_r)

chart <- Transitions(
  states,
  trans_r,
  source = "from",
  target = "to",
  value = "value",
  DisplayParams = DisplayParams(
    type = "grid"
  ),
  TitleParams = TitleParams(
    text = "States"
  )
)
```

![Board - R / data.table](man/figures/readme-14/transitions-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/transitions-common.R)

</details>

</details>

<details>
<summary><a id="example-transitions-focus"></a>Focus one state</summary>

focus must be a supplied state id. On a board, the same argument highlights that state in the views.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

states = pl.DataFrame(
    {
        'id': ['a', 'b', 'c', 'd'],
        'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
    },
)

trans = pl.DataFrame(
    {
        'source': ['a', 'b', 'c', 'b', 'c'],
        'target': ['b', 'c', 'd', 'b', 'b'],
        'value': [8.0, 6.0, 5.0, 2.0, 1.0],
    },
)

print(states)

print(trans)

chart = pe.Transitions(
    states,
    trans,
    value='value',
    focus='a',
    TitleParams=pe.TitleParams(
        text='States',
    ),
)
```

![Focus one state - Python / Polars](man/figures/readme-14/transitions-focus-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/transitions-focus.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

print(states)

print(trans_r)

chart <- Transitions(
  states,
  trans_r,
  source = "from",
  target = "to",
  value = "value",
  focus = "a",
  TitleParams = TitleParams(
    text = "States"
  )
)
```

![Focus one state - R / data.table](man/figures/readme-14/transitions-focus-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/transitions-focus.R)

</details>

</details>

<details>
<summary><a id="example-transitions-reopen"></a>Save the graph and reopen it</summary>

The reopened object is the same directed graph. The archive is editable. HTML remains a snapshot.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

states = pl.DataFrame(
    {
        'id': ['a', 'b', 'c', 'd'],
        'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
    },
)

trans = pl.DataFrame(
    {
        'source': ['a', 'b', 'c', 'b', 'c'],
        'target': ['b', 'c', 'd', 'b', 'b'],
        'value': [8.0, 6.0, 5.0, 2.0, 1.0],
    },
)

print(states)

print(trans)

import tempfile

from pathlib import Path

chart = pe.Transitions(
    states,
    trans,
    value='value',
    TitleParams=pe.TitleParams(
        text='States',
    ),
)

folder = Path(
    tempfile.mkdtemp(),
)

pe.Save(
    chart,
    folder / 'states.json',
)

chart = pe.Open(
    folder / 'states.json',
)
```

![Save the graph and reopen it - Python / Polars](man/figures/readme-14/transitions-reopen-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/transitions-reopen.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

print(states)

print(trans_r)

chart <- Transitions(
  states,
  trans_r,
  source = "from",
  target = "to",
  value = "value"
)

folder <- tempfile()

dir.create(
  folder
)

archive <- file.path(
  folder,
  "states.rds"
)

Save(
  chart,
  archive
)

chart <- Open(
  archive
)
```

![Save the graph and reopen it - R / data.table](man/figures/readme-14/transitions-reopen-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/transitions-reopen.R)

</details>

</details>

</details>
<br clear="all">

<a id="evolution"></a>

### Evolution <a href="man/figures/readme-14/evolution-minimal-python.png"><img src="man/figures/readme-14/evolution-minimal-python.png" align="right" width="160" alt="Evolution - open full-size rendered example"></a>

Playback walks supplied states. time and keys are required. The player does not interpolate a new observation.

<details>
<summary>Explore Evolution - 3 examples, from minimal to advanced</summary>

The retired `Evolution` constructor is represented by a single-view `World`. Supplied state, cadence and scenario roles remain explicit. No calendar or interpolation meaning is inferred.

<details>
<summary><a id="example-evolution-minimal"></a>Supplied states</summary>

t is the supplied state, 0 through 3. id is Harbor, Market, or Garden. x and y are the supplied position in that state. The player does not insert a state between them.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

evo = pl.DataFrame(
    {
        't': [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
        'id': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'x': [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
        'y': [
            12.0, 18.0, 9.0, 20.0, 16.0, 14.0, 28.0, 22.0, 18.0, 24.0,
            30.0, 21.0,
        ],
    },
)

print(evo)

chart = pe.World(
    evo,
    time='t',
    keys='id',
    interval=1000,
    emphasize='none',
    views=[
        pe.Points(
            data=evo,
            x='x',
            y='y',
            TitleParams=pe.TitleParams(text='Counter positions'),
        ),
    ],
    columns=1,
)
```

![Supplied states - Python / Polars](man/figures/readme-14/evolution-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/evolution-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

evo <- data.table(
  t = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3),
  id = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden"
  ),
  x = c(1, 2, 3, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6),
  y = c(12, 18, 9, 20, 16, 14, 28, 22, 18, 24, 30, 21)
)

print(evo)

chart <- World(
  evo,
  time = "t",
  keys = "id",
  interval = 1000,
  views = list(
    Points(
      data = evo,
      x = "x",
      y = "y",
      TitleParams = TitleParams(text = "Counter positions")
    )
  ),
  columns = 1
)
```

![Supplied states - R / data.table](man/figures/readme-14/evolution-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/evolution-minimal.R)

</details>

</details>

<details>
<summary><a id="example-evolution-common"></a>A bar player with a slower interval</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

evo = pl.DataFrame(
    {
        't': [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
        'id': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'x': [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
        'y': [
            12.0, 18.0, 9.0, 20.0, 16.0, 14.0, 28.0, 22.0, 18.0, 24.0,
            30.0, 21.0,
        ],
    },
)

print(evo)

chart = pe.World(
    evo,
    time='t',
    keys='id',
    interval=1500,
    emphasize='none',
    views=[
        pe.Bars(
            data=evo,
            x='x',
            y='y',
            TitleParams=pe.TitleParams(
                text='States',
            ),
        ),
    ],
    columns=1,
)
```

![A bar player with a slower interval - Python / Polars](man/figures/readme-14/evolution-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/evolution-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

evo <- data.table(
  t = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3),
  id = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden"
  ),
  x = c(1, 2, 3, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6),
  y = c(12, 18, 9, 20, 16, 14, 28, 22, 18, 24, 30, 21)
)

print(evo)

chart <- World(
  evo,
  time = "t",
  keys = "id",
  interval = 1500,
  views = list(
    Bars(
      data = evo,
      x = "x",
      y = "y",
      TitleParams = TitleParams(
        text = "States"
      )
    )
  ),
  columns = 1
)
```

![A bar player with a slower interval - R / data.table](man/figures/readme-14/evolution-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/evolution-common.R)

</details>

</details>

<details>
<summary><a id="example-evolution-advanced"></a>Emphasize values that differ from the previous state</summary>

emphasize='change' rings a point whose supplied value differs from the previous state in that scenario. The ring is display-only.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

panel = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
            33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
            15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
            46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
        ],
        'plan': [
            20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
            32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
            16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
            42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
        ],
        'scenario': [
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt',
        ],
    },
)

print(panel)

chart = pe.World(
    panel,
    time='month',
    keys='region',
    interval=1000,
    emphasize='change',
    scenario='scenario',
    views=[
        pe.Lines(
            data=panel,
            x='region',
            y='amount',
            TitleParams=pe.TitleParams(
                text='Takings',
            ),
        ),
    ],
    columns=1,
)
```

![Emphasize values that differ from the previous state - Python / Polars](man/figures/readme-14/evolution-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/evolution-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

panel <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
    "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
    "May", "May", "May", "Jun", "Jun", "Jun"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
    21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
  ),
  plan = c(
    20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
    22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
  ),
  scenario = c(
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
  )
)

print(panel)

chart <- World(
  panel,
  time = "month",
  keys = "region",
  interval = 1000,
  scenario = "scenario",
  views = list(
    Lines(
      data = panel,
      x = "region",
      y = "amount",
      TitleParams = TitleParams(
        text = "Takings"
      )
    )
  ),
  columns = 1
)
```

![Emphasize values that differ from the previous state - R / data.table](man/figures/readme-14/evolution-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/evolution-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="world"></a>

### World <a href="man/figures/readme-14/world-minimal-python.png"><img src="man/figures/readme-14/world-minimal-python.png" align="right" width="160" alt="World - open full-size rendered example"></a>

A world binds one supplied table to ordinary chart templates and returns a display. Templates must be retained charts, not displays.

<details>
<summary>Explore World - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-world-minimal"></a>Two views, one table</summary>

This call keeps one scenario, so each counter is a single row in a month. The next example keeps both scenarios.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

panel = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
            33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
            15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
            46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
        ],
        'plan': [
            20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
            32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
            16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
            42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
        ],
        'scenario': [
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt',
        ],
    },
)

print(panel)

base = panel.filter(
    pl.col('scenario') == 'base',
)

chart = pe.World(
    base,
    time='month',
    keys='region',
    views=[
        pe.Lines(
            data=base,
            x='region',
            y='amount',
            TitleParams=pe.TitleParams(text='Takings'),
        ),
        pe.Bars(
            data=base,
            x='region',
            y='plan',
            TitleParams=pe.TitleParams(text='Plan'),
        ),
    ],
)
```

![Two views, one table - Python / Polars](man/figures/readme-14/world-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/world-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

panel <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
    "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
    "May", "May", "May", "Jun", "Jun", "Jun"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
    21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
  ),
  plan = c(
    20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
    22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
  ),
  scenario = c(
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
  )
)

print(panel)

base <- panel[scenario == "base"]

chart <- World(
  base,
  time = "month",
  keys = "region",
  views = list(
    Lines(
      data = base,
      x = "region",
      y = "amount",
      TitleParams = TitleParams(text = "Takings")
    ),
    Bars(
      data = base,
      x = "region",
      y = "plan",
      TitleParams = TitleParams(text = "Plan")
    )
  )
)
```

![Two views, one table - R / data.table](man/figures/readme-14/world-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/world-minimal.R)

</details>

</details>

<details>
<summary><a id="example-world-common"></a>Two scenarios</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

panel = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
            33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
            15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
            46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
        ],
        'plan': [
            20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
            32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
            16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
            42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
        ],
        'scenario': [
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
            'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
            'alt', 'alt', 'alt',
        ],
    },
)

print(panel)

chart = pe.World(
    panel,
    time='month',
    keys='region',
    scenario='scenario',
    columns=2,
    views=[
        pe.Lines(
            data=panel,
            x='region',
            y='amount',
            TitleParams=pe.TitleParams(
                text='Takings',
            ),
        ),
        pe.Bars(
            data=panel,
            x='region',
            y='plan',
            TitleParams=pe.TitleParams(
                text='Plan',
            ),
        ),
    ],
)
```

![Two scenarios - Python / Polars](man/figures/readme-14/world-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/world-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

panel <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
    "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
    "May", "May", "May", "Jun", "Jun", "Jun"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
    21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
  ),
  plan = c(
    20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
    22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
  ),
  scenario = c(
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "base", "base", "base", "base", "base", "base", "base", "base", "base",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
    "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
  )
)

print(panel)

chart <- World(
  panel,
  time = "month",
  keys = "region",
  scenario = "scenario",
  columns = 2,
  views = list(
    Lines(
      data = panel,
      x = "region",
      y = "amount",
      TitleParams = TitleParams(
        text = "Takings"
      )
    ),
    Bars(
      data = panel,
      x = "region",
      y = "plan",
      TitleParams = TitleParams(
        text = "Plan"
      )
    )
  )
)
```

![Two scenarios - R / data.table](man/figures/readme-14/world-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/world-common.R)

</details>

</details>

<details>
<summary><a id="example-world-advanced"></a>A guide on a numeric view</summary>

The guide reads the first supplied observation of each state. It does not add a state.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

guide_frame = pl.DataFrame(
    {
        't': [1, 2, 3],
        'id': ['a', 'a', 'a'],
        'x': [0.0, 1.0, 2.0],
        'y': [3.0, 5.0, 4.0],
        'heading': ['Open', 'Next', 'Later'],
        'note': ['Start', 'Middle', 'Close'],
        'xmin': [0.0, 0.0, 0.0],
        'xmax': [3.0, 3.0, 3.0],
        'ymin': [0.0, 0.0, 0.0],
        'ymax': [8.0, 8.0, 8.0],
        'px': [0.0, 1.0, 2.0],
        'py': [3.0, 5.0, 4.0],
        'plabel': ['A', 'A', 'A'],
    },
)

print(guide_frame)

chart = pe.World(
    guide_frame,
    time='t',
    keys='id',
    GuideParams=pe.GuideParams(
        heading='heading',
        text='note',
        xlim=['xmin', 'xmax'],
        ylim=['ymin', 'ymax'],
        point=['px', 'py', 'plabel'],
    ),
    views=[
        pe.Points(
            data=guide_frame,
            x='x',
            y='y',
            TitleParams=pe.TitleParams(
                text='Position',
            ),
        ),
    ],
    columns=1,
)
```

![A guide on a numeric view - Python / Polars](man/figures/readme-14/world-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/world-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

guide_frame <- data.table(
  t = c(1, 2, 3),
  id = c("a", "a", "a"),
  x = c(0, 1, 2),
  y = c(3, 5, 4),
  heading = c("Open", "Next", "Later"),
  note = c("Start", "Middle", "Close"),
  xmin = c(0, 0, 0),
  xmax = c(3, 3, 3),
  ymin = c(0, 0, 0),
  ymax = c(8, 8, 8),
  px = c(0, 1, 2),
  py = c(3, 5, 4),
  plabel = c("A", "A", "A")
)

print(guide_frame)

chart <- World(
  guide_frame,
  time = "t",
  keys = "id",
  GuideParams = GuideParams(
    heading = "heading",
    text = "note",
    xlim = c("xmin", "xmax"),
    ylim = c("ymin", "ymax"),
    point = c("px", "py", "plabel")
  ),
  views = list(
    Points(
      data = guide_frame,
      x = "x",
      y = "y",
      TitleParams = TitleParams(
        text = "Position"
      )
    )
  ),
  columns = 1
)
```

![A guide on a numeric view - R / data.table](man/figures/readme-14/world-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/world-advanced.R)

</details>

</details>

</details>
<br clear="all">

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations)

## Relationships and hierarchies

<a id="relationships"></a>

Networks, chords, Sankey flows, trees, treemaps, sunbursts, and process scenes. Parents, endpoints, and values come from the tables.

[Network and Sankey](#network) / [Chord](#chord) / [Treemap and sunburst](#hierarchy) / [Tree](#tree) / [Scene](#scene)

<a id="network"></a>

### Network and Sankey <a href="man/figures/readme-14/network-minimal-python.png"><img src="man/figures/readme-14/network-minimal-python.png" align="right" width="160" alt="Network and Sankey - open full-size rendered example"></a>

Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.

<details>
<summary>Explore Network and Sankey - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-network-minimal"></a>Supplied routes</summary>

The node id is the structural identity. source and target on a link must be those ids. value is the supplied crate count on that route.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Network(
    nodes,
    links,
    TitleParams=pe.TitleParams(text='Cafe routes'),
)
```

![Supplied routes - Python / Polars](man/figures/readme-14/network-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/network-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Network(
  nodes,
  links,
  TitleParams = TitleParams(text = "Cafe routes")
)
```

![Supplied routes - R / data.table](man/figures/readme-14/network-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/network-minimal.R)

</details>

</details>

<details>
<summary><a id="example-network-common"></a>Weights on a circle</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Network(
    nodes,
    links,
    value='value',
    layout='circular',
    TitleParams=pe.TitleParams(
        text='Links',
    ),
)
```

![Weights on a circle - Python / Polars](man/figures/readme-14/network-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/network-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Network(
  nodes,
  links,
  value = "value",
  layout = "circular",
  TitleParams = TitleParams(
    text = "Links"
  )
)
```

![Weights on a circle - R / data.table](man/figures/readme-14/network-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/network-common.R)

</details>

</details>

<details>
<summary><a id="example-sankey-advanced"></a>Sankey</summary>

source, target, and value are the supplied flow. Dock sends 12 to Storage. Storage sends 8, 6, and 3 onward, which is 17. The chart draws each link and does not balance the node.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(links)

chart = pe.Sankey(
    data=links,
    source='source',
    target='target',
    value='value',
    TitleParams=pe.TitleParams(
        text='Crate flow',
    ),
)
```

![Sankey - Python / Polars](man/figures/readme-14/sankey-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/sankey-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(links)

chart <- Sankey(
  data = links,
  source = "source",
  target = "target",
  value = "value",
  TitleParams = TitleParams(
    text = "Crate flow"
  )
)
```

![Sankey - R / data.table](man/figures/readme-14/sankey-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/sankey-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="chord"></a>

### Chord <a href="man/figures/readme-14/chord-minimal-python.png"><img src="man/figures/readme-14/chord-minimal-python.png" align="right" width="160" alt="Chord - open full-size rendered example"></a>

Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total.

<details>
<summary>Explore Chord - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-chord-minimal"></a>Supplied exchanges</summary>

Each ribbon is one supplied link value. The chart does not add those values into a node total. Every endpoint has to be a node id. A negative mass is refused.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Chord(
    nodes,
    links,
    TitleParams=pe.TitleParams(text='Route mass'),
)
```

![Supplied exchanges - Python / Polars](man/figures/readme-14/chord-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/chord-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Chord(
  nodes,
  links,
  TitleParams = TitleParams(text = "Route mass")
)
```

![Supplied exchanges - R / data.table](man/figures/readme-14/chord-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/chord-minimal.R)

</details>

</details>

<details>
<summary><a id="example-chord-common"></a>Two masses between the same desks</summary>

The replacement Chord uses the supplied relationship table id column. Rename edge to id explicitly; all repeated endpoint pairs and their masses remain separate.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

chord_nodes = pl.DataFrame(
    {
        'id': ['Harbor', 'Market', 'Garden'],
        'label': ['Harbor', 'Market', 'Garden'],
    },
)

chord_edges = pl.DataFrame(
    {
        'edge': ['hm-a', 'hm-b', 'mg', 'gh'],
        'source': ['Harbor', 'Harbor', 'Market', 'Garden'],
        'target': ['Market', 'Market', 'Garden', 'Harbor'],
        'value': [12.0, 4.0, 9.0, 7.0],
    },
)

print(chord_nodes)

print(chord_edges)

chart = pe.Chord(
    chord_nodes,
    chord_edges.rename(
        {'edge': 'id'},
    ),
    TitleParams=pe.TitleParams(
        text='Exchanges',
    ),
)
```

![Two masses between the same desks - Python / Polars](man/figures/readme-14/chord-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/chord-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

chord_nodes <- data.table(
  id = c("Harbor", "Market", "Garden"),
  label = c("Harbor", "Market", "Garden")
)

chord_edges <- data.table(
  edge = c("hm-a", "hm-b", "mg", "gh"),
  source = c("Harbor", "Harbor", "Market", "Garden"),
  target = c("Market", "Market", "Garden", "Harbor"),
  value = c(12, 4, 9, 7)
)

print(chord_nodes)

print(chord_edges)

chart <- Chord(
  chord_nodes,
  setnames(
    copy(
      chord_edges
    ),
    "edge",
    "id"
  ),
  TitleParams = TitleParams(
    text = "Exchanges"
  )
)
```

![Two masses between the same desks - R / data.table](man/figures/readme-14/chord-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/chord-common.R)

</details>

</details>

<details>
<summary><a id="example-chord-advanced"></a>An explicit theme</summary>

Both examples select Editorial with theme="editorial". The supplied nodes and links define this chord; compose separately constructed charts with Display for multiple views.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Chord(
    nodes,
    links,
    TitleParams=pe.TitleParams(
        text='Exchanges',
    ),
    theme='editorial',
)
```

![An explicit theme - Python / Polars](man/figures/readme-14/chord-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/chord-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Chord(
  nodes,
  links,
  TitleParams = TitleParams(
    text = "Exchanges"
  ),
  theme = "editorial"
)
```

![An explicit theme - R / data.table](man/figures/readme-14/chord-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/chord-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="hierarchy"></a>

### Treemap and sunburst <a href="man/figures/readme-14/treemap-minimal-python.png"><img src="man/figures/readme-14/treemap-minimal-python.png" align="right" width="160" alt="Treemap and sunburst - open full-size rendered example"></a>

id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents.

<details>
<summary>Explore Treemap and sunburst - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-treemap-minimal"></a>Treemap</summary>

Menu is 240. Drinks and Food are 90 and 80. Those children sum to 170, which is below the parent, and the chart still draws 240. Espresso and Tea are 40 and 28 under Drinks. Pastry and Lunch are 32 and 36 under Food.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tree = pl.DataFrame(
    {
        'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
        'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
        'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
    },
)

print(tree)

chart = pe.Treemap(
    data=tree,
    roots=['root'],
    label='label',
    TitleParams=pe.TitleParams(text='Shelf area'),
)
```

![Treemap - Python / Polars](man/figures/readme-14/treemap-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/treemap-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tree <- data.table(
  id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
  value = c(240, 90, 80, 40, 28, 32, 36),
  label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
)

print(tree)

chart <- Treemap(
  data = tree,
  roots = c("root"),
  label = "label",
  TitleParams = TitleParams(text = "Shelf area")
)
```

![Treemap - R / data.table](man/figures/readme-14/treemap-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/treemap-minimal.R)

</details>

</details>

<details>
<summary><a id="example-sunburst-common"></a>Sunburst</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tree = pl.DataFrame(
    {
        'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
        'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
        'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
    },
)

print(tree)

chart = pe.Sunburst(
    data=tree,
    roots=['root'],
    label='label',
    TitleParams=pe.TitleParams(
        text='Rings',
    ),
)
```

![Sunburst - Python / Polars](man/figures/readme-14/sunburst-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/sunburst-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tree <- data.table(
  id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
  value = c(240, 90, 80, 40, 28, 32, 36),
  label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
)

print(tree)

chart <- Sunburst(
  data = tree,
  roots = c("root"),
  label = "label",
  TitleParams = TitleParams(
    text = "Rings"
  )
)
```

![Sunburst - R / data.table](man/figures/readme-14/sunburst-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/sunburst-common.R)

</details>

</details>

<details>
<summary><a id="example-treemap-advanced"></a>Treemap with a native tooltip</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tree = pl.DataFrame(
    {
        'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
        'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
        'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
    },
)

print(tree)

chart = pe.Treemap(
    data=tree,
    roots=['root'],
    label='label',
    TitleParams=pe.TitleParams(
        text='Tree',
    ),
    TooltipParams=pe.TooltipParams(
        formatter='{b}: {c}',
    ),
)
```

![Treemap with a native tooltip - Python / Polars](man/figures/readme-14/treemap-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/treemap-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tree <- data.table(
  id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
  value = c(240, 90, 80, 40, 28, 32, 36),
  label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
)

print(tree)

chart <- Treemap(
  data = tree,
  roots = c("root"),
  label = "label",
  TitleParams = TitleParams(
    text = "Tree"
  ),
  TooltipParams = TooltipParams(
    formatter = "{b}: {c}"
  )
)
```

![Treemap with a native tooltip - R / data.table](man/figures/readme-14/treemap-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/treemap-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="tree"></a>

### Tree <a href="man/figures/readme-14/tree-minimal-python.png"><img src="man/figures/readme-14/tree-minimal-python.png" align="right" width="160" alt="Tree - open full-size rendered example"></a>

id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial.

<details>
<summary>Explore Tree - 3 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-tree-minimal"></a>Parent links</summary>

Owner is 1. The espresso bar is 4 and the lunch line is 5. Those annotations are not added into the owner. A cycle or a parent that is not in the table is refused.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

org = pl.DataFrame(
    {
        'id': [
            'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
            'lunch',
        ],
        'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
        'label': [
            'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
            'Tea station', 'Pastry bench', 'Lunch line',
        ],
        'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
    },
)

print(org)

chart = pe.Tree(
    data=org,
    id='id',
    parent='parent',
    label='label',
    value='value',
    TitleParams=pe.TitleParams(text='Cafe roles'),
)
```

![Parent links - Python / Polars](man/figures/readme-14/tree-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/tree-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

org <- data.table(
  id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
  label = c(
    "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
    "Pastry bench", "Lunch line"
  ),
  value = c(1, 1, 1, 4, 2, 3, 5)
)

print(org)

chart <- Tree(
  data = org,
  id = "id",
  parent = "parent",
  label = "label",
  value = "value",
  TitleParams = TitleParams(text = "Cafe roles")
)
```

![Parent links - R / data.table](man/figures/readme-14/tree-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/tree-minimal.R)

</details>

</details>

<details>
<summary><a id="example-tree-common"></a>Top to bottom</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

org = pl.DataFrame(
    {
        'id': [
            'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
            'lunch',
        ],
        'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
        'label': [
            'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
            'Tea station', 'Pastry bench', 'Lunch line',
        ],
        'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
    },
)

print(org)

chart = pe.Tree(
    data=org,
    id='id',
    parent='parent',
    label='label',
    value='value',
    TitleParams=pe.TitleParams(
        text='Cafe roles',
    ),
    SeriesParams=pe.SeriesParams(orient='TB'),
)
```

![Top to bottom - Python / Polars](man/figures/readme-14/tree-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/tree-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

org <- data.table(
  id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
  label = c(
    "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
    "Pastry bench", "Lunch line"
  ),
  value = c(1, 1, 1, 4, 2, 3, 5)
)

print(org)

chart <- Tree(
  data = org,
  id = "id",
  parent = "parent",
  label = "label",
  value = "value",
  TitleParams = TitleParams(
    text = "Cafe roles"
  ),
  SeriesParams = SeriesParams(orient = "TB")
)
```

![Top to bottom - R / data.table](man/figures/readme-14/tree-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/tree-common.R)

</details>

</details>

<details>
<summary><a id="example-tree-advanced"></a>Radial layout</summary>

Python demonstrates radial native layout. The current R admission guard refuses changing radial geometry; the R example retains the supplied rectangular hierarchy with the same theme. This is a declared host limitation.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

org = pl.DataFrame(
    {
        'id': [
            'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
            'lunch',
        ],
        'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
        'label': [
            'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
            'Tea station', 'Pastry bench', 'Lunch line',
        ],
        'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
    },
)

print(org)

chart = pe.Tree(
    data=org,
    id='id',
    parent='parent',
    label='label',
    value='value',
    TitleParams=pe.TitleParams(
        text='Cafe roles',
    ),
    theme='editorial',
    SeriesParams=pe.SeriesParams(layout='radial'),
)
```

![Radial layout - Python / Polars](man/figures/readme-14/tree-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/tree-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

org <- data.table(
  id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
  label = c(
    "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
    "Pastry bench", "Lunch line"
  ),
  value = c(1, 1, 1, 4, 2, 3, 5)
)

print(org)

chart <- Tree(
  data = org,
  id = "id",
  parent = "parent",
  label = "label",
  value = "value",
  TitleParams = TitleParams(
    text = "Cafe roles"
  ),
  theme = "editorial"
)
```

![Radial layout - R / data.table](man/figures/readme-14/tree-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/tree-advanced.R)

</details>

</details>

</details>
<br clear="all">

<a id="scene"></a>

### Scene <a href="man/figures/readme-14/scene-minimal-python.png"><img src="man/figures/readme-14/scene-minimal-python.png" align="right" width="160" alt="Scene - open full-size rendered example"></a>

A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.

<details>
<summary>Explore Scene - 4 examples, from minimal to advanced</summary>

<details>
<summary><a id="example-scene-minimal"></a>Layered ranks</summary>

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Scene(
    nodes,
    links,
    layout='layered',
    TitleParams=pe.TitleParams(text='Scene'),
)
```

![Layered ranks - Python / Polars](man/figures/readme-14/scene-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/scene-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Scene(
  nodes,
  links,
  layout = "layered",
  TitleParams = TitleParams(text = "Scene")
)
```

![Layered ranks - R / data.table](man/figures/readme-14/scene-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/scene-minimal.R)

</details>

</details>

<details>
<summary><a id="example-scene-common"></a>Circular layout</summary>

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Scene(
    nodes,
    links,
    layout='circular',
    TitleParams=pe.TitleParams(
        text='Scene',
    ),
)
```

![Circular layout - Python / Polars](man/figures/readme-14/scene-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/scene-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Scene(
  nodes,
  links,
  layout = "circular",
  TitleParams = TitleParams(
    text = "Scene"
  )
)
```

![Circular layout - R / data.table](man/figures/readme-14/scene-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/scene-common.R)

</details>

</details>

<details>
<summary><a id="example-scene-force"></a>Force layout</summary>

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Scene(
    nodes,
    links,
    layout='force',
    TitleParams=pe.TitleParams(
        text='Scene',
    ),
)
```

![Force layout - Python / Polars](man/figures/readme-14/scene-force-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/scene-force.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Scene(
  nodes,
  links,
  layout = "force",
  TitleParams = TitleParams(
    text = "Scene"
  )
)
```

![Force layout - R / data.table](man/figures/readme-14/scene-force-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/scene-force.R)

</details>

</details>

<details>
<summary><a id="example-scene-supplied"></a>Supplied coordinates</summary>

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

scene_nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
        'x': [0.0, 1.0, 2.0, 2.0, 3.0, 4.0, 4.0],
        'y': [0.0, 0.0, 1.0, -1.0, 1.0, -1.0, 0.0],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(scene_nodes)

print(links)

chart = pe.Scene(
    scene_nodes,
    links,
    layout='supplied',
    TitleParams=pe.TitleParams(
        text='Scene',
    ),
)
```

![Supplied coordinates - Python / Polars](man/figures/readme-14/scene-supplied-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/scene-supplied.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

scene_nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"),
  x = c(0, 1, 2, 2, 3, 4, 4),
  y = c(0, 0, 1, -1, 1, -1, 0)
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(scene_nodes)

print(links)

chart <- Scene(
  scene_nodes,
  links,
  layout = "supplied",
  TitleParams = TitleParams(
    text = "Scene"
  )
)
```

![Supplied coordinates - R / data.table](man/figures/readme-14/scene-supplied-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/scene-supplied.R)

</details>

</details>

</details>
<br clear="all">

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations)

## Display types

<a id="composition"></a>

Display types place charts. They are separate from chart types. Inside a constructor, `DisplayParams` accepts `type`, `columns`, `layout`, `widths`, `breakpoints`, `ids`, `gap`, `min_column`, `row_height`, `aspects`, `height`, and `label`. `type` is single, grid, tabs, or sections. Spatial fields require grid. `label` requires tabs.

Standalone `Display` accepts `columns`, `layout`, `widths`, `breakpoints`, `ids`, `gap`, `min_column`, `row_height`, `aspects`, `theme`, `height`, `width`, `kind`, and `titles`. `kind` is board, tabs, or sections. On a board, `titles` draws one panel header per chart, using the same header as a grouped grid. That header does not replace `TitleParams`. Supplying both shows both. Tabs and sections use `titles` as the tab or section label. Layout strings, widths, breakpoints, and aspects belong to a board. [Typed display settings](docs-site/source/docs/DISPLAY-PARAMS.md).

| Placement | What you see |
| --- | --- |
| <a href="#example-lines-grouped-minimal"><img src="man/figures/readme-14/lines-grouped-minimal-python.png" width="360" alt="Grouped series on one chart"></a> | **[Single](#example-lines-grouped-minimal)**<br>`group` draws one series per level on one chart. Omitting DisplayParams keeps type single. |
| <a href="#example-lines-facet-minimal"><img src="man/figures/readme-14/lines-facet-minimal-python.png" width="360" alt="One chart per group"></a> | **[Grid](#example-lines-facet-minimal)**<br>`DisplayParams(type="grid")` builds one independent chart per group level. |
| <a href="#example-lines-facet-common"><img src="man/figures/readme-14/lines-facet-common-python.png" width="360" alt="Three columns of charts"></a> | **[Columns](#example-lines-facet-common)**<br>`columns` sets the grid width. This grid uses three columns. |
| <a href="#example-lines-display-tabs"><img src="man/figures/readme-14/lines-display-tabs-python.png" width="360" alt="Grouped charts in tabs"></a> | **[Tabs](#example-lines-display-tabs)**<br>`type="tabs"` gives each level its own chart, zoom, and legend. `label` names the tab strip. |
| <a href="#example-lines-display-sections"><img src="man/figures/readme-14/lines-display-sections-python.png" width="360" alt="Grouped charts in sections"></a> | **[Sections](#example-lines-display-sections)**<br>`type="sections"` stacks one chart per level under its own heading. |
| <a href="#example-lines-display-layout"><img src="man/figures/readme-14/lines-display-layout-python.png" width="360" alt="Asymmetric responsive grid"></a> | **[Bento](#example-lines-display-layout)**<br>`layout` names cells, `widths` sets their weights, and `breakpoints` restacks them under a max width. |
| <a href="#example-display-minimal"><img src="man/figures/readme-14/display-minimal-python.png" width="360" alt="Two finished charts side by side"></a> | **[Board](#example-display-minimal)**<br>`Display` places charts you already built. `kind` defaults to board. `columns` sets the grid. `titles` are panel headers above the charts. |
| <a href="#example-display-common"><img src="man/figures/readme-14/display-common-python.png" width="360" alt="Named two-row layout"></a> | **[Named layout](#example-display-common)**<br>A layout row such as main main side spans named charts. `widths` weights the columns. `titles` adds a panel header without replacing TitleParams. |
| <a href="#example-display-relayout"><img src="man/figures/readme-14/display-relayout-python.png" width="360" alt="The same board stacked"></a> | **[Relayout](#example-display-relayout)**<br>`Update` replaces the retained layout. Clearing widths drops the previous column weights. |
| <a href="#example-tabs-advanced"><img src="man/figures/readme-14/tabs-advanced-python.png" width="360" alt="Tabs of finished charts"></a> | **[Composed tabs](#example-tabs-advanced)**<br>`Display(..., kind="tabs")` puts finished charts in tabs. `kind="sections"` does the same with headings. Grid fields belong on a nested board. |

The programs for the grid, the column count, constructor tabs, constructor sections, and a two-chart board follow. Bento layout, named boards, relayout, and composed tabs are in [Advanced composition](#advanced-composition). The single-chart group program remains with [Lines](#lines).

<details>
<summary><a id="example-lines-facet-minimal"></a>One chart per counter</summary>

group names the column. DisplayParams=DisplayParams(type="grid") builds one independent chart per observed level. It does not aggregate. The container identifies each group outside the plot; authored titles and subtitles remain separate.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
    ),
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```

![One chart per counter - Python / Polars](man/figures/readme-14/lines-facet-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-facet-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid"
  ),
  TitleParams = TitleParams(text = "Counter takings")
)
```

![One chart per counter - R / data.table](man/figures/readme-14/lines-facet-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-facet-minimal.R)

</details>

</details>

<details>
<summary><a id="example-lines-facet-common"></a>Three columns of independent charts</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=3,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    AxisParams=pe.AxisParams(axis='y', name='Takings'),
)
```

![Three columns of independent charts - Python / Polars](man/figures/readme-14/lines-facet-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-facet-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 3
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  AxisParams = AxisParams(axis = "y", name = "Takings")
)
```

![Three columns of independent charts - R / data.table](man/figures/readme-14/lines-facet-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-facet-common.R)

</details>

</details>

<details>
<summary><a id="example-lines-display-tabs"></a>Independent charts in tabs</summary>

Each tab is its own chart, with its own zoom, legend, and toolbox.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='tabs',
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)
```

![Independent charts in tabs - Python / Polars](man/figures/readme-14/lines-display-tabs-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-display-tabs.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "tabs"
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)
```

![Independent charts in tabs - R / data.table](man/figures/readme-14/lines-display-tabs-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-display-tabs.R)

</details>

</details>

<details>
<summary><a id="example-lines-display-sections"></a>Independent charts in sections</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='sections',
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)
```

![Independent charts in sections - Python / Polars](man/figures/readme-14/lines-display-sections-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-display-sections.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "sections"
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)
```

![Independent charts in sections - R / data.table](man/figures/readme-14/lines-display-sections-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-display-sections.R)

</details>

</details>

<details>
<summary><a id="example-display-minimal"></a>Two charts</summary>

titles are the panel headers. These charts omit TitleParams. A chart with no TitleParams still keeps its role-derived title inside the plot.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Display(
    [
        pe.Lines(
            data=sales,
            x='month',
            y='amount',
        ),
        pe.Bars(
            data=sales,
            x='month',
            y='plan',
        ),
    ],
    columns=2,
    titles=['Takings', 'Plan'],
)
```

![Two charts - Python / Polars](man/figures/readme-14/display-minimal-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/display-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Display(
  list(
    Lines(data = sales, x = "month", y = "amount"),
    Bars(data = sales, x = "month", y = "plan")
  ),
  columns = 2,
  titles = c("Takings", "Plan")
)
```

![Two charts - R / data.table](man/figures/readme-14/display-minimal-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/display-minimal.R)

</details>

</details>


### Container sizing

Omit `width` and `height` and the chart fills the element around it. A standalone page draws a box you can drag. The right edge changes width, the bottom edge changes height, and the corner changes both. The same chart instance keeps its data, zoom, and selection. An explicit width or height is only the initial size.

A Display board keeps its grid and adds column and row dividers. A column drag keeps the two tracks and writes their weights. A row drag changes that row. Nested boards resize on their own. Tabs and sections resize the open panel, not the tab label. Panel headers stay above the chart title.

When another application owns the box, including an iframe or `data-vi-sizing="host"`, the chart fills that box and does not add a handle. `data-vi-resize="off"` hides handles. The standalone box stays at least 160 by 120. A board track stays at least 100. At 560 pixels or narrower the board stacks and the vertical dividers hide. An aspect panel keeps its ratio. A one-column board follows the container. A spanning cell changes width when a divider on its outer edge moves.

Save does not read the browser. Python `chart.capture_size(record)` and R `CaptureSize(chart, record)` store the box, then Save and Open restore it.

<img src="man/figures/sizing/standalone.png" width="640" alt="Standalone chart enlarged by dragging its box">

<img src="man/figures/sizing/grid.png" width="640" alt="Display grid after dragging a column divider">

<img src="man/figures/sizing/nested.png" width="640" alt="Nested Display after dragging the inner divider">

<img src="man/figures/sizing/heatmap.png" width="640" alt="100 by 100 heatmap after enlarging its box">

<pre><code>import plotengine as pe
import polars as pl

sales = pl.DataFrame({"month": ["Jan", "Feb", "Mar"], "amount": [42.0, 39.0, 48.0]})
chart = pe.Lines(sales, x="month", y="amount", TitleParams=pe.TitleParams(text="Monthly takings"))
record = {"version": 1, "hosts": [{"id": "host-0", "width": 640, "height": 280}], "boards": []}
kept = chart.capture_size(record)
pe.Save(kept, "sized.viz")

left = pe.Lines(sales, x="month", y="amount", TitleParams=pe.TitleParams(text="Monthly takings"))
right = pe.Bars(sales, x="month", y="amount", TitleParams=pe.TitleParams(text="Monthly plan"))
board = pe.Display([left, right], columns=2, titles=["Counter", "Target"])
inner = pe.Display([left, right], columns=2, titles=["Inner line", "Inner bars"])
nested = pe.Display([inner, left], columns=1, titles=["Board", "Line"])
cells = pl.DataFrame({
    "x": [f"C{x:02d}" for y in range(100) for x in range(100)],
    "y": [f"R{y:02d}" for y in range(100) for x in range(100)],
    "value": [float(y * 100 + x) for y in range(100) for x in range(100)],
})
heat = pe.Heatmap(cells, x="x", y="y", value="value")
</code></pre>

<pre><code>library(PlotEngine)
sales &lt;- data.frame(month = c("Jan", "Feb", "Mar"), amount = c(42, 39, 48))
chart &lt;- Lines(sales, x = "month", y = "amount", TitleParams = TitleParams(text = "Monthly takings"))
record &lt;- list(version = 1, hosts = list(list(id = "host-0", width = 640, height = 280)), boards = list())
kept &lt;- CaptureSize(chart, record)
Save(kept, "sized.rds")
left &lt;- Lines(sales, x = "month", y = "amount", TitleParams = TitleParams(text = "Monthly takings"))
right &lt;- Bars(sales, x = "month", y = "amount", TitleParams = TitleParams(text = "Monthly plan"))
board &lt;- Display(list(left, right), columns = 2, titles = c("Counter", "Target"))
inner &lt;- Display(list(left, right), columns = 2, titles = c("Inner line", "Inner bars"))
nested &lt;- Display(list(inner, left), columns = 1, titles = c("Board", "Line"))
cells &lt;- expand.grid(x = sprintf("C%02d", 0:99), y = sprintf("R%02d", 0:99), KEEP.OUT.ATTRS = FALSE)
cells$value &lt;- seq_len(nrow(cells))
heat &lt;- Heatmap(cells, x = "x", y = "y", value = "value")
</code></pre>

## Customization

<a id="advanced"></a>

Titles, axes, legends, tooltips, zoom, colors, and annotations are typed parameters. Pass `TitleParams=TitleParams(...)`, not a loose collection. Omission keeps the current value. Explicit None or NULL clears. `Update` changes the chart you already hold. Signature discovery is the next section. Saving, zooming, and export are in [Interaction and lifecycle](#interaction-and-lifecycle).

The same counter ledger, with more control each time.

<details>
<summary><a id="example-api-level-customize"></a>Retained labels, legend, zoom, and theme</summary>

Update and Update edit the retained chart. The series are not rebuilt from the table.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)

chart = pe.Update(
    chart,
    theme='editorial',
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)
```

![Retained labels, legend, zoom, and theme - Python / Polars](man/figures/readme-14/api-level-customize-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/api-level-customize.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)

chart <- Update(
  chart,
  theme = "editorial",
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  ),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
)
```

![Retained labels, legend, zoom, and theme - R / data.table](man/figures/readme-14/api-level-customize-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/api-level-customize.R)

</details>

</details>

<details>
<summary><a id="example-api-level-spec"></a>The same chart with typed native configuration</summary>

NativeChart builds the line directly from SeriesParams, AxisParams, and TitleParams configuration. The examples supply the category labels and amounts from the same table, then use Update with AxisParams=AxisParams(axis="y", name="Takings") to name the vertical axis. Nocturne is the default; no separate specification renderer or registry argument is needed.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
        pe.SeriesParams(
            type='line',
            data=sales['amount'].to_list(),
        ),
    )),
    XAxisParams=pe.XAxisParams(type='category', data=sales['month'].to_list()),
    YAxisParams=pe.YAxisParams(type='value'),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)

chart = pe.Update(
    chart,
    AxisParams=pe.AxisParams(axis='y', name='Takings'),
)
```

![The same chart with typed native configuration - Python / Polars](man/figures/readme-14/api-level-spec-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/api-level-spec.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- NativeChart(
  SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(
    SeriesParams(
      type = "line",
      data = sales[["amount"]]
    )
  )),
  XAxisParams = XAxisParams(type = "category", data = sales[["month"]]),
  YAxisParams = YAxisParams(type = "value"),
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)

chart <- Update(
  chart,
  AxisParams = AxisParams(axis = "y", name = "Takings")
)
```

![The same chart with typed native configuration - R / data.table](man/figures/readme-14/api-level-spec-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/api-level-spec.R)

</details>

</details>

<details>
<summary><a id="example-api-level-native"></a>Native legend gap, then a retained legend move</summary>

legend.itemGap and tooltip.confine are ECharts fields. The legend move afterwards does not rebuild the line.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    LegendParams=pe.LegendParams(
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        confine=True,
    ),
)

chart = pe.Update(
    chart,
    LegendParams=pe.LegendParams(
        show=True,
        left='center',
        top=None,
        bottom=8,
        orient='horizontal',
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
    AxisParams=pe.AxisParams(axis='y', name='Takings'),
)
```

![Native legend gap, then a retained legend move - Python / Polars](man/figures/readme-14/api-level-native-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/api-level-native.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  LegendParams = LegendParams(
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    confine = TRUE
  )
)

chart <- Update(
  chart,
  LegendParams = LegendParams(
    show = TRUE,
    left = "center",
    top = NULL,
    bottom = 8,
    orient = "horizontal"
  ),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  ),
  AxisParams = AxisParams(axis = "y", name = "Takings")
)
```

![Native legend gap, then a retained legend move - R / data.table](man/figures/readme-14/api-level-native-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/api-level-native.R)

</details>

</details>

<details>
<summary><a id="example-parameters"></a>Read a parameter, then keep an unknown native property</summary>

Python inspect.signature and R formals show the installed Lines and TitleParams parameters. The examples construct a typed title and use PlotOption to inspect the resulting native option without modifying the chart.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

import inspect

print(inspect.signature(pe.Lines))

print(inspect.signature(pe.TitleParams))

chart = pe.Lines(
    sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)

option = pe.PlotOption(
    chart,
)
```

[Complete executable Python / Polars](inst/examples/plotengine/readme/parameters.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

print(formals(Lines))

print(formals(TitleParams))

chart <- Lines(
  sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)

option <- PlotOption(
  chart
)
```

[Complete executable R / data.table](inst/examples/plotengine/readme/parameters.R)

</details>

</details>

## Parameter discovery


<details>
<summary>Inspect signatures and configure one series or dozens</summary>


Use ordinary IDE completion and explicit installed signatures: `inspect.signature(pe.Lines)`, `inspect.signature(pe.TitleParams)`, R `formals(Lines)` and `formals(TitleParams)`. Constructor help describes native applicability. The retired natural-language catalog and permissive unknown-field probe are not exported by PlotEngine. Their original demonstration is explicitly replaced with signature/export inspection.

[Typed parameter/native-path inventory](docs-site/source/docs/NATIVE-NAME-CONFIGURATION.md) / [Full API guide](docs-site/source/API.md). The naming inventory is a source/signature check, not proof of every native option combination.

### Configure one series or dozens

<details>
<summary>Single-series customization</summary>

<details>
<summary>Python - complete vectorized configuration</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Revenue',
        LineStyleParams=pe.LineStyleParams(
            width=4,
        ),
    ),
)

print(pe.PlotOption(chart))
```


</details>

<details>
<summary>R - complete vectorized configuration</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Revenue",
    LineStyleParams = LineStyleParams(
      width = 4
    )
  )
)

print(PlotOption(chart))
```


</details>

</details>

<details>
<summary>Scalar broadcast</summary>

<details>
<summary>Python - complete vectorized configuration</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target=['Revenue', 'Costs', 'Profit'],
        LineStyleParams=pe.LineStyleParams(
            width=3,
        ),
    ),
)

print(pe.PlotOption(chart))
```


</details>

<details>
<summary>R - complete vectorized configuration</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = c("Revenue", "Costs", "Profit"),
    LineStyleParams = LineStyleParams(
      width = 3
    )
  )
)

print(PlotOption(chart))
```


</details>

</details>

<details>
<summary>Complete positional settings with mixed property modes</summary>

<details>
<summary>Python - complete vectorized configuration</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target=['Revenue', 'Costs', 'Profit'],
        LineStyleParams=pe.LineStyleParams(
            width=[4, 2, 3],
            type={'Costs': 'dashed'},
            opacity=0.8,
        ),
    ),
)

print(pe.PlotOption(chart))
```


</details>

<details>
<summary>R - complete vectorized configuration</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = c("Revenue", "Costs", "Profit"),
    LineStyleParams = LineStyleParams(
      width = c(4, 2, 3),
      type = c(Costs = "dashed"),
      opacity = 0.8
    )
  )
)

print(PlotOption(chart))
```


</details>

</details>

<details>
<summary>Selective named settings</summary>

<details>
<summary>Python - complete vectorized configuration</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target=['Revenue', 'Costs', 'Profit'],
        LineStyleParams=pe.LineStyleParams(
            width={'Costs': 2},
            type={'Revenue': 'solid', 'Profit': 'dashed'},
        ),
    ),
)

print(pe.PlotOption(chart))
```


</details>

<details>
<summary>R - complete vectorized configuration</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = c("Revenue", "Costs", "Profit"),
    LineStyleParams = LineStyleParams(
      width = c(Costs = 2),
      type = c(Revenue = "solid", Profit = "dashed")
    )
  )
)

print(PlotOption(chart))
```


</details>

</details>

<details>
<summary>Successive Updates retain earlier properties</summary>

<details>
<summary>Python - complete vectorized configuration</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Revenue',
        LineStyleParams=pe.LineStyleParams(
            width=4,
        ),
    ),
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Costs',
        LineStyleParams=pe.LineStyleParams(
            width=2,
        ),
    ),
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Costs',
        LineStyleParams=pe.LineStyleParams(
            type='dashed',
        ),
    ),
)

print(pe.PlotOption(chart))
```


</details>

<details>
<summary>R - complete vectorized configuration</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Revenue",
    LineStyleParams = LineStyleParams(
      width = 4
    )
  )
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Costs",
    LineStyleParams = LineStyleParams(
      width = 2
    )
  )
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Costs",
    LineStyleParams = LineStyleParams(
      type = "dashed"
    )
  )
)

print(PlotOption(chart))
```


</details>

</details>

<details>
<summary>Named settings, save, reopen and continue</summary>

<details>
<summary>Python - complete vectorized configuration</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100, 125, 140],
        'Costs': [65, 70, 80],
        'Profit': [35, 55, 60],
    },
)

print(data)

chart = pe.Lines(
    data=data,
    x='Month',
    y=['Revenue', 'Costs', 'Profit'],
)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target=['Revenue', 'Costs', 'Profit'],
        LineStyleParams=pe.LineStyleParams(
            width={'Costs': 2},
            type={'Revenue': 'solid', 'Profit': 'dashed'},
        ),
    ),
)

with TemporaryDirectory() as directory:
    path = Path(directory) / 'revenue.json'
    pe.Save(chart=chart, path=path)
    chart = pe.Open(path=path)

chart = pe.Update(
    chart,
    SeriesParams=pe.SeriesParams(
        target='Costs',
        LineStyleParams=pe.LineStyleParams(
            opacity=0.7,
        ),
    ),
)

print(pe.PlotOption(chart))
```


</details>

<details>
<summary>R - complete vectorized configuration</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)

print(data)

chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = c("Revenue", "Costs", "Profit"),
    LineStyleParams = LineStyleParams(
      width = c(Costs = 2),
      type = c(Revenue = "solid", Profit = "dashed")
    )
  )
)

path <- tempfile(
  fileext = ".rds"
)

Save(
  chart = chart,
  path = path
)

chart <- Open(
  path = path
)

chart <- Update(
  chart,
  SeriesParams = SeriesParams(
    target = "Costs",
    LineStyleParams = LineStyleParams(
      opacity = 0.7
    )
  )
)

print(PlotOption(chart))
```


</details>

</details>

</details>

## Themes


All 32 themes use the same supplied measurements and composition below. Each complete program demonstrates the theme on an area chart, bars and points. Themes change paper, type, palette and native presentation; they do not change data. Expand either host example to reproduce its image.

<details>
<summary><a id="example-theme-installed"></a>Use an installed theme by name</summary>

Theme("nocturne") creates a reusable theme value in both languages. The example prints that value and passes it through theme=. Nocturne is also the default when theme is omitted; Studio is an explicitly selectable built-in theme.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'nocturne',
)

print(theme.inspect())

chart = pe.Lines(
    sales,
    x='month',
    y='amount',
    theme=theme,
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
)
```

![Use an installed theme by name - Python / Polars](man/figures/readme-14/theme-installed-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/theme-installed.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "nocturne"
)

print(theme)

chart <- Lines(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  TitleParams = TitleParams(
    text = "Counter takings"
  )
)
```

![Use an installed theme by name - R / data.table](man/figures/readme-14/theme-installed-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/theme-installed.R)

</details>

</details>


| Installed preview | Visual collection and themes |
| --- | --- |
| <a href="#theme-collection-signature"><img src="man/figures/readme-14/theme-studio-python.png" width="176" alt="Signature collection installed preview"></a> | **[Signature collection](#theme-collection-signature)**<br>[studio](#theme-studio) / [nocturne](#theme-nocturne) / [editorial](#theme-editorial) / [aurora](#theme-aurora) / [copper](#theme-copper) / [ink](#theme-ink) |
| <a href="#theme-collection-scientific"><img src="man/figures/readme-14/theme-laboratory-python.png" width="176" alt="Scientific and field notebooks installed preview"></a> | **[Scientific and field notebooks](#theme-collection-scientific)**<br>[laboratory](#theme-laboratory) / [fieldnotes](#theme-fieldnotes) / [blueprint](#theme-blueprint) / [observatory](#theme-observatory) / [clinical](#theme-clinical) / [atlas](#theme-atlas) |
| <a href="#theme-collection-publication"><img src="man/figures/readme-14/theme-journal-python.png" width="176" alt="Publication and print installed preview"></a> | **[Publication and print](#theme-collection-publication)**<br>[journal](#theme-journal) / [gazette](#theme-gazette) / [folio](#theme-folio) / [letterpress](#theme-letterpress) / [vellum](#theme-vellum) |
| <a href="#theme-collection-light"><img src="man/figures/readme-14/theme-silence-python.png" width="176" alt="Quiet and light installed preview"></a> | **[Quiet and light](#theme-collection-light)**<br>[silence](#theme-silence) / [porcelain](#theme-porcelain) / [linen](#theme-linen) / [arctic](#theme-arctic) / [contrast-light](#theme-contrast-light) |
| <a href="#theme-collection-dark"><img src="man/figures/readme-14/theme-graphite-python.png" width="176" alt="Dark and high contrast installed preview"></a> | **[Dark and high contrast](#theme-collection-dark)**<br>[graphite](#theme-graphite) / [slate](#theme-slate) / [velvet](#theme-velvet) / [ember](#theme-ember) / [circuit](#theme-circuit) / [contrast-dark](#theme-contrast-dark) |
| <a href="#theme-collection-expressive"><img src="man/figures/readme-14/theme-signal-python.png" width="176" alt="Expressive and graphic installed preview"></a> | **[Expressive and graphic](#theme-collection-expressive)**<br>[signal](#theme-signal) / [swiss](#theme-swiss) / [bauhaus](#theme-bauhaus) / [orchid](#theme-orchid) |

<a id="theme-collection-signature"></a>
<details>
<summary>Signature collection - Studio, Nocturne, Editorial, Aurora, Copper, Ink</summary>

<details>
<summary><a id="theme-studio"></a>Studio - full-size preview and R/Python programs</summary>

### Studio

![Installed studio theme - Python](man/figures/readme-14/theme-studio-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'studio',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme studio - python](man/figures/readme-14/theme-studio-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "studio"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme studio - r](man/figures/readme-14/theme-studio-r.png)

</details>

</details>

<details>
<summary><a id="theme-nocturne"></a>Nocturne - full-size preview and R/Python programs</summary>

### Nocturne

![Installed nocturne theme - Python](man/figures/readme-14/theme-nocturne-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'nocturne',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme nocturne - python](man/figures/readme-14/theme-nocturne-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "nocturne"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme nocturne - r](man/figures/readme-14/theme-nocturne-r.png)

</details>

</details>

<details>
<summary><a id="theme-editorial"></a>Editorial - full-size preview and R/Python programs</summary>

### Editorial

![Installed editorial theme - Python](man/figures/readme-14/theme-editorial-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'editorial',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme editorial - python](man/figures/readme-14/theme-editorial-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "editorial"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme editorial - r](man/figures/readme-14/theme-editorial-r.png)

</details>

</details>

<details>
<summary><a id="theme-aurora"></a>Aurora - full-size preview and R/Python programs</summary>

### Aurora

![Installed aurora theme - Python](man/figures/readme-14/theme-aurora-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'aurora',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme aurora - python](man/figures/readme-14/theme-aurora-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "aurora"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme aurora - r](man/figures/readme-14/theme-aurora-r.png)

</details>

</details>

<details>
<summary><a id="theme-copper"></a>Copper - full-size preview and R/Python programs</summary>

### Copper

![Installed copper theme - Python](man/figures/readme-14/theme-copper-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'copper',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme copper - python](man/figures/readme-14/theme-copper-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "copper"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme copper - r](man/figures/readme-14/theme-copper-r.png)

</details>

</details>

<details>
<summary><a id="theme-ink"></a>Ink - full-size preview and R/Python programs</summary>

### Ink

![Installed ink theme - Python](man/figures/readme-14/theme-ink-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'ink',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme ink - python](man/figures/readme-14/theme-ink-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "ink"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme ink - r](man/figures/readme-14/theme-ink-r.png)

</details>

</details>

</details>

<a id="theme-collection-scientific"></a>
<details>
<summary>Scientific and field notebooks - Laboratory, Fieldnotes, Blueprint, Observatory, Clinical, Atlas</summary>

<details>
<summary><a id="theme-laboratory"></a>Laboratory - full-size preview and R/Python programs</summary>

### Laboratory

![Installed laboratory theme - Python](man/figures/readme-14/theme-laboratory-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'laboratory',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme laboratory - python](man/figures/readme-14/theme-laboratory-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "laboratory"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme laboratory - r](man/figures/readme-14/theme-laboratory-r.png)

</details>

</details>

<details>
<summary><a id="theme-fieldnotes"></a>Fieldnotes - full-size preview and R/Python programs</summary>

### Fieldnotes

![Installed fieldnotes theme - Python](man/figures/readme-14/theme-fieldnotes-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'fieldnotes',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme fieldnotes - python](man/figures/readme-14/theme-fieldnotes-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "fieldnotes"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme fieldnotes - r](man/figures/readme-14/theme-fieldnotes-r.png)

</details>

</details>

<details>
<summary><a id="theme-blueprint"></a>Blueprint - full-size preview and R/Python programs</summary>

### Blueprint

![Installed blueprint theme - Python](man/figures/readme-14/theme-blueprint-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'blueprint',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme blueprint - python](man/figures/readme-14/theme-blueprint-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "blueprint"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme blueprint - r](man/figures/readme-14/theme-blueprint-r.png)

</details>

</details>

<details>
<summary><a id="theme-observatory"></a>Observatory - full-size preview and R/Python programs</summary>

### Observatory

![Installed observatory theme - Python](man/figures/readme-14/theme-observatory-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'observatory',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme observatory - python](man/figures/readme-14/theme-observatory-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "observatory"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme observatory - r](man/figures/readme-14/theme-observatory-r.png)

</details>

</details>

<details>
<summary><a id="theme-clinical"></a>Clinical - full-size preview and R/Python programs</summary>

### Clinical

![Installed clinical theme - Python](man/figures/readme-14/theme-clinical-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'clinical',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme clinical - python](man/figures/readme-14/theme-clinical-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "clinical"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme clinical - r](man/figures/readme-14/theme-clinical-r.png)

</details>

</details>

<details>
<summary><a id="theme-atlas"></a>Atlas - full-size preview and R/Python programs</summary>

### Atlas

![Installed atlas theme - Python](man/figures/readme-14/theme-atlas-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'atlas',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme atlas - python](man/figures/readme-14/theme-atlas-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "atlas"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme atlas - r](man/figures/readme-14/theme-atlas-r.png)

</details>

</details>

</details>

<a id="theme-collection-publication"></a>
<details>
<summary>Publication and print - Journal, Gazette, Folio, Letterpress, Vellum</summary>

<details>
<summary><a id="theme-journal"></a>Journal - full-size preview and R/Python programs</summary>

### Journal

![Installed journal theme - Python](man/figures/readme-14/theme-journal-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'journal',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme journal - python](man/figures/readme-14/theme-journal-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "journal"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme journal - r](man/figures/readme-14/theme-journal-r.png)

</details>

</details>

<details>
<summary><a id="theme-gazette"></a>Gazette - full-size preview and R/Python programs</summary>

### Gazette

![Installed gazette theme - Python](man/figures/readme-14/theme-gazette-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'gazette',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme gazette - python](man/figures/readme-14/theme-gazette-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "gazette"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme gazette - r](man/figures/readme-14/theme-gazette-r.png)

</details>

</details>

<details>
<summary><a id="theme-folio"></a>Folio - full-size preview and R/Python programs</summary>

### Folio

![Installed folio theme - Python](man/figures/readme-14/theme-folio-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'folio',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme folio - python](man/figures/readme-14/theme-folio-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "folio"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme folio - r](man/figures/readme-14/theme-folio-r.png)

</details>

</details>

<details>
<summary><a id="theme-letterpress"></a>Letterpress - full-size preview and R/Python programs</summary>

### Letterpress

![Installed letterpress theme - Python](man/figures/readme-14/theme-letterpress-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'letterpress',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme letterpress - python](man/figures/readme-14/theme-letterpress-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "letterpress"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme letterpress - r](man/figures/readme-14/theme-letterpress-r.png)

</details>

</details>

<details>
<summary><a id="theme-vellum"></a>Vellum - full-size preview and R/Python programs</summary>

### Vellum

![Installed vellum theme - Python](man/figures/readme-14/theme-vellum-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'vellum',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme vellum - python](man/figures/readme-14/theme-vellum-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "vellum"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme vellum - r](man/figures/readme-14/theme-vellum-r.png)

</details>

</details>

</details>

<a id="theme-collection-light"></a>
<details>
<summary>Quiet and light - Silence, Porcelain, Linen, Arctic, Contrast-Light</summary>

<details>
<summary><a id="theme-silence"></a>Silence - full-size preview and R/Python programs</summary>

### Silence

![Installed silence theme - Python](man/figures/readme-14/theme-silence-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'silence',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme silence - python](man/figures/readme-14/theme-silence-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "silence"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme silence - r](man/figures/readme-14/theme-silence-r.png)

</details>

</details>

<details>
<summary><a id="theme-porcelain"></a>Porcelain - full-size preview and R/Python programs</summary>

### Porcelain

![Installed porcelain theme - Python](man/figures/readme-14/theme-porcelain-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'porcelain',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme porcelain - python](man/figures/readme-14/theme-porcelain-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "porcelain"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme porcelain - r](man/figures/readme-14/theme-porcelain-r.png)

</details>

</details>

<details>
<summary><a id="theme-linen"></a>Linen - full-size preview and R/Python programs</summary>

### Linen

![Installed linen theme - Python](man/figures/readme-14/theme-linen-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'linen',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme linen - python](man/figures/readme-14/theme-linen-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "linen"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme linen - r](man/figures/readme-14/theme-linen-r.png)

</details>

</details>

<details>
<summary><a id="theme-arctic"></a>Arctic - full-size preview and R/Python programs</summary>

### Arctic

![Installed arctic theme - Python](man/figures/readme-14/theme-arctic-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'arctic',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme arctic - python](man/figures/readme-14/theme-arctic-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "arctic"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme arctic - r](man/figures/readme-14/theme-arctic-r.png)

</details>

</details>

<details>
<summary><a id="theme-contrast-light"></a>Contrast-Light - full-size preview and R/Python programs</summary>

### Contrast-Light

![Installed contrast-light theme - Python](man/figures/readme-14/theme-contrast-light-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'contrast-light',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme contrast-light - python](man/figures/readme-14/theme-contrast-light-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "contrast-light"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme contrast-light - r](man/figures/readme-14/theme-contrast-light-r.png)

</details>

</details>

</details>

<a id="theme-collection-dark"></a>
<details>
<summary>Dark and high contrast - Graphite, Slate, Velvet, Ember, Circuit, Contrast-Dark</summary>

<details>
<summary><a id="theme-graphite"></a>Graphite - full-size preview and R/Python programs</summary>

### Graphite

![Installed graphite theme - Python](man/figures/readme-14/theme-graphite-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'graphite',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme graphite - python](man/figures/readme-14/theme-graphite-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "graphite"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme graphite - r](man/figures/readme-14/theme-graphite-r.png)

</details>

</details>

<details>
<summary><a id="theme-slate"></a>Slate - full-size preview and R/Python programs</summary>

### Slate

![Installed slate theme - Python](man/figures/readme-14/theme-slate-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'slate',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme slate - python](man/figures/readme-14/theme-slate-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "slate"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme slate - r](man/figures/readme-14/theme-slate-r.png)

</details>

</details>

<details>
<summary><a id="theme-velvet"></a>Velvet - full-size preview and R/Python programs</summary>

### Velvet

![Installed velvet theme - Python](man/figures/readme-14/theme-velvet-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'velvet',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme velvet - python](man/figures/readme-14/theme-velvet-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "velvet"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme velvet - r](man/figures/readme-14/theme-velvet-r.png)

</details>

</details>

<details>
<summary><a id="theme-ember"></a>Ember - full-size preview and R/Python programs</summary>

### Ember

![Installed ember theme - Python](man/figures/readme-14/theme-ember-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'ember',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme ember - python](man/figures/readme-14/theme-ember-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "ember"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme ember - r](man/figures/readme-14/theme-ember-r.png)

</details>

</details>

<details>
<summary><a id="theme-circuit"></a>Circuit - full-size preview and R/Python programs</summary>

### Circuit

![Installed circuit theme - Python](man/figures/readme-14/theme-circuit-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'circuit',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme circuit - python](man/figures/readme-14/theme-circuit-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "circuit"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme circuit - r](man/figures/readme-14/theme-circuit-r.png)

</details>

</details>

<details>
<summary><a id="theme-contrast-dark"></a>Contrast-Dark - full-size preview and R/Python programs</summary>

### Contrast-Dark

![Installed contrast-dark theme - Python](man/figures/readme-14/theme-contrast-dark-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'contrast-dark',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme contrast-dark - python](man/figures/readme-14/theme-contrast-dark-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "contrast-dark"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme contrast-dark - r](man/figures/readme-14/theme-contrast-dark-r.png)

</details>

</details>

</details>

<a id="theme-collection-expressive"></a>
<details>
<summary>Expressive and graphic - Signal, Swiss, Bauhaus, Orchid</summary>

<details>
<summary><a id="theme-signal"></a>Signal - full-size preview and R/Python programs</summary>

### Signal

![Installed signal theme - Python](man/figures/readme-14/theme-signal-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'signal',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme signal - python](man/figures/readme-14/theme-signal-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "signal"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme signal - r](man/figures/readme-14/theme-signal-r.png)

</details>

</details>

<details>
<summary><a id="theme-swiss"></a>Swiss - full-size preview and R/Python programs</summary>

### Swiss

![Installed swiss theme - Python](man/figures/readme-14/theme-swiss-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'swiss',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme swiss - python](man/figures/readme-14/theme-swiss-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "swiss"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme swiss - r](man/figures/readme-14/theme-swiss-r.png)

</details>

</details>

<details>
<summary><a id="theme-bauhaus"></a>Bauhaus - full-size preview and R/Python programs</summary>

### Bauhaus

![Installed bauhaus theme - Python](man/figures/readme-14/theme-bauhaus-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'bauhaus',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme bauhaus - python](man/figures/readme-14/theme-bauhaus-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "bauhaus"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme bauhaus - r](man/figures/readme-14/theme-bauhaus-r.png)

</details>

</details>

<details>
<summary><a id="theme-orchid"></a>Orchid - full-size preview and R/Python programs</summary>

### Orchid

![Installed orchid theme - Python](man/figures/readme-14/theme-orchid-python.png)

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

theme = pe.Theme(
    'orchid',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme orchid - python](man/figures/readme-14/theme-orchid-python.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

theme <- Theme(
  "orchid"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme orchid - r](man/figures/readme-14/theme-orchid-r.png)

</details>

</details>

</details>

### Theme inheritance and targeted overrides

Derive a value with `Theme("research", extends=Theme("studio"), ...)`, save it, reopen it, and reuse that value. Custom themes do not create global registrations. Exact named targets change one series while preserving supplied observations.

<details>
<summary>Python / Polars - inherit, override, save and reuse</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
        'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0],
        'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0],
    },
)

print(data)

base = pe.Theme(
    'studio',
)

research = pe.Theme(
    'research',
    extends=base,
    LineStyleParams=pe.LineStyleParams(
        width=4,
    ),
    TitleParams=pe.TitleParams(
        TextStyleParams=pe.TextStyleParams(
            fontSize=24,
            fontFamily='Georgia, serif',
        ),
    ),
)

print(research.inspect())

with TemporaryDirectory() as directory:
    path = Path(directory) / 'research.json'
    pe.Save(research, path)
    restored = pe.Open(path)

chart = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=base,
)

customized = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=restored,
)

customized = pe.Update(
    customized,
    SeriesParams=pe.SeriesParams(
        target='Comparison',
        LineStyleParams=pe.LineStyleParams(
            type='dashed',
            width=2,
        ),
    ),
)

chart = pe.Display(
    {'Inherited': chart, 'Targeted': customized},
    columns=2,
)
```

![Inheritance and targeted override - python](man/figures/readme-14/theme-inheritance-python.png)

</details>

<details>
<summary>R / data.table - inherit, override, save and reuse</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  Observed = c(24, 32, 29, 45, 48, 58),
  Comparison = c(27, 29, 36, 39, 47, 52)
)

print(data)

base <- Theme(
  "studio"
)

research <- Theme(
  "research",
  extends = base,
  LineStyleParams = LineStyleParams(
    width = 4
  ),
  TitleParams = TitleParams(
    TextStyleParams = TextStyleParams(
      fontSize = 24,
      fontFamily = "Georgia, serif"
    )
  )
)

print(research)

path <- tempfile(
  fileext = ".json"
)

Save(
  research,
  path
)

restored <- Open(
  path
)

chart <- Lines(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = base
)

customized <- Lines(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = restored
)

customized <- Update(
  customized,
  SeriesParams = SeriesParams(
    target = "Comparison",
    LineStyleParams = LineStyleParams(
      type = "dashed",
      width = 2
    )
  )
)

chart <- Display(
  list(
    Inherited = chart,
    Targeted = customized
  ),
  columns = 2
)
```

![Inheritance and targeted override - r](man/figures/readme-14/theme-inheritance-r.png)

</details>

## Interaction and lifecycle

<a id="lifecycle"></a>
<a id="save-reopen"></a>
<a id="lifecycle-examples"></a>

<details>
<summary><a id="example-lifecycle"></a>Create, configure zoom, save, reopen, edit, and export</summary>

The examples retain month keys, configure zoom and axes with Update, then Save, Open, edit the reopened title, and Export browser HTML. They do not issue a programmatic selection command. The archive remains editable; HTML is a rendered snapshot.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

import tempfile

from pathlib import Path

chart = pe.Lines(
    sales,
    x='month',
    y='amount',
    keys='month',
)

chart = pe.Update(
    chart,
    TitleParams=pe.TitleParams(
        text='Revised takings',
    ),
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            start=0,
            end=60,
        ),
        SliderZoomParams=pe.SliderZoomParams(
            start=0,
            end=60,
        ),
    ),
    AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
)

folder = Path(
    tempfile.mkdtemp(),
)

pe.Save(
    chart,
    folder / 'amounts.json',
)

chart = pe.Open(
    folder / 'amounts.json',
)

chart = pe.Update(
    chart,
    TitleParams=pe.TitleParams(
        text='After reopen',
    ),
)

pe.Export(
    chart,
    folder / 'amounts',
)
```

![Create, configure zoom, save, reopen, edit, and export - Python / Polars](man/figures/readme-14/lifecycle-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lifecycle.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  sales,
  x = "month",
  y = "amount",
  keys = "month"
)

chart <- Update(
  chart,
  TitleParams = TitleParams(
    text = "Revised takings"
  ),
  AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings")),
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      start = 0,
      end = 60
    ),
    SliderZoomParams = SliderZoomParams(
      start = 0,
      end = 60
    )
  )
)

folder <- tempfile()

dir.create(
  folder
)

archive <- file.path(
  folder,
  "amounts.rds"
)

Save(
  chart,
  archive
)

chart <- Open(
  archive
)

chart <- Update(
  chart,
  TitleParams = TitleParams(
    text = "After reopen"
  )
)

Export(
  chart,
  file.path(
    folder,
    "amounts"
  )
)
```

![Create, configure zoom, save, reopen, edit, and export - R / data.table](man/figures/readme-14/lifecycle-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lifecycle.R)

</details>

</details>

<details>
<summary><a id="example-update-continue"></a>Replace the table and keep editing</summary>

Update(chart, data=revised, TitleParams=TitleParams(text=...)) replaces the retained table and changes its title in both languages. The revised table adds 1 to amount explicitly before Update; PlotEngine does not compute that adjustment. No running session is required for this retained edit.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    sales,
    x='month',
    y='amount',
)

revised = sales.with_columns(
    pl.col('amount') + 1,
)

chart = pe.Update(
    chart,
    data=revised,
    TitleParams=pe.TitleParams(
        text='Revised takings',
    ),
)
```

![Replace the table and keep editing - Python / Polars](man/figures/readme-14/update-continue-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/update-continue.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  sales,
  x = "month",
  y = "amount"
)

revised <- copy(sales)[, `:=`(amount, amount + 1)]

chart <- Update(
  chart,
  data = revised,
  TitleParams = TitleParams(
    text = "Revised takings"
  )
)
```

![Replace the table and keep editing - R / data.table](man/figures/readme-14/update-continue-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/update-continue.R)

</details>

</details>

<details>
<summary><a id="example-data-only-interval"></a>Data-only interval option</summary>

The option keeps the supplied estimates and endpoints. It does not add a tooltip formatter or a renderItem. R data_only_option requires a data.frame. The interactive Forest chart is a different object.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

forest = pl.DataFrame(
    {
        'label': ['Adams 2019', 'Berg 2020'],
        'estimate': [1.4, 0.8],
        'lower': [0.6, 0.1],
        'upper': [2.2, 1.5],
    },
)

print(forest)

option = pe.DataOnlyOption(
    forest,
    kind='interval',
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    title='Intervals',
)
```

[Complete executable Python / Polars](inst/examples/plotengine/readme/data-only-interval.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

forest <- data.table(
  label = c("Adams 2019", "Berg 2020"),
  estimate = c(1.4, 0.8),
  lower = c(0.6, 0.1),
  upper = c(2.2, 1.5)
)

print(forest)

option <- DataOnlyOption(
  forest,
  kind = "interval",
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  title = "Intervals"
)
```

[Complete executable R / data.table](inst/examples/plotengine/readme/data-only-interval.R)

</details>

</details>


`Save` writes an editable archive; `Open` restores it. `Export` writes HTML. The lifecycle examples above include native configuration and edits after reopening. An archive is the retained scientific/presentation object; it is not an atomic browser camera, zoom, active tab or focus capture. A drag resize stays in the browser until Python `chart.capture_size(record)` or R `CaptureSize(chart, record)` stores that box; Save and Open then restore it.

For a running Python view, `Live(chart)` opens the existing local session; `Update(live, view=..., ...)` edits a targeted panel and `Snapshot(live)` reads the last observed native-painted state. R uses `Output`, `Render` and `Live` within Shiny. Those session operations need a connected browser; a noninteractive script cannot manufacture a paint acknowledgment.

<details>
<summary>Python - live session, targeted update and observed snapshot</summary>

```python
# Interactive session: keep this context open while the browser is connected.

import plotengine as pe

import polars as pl

data = pl.DataFrame(
    {'id': ['a', 'b'], 'value': [1.0, 2.0]},
)

print(data)

chart = pe.Bars(
    data,
    x='id',
    y='value',
    keys='id',
)

with pe.Live(chart) as live:
    print(live.url)
    live.wait_ready()
    receipt = pe.Update(
        live,
        TitleParams=pe.TitleParams(text='Live supplied bars'),
    )
    live.wait_painted(receipt)
    observed = pe.Snapshot(live)
```

</details>

The interactive snippet is intentionally not auto-started during documentation regeneration. Its installed lifecycle is covered by the source-specific live acceptance record; the static programs are independently executed.

The corresponding R session uses the existing Shiny host. This block builds an app; start it explicitly to exercise browser updates.

<details>
<summary>R - build a Shiny app with a live title update</summary>

```r
library(PlotEngine)
library(data.table)
library(shiny)

data <- data.table(
  id=c("a", "b"),
  value=c(1, 2)
)
print(data)
ui <- fluidPage(
  actionButton("rename", "Change title"),
  Output("chart", height="400px")
)
server <- function(input, output, session) {
  chart <- Bars(
    data,
    x="id",
    y="value",
    keys="id"
  )
  output$chart <- Render(chart)
  live <- Live(
    "chart",
    session,
    chart=chart
  )
  observeEvent(input$rename, {
    Update(
      live,
      TitleParams=TitleParams(
        text="Live supplied bars"
      )
    )
  })
}
app <- shinyApp(ui, server)
# Start explicitly when a browser session is wanted:
# shiny::runApp(app)
```


</details>

## Advanced composition

Complex boards name every cell, restack at a breakpoint, and still update one retained chart. `row_height`, `aspects`, `gap`, and `min_column` control panel space. They do not rescale the supplied values. A responsive breakpoint is `DisplayBreakpointParams` inside `ComponentsParams`.

<details>
<summary><a id="example-lines-facet-advanced"></a>Independent charts, one column</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    DisplayParams=pe.DisplayParams(
        type='grid',
        columns=1,
        gap=12,
    ),
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    theme='aurora',
    DataZoomParams=pe.DataZoomParams(
        InsideZoomParams=pe.InsideZoomParams(
            filterMode='none',
        ),
        SliderZoomParams=pe.SliderZoomParams(
            filterMode='none',
            bottom=38,
        ),
    ),
)
```

![Independent charts, one column - Python / Polars](man/figures/readme-14/lines-facet-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-facet-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 1,
    gap = 12
  ),
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  theme = "aurora",
  DataZoomParams = DataZoomParams(
    InsideZoomParams = InsideZoomParams(
      filterMode = "none"
    ),
    SliderZoomParams = SliderZoomParams(
      filterMode = "none",
      bottom = 38
    )
  )
)
```

![Independent charts, one column - R / data.table](man/figures/readme-14/lines-facet-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-facet-advanced.R)

</details>

</details>

<details>
<summary><a id="example-lines-display-layout"></a>Asymmetric responsive layout</summary>

The layout names are the group levels. At 700px the span clears and the three charts stack.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales_region = pl.DataFrame(
    {
        'month': [
            'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
            'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
            'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
        ],
        'region': [
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
        ],
        'amount': [
            18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
            30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
            30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
            24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
        ],
    },
)

print(sales_region)

chart = pe.Lines(
    data=sales_region,
    x='month',
    y='amount',
    group='region',
    TitleParams=pe.TitleParams(
        text='Counter takings',
    ),
    DisplayParams=pe.DisplayParams(
        type='grid',
        layout=['Harbor Harbor', 'Market Garden'],
        widths=[2, 1],
        breakpoints=pe.ComponentsParams(
            pe.DisplayBreakpointParams(
                max_width=700,
                layout=['Harbor', 'Market', 'Garden'],
            ),
        ),
    ),
)
```

![Asymmetric responsive layout - Python / Polars](man/figures/readme-14/lines-display-layout-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/lines-display-layout.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales_region <- data.table(
  month = c(
    "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
    "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
    "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
    "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
  ),
  region = c(
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
    "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
    "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
    "Garden"
  ),
  amount = c(
    18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
    46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
  )
)

print(sales_region)

chart <- Lines(
  data = sales_region,
  x = "month",
  y = "amount",
  group = "region",
  TitleParams = TitleParams(
    text = "Counter takings"
  ),
  DisplayParams = DisplayParams(
    type = "grid",
    layout = c("Harbor Harbor", "Market Garden"),
    widths = c(2, 1),
    breakpoints = ComponentsParams(
      DisplayBreakpointParams(
        max_width = 700,
        layout = c("Harbor", "Market", "Garden")
      )
    )
  )
)
```

![Asymmetric responsive layout - R / data.table](man/figures/readme-14/lines-display-layout-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/lines-display-layout.R)

</details>

</details>

<details>
<summary><a id="example-display-common"></a>A named layout</summary>

The panel headers are Counter and Target. The chart titles are Monthly takings and Monthly plan. The two texts stay independent, including when a later edit changes only one chart title.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Display(
    {
        'main': pe.Lines(
            data=sales,
            x='month',
            y='amount',
            TitleParams=pe.TitleParams(
                text='Monthly takings',
            ),
        ),
        'side': pe.Bars(
            data=sales,
            x='month',
            y='plan',
            TitleParams=pe.TitleParams(
                text='Monthly plan',
            ),
        ),
    },
    layout=['main main side'],
    widths=[1, 1, 1],
    titles=['Counter', 'Target'],
)
```

![A named layout - Python / Polars](man/figures/readme-14/display-common-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/display-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Display(
  list(
    main = Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Monthly takings"
      )
    ),
    side = Bars(
      data = sales,
      x = "month",
      y = "plan",
      TitleParams = TitleParams(
        text = "Monthly plan"
      )
    )
  ),
  layout = c("main main side"),
  widths = c(1, 1, 1),
  titles = c("Counter", "Target")
)
```

![A named layout - R / data.table](man/figures/readme-14/display-common-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/display-common.R)

</details>

</details>

<details>
<summary><a id="example-display-relayout"></a>Stack the same two charts</summary>

Update(board, layout=..., widths=None) in Python, or widths=NULL in R, replaces the retained placement with two rows and clears the previous column-width weights. This example edits a retained Display; it does not open a browser session or demonstrate live relayout.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

board = pe.Display(
    {
        'main': pe.Lines(
            sales,
            x='month',
            y='amount',
        ),
        'side': pe.Bars(
            sales,
            x='month',
            y='plan',
        ),
    },
    layout=['main main side'],
    widths=[1, 1, 1],
)

chart = pe.Update(
    board,
    layout=['main', 'side'],
    widths=None,
)
```

![Stack the same two charts - Python / Polars](man/figures/readme-14/display-relayout-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/display-relayout.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

board <- Display(
  list(
    main = Lines(
      sales,
      x = "month",
      y = "amount"
    ),
    side = Bars(
      sales,
      x = "month",
      y = "plan"
    )
  ),
  layout = c("main main side"),
  widths = c(1, 1, 1)
)

chart <- Update(
  board,
  layout = c("main", "side"),
  widths = NULL
)
```

![Stack the same two charts - R / data.table](man/figures/readme-14/display-relayout-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/display-relayout.R)

</details>

</details>

<details>
<summary><a id="example-tabs-advanced"></a>Tabs, then edit one view</summary>

Python targets the stable panel title; R Update selects the corresponding panel with one-based view=1. Both edit the existing composed chart.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Display(
    {
        'Takings': pe.Lines(
            sales,
            x='month',
            y='amount',
        ),
        'Plan': pe.Bars(
            sales,
            x='month',
            y='plan',
        ),
    },
    kind='tabs',
)

chart = pe.Update(
    chart,
    view='Takings',
    AxisParams=pe.AxisParams(axis='y', name='Takings'),
)
```

![Tabs, then edit one view - Python / Polars](man/figures/readme-14/tabs-advanced-python.png)

[Complete executable Python / Polars](inst/examples/plotengine/readme/tabs-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Display(
  list(
    Takings = Lines(
      sales,
      x = "month",
      y = "amount"
    ),
    Plan = Bars(
      sales,
      x = "month",
      y = "plan"
    )
  ),
  kind = "tabs"
)

chart <- Update(
  chart,
  view = 1,
  AxisParams = AxisParams(axis = "y", name = "Takings")
)
```

![Tabs, then edit one view - R / data.table](man/figures/readme-14/tabs-advanced-r.png)

[Complete executable R / data.table](inst/examples/plotengine/readme/tabs-advanced.R)

</details>

</details>

## Public API index


<details>
<summary><a id="example-agent-discover"></a>Ask what the library can draw</summary>

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

import inspect

print(pe.__all__)

print(inspect.signature(pe.Lines))

print(inspect.signature(pe.Update))
```

[Complete executable Python / Polars](inst/examples/plotengine/readme/agent-discover.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

print(getNamespaceExports("PlotEngine"))

print(formals(Lines))

print(formals(Update))
```

[Complete executable R / data.table](inst/examples/plotengine/readme/agent-discover.R)

</details>

</details>


### Plot types

Expand a related family group; every constructor links to its independent examples.

<details>
<summary>Foundational plots - Lines, Bars, Areas, Points, Pie, Funnel, Gauge</summary>

| Family | Purpose |
| --- | --- |
| [`Lines`](#lines) | Supplied Lines observations and typed native configuration |
| [`Bars`](#bars) | Supplied Bars observations and typed native configuration |
| [`Areas`](#areas) | Supplied Areas observations and typed native configuration |
| [`Points`](#points) | Supplied Points observations and typed native configuration |
| [`Pie`](#pie) | Supplied Pie observations and typed native configuration |
| [`Funnel`](#funnel) | Supplied Funnel observations and typed native configuration |
| [`Gauge`](#gauge) | Supplied Gauge observations and typed native configuration |

</details>

<details>
<summary>Statistical and supplied distributions - Histogram, Distribution, Boxes, Forest, Diagnostics</summary>

| Family | Purpose |
| --- | --- |
| [`Histogram`](#histogram) | Supplied Histogram observations and typed native configuration |
| [`Distribution`](#distribution) | Supplied Distribution observations and typed native configuration |
| [`Boxes`](#boxes) | Supplied Boxes observations and typed native configuration |
| [`Forest`](#forest) | Supplied Forest observations and typed native configuration |
| [`Diagnostics`](#diagnostics) | Supplied Diagnostics observations and typed native configuration |

</details>

<details>
<summary>Scientific and multivariate plots - Heatmap, Parallel, Candles, Radar, Ternary, Vectors, Vectors3D, Surface3D, SurfaceViews, Bar3D, Points3D, Path3D</summary>

| Family | Purpose |
| --- | --- |
| [`Heatmap`](#heatmap) | Supplied Heatmap observations and typed native configuration |
| [`Parallel`](#parallel) | Supplied Parallel observations and typed native configuration |
| [`Candles`](#candles) | Supplied Candles observations and typed native configuration |
| [`Radar`](#radar) | Supplied Radar observations and typed native configuration |
| [`Ternary`](#ternary) | Supplied Ternary observations and typed native configuration |
| [`Vectors`](#vectors) | Supplied Vectors observations and typed native configuration |
| [`Vectors3D`](#surface) | Supplied Vectors3D observations and typed native configuration |
| [`Surface3D`](#surface) | Supplied Surface3D observations and typed native configuration |
| [`SurfaceViews`](#surface) | Supplied SurfaceViews observations and typed native configuration |
| [`Bar3D`](#bar3d) | Supplied Bar3D observations and typed native configuration |
| [`Points3D`](#surface) | Supplied Points3D observations and typed native configuration |
| [`Path3D`](#surface) | Supplied Path3D observations and typed native configuration |

</details>

<details>
<summary>Relationships and hierarchies - Network, Chord, Sankey, Treemap, Sunburst, Tree, Scene</summary>

| Family | Purpose |
| --- | --- |
| [`Network`](#network) | Supplied Network observations and typed native configuration |
| [`Chord`](#chord) | Supplied Chord observations and typed native configuration |
| [`Sankey`](#network) | Supplied Sankey observations and typed native configuration |
| [`Treemap`](#hierarchy) | Supplied Treemap observations and typed native configuration |
| [`Sunburst`](#hierarchy) | Supplied Sunburst observations and typed native configuration |
| [`Tree`](#tree) | Supplied Tree observations and typed native configuration |
| [`Scene`](#scene) | Supplied Scene observations and typed native configuration |

</details>

<details>
<summary>Temporal plots - Calendar, Transitions</summary>

| Family | Purpose |
| --- | --- |
| [`Calendar`](#calendar) | Supplied Calendar observations and typed native configuration |
| [`Transitions`](#transitions) | Supplied Transitions observations and typed native configuration |

</details>

### Layers and composition

| Operation / configuration | Purpose |
| --- | --- |
| `LineLayer / BarLayer / AreaLayer / ScatterLayer / EffectScatterLayer / CandlestickLayer / BoxplotLayer` | Independent supplied layers and secondary-axis routing |
| `Display` | Boards, tabs, sections, spans and responsive composition |
| `World` | Supplied-state playback and explanation |

### Themes and visual customization

| Operation / configuration | Purpose |
| --- | --- |
| `Theme` | Built-in or inherited reusable theme values |

### Typed configuration constructors

| Operation / configuration | Purpose |
| --- | --- |
| `ComponentsParams / NamedComponentsParams` | Typed ordered components and named native records; no anonymous configuration containers |
| `DataZoomParams / InsideZoomParams / SliderZoomParams / ToolboxZoomParams` | Named native zoom modes and toolbox feature |
| `GuideParams` | Explicit supplied-state presentation columns |
| `TitleParams / TextStyleParams / SubtextStyleParams` | Titles and typography |
| `LegendParams / ToolboxParams / TooltipParams` | Legends, native actions and readouts |
| `AxisParams / GridParams / DataZoomParams / BrushParams` | Axes, framing and exploration |
| `SeriesParams / LineStyleParams / AreaStyleParams / ItemStyleParams / LabelParams` | Exact series targets and native presentation |
| `MarkLineParams / MarkPointParams / MarkAreaParams` | Supplied annotations |
| `VisualMapParams / InRangeParams / OutOfRangeParams` | Conditional native color and marker size |
| `Grid3DParams / ViewControlParams / LightParams / RealisticMaterialParams` | 3D camera, lighting and material configuration |

### Expanded native plot types

| Operation / configuration | Purpose |
| --- | --- |
| `Choropleth / GeoPoints / GeoBubbles / GeoRoutes` | Local geographic regions, locations and directed supplied routes |
| `ThemeRiver / PictorialBar / EffectScatter` | Native stream layout, repeated symbols and ripple emphasis |
| `MatrixHeatmap / PolarLines / PolarBars / PolarScatter` | Supplied matrix cells and angle/radius geometry |
| `FlowGL` | Native continuous particles over supplied vectors; no final paint or snapshot guarantee |
| `Bars(group, barGap) / Bars(stacked) / Areas(stacked) / Lines(step, smooth)` | Grouped, stacked, stepped and smoothed charts use the canonical constructors |

### Advanced native construction

| Operation / configuration | Purpose |
| --- | --- |
| `NativeChart` | Typed native expert construction |

### Updates, interaction, and persistence

| Operation / configuration | Purpose |
| --- | --- |
| `Update` | Incremental targeted configuration, replacement, data and layout edits |
| `Save / Open / Export` | Editable archive and browser output |
| `Assets` | Copy the browser runtime into a host directory |
| `Mount` | Host-page record for `VIR.mount` / `VIPython.mount` |
| `PlotOption` | Caller-isolated native option inspection |
| `Live / State / Snapshot` | Mounted sessions and observed native state |
| `Play / Pause / Step / Rewind / Seek` | Existing supplied playback controls |
| `DataOnlyOption` | Explicit safe supplied-data representation |


[Typed component collections and named zoom modes](docs-site/source/docs/CONFIGURATION-COLLECTIONS.md) compose advanced configuration without anonymous containers. All nested configuration constructors are documented in the [Params vocabulary and installed help](docs-site/source/docs/PARAMS-REFERENCE.md). Exact installed signatures and IDE completion remain authoritative.

## Default presentation contracts

Automatic Cartesian reading space measures native tick glyphs, axis names and adjacent controls in the current viewport. Explicit native geometry and dedicated scientific layouts remain caller-owned. [Scope and limits](docs-site/source/docs/AXIS-LAYOUT.md).

Ordinary Lines and Areas use straight connections between supplied observations in both languages. Explicit `smooth=True` / `smooth=TRUE` requests native curved drawing. Supplied density uses its existing shape-preserving policy; empirical steps, events and scientific trajectories retain their own contracts. None of these choices estimate observations.

A sole grouped measure uses the supplied group name for its legend and endpoint label. Additional measures/layers include their measure name. Missing source/currentness metadata remains retained without a repetitive placeholder caption; supplied provenance and family-specific scientific qualifications stay visible.

## Language differences


<details>
<summary>R/Python host differences and supported boundaries</summary>


Both hosts provide the 33 family constructors, typed native components, immutable retained edits, composition, supplied-state Worlds and editable persistence. Deliberate host boundaries remain:

- R and Python use matching Params constructor names. R examples attach `PlotEngine` and `data.table`, then call exported constructors directly. Namespace qualification is reserved for real name collisions.
- Python uses Polars and `None`; R uses data.table and `NULL`. A reserved Python keyword alone receives an underscore; R/native property spelling is preserved.
- R `Export(chart, path)` has no `overwrite` argument. Python Export accepts it. `Save` has an explicit overwrite choice in both hosts. For editable R charts, use a `.rds` path; other R suffixes select browser HTML.
- `Assets(path)` and `Mount(chart)` are the host-page contract in both languages. R calls `VIR.mount(element, chart)` after loading `r-mount.js`. Python calls `VIPython.mount(element, chart)` after loading `python-mount.js`. `Export` remains the standalone page. A host that owns the box with `data-vi-sizing="host"` or `data-vi-resize="off"` fills that box; otherwise the resize frame stays available, including inside a report.
- Live R rendering belongs to Shiny; Python exposes a local context-managed session. Genuine native completion is required in both.
- Safe data-only export is distinct from interactive rendering and downstream report import/publication. No arbitrary executable JavaScript is made safe by exporting it.
- Removed legacy recipe, discovery and column-style roles are recorded per demonstration in the coverage inventory rather than exposed through compatibility aliases.
- A Date column and a timezone-aware datetime use a time axis in both languages, so irregular dates are spaced by elapsed time. A timezone-naive Python datetime stays categorical. Character date strings stay categorical. XAxisParams(type="category") or type="time" selects the other axis. Python bar charts keep one category slot per supplied row. An R bar whose x column is Date uses a time axis.

</details>

## Limitations


- PlotEngine draws supplied values. It does not calculate a forecast, density, confidence interval, optimized allocation or scientific estimator. Illustrative examples are not producer qualifications.
- Conditional color and marker size use native `VisualMapParams` and `InRangeParams`, not legacy column-style aliases. A numeric dimension refers to the transported schema; construction with an explicit numeric mapping preserves the supplied column order. A lightweight update cannot introduce an untransported dimension: use an explicit chart replacement. Native color-key, legend and grid positions must be coordinated when authored together.
- Default outside point labels wrap and stay inside the chart canvas; the native tooltip exposes the full supplied label text. Native overlap hiding remains active for dense labels. Explicit rich, rotated, inside, custom-position or custom-layout labels remain caller-owned.
- Planar Vectors defaults to equal physical x/y units on linear axes in R and Python. Use `aspect="auto"` for independent scaling. Resizing and domain updates fit the existing native plot rectangle without changing supplied endpoints or domains; explicit native styling remains authoritative.
- Native responsive camera-distance rules may reapply zoom at a breakpoint. Camera pose is not archived; 3D supplied-key linking is not currently implemented. Multi-grid native layouts remain caller-owned.
- Save/Open preserves authored native zoom windows. Snapshot records the last observed state; transient pointer pan, atomic camera/zoom changes and active-tab/focus state are not promised archive inputs.
- Native array clearing and field retirement must follow the typed public contract. A native finish is not proof of every compositor frame; queued updates may coalesce paints.
- The original 200 full-replacement R/Shiny workload retained all 200 ordered revisions, exact supplied values and one chart instance. Three final-source Windows samples reached genuine final native completion in 6.5979, 5.9408 and 6.0902s; an unmodified repeat measured 4.7103, 4.7011 and 4.6976s. The repeat met the five-second target, but the earlier samples did not. Rprof was enabled; host/run variation is not a demonstrated product optimization. Native paints may coalesce, so this is not 200 separately painted frames or a general frame-rate guarantee.
- Default single plain 3D titles wrap beside Reset and reserve scene space at narrow widths. Physical camera drag/Reset is verified across Points3D, Path3D and Surface3D. Explicit multi-title, rich and custom layouts remain caller-owned; extremely short or dense scenes are not generally qualified.
- Documentation execution does not replace independent product qualification. Runtime and scientific contracts are unchanged by this migration. [Current scope and limits](docs-site/docs/guides/limits.md).
- On a grouped scatter, R sends each point as the x and y pair. Python sends the full supplied table when a numeric VisualMap dimension is present at construction, which sizes the income bubbles in the visual gallery by population. The R export of that chart colors each region and uses one bubble size.

[Visual gallery](#visual-gallery) / [Quick start](#quick-start) / [Core concepts](#core-concepts) / [Chart types](#chart-types) / [Display types](#display-types) / [Customization](#customization) / [Themes](#themes) / [Interaction](#interaction-and-lifecycle) / [Composition](#advanced-composition) / [API reference](#public-api-index) / [Parity](#language-differences) / [Limitations](#limitations)
