# VisualizationIntelligence competitive research 1.0

Historical research record, measured on 2026-10-24. It is not current product guidance. Later constructors include Radar, Tree, Calendar, Bar3D, Ternary, Vectors, and SurfaceViews in both languages. Current calls and restrictions are in the README. FacetRows below is an AutoPlots argument, not a VisualizationIntelligence function.

This file is the Grok research record for competitive capability, human usability, ECharts 6.1.0 discovery, and the high-level API. It is source-controlled and excluded from the installed package by `.Rbuildignore` (`^tools`).

The configuration candidate that this research sits beside is the dataset round-trip on `grok/configuration-0.3.0`. The parent of the commit that adds this file is `eddffbc0e6185534d66cb65c06b9629bbdd3d6f9`. Pull request https://github.com/AdrianAntico/VisualizationIntelligence/pull/12 stays open until a maintainer authorizes a merge. Codex owns chart constructors. Dots owns data preparation and scientific acceptance. This campaign does not implement the API recommendations below and does not modify those owners' branches.

## How this was measured

The comparison uses installed packages and the official ECharts 6.1.0 release, read and executed on this machine on 2026-10-24.

| Package | Identity | Runtime |
| --- | --- | --- |
| VisualizationIntelligence | 0.3.0 candidate, repair library `C:\Users\Bizon\AppData\Local\Temp\vi-config-repair-lib` | Vendored `inst/htmlwidgets/lib/echarts-6.1.0/echarts.min.js`, 1,121,928 bytes, SHA-256 `126ba5a6cf814a91bb1c93274ef7aeef4a0889f74d4bf423feb6204ec2efbd57`. The file contains the version string `6.1.0`. Widget default renderer is `canvas` (`inst/htmlwidgets/visualizationintelligence.js`). |
| AutoPlots | 1.5.2, dated 2026-10-18, user library `C:\Users\Bizon\AppData\Local\R\win-library\4.5`. License AGPL (>= 3). Imports echarts4r. | Same runtime as the installed echarts4r. |
| echarts4r | 0.5.0, same user library. License Apache (>= 2.0). | `htmlwidgets/lib/echarts-6.0.0/echarts.min.js`, 1,117,984 bytes, SHA-256 `5b05a8b44559f756b2c40f1ef3d67095562d28cb4f5d24891b3a919cc65109da`. Version string `6.0.0`. |
| echarty | 1.7.3, dated 2026-08-10, installed for this campaign at `C:\Users\Bizon\AppData\Local\Temp\echarty-lib` with data.tree 1.2.0. License Apache (>= 2.0). | `js/echarts.min.js`, same size and SHA-256 as echarts4r's 6.0.0 file. |
| pyecharts | 2.0.4, `C:\Users\Bizon\AppData\Roaming\Python\Python312\site-packages\pyecharts`. License MIT. | No vendored ECharts build. `CurrentConfig.ONLINE_HOST` is `https://assets.pyecharts.org/assets/v5/`. |
| Apache ECharts | 6.1.0, tag commit `c5a48f5f97d23e5379720870b8444cd05b50ffb4`, released 2026-05-18. License Apache-2.0. zrender 6.1.0. | `package.json` from `https://raw.githubusercontent.com/apache/echarts/6.1.0/package.json`. |

This is an analyst walkthrough of public functions, installed files, and official documents. It is not a timed study with external participants. An earlier local timer printed values at the resolution of the clock, and those values are not a ranking. IDE autocomplete was not observed. Discoverability below is the formal argument list, the defaults, and the error text a caller actually receives.

The English examples index at `https://echarts.apache.org/examples/en/index.html` returned only the no-JavaScript shell. Series identity is taken from the 6.1.0 `package.json` chart exports. Handbook pages that did return text are cited inline.

Constructor counts are not a completeness score. echarts4r exports hundreds of `e_*` helpers, many of them proxies, themes, and graphic primitives. pyecharts exports 40 public chart classes, and that list mixes series, coordinates, containers, and WebGL. echarty exposes the native option through a short function list. AutoPlots exposes familiar chart names. Each row below says what was executed or read.

## ECharts 6.1.0 capability inventory

The 6.1.0 package exports these chart modules under `./lib/chart/`:

`bar`, `boxplot`, `candlestick`, `chord`, `custom`, `effectScatter`, `funnel`, `gauge`, `graph`, `heatmap`, `line`, `lines`, `map`, `parallel`, `pictorialBar`, `pie`, `radar`, `sankey`, `scatter`, `sunburst`, `themeRiver`, `tree`, `treemap`.

That is 23 series. The generated VisualizationIntelligence schema (`echarts` field `6.1.0`, 433 nodes) has a `SeriesOption` node for each of those 23 plus the shared `SeriesOption` and `BaseBarSeriesOption` nodes. `ChordSeriesOption` is present. Root option keys include `matrix`, `calendar`, `thumbnail`, `dataset`, `geo`, `grid`, `polar`, `radar`, `parallel`, `singleAxis`, `dataZoom`, `visualMap`, `timeline`, `graphic`, `brush`, `aria`, `toolbox`, `tooltip`, `legend`, and `title`.

Coordinate systems shipped as components: Cartesian `grid`, `polar`, `geo`, `calendar`, `matrix`, `parallel`, `radar`, and `singleAxis`. Pie, gauge, funnel, sankey, graph, treemap, sunburst, tree, chord, and themeRiver are series that carry their own layout. Since 6.0.0, the release notes say series and components can be laid out in cells of the matrix and calendar coordinate systems.

