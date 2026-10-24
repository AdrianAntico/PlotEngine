# VisualizationIntelligence

VisualizationIntelligence transmits native Apache ECharts option lists from R
to a locally pinned ECharts 6.1.0 htmlwidget. Indexes, option structure, and
data values stay as the caller wrote them.

Canonical main is the qualified 0.2.0 package. This development branch contains
the combined 0.3.0 high-level chart/configuration/data candidate and an
[experimental competitive API study](inst/competitive-1.0/PROTOCOL.md).
The candidate is not a qualified release: complete native dataset admission
remains unresolved. API selection remains open.

The package includes maintained chart constructors, composition, themes,
layouts and data preparation as well as the native renderer. Start with the
[high-level API guide](inst/HIGHLEVEL_API_0_3_0.md); the examples below describe
the lower-level rendering contract in [`CONTRACT.md`](CONTRACT.md), also installed
at `system.file("CONTRACT.md", package = "VisualizationIntelligence")`.
AnalyticsWorkstation integration remains a separately qualified migration.

Rendering does not depend on the echarts4r or echarty R packages.

## Install

From a local source tree, against a library you choose:

```r
install.packages("path/to/VisualizationIntelligence", repos = NULL, type = "source")
```

The package needs R (>= 4.1.0) and htmlwidgets. Tabular payloads may be data
frames or data.tables. The renderer reads them with base R.

## Render an option list

```r
library(VisualizationIntelligence)

option <- list(
  xAxis = list(type = "category", data = list("Jan", "1+2", "true", "Apr")),
  yAxis = list(
    list(type = "value", name = "Water"),
    list(type = "value", name = "Temp")
  ),
  series = list(
    list(type = "bar", name = "Rain", data = c(10, 20, 30, 40)),
    list(type = "line", name = "Temp", yAxisIndex = 1L, data = c(2, 4, 6, 8))
  )
)

vi_render(option, width = 960, height = 560)
```

`yAxisIndex = 1L` is the second value axis. It is transmitted as the JSON
number `1`.

## Attach a table

```r
payload <- vi_payload(
  data.frame(product = c("Matcha", "Walnut"), amount = c(43.3, 72.4)),
  id = "products"
)
option <- list(
  xAxis = list(type = "category"),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", encode = list(x = "product", y = "amount")))
)
vi_render(option, payload)
```

When `option$dataset` and `payload$dataset` are both set, `vi_render()` stops
instead of merging them.

## Numbers and times

Finite doubles on the HTML and Shiny payload are written with 17
significant digits. htmlwidgets 1.6.4 reads `TOJSON_ARGS` only from a
child named `x`, and `htmlwidgets:::createPayload(widget)` is that object.
A direct `htmlwidgets:::toJSON(widget$x)` call keeps the 16-digit default.
This package does not replace `htmlwidgets:::toJSON`. The payload JSON
number parses back to the same binary64 value in JavaScript, including
`1 + 2^-52`, subnormals, and `.Machine$double.xmax`. `NA` becomes JSON
`null`. `Inf`, `-Inf`, and `NaN` stop `vi_render()`, including `Date`,
`POSIXct`, `difftime`, and complex values. The caller data is left
unchanged. A `Date` is `YYYY-MM-DD`. A `POSIXct` value is UTC ISO-8601 with
six fractional digits. Instants closer than one microsecond can move by at
most one microsecond. The full rules are in `CONTRACT.md`.

## Rendering and presentation 0.2.0

`vi_controls(connect = TRUE, group = "compare")` assigns `chart.group` and
calls `echarts.connect` for that group. With `connect` FALSE, `chart.group`
is empty and `data-vi-group` still records the requested name.
`update = "merge"` applies the next option to the live chart.
`update = "replace"` disposes and inits, which remains the default.
The widget observes its element and resizes from the element's pixel box.

`vi_board()` places independent charts on a CSS grid. Positions are
1-based cell coordinates. Each panel keeps its own option, renderer, and
handlers. `link` copies the widgets onto one connected group. A container
query stacks the cells when the board is at most 720px wide.

```r
vi_board(list(
  vi_panel(vi_render(rain), row = 1, col = 1, rowspan = 2, height = "520px"),
  vi_panel(vi_render(temp), row = 1, col = 2, height = "250px"),
  vi_panel(vi_render(note), row = 2, col = 2, height = "250px")
), link = "board-link")
```

Brush, selection, and drill-down are native ECharts options plus `vi_on()`
handlers. `CONTRACT.md` has the working calls.

## Configuration 0.3.0

`vi_resolve_config()` turns defaults, a theme, reusable fragments, a chart
family, series overrides, and explicit user options into one native ECharts
option. Absent paths can be filled. Explicit NULL stays JSON null. `vi_clear()`
and `clear` remove a path. Same-layer disagreements and unknown schema keys
are reported or refused. The option is passed to the existing renderer.
`vi_chart()` and the chart constructors are unchanged.

```r
resolved <- vi_resolve_config(
  family = "cartesian",
  theme = vi_theme("midnight"),
  series = vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
  user = list(series = list(list(type = "bar", name = "Actual", data = c(80, 110))))
)
vi_render(resolved$option)
```

