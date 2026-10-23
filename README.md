# VisualizationIntelligence 0.1.1

VisualizationIntelligence transmits native Apache ECharts option lists from R
to a locally pinned ECharts 6.1.0 htmlwidget. Indexes, option structure, and
data values stay as the caller wrote them.

This version is the rendering foundation. It does not build chart constructors,
analytical transformations, or an AnalyticsWorkstation integration. Those
callers use the contract in [`CONTRACT.md`](CONTRACT.md) (also installed at
`system.file("CONTRACT.md", package = "VisualizationIntelligence")`).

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

## License

R source is AGPL-3.0-or-later. The vendored `echarts.min.js` is Apache ECharts
6.1.0, unmodified, under the Apache License 2.0. See `NOTICE`.