6.0.0, not 6.1.0, added the chord series, the matrix coordinate system, the 6.0 theme, and registerable custom series (`renderItem` may be a registered name plus `itemPayload`). 6.1.0 does not add a series type. Its release notes add, among other things:

- `dataMin` and `dataMax` for a nice axis extent.
- `containShape`, with bar, pictorialBar, candlestick, and boxplot kept inside the grid, including a category axis with `boundaryGap: false`. `containShape: false` restores the old overflow.
- Log axes drop non-positive values.
- `axisLabel.formatter` receives an index when used with `customValues`.
- Line `triggerEvent`. Pie label rotation `tangential-noflip`. Gauge `progress.color: 'auto'`. Radar `clockwise`. Candlestick `cursor`. Inside dataZoom `cursorGrab` and `cursorGrabbing`.
- `clip` on scatter and effectScatter in `geo`.
- `visualMap.seriesTargets`.
- `matrix.x.length` and `matrix.y.length`, and matrix `triggerEvent`.

Breaking changes against 6.0.0, from the same release notes: `tooltip.valueFormatter`'s second argument is the raw data index. `axis.startValue` no longer fills in `axis.min`. Edge bars no longer paint outside the grid unless `containShape` is false.

Dataset, from the current handbook page `https://echarts.apache.org/handbook/en/concepts/dataset/`:

- `dataset.source` may be a row-oriented two-dimensional array, an array of row objects with `dataset.dimensions`, or a column-oriented object of arrays. `seriesLayoutBy` is column or row for the two-dimensional form. The handbook says `seriesLayoutBy` is not available for the key-value column form.
- `dataset.dimensions` entries are names or objects with `name` and `type`. Documented types are `number`, `ordinal`, `time`, `float`, and `int`.
- `series.encode` maps dimensions to axes, tooltip, item name, and item id. Several series can share one dataset through `datasetIndex`.
- The same page says `series.data` remains required for non-tabular series. It names treemap, graph, and lines. It also says `appendData` for very large data is outside `dataset`.
- The same page's dataset-capable list is `line`, `bar`, `pie`, `scatter`, `effectScatter`, `parallel`, `candlestick`, `map`, `funnel`, and `custom`. This campaign did not re-audit the 6.1.0 series source to see whether later series grew dataset support. The handbook text is the citation, and it still omits chord, heatmap, boxplot, radar, gauge, sankey, sunburst, tree, treemap, graph, themeRiver, pictorialBar, and lines.

Data transform, from `https://echarts.apache.org/handbook/en/concepts/data-transform/`: built-in `filter` and `sort` live on `dataset.transform`, including piped arrays and `fromTransformResult` for multi-output transforms such as `boxplot`. External transforms register with `echarts.registerTransform`. The handbook's regression, clustering, aggregation, and histogram examples go through echarts-stat (`ecStat:regression` and related names). A minimal bundle must import `TransformComponent`. The full `echarts.min.js` used by VisualizationIntelligence is the full build.

Style, from `https://echarts.apache.org/handbook/en/concepts/style/`: `echarts.init(dom, themeName)`, `echarts.registerTheme`, a `color` palette, `itemStyle` / `lineStyle` / `areaStyle` / `label`, emphasis and blur states, and `visualMap`. Built-in theme name used in the handbook is `dark`. Other themes are separate files. Callbacks such as `symbolSize` and `label.formatter` are ordinary JavaScript functions.

Events, from `https://echarts.apache.org/handbook/en/concepts/event/`: mouse events `click`, `dblclick`, `mousedown`, `mousemove`, `mouseup`, `mouseover`, `mouseout`, `globalout`, and `contextmenu`, plus component events such as `legendselectchanged` and `datazoom`. `dispatchAction` drives highlight, downplay, and showTip. Blank-canvas clicks are zrender events from `chart.getZr()`. The component-event catalog on the API page was not copied into this record.

Rendering: the package keywords and the SVG encode fix in the 6.1.0 notes establish canvas and SVG. `package.json` also exports an SSR client and a `thumbnail` component. This campaign did not execute SSR, SVG, or thumbnail.

Extensions that are in the 6.1.0 package but outside the full bundle entry: `extension/dataTool` (including `prepareBoxplotData` and GEXF) and `extension/bmap`. They are Apache ECharts extensions, and they are not loaded by the full `echarts.min.js` widget dependency.

Extensions that are separate projects:

| Project | What it adds | License read from its `package.json` or repository | Class |
| --- | --- | --- | --- |
| echarts-gl (`ecomfe/echarts-gl`) | WebGL 3D, globe, flow | BSD-3-Clause, `LICENSE` fetched from master | External JavaScript |
| echarts-stat 1.2.0 | Regression, clustering, histogram, aggregation transforms | `"license": "BSD"` | External JavaScript, registered transform |
| echarts-wordcloud 2.1.0 | Word cloud | ISC. `peerDependencies.echarts` is `^5.0.1` | External JavaScript. Peer range stops before 6 |
| echarts-liquidfill 3.1.0 | Liquid fill | MIT. Peer `echarts` `^5.0.1` | External JavaScript. Peer range stops before 6 |
| `apache/echarts-custom-series` | liquid fill, word cloud, violin, contour, stage, segmented doughnut, bar range, line range | Apache-2.0 repository license. Public README lists those eight packages and names ECharts v6 as the minimum | Custom series registered by the extension's script |

