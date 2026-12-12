> Engine contract record. Not current user or agent instructions. Call `Discover()` and the exported constructors. Names below are internal engine history, not exported calls.

# PlotEngine public contracts and source-specific engine history

The current R/Python authoring contract is the [README](https://github.com/AdrianAntico/PlotEngine/blob/main/README.md),
[API reference](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/API.md) and [Params vocabulary](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/PARAMS-REFERENCE.md).
Typed arguments use their matching Params constructors; JavaScript arguments
use explicit JS suffixes and retain Trust authorization. Obsolete `vi_*`
spellings in the historical engine notes below identify their original source
interfaces; they are not current PlotEngine usage instructions or exported
compatibility aliases.

Scientific-value, identity, trust and native-completion invariants remain
binding. Source-specific capability statements must be read with their dated
addenda: earlier statements that there is no player clock or GL loader are
superseded by the later lifecycle contracts. The current pinned native engines
are ECharts6.1.0 and GL2.1.0. A native completion is not an atomic browser-camera
capture or compositor/offscreen qualification. The new public API does not
broaden any analytical-estimation claim.

## Product Maturity 6.0 current lifecycle addendum

This additive policy supersedes the earlier private-target/readback restriction
below for the supported opt-in matched-vertex motion path. Default 3D motion stays
off. Payload 0.1.1, update 1.0.0, configuration 0.3.0, ECharts 6.1.0 and GL 2.1.0 remain.
`PlotEngine.state(id)` reports `visual_state` (supplied,
interpolating or unavailable); during interpolation native model coordinates are
visual paint, while upstream frame metadata names the supplied target. Explicit
`state(id, true)` additionally returns `supplied_option` during interpolation,
with callback text descriptors under the existing readback policy. It allocates
that snapshot only on requested readback. `render_finished` waits for the supplied
target, not an intermediate engine finished event. Native presentation patches
settle a pending visual glide before applying the patch.

The Shiny queue reports `queued`/`waiting_for_target`, and additive `delivery`
fields distinguish waiting, applied, painted, refused/failed and `timed_out`.
The five-second monotonic deadline concerns mount waiting before execution;
a late ready target cannot bypass it. Overlapping requests retain arrival order.
`superseded` describes cancelled unfinished paint, not rollback of an applied
model or automatic coalescing of queued data. Batch partial-failure limits remain.

Removed widgets dispose their engine/observers and notify live consumers with
`disposed` (or `unmounted` plus a disposal error), `not_mounted`, and unknown
analytical metadata. R readiness is not retained across unproved ordinary
remounts or refused commands. Authored R recipes remain available after disposal
for supported rebind/update calls. A matching registered collection remains an
accepted acknowledgement under the existing frame contract. Readiness is model
application, never a completed-paint or zero-network-latency assertion.
Modern ResizeObserver browsers avoid per-static-widget global resize handlers;
the legacy fallback is not resource-qualified. Hiding connected tabs retains
engines; physical asynchronous removal requires a new instance. Explicit remount
readback identifies the previous/new engine. Newly mapped views can adopt linked
peer identities without clearing peers; explicit reset semantics are unchanged.

## Spatial visual-motion boundary

Ordinary 3D constructors set `viVisualMotion=FALSE`, so current native coordinate readback remains the supplied frame immediately after an update. `native=list(viVisualMotion="matched-vertices")` explicitly enables the renderer's visual-only glide; the mathematical-evolution example opts in. In that mode native ECharts model/callback/readback coordinates may be intermediate paint for about1500ms while supplied-frame metadata identifies the target. The private supplied-frame target is not a qualified public readback contract. Do not treat interpolated paint as additional analytical observations. Default motion remains off pending that public transition/data boundary; no payload/update contract version changes.

## Current extension-asset integration (2026-10-25)

Grok source `fec0c34f710fcf95400e0c751a02540c5203f1bb` adds the locally bundled **echarts-gl 2.1.0** extension while preserving the **ECharts 6.1.0** pin and payload **0.1.1** contract. This current development policy supersedes the historical no-GL/later-extension exclusions in the earlier sections below; those statements remain historical evidence, not current asset behavior. The extension ships with every widget, including ordinary 2D exports, enabling supported native 2D/3D live changes without asynchronous dependency installation or chart reinitialization. No D3, echarts4r binding, ecStat or remote CDN dependency is introduced.

Installed asset assertions require the exact local GL version. The supplied dimensional-evolution example actually paints WebGL and switches 2D/3D through one chart instance; 24 changes retain bounded DOM canvases (one 2D canvas plus the retained GL layer). This is scoped lifecycle evidence, not a sustained heap/GPU-memory plateau or all GL-family qualification. Ordinary exports pay the GL bundle size/parse cost. Conditional or lazy loading remains renderer-owned performance work and must retain explicit live-update behavior and offline export assets.

# PlotEngine rendering contract

Payload, controls, and chart objects remain version 0.1.1. Package 0.2.0
adds `connect`, `update`, element resize, and a placement board on that
contract. The package transmits a native Apache ECharts option to a locally
pinned ECharts 6.1.0 htmlwidget. Data preparation and chart constructors are
other owners' work. They call this contract. They do not need the echarts4r
or echarty R packages to render.

Normative source: `inst/CONTRACT.md` in the installed package
(`system.file("CONTRACT.md", package = "PlotEngine")`).

## Owners

Rendering owns:

- `R/contract.R`, `R/payload.R`, `R/widget.R`, `R/shiny.R`, `R/board.R`, `R/scene.R`, `R/composition.R`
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
  group = NULL,
  connect = NULL,
  update = NULL
)
vi_chart(option, controls = NULL)
vi_render(chart, payload = NULL, width = NULL, height = NULL, elementId = NULL)
vi_panel(chart, row = NULL, col = NULL, rowspan = 1L, colspan = 1L, height = "400px")
vi_board(panels, columns = NULL, link = NULL, min_column = "280px", gap = "16px", frame = NULL)
vi_board_html(x)
vi_tabs(charts, titles = NULL, selected = 1L, height = "400px", link = NULL)
vi_tabs_html(x)
vi_sections(
  sections, titles = NULL, columns = NULL, height = "400px",
  collapsible = TRUE, open = TRUE, link = NULL, gap = "16px",
  section_gap = "16px"
)
vi_sections_html(x)
vi_scene(
  nodes, edges = NULL, groups = NULL, annotations = NULL,
  x_range = NULL, y_range = NULL, style = NULL, title = NULL,
  transition = TRUE
)
plotengineOutput(outputId, width = "100%", height = "400px")
renderPlotEngine(expr, env = parent.frame(), quoted = FALSE)
```

`vi_render()` accepts a `vi_chart()` or a bare named ECharts option list.
A bare list uses default controls. A `vi_payload` or `vi_controls` object
passed as `chart` is refused. Objects of class `echarts4r` or `echarty`
are refused.

## Objects

Payload:

```r
list(
  contract = "plotengine.payload",
  version = "0.1.1",
  dataset = NULL,
  id = NULL,
  roles = NULL
)
```

Controls:

```r
list(
  contract = "plotengine.controls",
  version = "0.1.1",
  renderer = "canvas",
  theme = NULL,
  on = NULL,
  register_theme = NULL,
  init = NULL,
  group = NULL,
  connect = FALSE,
  update = "replace"
)
```

`connect = NULL` is stored as `FALSE`. `update = NULL` is stored as
`"replace"`. `connect = TRUE` requires `group`. The object `version` stays
`"0.1.1"`.

Chart:

```r
list(
  contract = "plotengine.chart",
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

- A `data.frame` or `data.table`. The renderer takes each column, converts
  factors to character labels, and builds one ECharts dataset
  `{dimensions, source}`. `source` is a named list of column arrays. A column
  of one value is a one-element list, so the wire stays a JSON array. A longer
  column stays that vector, including `Date`, `POSIXct`, and `difftime`.
  `dimensions` is a list so a one-column table stays a JSON array.
  `payload$id`, when set, becomes `dataset$id`. A data.table column is copied
  before it is attached, so a later `:=` update does not change the widget.
- An ECharts dataset list that already has `source`, `transform`, or
  `fromDatasetId`. A source that is already a list is attached unchanged.
  A `source` that is itself a data frame is converted to column arrays.
  Existing `dimensions` are kept. `payload$id` fills a missing dataset id. A
  different existing id stops the render.
- A list of those dataset lists. Names on that list are removed, so the
  wire value is a JSON array. Each element is prepared on its own: a
  data.frame `source` becomes column arrays, and missing `dimensions`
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

`vi_render()` returns an htmlwidget named `plotengine`.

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
  group = NULL | "group id",
  connect = false | true,
  update = "replace" | "merge" | "reset",
  replaceMerge = NULL | ["series", ...],
  registerSeries = NULL | [{name, render}, ...]
)
```

`register_theme` in R is `registerTheme` on the widget. `register_series`
in R is `registerSeries` on the widget. One painter is stored as a
one-element list so the wire is a JSON array. `render` is an
`htmlwidgets::JS()` function. A character string is refused and is not
wrapped. `vi_on()` remains the only place a character handler is wrapped
in `htmlwidgets::JS()`. `renderer` replaces `init$renderer` when both are
set. Handlers are not copied into `option`.

There is no `x$opts` alias.

## Browser lifecycle

Before merge, reset, or init, the widget calls
`echarts.registerCustomSeries(name, render)` for each `registerSeries`
record whose `render` is a function. Zero records register nothing. A
render value that is not a function is skipped and is not evaluated. The
same name on a later render replaces that painter. Names are global to the
page, as registered themes are.

The widget script, in order:

1. When `controls.update` is `"merge"` and this element already has a chart,
   calls `chart.setOption(option, {notMerge: false})` with the option it
   received, including `dataset`. A non-empty `controls.replaceMerge` array
   is passed as `replaceMerge`. It removes the handlers this widget bound
   on the previous render, binds the current handlers, reapplies group and
   connect, and skips init. Merge keeps the renderer and the theme from the
   existing chart. Merge does not omit `dataset`. Ordinary merge does not
   delete a series the new option omits. `replaceMerge` names the component
   lists that are replaced wholesale.
2. When `controls.update` is `"reset"`, a chart is already bound, and the
   renderer and theme are the ones from init, calls `chart.setOption` with
   `{notMerge: true}` on that same chart. The unread-dataset rule in step 8
   applies. Handlers, group, and connect are rebound. A renderer or theme
   change falls through to dispose and init. `replaceMerge` is not sent,
   because the whole model is replaced.
3. Otherwise disposes an existing chart on that element.
4. Copies `controls.init` into the `echarts.init` option object.
5. Sets `renderer` from `controls.renderer` (`"canvas"` by default).
6. Calls `echarts.registerTheme(name, theme)` when `registerTheme` is set.
7. Calls `echarts.init(el, theme, initOpts)`. `theme` `NULL` becomes
   JavaScript `null`. The built-in theme name `"dark"` is a theme string,
   not a theme object.
8. Calls `chart.setOption` with `{notMerge: true}`. On this replace path,
   when every series already owns `data`, `nodes`, `links`, or `edges`,
   none of those series encode a dimension by name or set `datasetIndex`
   or `datasetId`, no dataset uses `transform`, `fromDatasetId`, or
   `fromTransformResult`, and `visualMap` is absent, the object passed to
   `setOption` is a shallow copy that omits `dataset`. The widget option
   is unchanged. A series that encodes a column by name, selects a dataset,
   or has no data of its own keeps `dataset`. The script does not clone
   the option through an evaluator.
9. Calls `chart.on(event, query, handler)` when `query` is a non-empty
   object. A null query, an array, or an empty object uses
   `chart.on(event, handler)`. An empty R query list is stored as `NULL`
   before it reaches the widget. Pass several handlers as
   `list(vi_on(), vi_on())`. `c()` repeats the record names and is refused.
10. Sets `chart.group` to `group` and calls `echarts.connect(group)` when
   `connect` is true. When `connect` is false, sets `chart.group` to an empty
   string, including on a later render. ECharts links every chart whose
   `chart.group` equals a connected id. `echarts.disconnect` is not called
   from one chart, because that flag belongs to the group id.
   `data-vi-group` records the requested group name.
11. Resizes when the recorded width and height are positive. A
    `ResizeObserver` on the element calls `chart.resize` with the element's
    client width and height when both are positive. A later observation of
    the same pixel size does not call `resize` again. The htmlwidgets
    `resize` callback uses that client size when both sides are positive,
    and the width and height it was given otherwise.

`getChart` returns the ECharts instance.
The default `update` is `"replace"`, so a second `renderValue` disposes the
chart and inits a new one. `"reset"` keeps the instance when the renderer
and theme are unchanged.

The element records `data-vi-handlers`, `data-vi-renderer`, `data-vi-theme`,
`data-vi-group`, `data-vi-connect`, `data-vi-update`, `data-vi-series`, and
`data-vi-connected` after a successful bind. `data-vi-handlers` is the
number of handlers passed to `chart.on`. `data-vi-series` is the number of
custom series painters registered on that render. `data-vi-connected` is
`"true"` when that render called `echarts.connect`.

Brush selection, drill-down, and custom series stay native ECharts options
plus `vi_on()` handlers. A handler runs with the chart as `this`, so
`this.setOption(...)` can replace the visible series. The package does not
add a brush or drill constructor.

Finite doubles still use 17 significant digits on
`htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))`. The package
does not replace `htmlwidgets:::toJSON`.

## Supplied frames

`vi_prepare_frames()` and `vi_frame_data()` belong to data preparation.
This renderer does not read that object. It does not fill absent entities,
interpolate coordinates, or estimate a transition. A frame reaches the
browser as the ECharts option the chart author built for that frame.
Series `id` and data `id` in that option are the identities ECharts keeps.
A prepared `entity_index` is a caller-supplied id, and this renderer does
not renumber it.

`"reset"` replaces the model on the current chart, so entities omitted from
the new option are omitted from the model, while a caller-supplied
`universalTransition` can run. `"merge"` with `replaceMerge` replaces the
named component lists and leaves the other components in place. Coordinated
charts keep using `group` and `connect`. This package does not play a clock.

The package does not load D3 or `echarts-gl`. Supplied 2D geometry,
including a custom series `renderItem`, uses the pinned ECharts canvas or
SVG renderer. A 3D bundle remains a later pin. A series may set
`renderItem` to a name registered with `register_series`. The function
stays on the controls record. `itemPayload` is a series field the caller
supplies, and the painter reads it as `params.itemPayload`. The renderer
does not create that payload, does not wrap a character painter in
`htmlwidgets::JS()`, and does not fill geometry for an entity the frame
omits. A resize calls the painter again through the chart coordinate
system.

## Placement board

`vi_panel()`, `vi_board()`, and `vi_board_html()` place charts. They are
CSS layout. `row` and `col` are 1-based grid positions. ECharts indexes
inside each option stay the caller's 0-based values.

A board accepts a plotengine htmlwidget, a `vi_chart`, a
`vi_visualization`, or a named ECharts option list. A data frame is refused.
Every panel flows, or every panel has `row` and `col`. Mixed placement is
refused. Placed cells that cover the same grid position are refused.
Flowing panels use `rowspan` 1 and `colspan` 1.

`columns = NULL` on a placed board uses the furthest occupied column. On a
flowing board it uses `repeat(auto-fit, minmax(min_column, 1fr))`. A column
count on a flowing board uses that many equal tracks.

`link` copies each widget, sets `group` and `connect = TRUE`, and leaves
the caller's chart unchanged. A panel that already has a different group
stops the board. The same group is kept and `connect` is set on the copy.
Each cell sizes its widget to 100% of a cell whose height is the panel
height. The grid sits inside a container element, and a container query at
a board width of 720px or less stacks that grid in one column and clears
explicit `grid-column` and `grid-row`. `gap` and the flowing minimum column
are properties of that board element. `as.tags()` and `knit_print()` render
the grid. A bare board list is not spliced into the page.
`vi_layout()` remains the prepared-chart layout and is unchanged.

## Shiny

`plotengineOutput()` and `renderPlotEngine()`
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

The same painter registered once, then named by a supplied frame. A later
frame keeps the name and replaces `data`. `itemPayload` travels on the
series:

```r
painter <- htmlwidgets::JS(
  "function(params, api) { var p = api.coord([api.value(0), api.value(1)]); var q = api.coord([api.value(0) + api.value(2), api.value(1) - api.value(3)]); return {type:'rect', shape:{x:Math.min(p[0], q[0]), y:Math.min(p[1], q[1]), width:Math.abs(q[0] - p[0]), height:Math.abs(q[1] - p[1])}, style: api.style()}; }"
)
vi_render(vi_chart(
  list(
    xAxis = list(type = "value", min = 0, max = 100, show = FALSE),
    yAxis = list(type = "value", min = 0, max = 100, show = FALSE),
    series = list(list(
      type = "custom",
      id = "process",
      renderItem = "viProcess",
      itemPayload = list(lane = 8),
      data = list(list(id = "ingest", name = "Ingest", value = c(10, 80, 18, 12)))
    ))
  ),
  vi_controls(
    update = "reset",
    register_series = list(name = "viProcess", render = painter)
  )
))
```

Linked charts and a later merge:

```r
linked <- vi_controls(group = "compare", connect = TRUE, update = "merge")
vi_render(vi_chart(option, linked))
```

Brush selection is an ECharts `brush` option plus a handler:

```r
vi_render(vi_chart(
  list(
    brush = list(toolbox = list("rect", "clear")),
    toolbox = list(feature = list(brush = list(type = list("rect", "clear")))),
    xAxis = list(type = "category", data = list("Jan", "Feb", "Mar")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(10, 20, 30)))
  ),
  vi_controls(
    on = vi_on("brushSelected", "function(params){this.__viBrushBatch = params.batch ? params.batch.length : 0;}")
  )
))
```

A click handler can drill by calling `setOption` on the chart:

```r
vi_render(vi_chart(
  option,
  vi_controls(on = vi_on(
    "click",
    "function(params){this.setOption({title:{text:'drilled '+params.name}},{notMerge:false});}"
  ))
))
```

Two panels, one linked group, with the first cell spanning both rows:

```r
vi_board(list(
  vi_panel(vi_render(option), row = 1, col = 1, rowspan = 2, height = "520px"),
  vi_panel(vi_render(other), row = 1, col = 2, height = "250px"),
  vi_panel(vi_render(other), row = 2, col = 2, height = "250px")
), link = "board-link")
```

## Tabs, sections, and a supplied scene

`vi_tabs()` and `vi_sections()` place the same charts a board places. A tab
strip shows one chart and keeps the others in the page. Inactive panels use
the HTML `hidden` attribute. Choosing a tab reveals that panel, reads its
layout, and dispatches `window` `resize`, so each chart uses its client
size. A collapsible section is a `details` element. Opening or closing it
reads the layout and dispatches the same resize. `collapsible = FALSE`
renders a `section` and an `h2`. Each section is one `vi_board()`, so the
720px container query still stacks that section. `link` follows the board:
the copy receives `group` and `connect = TRUE`, and the caller's chart stays
as supplied. These objects use `plotengine.tabs` and
`plotengine.sections`, version `0.3.0`. The chart contract
stays `0.1.1`. `vi_layout()` stays the prepared-chart layout.

`vi_scene()` accepts supplied nodes, relationships, groups, and annotations
and returns a `vi_chart` of version `0.1.1`. `x` and `y` are centers.
`width` and `height` use that system. When every node supplies `x` and `y`,
those centers are kept. `layout = "layered"`, or a node that omits `x` or
`y`, places every node in layers from the supplied edges. A layered node
that omits `width` grows with its label. Nodes in one layer
keep group order, then id order. A group `parent` nests that box inside
another group. Layered placement recomputes group boxes from the placed
members and adds a label band on the top. A supplied layout keeps a supplied
group box. A straight edge is the segment between the rectangle boundaries
of its source and target. `route = "orthogonal"` leaves the facing side of
the source and enters the facing side of the target through one bend. The
painter draws an arrow at the target unless `style$arrow` is `FALSE`. An
edge `label` is an ordinal dimension. The chart registers painters
`vi.scene.node`, `vi.scene.edge`, `vi.scene.group`, and `vi.scene.note`.
Each series `renderItem` is that name. Visible text for a node, group, or
annotation is an ordinal dimension on that item's `value`. The painter
reads it with `api.ordinalRawValue`. Nodes and relationships use
`selectedMode` `"single"`, an emphasis stroke, and a tooltip. A chart in a
linked group forwards the clicked `name` with `highlight` and `select`.
`update` is `"reset"`. `transition = TRUE` sets series `universalTransition`,
`animation`, and `animationDurationUpdate`. `transition = FALSE` leaves
animation off. Series ids and data ids are the supplied ids. A later scene
that omits an id omits that entity. The function does not invent a
relationship, parse source text, or fill a missing entity. It does not load
D3 or `echarts-gl`, and it does not set `progressive` or `large`.

```r
vi_scene(
  nodes = data.frame(
    id = c("ingest", "score"),
    x = c(10, 40),
    y = c(20, 20),
    group = c("pipeline", "pipeline")
  ),
  edges = data.frame(id = "ingest-score", source = "ingest", target = "score"),
  groups = data.frame(id = "pipeline", label = "Pipeline"),
  title = "Scoring pipeline"
)