The rules and the Codex call are in `inst/CONFIGURATION_0_3_0.md`. Working
examples are in `inst/examples/configuration-0.3.0.R`. Option keys come from
the pinned ECharts 6.1.0 schema, not from one R argument per property.

## License

R source is AGPL-3.0-or-later. The vendored `echarts.min.js` is Apache ECharts
6.1.0, unmodified, under the Apache License 2.0. See `NOTICE`.

## Prepared charts and capability discovery

High-level constructors consume the data owner's prepared envelope and call the
owned renderer. The complete envelope remains separately inspectable in R.

```r
prepared <- vi_prepare_data(data.frame(month=c("Jan","Feb"), rain=c(10,-3)),
  metadata=list(units=list(list(ref=vi_ref("rain"),unit="mm")),
                source=list(id="supplied-example"),currentness="unknown"))
chart <- vi_plot(prepared, "month", "rain", type="bar", title="Supplied rain")
chart
chart$prepared$metadata
vi_capabilities(priority="P0")
```

See [high-level authoring](inst/CODEX_HIGHLEVEL.md) and the
[versioned capability catalog](inst/catalog/README.md):146 reusable capabilities,
436 gallery mappings (core and GL) and82 maintained AutoPlots export obligations.
The initial prepared Cartesian subset and native option helpers are implemented;
family-specific analytical adapters and extension-dependent views remain explicit
roadmap items. The historical0.1.0wire failure is retained in [issue1](https://github.com/AdrianAntico/VisualizationIntelligence/issues/1);0.1.1native-payload policy and exact-source qualification are separate.
This draft integration does not qualify the complete shared release or change
AnalyticsWorkstation dependencies.


## 0.1.1 capability expansion

Prepared grouped/signed bars, supplied histogram/density/QQ and diagnostic views,
explicit supplied uncertainty endpoints/bands, finite palettes and responsive
independent small multiples now have public constructors. See
[the coherent public API and boundaries](inst/CAPABILITIES_0_1_1.md),
[installed examples](inst/examples/capabilities-0.1.1.R) and
[the versioned capability/migration catalog](inst/catalog/README.md).
Exact-source release qualification is recorded separately from implementation; the
installed chart subset is evaluated separately. AnalyticsWorkstation is unchanged.


## 0.2.0 high-level capabilities

Prepared network/Sankey, treemap/sunburst, OHLC, funnel, explicit-domain gauge and
categorical heatmap constructors join reusable mixed components, multiple axes,
long grouped series, supplied interval composition, references/annotations and
four reusable theme presets. `vi_layout()` keeps full child envelopes and delegates
placement to the owned `vi_board()` infrastructure. See [public usage and metadata
boundaries](inst/HIGHLEVEL_0_2_0.md), [installed working examples](inst/examples/capabilities-0.2.0.R),
[current capability discovery](inst/catalog/OVERVIEW-0.2.0.md) and [actual maintained
AutoPlots task comparisons](inst/benchmarks/README-0.2.0.md).

Constructor data and domain violations refuse before redraw/save; no hidden
aggregation, fitting, balancing or missing-value repair occurs. Native
`vi_chart()` options remain available for deliberate mappings beyond these APIs.
Canonical release qualification is recorded separately from candidate evidence.
AnalyticsWorkstation and its AutoPlots dependency remain unchanged.


## Draft hybrid public API 0.3.0

The selected API is implemented in this draft branch. It is not a canonical
release: final integration remains pending native-dataset schema qualification.

```r
library(VisualizationIntelligence)
d <- data.table::data.table(product = c("Cedar", "Pine"), revenue = c(12450, 10820))
chart <- vi_create(d, "product", "revenue")
vi_configure(chart, theme = "midnight", title = "Revenue review")
```

See [the high-level API guide](inst/HIGHLEVEL_API_0_3_0.md) and
[all eight executable task examples](inst/examples/highlevel-api-0.3.0.R).
Configuration is reusable through `vi_config()` and typed helpers; full native
options use Grok's resolver. Data preparation uses Dots' qualified helpers.
Existing constructors and the0.2.0 rollback remain preserved. The historical
comparison and integration patch remain under `inst/api-design-0.3.0`.

## Direct plots and trusted analytical inputs

`vi_bar(data,"x","y")`, `vi_line()`, `vi_area()` and `vi_scatter()` accept supplied tables and variables directly, with discoverable named styling settings. Existing `vi_create()`/`vi_series()` composition and full native options remain available. [Trust boundary, column transport and examples](inst/TRUSTED_INPUT_0_3_0.md). This is an integrated development candidate, not an8+ qualification or final API selection. [Permanent live updates: issue13](https://github.com/AdrianAntico/VisualizationIntelligence/issues/13) stays on the roadmap.

High-level API direction and working layers/live-instance examples: [hybrid API](inst/API_DIRECTION_0_3_0.md).

Public Shiny/live update and direct customization examples: [live API](inst/LIVE_UPDATE_1_0.md).