This campaign did not install or execute those extension builds against the pinned 6.1.0 file. echarts4r vendors echarts-gl, ecStat, liquidfill, wordcloud, leaflet, violin, contour, bar range, line range, doughnut, graph-modularity, annotations, and stage next to its 6.0.0 file, plus a themes directory and mapbox. echarty's `plugins.csv` points at CDN copies, including `echarts-custom-series@main` and several `@latest` URLs. Those are wrapper decisions. They are not ECharts 6.1.0 core, and an unpinned `@main` URL is not a reproducible extension.

## Capability matrix

"Core" means the behavior is in ECharts 6.1.0. "Exposed" means this campaign found a public function or a vendored file that reaches it. "Pass-through" means the wrapper can carry a native option without a dedicated constructor.

| Capability | ECharts 6.1.0 | AutoPlots 1.5.2 | echarts4r 0.5.0 | echarty 1.7.3 | pyecharts 2.0.4 | VisualizationIntelligence 0.3.0 |
| --- | --- | --- | --- | --- | --- | --- |
| Pinned runtime | 6.1.0 release | Inherits echarts4r 6.0.0 | Vendored 6.0.0, hash above | Same 6.0.0 bytes as echarts4r | Remote v5 asset host | Vendored 6.1.0, hash above |
| First bar from a three-row frame | Native option | `Plot.Bar(dt, XVar, YVar, PreAgg=TRUE)` returned one bar series | `e_charts \|> e_bar \|> e_title` returned one bar series | `ec.init(ctype="bar")` and `series.param=list(type="bar")` returned a bar | `Bar().add_xaxis().add_yaxis()` returned one bar series | `vi_prepare_data` then `vi_bars` returned one bar series named `amount` |
| Raw frame accepted by the chart call | The option has no frame type | Yes, `dt=` | Yes, the piped data | Yes, `df=` | No frame. The caller splits columns | Refused: `vi_data_error`, `data: requires vi_prepared_data 0.1.0` |
| Missing column | JavaScript later | `undefined columns selected` | `undefined columns selected` | One-column frame plus `series.param=list(type="bar")` still returned a bar widget. Dataset names were empty | `add_yaxis(..., None)` kept `data` as `None`. `add_yaxis(..., [1])` against three categories kept `data` as `[1]`. Neither raised | `vi_chart_error`: `INVALID_CHART_SPEC: specification: Plot mappings require distinct existing primary-table columns.` The message does not name `missing` |
| Two measures on one bar call | Two series, or one dataset and two series | `YVar=c("amount","cost")` raised `subscript out of bounds` | `e_bar(amount) \|> e_line(cost)` returned `bar,line` and one y axis | A native `series` list can carry both. Not executed as a combo in this pass | `overlap` returned a bar value list plus a line of `[category, value]` pairs | `vi_compose` with two `vi_series` returned `bar,line`, `yAxisIndex` `0,1`, and two y axes |
| Dual scale | Second `yAxis` plus `yAxisIndex` | `Plot.Line(..., DualYVar="cost", PreAgg=TRUE)` returned two line series, two y axes, indexes 0 and 1. `DualYVar` is a formal on line, step, and area (`R/PlotFunctions.R`), default NULL. It is not a `Plot.Bar` formal | The combo above stayed on one y axis. `e_bar` has `y_index` and `x_index` formals, so a second scale is possible when the caller builds the axis | Pass-through in the option list | The caller builds axes. Not executed as a dual-scale case | The compose call above built the second axis |
| Dataset dimensions and row source | Handbook forms above | Not the public plotting path. AutoPlots aggregates into series data | `e_charts` maps columns into series. Dataset is available through the option, and this pass did not round-trip a dataset document | `ec.init(frame)` set `has_dataset` TRUE, default series type `scatter`, and three y axes | Columns are passed as Python lists | The candidate resolver admits dimension names, dimension objects, row objects, row arrays, keyed column arrays, a numeric array, and an original item array. See the contract section |
| Built-in filter and sort transforms | Yes, on `dataset.transform` | Not a documented AutoPlots argument in this pass | Not executed | Not executed | Not executed | The resolver already accepts `dataset.transform = list(list(type="filter"))` and refuses a bare numeric vector there. It does not register echarts-stat |
| Silent aggregation | A series plots the arrays it is given | Source defaults: `AggMethod = "mean"`. `Plot.Bar` has `PreAgg = FALSE`, so the executed call passed `PreAgg=TRUE`. `Plot.Line` has `PreAgg = TRUE` | The pipe plots the columns it is given | The dataset is passed through | The lists are passed through | Constructors refuse to aggregate. Duplicate categories on `vi_bars` fail with `DUPLICATE_CATEGORY` and tell the caller to aggregate through the data owner |
| Familiar statistical chart names | The series types above. Regression and histograms in the handbook go through echarts-stat or custom series | `Plot.ROC`, `Plot.Calibration.Line`, `Plot.Forecast*`, `Plot.Histogram`, `Plot.Box`, `Plot.CorrMatrix`, partial dependence, gains, lift, ACF, PACF, residuals, Shap, copula, word cloud, river, rose, donut, 3D bar and scatter. These names are exports. This pass executed bar and dual-axis line only | `e_histogram`, `e_lm`, `e_loess`, `e_density`, `e_boxplot`, `e_correlations`, and the GL series are exports. This pass executed `e_bar` and `e_line` | No statistical constructor. `ecStat.min.js` is a widget dependency | `Boxplot`, `HeatMap`, `Line` are classes. Statistical transforms were not executed | `vi_bars`, `vi_distribution` (histogram, density, qq), `vi_uncertainty`, `vi_diagnostic` (residuals, calibration, roc), `vi_heatmap`, `vi_candlestick`, `vi_funnel`, `vi_gauge`, `vi_sankey`, `vi_treemap`, `vi_sunburst`, `vi_network`. Histogram bars are a custom `renderItem`. Density, QQ, residuals, calibration, and ROC display supplied coordinates. The constructors do not fit a model |
| Chord, matrix, pie, radar, boxplot, parallel, map as a named constructor | All are core except matrix, which is a coordinate component | No chord or matrix export turned up in the AutoPlots NAMESPACE read. Pie, radar, box, parallel, and heatmap are exports | `e_chord`, `e_matrix`, `e_pie`, `e_radar`, `e_boxplot`, `e_parallel`, `e_map` are exports, on ECharts 6.0.0 | Pass-through `series.param` / preset. Not executed for these types | `Pie`, `Radar`, `Boxplot`, `Parallel`, `Map` are classes. No chord class in the 40-name list. `Calendar` is a class | No `vi_pie`, `vi_radar`, `vi_boxplot`, `vi_parallel`, `vi_map`, `vi_chord`, or `vi_matrix`. The 6.1.0 schema can still validate a native option that uses those types, because the nodes exist |
| 3D and WebGL | Not in the 23 chart modules. echarts-gl is separate | `Plot.BarPlot3D`, `Plot.Scatter3D`, `Plot.Copula3D` exports | Vendored `echarts-gl.min.js` and `e_bar_3d`, `e_line_3d`, `e_globe`, `e_flow_gl` | `plugins.csv` CDN `echarts-gl@2.1.0` | `Bar3D`, `Line3D`, `Lines3D`, `Scatter3D`, `Surface3D`, `Map3D`, `MapGlobe`, `GraphGL` | Not vendored. The widget dependency is the 2D full build |
| Themes | `init` theme plus `registerTheme` | `Plot.Bar` formal `EchartsTheme = "macarons"`, `Title = "Bar Plot"`, `AggMethod = "mean"`, `PreAgg = FALSE`. `Plot.Line` uses `EchartsTheme = "macarons"`, `Title = "Line Plot"`, `PreAgg = TRUE`. macarons.js is in the echarts4r theme directory | Theme JavaScript files are vendored, including `dark`, `macarons`, `vintage` | Five theme files under `themes/` | `InitOpts(theme="dark")` returned a `Bar` | `vi_theme` presets `report`, `midnight`, `paper`, `presentation`. `vi_style(..., vi_theme("midnight"))` resolved `backgroundColor` `#111827` |
| Events and callbacks | `on`, `dispatchAction`, formatter functions, `renderItem` | Inherits echarts4r | `e_on`, `e_off`, and many `e_*_p` proxies | `ecs.exec` / proxy helpers are exports. Not executed | Python callables can be embedded by pyecharts' own JS bridge. Not executed | `vi_on` accepts a JavaScript function string or `htmlwidgets::JS()`. The resolver keeps `JS_EVAL`. Histogram, uncertainty whiskers, and sankey labels already pass `htmlwidgets::JS` render or formatter functions |
| Reusable settings | A theme object or a shared option | Per-call font, title, and theme arguments | Pipe helpers (`e_theme`, `e_title`, `e_legend`) | The caller keeps an R list | `opts.*` objects | `vi_theme` plus `vi_style`, and the configuration resolver's theme, family, and reuse fragments |
| Error on a bad length or a bad type | ECharts paints or warns in the browser | Base R subscript and column errors on the cases above | Base R column error | Silent widget on a one-column frame | Silent `None` and a short series | Classed R errors before render on a raw frame, a missing column, and a non-numeric axis. Length alignment is the prepared table's row identity, which this pass did not separately break |

