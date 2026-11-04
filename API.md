# PlotEngine API reference

The public model is **construct Ã¢â€ â€™ configure with typed values Ã¢â€ â€™ Update existing objects**. Constructors never inspect an existing chart and silently turn into updates.

## Constructors

`Areas`, `Bar3D`, `Bars`, `Boxes`, `Calendar`, `Candles`, `Chord`, `Diagnostics`, `Distribution`, `Forest`, `Funnel`, `Gauge`, `Heatmap`, `Histogram`, `Lines`, `Network`, `Parallel`, `Path3D`, `Pie`, `Points`, `Points3D`, `Radar`, `Sankey`, `Scene`, `Sunburst`, `Surface3D`, `SurfaceViews`, `Ternary`, `Transitions`, `Tree`, `Treemap`, `Vectors`, `Vectors3D`.

Each constructor exposes its applicable Style objects as actual named arguments. Supplied columns describe observations, intervals, coordinates, graph relationships or other prepared geometry. Mathematical calculations remain upstream.

## Typed native configuration

There are 565 generated configuration constructors. `TitleStyle`, `LineStyle`, `AxisStyle`, `LegendStyle`, `TooltipStyle`, `ItemStyle` and `SeriesStyle` are ordinary callable objects with real formals. Native property spelling remains exact. Python keywords alone gain `_`; `global_` maps exactly to native `global`. R retains `global`.

Use R `names(formals(LineStyle))` / `?LineStyle`, or Python `inspect.signature(pe.LineStyle)` / `help(pe.LineStyle)`. Native declaration types and literal alternatives come from the pinned ECharts source. Nested objects are typed constructors, not arbitrary configuration dictionaries. Omission inherits existing values; explicit NULL/None clears.

Axis indexes are native zero-based indexes. `SeriesStyle(series=...)` chooses an exact authored id or unambiguous series name. A chart's direct Y vector constructs multiple independent series without extra layers.

## Layers and composition

`LineLayer`, `BarLayer`, `AreaLayer`, `ScatterLayer`, `EffectScatterLayer`, `CandlestickLayer` and `BoxplotLayer` carry supplied-column and native-axis roles. Candlestick Y columns are ordered open, close, lowest, highest; boxplot columns are minimum, Q1, median, Q3, maximum. All dimensions are supplied, never estimated. Additional native layer/application coverage remains part of the full migration; it is not declared complete.

`Display(charts, columns=2)` makes an automatic grid. `kind="tabs"` and `kind="sections"` preserve the existing alternate composition modes; grid placement is expressed by a nested board, never silently ignored. Named charts provide stable selectors; layout rows, spans, nesting and breakpoints reuse the existing composition implementation. `Update(board, view=...)` targets an explicit child/path. Shared retained styling omits the view selector. Grouped construction uses `group` and `display`.

## Retained and application updates

`Update(chart, LineStyle=...)` returns an edited retained chart. `Update(live, ...)` uses existing sparse native transport. Presentation updates preserve scientific datasets and unaffected components. R sends are asynchronous; `State(live)` reports native completion. Python receipts can be passed to the existing live handle's `wait_painted`.

`Output`, `Render`, `Live` and `State` provide the R Shiny host interface. Python `Live(chart)` serves the current retained chart or composition. Supplied-state `World`, `Play`, `Pause`, `Step`, `Rewind`, `Seek` and `Snapshot` reuse the existing lifecycle. Host-specific indexing and asynchronous boundaries are documented in the installed help; no atomic browser-camera capture is promised.

## Themes and persistence

`Theme(name, extends=..., LineStyle=..., TitleStyle=...)` creates an immutable portable value through the existing theme registry. Pass it as `theme=`. `Save` and `Open` preserve editable chart/composition archives or portable theme values. R editable chart archives use `.rds`; HTML is a separate exported snapshot. `Export` writes interactive HTML with existing local assets. `DataOnlyOption` retains the callback-free supplied-interval/diagnostic representation.

## Native callbacks and security

Executable callbacks require explicit permission: R `Trust(TRUE)` then `JS(code)`, or Python `with pe.Trust(True): pe.JS(code)`. Ordinary strings are never silently executed. Trust is not stored in archives and no saved declaration grants permission. The existing renderer, scientific mapping guards, callback admission and genuine native paint acknowledgements remain authoritative.

## Coverage and qualification

[The single native authority](inst/schema/echarts-option-6.1.0.json), [coverage inventory](inst/config/plotengine-coverage-1.0.0.json), generated code and installed signatures are independently inspectable. Coverage and qualification remain explicitly incomplete where the native source/path, semantic documentation or runtime test is pending. Generated signatures alone are not product acceptance. See [migration status](PLOTENGINE-MIGRATION.md).