vi_scene(
  nodes = data.frame(
    id = c("orders", "join", "score"),
    group = c("sources", "prepare", "model")
  ),
  edges = data.frame(
    id = c("orders-join", "join-score"),
    source = c("orders", "join"),
    target = c("join", "score"),
    route = c("orthogonal", "orthogonal")
  ),
  groups = data.frame(
    id = c("sources", "prepare", "model"),
    label = c("Sources", "Prepare", "Model")
  ),
  layout = "layered",
  title = "Scoring pipeline"
)

vi_tabs(
  list(Intake = vi_render(option), Report = vi_render(other)),
  link = "report"
)

vi_sections(list(
  Flow = list(vi_render(option), vi_render(other)),
  Detail = vi_render(option)
), columns = 2L, link = "report")
```


## Product Completion1.1 selection and synchronization addendum

This extends the existing scene and update interfaces; payload0.1.1 and update1.0.0 remain. Scenes accept self-relationships, curved feedback and zero nodes. Empty input retains a live chart with finite display bounds; inactive groups are not assigned invented geometry. Groups are selectable and expand to supplied descendant groups/nodes. `selection` is multiple, single or none.

Identity selection supersedes earlier name-linked behavior for scenes. Scene items use stable engine names/viKey values; their readable display label is viLabel and the ordinal label dimension. Native JavaScript callbacks retain the engine context: params.name is the engine identity, params.data.viLabel is the supplied scene label. Labels, typed key values and scientific numerical observations remain unchanged. `vi_selection(chart,keys,kind,mode)` opts ordinary ungrouped primary-table Cartesian charts into the same typed identity mechanism, with one appended string dimension and unchanged column transport/scientific columns. Arbitrary transformed/grouped or native datasets need explicit mapping and are refused by this convenience interface.

`vi_select` addresses supplied single/composite node/relationship/group keys. Linked charts match typed keys regardless of labels, row order or container-local entity indexes. Selected group descendants are derived from supplied membership, never from spatial proximity. A missing selected key remains latent across frames/empty scenes and is selected on return. Explicit replace/clear/reset removes that intent across the linked group. Selection state is returned through vi_state; no historical frame data is cached.

`vi_update_many` constructs/serializes all charts before sending, preflights every browser target/engine configuration, then applies models in one event-loop turn. A common applying/applied/refused/partial batch status is inspectable. Browser acknowledgements are deferred until the batch ends; readback does not erase the last receipt. An arbitrary ECharts renderer or callback failure can occur after earlier outputs changed: the receipt names partial application, and known complete charts provide public recovery. No rollback transaction or atomic external side effect is claimed. Separate Shiny observers should wait for matching completed batch ids.

## Engine-error recovery and mount ordering

Successful ordinary updates keep their instance. Mutating engine exceptions mark recovery_required and analytical metadata uncertain; a known complete update explicitly remounts through the owned replacement lifecycle and reports old/new identities. Queued Shiny batches wait all targets up to five seconds, preserve overlapping arrival order, and refuse each output on timeout. The mount queue is bounded to256 jobs. Stale refusals never replace a newer applied receipt. See inst/UPDATE_RECOVERY.md (installed as UPDATE_RECOVERY.md) for scopes and recovery.

## Presentation-only supplied-frame updates (Product Completion 4.0)

Named presentation edits reuse the existing supplied-frame/player lifecycle.
Uniform chart-family players retain their authored frame wire and carry a compact
presentation overlay; observations, encodings, metadata and typed identities do
not enter that overlay. An acknowledged live collection receives the additive
internal `frame_style` operation on the existing update 1.0.0 transport. It applies
through the same renderer, selection restoration and acknowledgement path as a
frame seek. It does not create another chart or rendering engine.

Data, component identities/types and callback/initialization changes are excluded
from this fast path. Such edits retain the complete existing bind/compile path.
Data-dependent scene paints can also require that path. A refused live style edit
restores its R recipe. Model acknowledgement still does not assert finished paint.
The player readback `presentation` field reports authored versus path-overlay
presentation and the current override-path count. Existing public customization
arguments remain the configuration interface; path operations are transport detail.