## Human usability

The shared frame in every executed call was:

```r
frame <- data.frame(
  product = c("Matcha", "Tea", "Cocoa"),
  amount = c(89.3, 92.1, 70),
  cost = c(20, 18, 25),
  stringsAsFactors = FALSE
)
```

### AutoPlots, the discoverability benchmark

`Plot.Bar` formals, in order: `dt`, `PreAgg`, `XVar`, `YVar`, `GroupVar`, `LabelValues`, `YVarTrans`, `XVarTrans`, `FacetRows`, `FacetCols`, `FacetLevels`, `AggMethod`, `Height`, `Width`, `Title`, `ShowLabels`, `Title.YAxis`, `Title.XAxis`, `EchartsTheme`, `MouseScroll`, `TimeLine`, `TextColor`, title font and shadow fields, axis font and rotate fields, `ContainLabel`, `Debug`. The function source defaults `PreAgg` to FALSE, `AggMethod` to `"mean"`, `Title` to `"Bar Plot"`, `EchartsTheme` to `"macarons"`, `MouseScroll` to TRUE, and `TimeLine` to TRUE. `Plot.Line` defaults `PreAgg` to TRUE and `DualYVar` to NULL.

```r
Plot.Bar(dt = frame, XVar = "product", YVar = "amount", Title = "Drinks", PreAgg = TRUE)
```

