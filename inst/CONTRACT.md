# VisualizationIntelligence rendering contract 0.1.1

This is the shared rendering contract for VisualizationIntelligence 0.1.1.
The R package transmits a native Apache ECharts option to a locally pinned
ECharts 6.1.0 htmlwidget. Data preparation and chart constructors are other
owners' work. They call this contract. They do not need the echarts4r or
echarty R packages to render.

Normative source: `inst/CONTRACT.md` in the installed package
(`system.file("CONTRACT.md", package = "VisualizationIntelligence")`).

## Owners

Rendering owns:

- `R/contract.R`, `R/payload.R`, `R/widget.R`, `R/shiny.R`
- `inst/htmlwidgets/**`
- `inst/CONTRACT.md`
- the Rd pages for the functions below

`DESCRIPTION` and `NAMESPACE` are shared. Rendering exports stay in place.
`Imports` keeps `htmlwidgets`. The data-preparation owner may add
`data.table`. These dependencies stay out of the package: `dplyr`, `tibble`,
`echarts4r`, `echarty`, `shiny`, `crosstalk`, `countrycode`, and `data.tree`.

The renderer accepts a `data.table` because it is a data frame and uses base
R to read it. Rendering code does not import `data.table`.

Chart constructors, themes-as-palettes, layouts, and AnalyticsWorkstation
integration are outside this contract. Analytical role names are outside this
contract. `roles` on a payload is an opaque list the renderer stores and does
not read.

A change to this file is a contract change. Make the change in the open, in
the same edit as the code that requires it.

## Public R surface

```r
vi_array(x)
vi_payload(dataset = NULL, id = NULL, roles = NULL)
vi_on(event, handler, query = NULL)
vi_controls(
  renderer = c("canvas", "svg"),
  theme = NULL,
  on = NULL,
  register_theme = NULL,
  init = NULL,
  group = NULL
)
vi_chart(option, controls = NULL)
vi_render(chart, payload = NULL, width = NULL, height = NULL, elementId = NULL)
visualizationintelligenceOutput(outputId, width = "100%", height = "400px")
renderVisualizationintelligence(expr, env = parent.frame(), quoted = FALSE)
```

`vi_render()` accepts a `vi_chart()` or a bare named ECharts option list.
A bare list uses default controls. A `vi_payload` or `vi_controls` object
passed as `chart` is refused. Objects of class `echarts4r` or `echarty`
are refused.

## Objects

Payload:

```r
list(
  contract = "visualizationintelligence.payload",
  version = "0.1.1",
  dataset = NULL,
  id = NULL,
  roles = NULL
)
```

Controls:

```r
list(
  contract = "visualizationintelligence.controls",
  version = "0.1.1",
  renderer = "canvas",
  theme = NULL,
  on = NULL,
  register_theme = NULL,
  init = NULL,
  group = NULL
)
```

Chart:

```r
list(
  contract = "visualizationintelligence.chart",
  version = "0.1.1",
  option = list(),
  controls = vi_controls()
)
```

`option` is a native ECharts option. Axis, grid, series, and dataZoom
indexes are stored and transmitted as the caller supplied them. The
renderer does not add or subtract 1. ECharts 0-based indexes stay 0-based.
`yAxisIndex = 1L` is transmitted as the JSON number `1`.

## Payload dataset

`vi_render()` attaches a payload dataset only when `option$dataset` is
`NULL`. When both `option$dataset` and `payload$dataset` are non-`NULL`,
`vi_render()` stops. It does not merge them and it does not overwrite
either list.

Accepted `payload$dataset` values:

- A `data.frame` or `data.table`. The renderer copies it, converts factors
  to character labels, and builds one ECharts dataset
  `{dimensions, source}` of named row lists. `dimensions` is a list so a
  one-column table stays a JSON array. `payload$id`, when set, becomes
  `dataset$id`.
- An ECharts dataset list that already has `source`, `transform`, or
  `fromDatasetId`. It is attached without rewriting `source`. A `source`
  that is itself a data frame is converted to row lists. Existing
  `dimensions` are kept. `payload$id` fills a missing dataset id. A
  different existing id stops the render.