Result: class `echarts4r/htmlwidget`, one series, type `bar`.

```r
Plot.Bar(dt = frame, XVar = "product", YVar = "missing", PreAgg = TRUE)
```

Result: `undefined columns selected`.

```r
Plot.Bar(dt = frame, XVar = "product", YVar = c("amount", "cost"), PreAgg = TRUE)
```

Result: `subscript out of bounds`.

```r
Plot.Line(dt = frame, XVar = "product", YVar = "amount", DualYVar = "cost", PreAgg = TRUE)
```

Result: two `line` series, `yAxis` length 2, `yAxisIndex` 0 and 1.

What a caller can discover from the function itself: the data argument, the column arguments, faceting, aggregation, theme, and text styling are named. What the errors do: they are base R, and they do not say which argument was wrong. Two measures are not a bar-chart feature. A second scale is a named argument on line, step, and area.

### echarts4r

`e_bar` formals: `e`, `serie`, `bind`, `name`, `legend`, `y_index`, `x_index`, `coord_system`, `...`.

```r
frame |> e_charts(product) |> e_bar(amount) |> e_title("Drinks")
```

Result: class `echarts4r/htmlwidget`, one `bar` series.

```r
frame |> e_charts(product) |> e_bar(missing)
```

Result: `undefined columns selected`.

```r
frame |> e_charts(product) |> e_bar(amount) |> e_line(cost)
```

Result: series types `bar,line`, one y axis.

The pipe makes the second series obvious. The second scale does not arrive with that second series. `y_index` is discoverable on `e_bar`. The rest of the advanced surface is `...` plus a large set of `e_*` functions, including plugins that ship beside ECharts 6.0.0.

### echarty

`ec.init` formals: `df`, `preset`, `...`, `series.param`, `tl.series`, `width`, `height`.

```r
ec.init(frame)
```

Result: class `echarty/htmlwidget`, series type `scatter`, three y axes, dataset present.

```r
ec.init(frame, ctype = "bar")
ec.init(frame, series.param = list(type = "bar"))
```

Both returned a bar series.

```r
ec.init(data.frame(product = frame$product), series.param = list(type = "bar"))
```

Result: a bar widget. The dataset names printed empty. The call did not stop.

One function accepts a data.frame and a native list. The default series is scatter, which is a surprising first chart for a three-column product table. A one-column input does not explain itself. Extension scripts are selected from `plugins.csv`, including moving `@main` and `@latest` URLs.

### pyecharts

```python
Bar().add_xaxis(["Matcha", "Tea", "Cocoa"]).add_yaxis("amount", [89.3, 92.1, 70])
```

Result: series `[('bar', 'amount', [89.3, 92.1, 70])]`, categories on `xAxis[0].data`.

```python
Bar().add_xaxis(products).add_yaxis("amount", None)
Bar().add_xaxis(products).add_yaxis("amount", [1])
```

Results: `data` is `None`, then `data` is `[1]`. No exception.

```python
Bar().add_xaxis(products).add_yaxis("amount", amount).overlap(
    Line().add_xaxis(products).add_yaxis("cost", cost)
)
```

Result: bar data stays `[89.3, 92.1, 70]`. Line data becomes `[['Matcha', 20], ['Tea', 18], ['Cocoa', 25]]`.

```python
Bar(init_opts=opts.InitOpts(theme="dark"))
```

Result: class `Bar`.

The caller sees axis and series methods, and `add_yaxis` exposes stack, label, mark point, mark line, item style, encode, and dataset index. There is no data.frame. A wrong length is stored. Overlap changes the line's data shape. The page that this object renders asks the browser for the v5 asset host.

### VisualizationIntelligence

`vi_bars` formals: `data`, `x`, `y`, `stack`, `title`, `options`, `controls`.

`vi_series` formals: `y`, `type`, `axis`, `name`, `stack`, `options`. `type` is `line`, `bar`, `area`, or `scatter`. Area becomes a line with `areaStyle`. `axis` is the zero-based y axis and it sits before `name`.

```r
prepared <- vi_prepare_data(frame)
bars <- vi_bars(prepared, x = "product", y = "amount", title = "Drinks")
vi_plot_option(bars)
```

Result: class `vi_visualization/list`. Resolved series type `bar`, name `amount`, one series.

```r
vi_bars(frame, x = "product", y = "amount")
```

Result: `vi_data_error`: `data: requires vi_prepared_data 0.1.0`.

```r
vi_bars(prepared, x = "product", y = "missing")
```

Result: `vi_chart_error`: `INVALID_CHART_SPEC: specification: Plot mappings require distinct existing primary-table columns.`

```r
vi_compose(prepared, "product", list(vi_series("amount", "bar", "Amount")))
```

Result: `vi_chart_error`: `INVALID_CHART_SPEC: specification: axis must contain nonnegative native ECharts indexes.` The string `"Amount"` bound to `axis`.

```r
both <- vi_compose(
  prepared, "product",
  list(
    vi_series("amount", "bar", name = "Amount"),
    vi_series("cost", "line", axis = 1L, name = "Cost")
  ),
  title = "Both"
)
vi_plot_option(both)
```

Result: types `bar,line`, names `Amount,Cost`, `yAxisIndex` `0,1`, `yAxis` length 2.

```r
vi_plot_option(vi_style(bars, vi_theme("midnight")))
```

Result: `backgroundColor` `#111827`.

The first useful chart takes two calls, and the second call's argument names are clear. The prepare refusal is specific. The missing-column refusal is a package error and still does not name the column. The series helper's positional order turns a display name into an axis index. Once the caller uses `name=` and `axis=`, combo and dual scale both happen, which is further than the echarts4r one-liner and matches the AutoPlots `DualYVar` outcome. Theme presets are reusable objects. `vi_style` revalidates the chart before it returns.

Moving from a simple chart to a richer one is `vi_series` plus `vi_compose`, or a native option through `vi_resolve_config`. The native path can express the 6.1.0 schema. The high-level path cannot name pie, radar, chord, matrix, boxplot, or parallel. Histogram and interval geometry already use custom series render functions, so that step exists for those two shapes.

## Discoverability against AutoPlots

AutoPlots is the benchmark because a caller can type `Plot.Bar(` and see the data, the columns, the facet, the aggregate, the theme, and the text styling as named arguments. The chart name is the chart the analyst asked for.

VisualizationIntelligence's `vi_bars(` is the same shape after the data exists: `x`, `y`, `stack`, `title`. The gap is the step before that. `vi_prepare_data` is required, and its role metadata is not a formal of `vi_bars`. A caller who starts from AutoPlots muscle memory passes the frame and gets a class error. That error is recoverable because it names `vi_prepared_data 0.1.0`. It is still a second concept to learn before any rectangle is drawn.

`vi_series` is less discoverable than `Plot.Line(..., DualYVar=)`. The dual-axis argument on AutoPlots is a name. On VisualizationIntelligence the second axis is a positional integer that currently occupies the slot a person will fill with a series title.

echarts4r is discoverable as a pipe of short verbs and then undiscoverable: the advanced work disappears into `...` and into plugin functions whose ECharts version is 6.0.0. echarty is discoverable as one function and then requires the ECharts option handbook, because `ctype` and `series.param` are the customization surface. pyecharts is discoverable as methods on a class, and its failure mode is a chart that renders the wrong data rather than an error the caller can read.

Fewer exported functions do not make echarty more capable. More exported functions do not make echarts4r a complete 6.1.0 analytical interface. AutoPlots' long formal lists are a strength when they are the chart the user asked for, and they are noise when they hide base-R failures.

## Extension catalog

Classes: (1) native ECharts option, (2) custom series or registered transform, (3) external JavaScript, (4) a change to ECharts core. This campaign recommends no class 4 work. The pinned file stays the Apache 6.1.0 build.

| Priority | Opportunity | Class | Cost and burden | Performance | License | Scientific meaning | Why it is here |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | First-chart function with AutoPlots-like names, still refusing silent aggregation | 1, plus an R constructor Codex owns | Small. Argument order and a frame adapter. No new JS | Same as a bar series | Already AGPL package code | The chart displays supplied columns. Aggregation stays an explicit data-owner step | Largest usability gap in the executed probes |
| 2 | Name the missing column and reject a positional series title | 1 | Small. Message text and formal order | None | Package code | A wrong column is an identity error, and the message should carry the name | Executed `missing` and `"Amount"` failures |
| 3 | Supplied five-number boxplot as series type `boxplot` | 1 | Small constructor over a native series | Native boxplot is cheaper than a custom painter | Core Apache-2.0 | Display owner-supplied hinges. Do not compute them in the chart | `vi_uncertainty` already draws whiskers with a custom `renderItem`. Native boxplot keeps tooltip, brush, and dataZoom |
| 4 | Keep owner-supplied histogram bins | 2, already implemented | Maintenance is the render function and its tests | Custom series is appropriate for analytical bin counts | Package JS strings | Bin edges and counts arrive from the data owner. The chart must not re-bin | `vi_distribution(kind="histogram")` |
| 5 | Matrix small-multiples and a chord for a supplied relation | 1 | Medium. New constructors, examples, and a browser page | Native layout | Core | Display a supplied matrix or link table. Do not compute a correlation or a clustering inside the constructor | Core since 6.0. echarts4r already has `e_matrix` and `e_chord` on 6.0.0. VisualizationIntelligence's schema has the nodes and no constructor |
| 6 | `containShape`, `dataMin` / `dataMax`, and `visualMap.seriesTargets` as named axis and scale arguments | 1 | Small. The runtime is already 6.1.0 | Native scale | Core | Axis limits stay honest about non-positive logs and about bars that used to overflow | 6.1.0 behavior the high-level axis helper does not name |
| 7 | Violin or contour from a supplied density grid | 3, Apache `echarts-custom-series`, pinned to a release | Medium. One audited script, a registration hook, visual tests on 6.1.0 | Custom series, fine for analytical grids, poor for millions of cells | Apache-2.0 | The density is an input. Estimating it in JavaScript would move science into the widget | echarty's CSV points at `@main`, which is the wrong pin. The old wordcloud and liquidfill peers are ECharts 5 |
| 8 | Show a regression, cluster, or LOESS only as a supplied series | 1 for the line. Class 3 only if a future owner chooses `registerTransform(ecStat)` | The line is cheap. Bundling echarts-stat is a permanent dependency | A transform runs in the browser on every update | echarts-stat is BSD | The fit belongs to the statistical owner. A chart that silently fits will disagree with the owner's model | AutoPlots and echarts4r expose `e_lm` / `e_loess`. That is convenient and it is a second implementation of the statistic |
| 9 | Linked charts on a board | 1, already present as `connect` on `vi_controls` | Documentation and an example | `echarts.connect` | Core | Shared category identity, no extra statistic | Discoverability, not a missing runtime |
| 10 | WebGL 3D, maps, word cloud, liquid fill | 3 | High. Separate stacks, tile terms, and peer ranges that stop at ECharts 5 for word cloud and liquid fill | WebGL is a second renderer | echarts-gl BSD-3-Clause. wordcloud ISC. liquidfill MIT. wordcloud2.js was not relicensed in this pass | Weak for this package's analytical contract | AutoPlots and pyecharts expose them. Chasing the names does not fix the first-chart or dataset contract |