- A list of those dataset lists. Names on that list are removed, so the
  wire value is a JSON array. Each element is prepared on its own: a
  data.frame `source` becomes named row lists, and missing `dimensions`
  are filled from that table. A child named `source` is still one dataset
  in the list when that child is itself a dataset. `payload$id` is refused
  there; each dataset carries its own id.

`roles` remains on the R payload. It is not copied into `option`.

The caller's `option` and the caller's payload dataset are left unchanged.
The widget receives a list with the dataset attached.

`NA`, `NA_real_`, `NA_integer_`, and a missing logical become JSON `null`.
`vi_render()` refuses `Inf`, `-Inf`, and `NaN` before it writes JSON,
including when those values are stored as `Date`, `POSIXct`, `difftime`,
or complex. The caller data is left unchanged. Those values are not written
as `null` or as the strings `"Inf"` and `"NaN"`.

Finite doubles are JSON numbers with 17 significant digits
(`use_signif = TRUE`) on the HTML and Shiny wire. JavaScript `JSON.parse`
restores the same binary64 value, including values near machine precision,
subnormals, and `.Machine$double.xmax`. The 16-digit htmlwidgets default
turns `1 + 2^-52` into `1`, and the 16-digit spelling of
`.Machine$double.xmax` parses as `Infinity`. `digits = NA` in jsonlite
2.0.0 prints at most 15 significant digits and is worse. The widget data
carries `TOJSON_ARGS` with `digits = 17` and
`time_format = "%Y-%m-%dT%H:%M:%OS6Z"`. htmlwidgets 1.6.4 reads that
attribute only when the serialized object has a child named `x`. That
object is `htmlwidgets:::createPayload(widget)`, which is what the HTML
script and Shiny use. A direct `htmlwidgets:::toJSON(widget$x)` call keeps
the 16-digit default: its children are `option` and `controls`, so the
attribute is not read. This package does not replace
`htmlwidgets:::toJSON`. The authoritative check is
`htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))`.

A negative zero stays a negative zero. R integers stay JSON numbers.
Integers above `2^53` are outside the exact JSON integer range. R's integer
type is 32-bit. This contract does not claim bit-identical int64
transmission.

Character values stay strings, including `"1"`, `"1+2"`, and `"true"`. A
logical stays a JSON boolean. A `Date` is a calendar day, `YYYY-MM-DD`. A
missing date is `null`. A `POSIXct` value is a UTC ISO-8601 string with six
fractional digits (`%Y-%m-%dT%H:%M:%OS6Z`). A missing time is `null`.
Quarter-seconds and millisecond times survive. An instant closer than one
microsecond can move by at most one microsecond; the POSIXct double is not
claimed to be bit-identical. A whole second is spelled with `.000000`.

## JavaScript values

htmlwidgets serializes widget data with `auto_unbox = TRUE`. A length-one
atomic vector becomes a JSON scalar. That is the correct wire form for
`yAxisIndex = 1L` and `xAxisIndex = 0L`. A length-one data array must be
a list. `vi_array(10)` returns `list(10)`, which is transmitted as `[10]`.
`vi_array()` drops names on an atomic vector and refuses a named list,
because a named list would be transmitted as a JSON object.
`vi_array(c(a = 10))` returns an unnamed `list(10)`.
`list(10, 20)` and `c(10, 20)` are already JSON arrays.

Option strings are transmitted as strings. The widget script does not walk
the option and does not evaluate strings. htmlwidgets itself records each
`htmlwidgets::JS()` value in the widget `evals` array and evaluates only
those paths before `renderValue`. A bare formatter string is absent from
`evals` and stays a string. A label formatter that should run as JavaScript
is `htmlwidgets::JS()` placed on that option field by the caller. `vi_on()`
is the only place a character handler is wrapped in `htmlwidgets::JS()`.

## Widget data

`vi_render()` returns an htmlwidget named `visualizationintelligence`.