## Recommendations for the high-level API

Codex integrates constructors. Dots accepts the scientific boundary. The verification column is the check that shows the advantage, using the same frame as the probes unless a row says otherwise.

### 1. A single discoverable bar call

- Current limitation: `vi_bars(frame, x="product", y="amount")` stops with `data: requires vi_prepared_data 0.1.0` before a chart exists.
- Strongest existing alternative: AutoPlots `Plot.Bar(dt=frame, XVar="product", YVar="amount", Title="Drinks", PreAgg=TRUE)`, which returned one bar series.
- Desired advantage: a named call on a data.frame draws that bar, and a duplicate category still stops with the existing `DUPLICATE_CATEGORY` reason so aggregation cannot sneak in.
- Verification: the three-row frame renders one `bar` series named `amount`. A frame with two rows of `product="Matcha"` fails before render and the message tells the caller to aggregate explicitly. A missing `y` names the missing column.

### 2. Series titles that cannot become axis indexes

- Current limitation: `vi_series("amount", "bar", "Amount")` fails with `axis must contain nonnegative native ECharts indexes.`
- Strongest existing alternative: AutoPlots `DualYVar`, a named formal. echarts4r `y_index` is also named, after `serie`.
- Desired advantage: the positional call that analysts will type sets the display name. `axis=` remains the only way to choose a second scale.
- Verification: `vi_series("amount", "bar", "Amount")` resolves a series named `Amount` on axis 0. `vi_series("cost", "line", axis=1L, name="Cost")` stays on axis 1. The compose probe still yields `yAxisIndex` 0 and 1 and two y axes.

### 3. Errors that name the column

- Current limitation: the missing-column failure says mappings must be distinct existing columns and does not contain `missing`.
- Strongest existing alternative: none of the four competitors name the column. AutoPlots and echarts4r say `undefined columns selected`. VisualizationIntelligence at least uses its own error class.
- Desired advantage: the message contains the argument and the column, for example the field `y` and the name `missing`.
- Verification: the probe input `y="missing"` produces a `vi_chart_error` whose text contains `missing`.

### 4. Keep dual-scale composition, and make it as findable as `DualYVar`

- Current limitation: the successful dual-scale path is `vi_compose` plus `vi_series(..., axis=1L)`. `vi_bars` refuses a second axis (`BAR_AXIS_DOMAIN`).
- Strongest existing alternative: AutoPlots `Plot.Line(..., DualYVar="cost")`, executed above, two axes. echarts4r's `e_bar |> e_line` combo stayed on one axis.
- Desired advantage: a line-or-compose helper documents the second measure as a named argument, and unlike units still refuse to share an axis.
- Verification: amount and cost render as bar and line on indexes 0 and 1. A second measure with a different owner unit and no explicit axis fails with the existing unlike-units stop.

### 5. Add familiar names only where the geometry is already specified

- Current limitation: pie, radar, boxplot, parallel, chord, and matrix are core and have schema nodes, and the high-level NAMESPACE has no constructor for them. AutoPlots and echarts4r publish the everyday names.
- Strongest existing alternative: AutoPlots `Plot.Pie`, `Plot.Radar`, `Plot.Box`, `Plot.Parallel` for names. echarts4r `e_chord` and `e_matrix` for the 6.0 geometry. Their runtimes are 6.0.0, so the implementation reference is the 6.1.0 option, not their JavaScript.
- Desired advantage: `vi_pie`, `vi_radar`, `vi_boxplot`, `vi_parallel`, `vi_chord`, and a matrix layout accept supplied tables and emit the native series type. They do not compute proportions beyond the values given, do not invent a correlation, and do not invent box hinges.
- Verification: each constructor's resolved `series.type` is the native type, row order matches the input, and a missing column fails as in recommendation 3.

### 6. Let a high-level chart emit a dataset the resolver can read back

- Current limitation: before this candidate, a VisualizationIntelligence dataset option with dimension names and row-oriented `source` was refused. The high-level builders still emit per-series encode data rather than one shared `dataset`.
- Strongest existing alternative: the ECharts handbook dataset example, and echarty's `ec.init(frame)`, which placed the frame in `dataset` (default series type scatter).
- Desired advantage: one prepared table can feed several series through `dataset.source`, `dimensions`, and `series.encode`, and `vi_resolve_config` accepts that option, including an option the package itself produced.
- Verification: the dataset contract tests in `tests/testthat/test-config-schema-repair.R` stay green, and a high-level combo's resolved option round-trips through `vi_resolve_config` with the same values, types, order, and column names.

### 7. Treat plugins as a decision, not as a score