```r
widget$x$option
widget$x$controls
```

`x$controls` on the wire uses:

```r
list(
  renderer = "canvas" | "svg",
  theme = NULL | "name",
  on = list(list(event, handler, query)),
  registerTheme = NULL | list(name, theme),
  init = NULL | named list,
  group = NULL | "group id"
)
```

`register_theme` in R is `registerTheme` on the widget. `renderer` replaces
`init$renderer` when both are set. Handlers are not copied into `option`.

There is no `x$opts` alias.

## Browser lifecycle

The widget script, in order:

1. Disposes an existing chart on that element.
2. Copies `controls.init` into the `echarts.init` option object.
3. Sets `renderer` from `controls.renderer` (`"canvas"` by default).
4. Calls `echarts.registerTheme(name, theme)` when `registerTheme` is set.
5. Calls `echarts.init(el, theme, initOpts)`. `theme` `NULL` becomes
   JavaScript `null`. The built-in theme name `"dark"` is a theme string,
   not a theme object.
6. Calls `chart.setOption(option, {notMerge: true})` with the option object
   it received. It does not clone the option through an evaluator.
7. Calls `chart.on(event, query, handler)` when `query` is a non-empty
   object. A null query, an array, or an empty object uses
   `chart.on(event, handler)`. An empty R query list is stored as `NULL`
   before it reaches the widget. Pass several handlers as
   `list(vi_on(), vi_on())`. `c()` repeats the record names and is refused.
8. Assigns `chart.group` when `group` is set. It does not call
   `echarts.connect`.
9. Resizes when the element has a positive width and height.

`resize` calls `chart.resize`. `getChart` returns the ECharts instance.

The element records `data-vi-handlers`, `data-vi-renderer`, `data-vi-theme`,
and `data-vi-group` after a successful bind. `data-vi-handlers` is the
number of handlers passed to `chart.on`.

## Shiny

`visualizationintelligenceOutput()` and `renderVisualizationintelligence()`
are the output names. They use htmlwidgets' Shiny helpers. This package
does not import shiny. A Shiny application that already has shiny can host
the widget.

## ECharts pin

`inst/htmlwidgets/lib/echarts-6.1.0/echarts.min.js`

- byte size `1121928`
- SHA-256 `126BA5A6CF814A91BB1C93274EF7AEEF4A0889F74D4BF423FEB6204EC2EFBD57`
- exactly one `version:"6.1.0"`
- Apache-2.0 header left in the file
- `LICENSE` and `NOTICE` beside the file

The widget dependency name is `echarts`, version `6.1.0`. The R package
does not load `echarts4r.js`, `echarts-gl`, or `ecStat`. Extension bundles
are a later pin, not part of 0.1.1.

## What a caller writes

Mixed bar and line, with the second series on the second value axis:

```r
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

Table supplied by the data owner, option supplied by the chart owner:

```r
payload <- vi_payload(
  data.frame(product = c("Matcha", "Walnut"), amount = c(43.3, 72.4)),
  id = "products"
)
option <- list(
  xAxis = list(type = "category"),
  yAxis = list(type = "value"),
  series = list(list(
    type = "bar",
    encode = list(x = "product", y = "amount")
  ))
)
vi_render(option, payload)
```

Click handler and an SVG renderer:

```r
vi_render(vi_chart(
  option,
  vi_controls(
    renderer = "svg",
    on = vi_on("click", "function(params){return params.name;}")
  )
))
```

Registered theme, applied by name before init:

```r
vi_render(vi_chart(
  option,
  vi_controls(
    theme = "viLab",
    register_theme = list(
      name = "viLab",
      theme = list(backgroundColor = "#102030")
    )
  )
))
```

Custom series render function, placed on the option by the caller:

```r
option$series[[1]]$renderItem <- htmlwidgets::JS(
  "function(params, api) { var p = api.coord([api.value(0), api.value(1)]); return {type:'circle', shape:{cx:p[0], cy:p[1], r:14}, style: api.style({fill:'#c3107a'})}; }"
)
```