- Current limitation: the package has no 3D, word cloud, liquid, leaflet, or echarts-stat bundle. Competitors advertise those names.
- Strongest existing alternative: echarts4r's vendored plugin directory on 6.0.0, and pyecharts' 3D class list against a v5 host.
- Desired advantage: stay on the pinned 6.1.0 file. Add an external script only from the priority table, pinned, license-reviewed, and tested in the widget. Do not load `echarts-custom-series@main` or an ECharts 5 peer plugin and call it 6.1.0 support.
- Verification: the widget's echarts file hash remains `126ba5a6cf814a91bb1c93274ef7aeef4a0889f74d4bf423feb6204ec2efbd57`. A new script, if any, has its own hash in the dependency yaml and a browser page that exercises it.

### 8. Default presentation that a first chart shows without a theme manual

- Current limitation: `vi_bars` does not apply `vi_theme("report")` unless the caller wraps `vi_style`. AutoPlots applies a theme, title, and axis text from the `Plot.Bar` formals.
- Strongest existing alternative: AutoPlots' named style arguments and default theme path.
- Desired advantage: the omitted-theme chart still has the report background, type face, and axis label color, and `vi_theme("midnight")` still overrides them to `#111827`.
- Verification: `vi_plot_option` on a plain `vi_bars` result has the report background. The midnight probe still returns `#111827`. A caller-supplied `backgroundColor` in `options` still wins under the documented resolver precedence.

## Dataset round-trip contract on this candidate

The resolver work is the configuration completion this research depends on. It is not a special case for one fixture.

`vi_resolve_config` admits a supported native option that contains:

- `dataset.dimensions` as names (`"amount"`), objects (`name`, `displayName`, `type`), and a mixture. `DimensionDefinitionLoose` keeps those object keys and also has primitive `string`.
- `dataset.source` as row objects, row arrays, a named list of column arrays, a numeric array, or an original item array. `OptionSourceData` is closed and not `any`. Its alternatives, in order, are `original`, `objectRows`, `arrayRows`, `keyedColumns`, and `typedArray`.
- The same shapes when VisualizationIntelligence produced the option.

Preserved: values, R types that the transport already maps, array-versus-scalar structure, order, names, integer values, and `NA` as missing. `vi_null()` stays class `vi_null`. A length-1 character or numeric vector is not a JSON array, because htmlwidgets unboxes it, so a bare string is not a source. `c("product","amount")` is a dimension-name array and is accepted. Empty `list()` is an empty array. Keyed columns may hold a length-1 atomic. An object inside an object-row cell is refused. `Inf`, `-Inf`, and `NaN` are refused in source cells. Factors, data.frames, matrices, and integer64 stay hostile.

`MatrixDimensionCellLooseOption` gained primitives `null` and `string` by the same indexed-alias rule. That is the TypeScript `Option['value']` arm. It is locked by the schema test.

Not loosened: series `xAxisIndex` and `yAxisIndex` remain one number. `colorLayer` remains an array of color rows. Font size remains a number or a string, and an object there still fails when `allow_unknown=TRUE`. `dataset.transform` still requires transform objects. Model-finder indexes still accept a scalar, `list(0L)`, `c(0L, 1L)`, and `"all"`.

Schema generation is `tools/extract_echarts_option_schema.py`. The JSON under `inst/schema/` is generated. Five helper nodes that became unreachable (`OptionSourceDataArrayRows`, `OptionSourceDataKeyedColumns`, `OptionSourceDataObjectRows`, `OptionSourceDataOriginal`, `OptionSourceDataTypedArray`) are absent. Node count is 433.

An independent read of the diff found that the first primitive-or-object test treated a union of separate nodes as one mixed array. `tooltip.position = list(10, 20)` and `list(10, "50%")`, including `series.tooltip.position`, were rejected. The predicate now requires one referenced node to carry both primitives and keys. Dimension names, matrix cells, and `ZRColor` still match. The tooltip lists resolve again.

Qualification on the installed candidate after that fix:

- Installed suite: 115 tests, 0 failed rows, 1015 expectations.
- Headless Edge `tools/qualify_configuration.R`: `CONFIG_BROWSER OK`. The ten screenshots are byte-identical to the pre-fix candidate render, including `zoom_index` at 16,043 bytes.
- Nine historical screenshot hashes matched the qualified `eddffbc` record, including `simple` SHA-256 `10433e1bc742b692f64095f28f42f21d916fbb006b95bbf12808ef34d49303f3`.
- `zoom_index` from the candidate and from a fresh render of unmodified `eddffbc` are the same file: 16,043 bytes, SHA-256 `6185d9caebbbba36d13eeb13408cf0d6ad2dd9534626d88e7d528b07075d0320`. An older recorded zoom hash was not reproduced by that fresh `eddffbc` render. The resolved zoom option JSON was byte-identical between the two installs.

## Handoff

Codex: the high-level recommendations are proposals. The integration surface for the resolver is `vi_resolve_config` on the candidate commit. Chart constructors in `R/highlevel_*.R` were not edited. Please accept or reject the dataset option shapes against your constructor output, including a dataset you build yourself.

Dots: data preparation was not edited. The scientific boundary in the recommendations is that binning, hinges, correlations, regressions, and densities stay in the data owner. The chart displays them. Please accept or reject that split. The missing-column and duplicate-category messages are the current caller-facing contract if you want different wording.

Grok keeps pull request 12 unmerged. No Guide rescore is part of this research record.
