# PlotEngine API reference

The public model is **construct -> configure with typed values -> Update existing objects**. Constructors never inspect an existing chart and silently turn into updates.

## Constructors

`Areas`, `Bar3D`, `Bars`, `Boxes`, `Calendar`, `Candles`, `Chord`, `Diagnostics`, `Distribution`, `Forest`, `Funnel`, `Gauge`, `Heatmap`, `Histogram`, `Lines`, `Network`, `Parallel`, `Path3D`, `Pie`, `Points`, `Points3D`, `Radar`, `Sankey`, `Scene`, `Sunburst`, `Surface3D`, `SurfaceViews`, `Ternary`, `Transitions`, `Tree`, `Treemap`, `Vectors`, `Vectors3D`.

Each constructor exposes native-field configuration values as actual named arguments. Copy a typed parameter name and call the same name, recursively. Supplied columns describe observations, intervals, coordinates, graph relationships or other prepared geometry. Mathematical calculations remain upstream.

## Typed native configuration

There are 238 generated configuration constructors. `TitleParams`, `LineStyleParams`, `AxisParams`, `LegendParams`, `TooltipParams`, `ItemStyleParams` and `SeriesParams` have explicit formals. A typed parameter shares its constructor name recursively. Ordinary values such as `text`, `fontSize`, `smooth` and `showSymbol` retain simple descriptive names. Native output property spelling remains exact. Python keywords alone gain `_`; `global_` maps exactly to native `global`. R retains `global`.

Use R `names(formals(LineStyleParams))` / `?LineStyleParams`, or Python `inspect.signature(pe.LineStyleParams)` / `help(pe.LineStyleParams)`. Native declaration types and literal alternatives come from the pinned ECharts source. Nested objects are typed constructors, not arbitrary configuration dictionaries. Omission inherits existing values; explicit NULL/None clears where scientific visibility permits. Chart construction stays at the top level. Component text belongs in its typed helper: `TitleParams=TitleParams(text="Revenue", subtext="Monthly")`. A local subtext is prepended to retained scientific/source context, which cannot be hidden or silently erased. Native label templates may reference declared transported dimensions; unencoded dimensions refuse instead of producing ineffective labels.

Axis indexes are native zero-based indexes. `SeriesParams(target=...)` chooses an exact authored id or unambiguous series name. A chart's direct Y vector constructs multiple independent series without extra layers.

## Layers and composition

`LineLayer`, `BarLayer`, `AreaLayer`, `ScatterLayer`, `EffectScatterLayer`, `CandlestickLayer` and `BoxplotLayer` carry supplied-column and native-axis roles. Candlestick Y columns are ordered open, close, lowest, highest; boxplot columns are minimum, Q1, median, Q3, maximum. All dimensions are supplied, never estimated. These layers preserve supplied dimensions and validate their native context. Expert native series use `NativeChart(SeriesParams=SeriesParams(type=...))`; generated signature coverage and actual runtime/browser evidence are reported separately.

`Display(charts, columns=2)` makes an automatic grid. `kind="tabs"` and `kind="sections"` preserve the existing alternate composition modes; grid placement is expressed by a nested board, never silently ignored. Named charts provide stable selectors; layout rows, spans, nesting and breakpoints reuse the existing composition implementation. `Update(board, view=...)` targets an explicit child/path. Shared retained styling omits the view selector. Grouped construction uses `group` and `display`.

## Retained and application updates

`Update(chart, LineStyleParams=...)` returns an edited retained chart. `Update(live, ...)` uses existing sparse native transport. Presentation updates preserve scientific datasets and unaffected components. R sends are asynchronous; `State(live)` reports native completion. Python receipts can be passed to the existing live handle's `wait_painted`.

`Output`, `Render`, `Live` and `State` provide the R Shiny host interface. Python `Live(chart)` serves the current retained chart or composition. Supplied-state `World`, `Play`, `Pause`, `Step`, `Rewind`, `Seek` and `Snapshot` reuse the existing lifecycle. Host-specific indexing and asynchronous boundaries are documented in the installed help; no atomic browser-camera capture is promised.

## Themes and persistence

`Theme(name, extends=..., LineStyleParams=..., TitleParams=...)` creates an immutable portable value through the existing theme registry. Pass it as `theme=`. `Save` and `Open` preserve editable chart/composition archives or portable theme values. R editable chart archives use `.rds`; HTML is a separate exported snapshot. `Export` writes interactive HTML with existing local assets. `DataOnlyOption` retains the callback-free supplied-interval/diagnostic representation.

## Native callbacks and security

Callback arguments use a `JS` suffix, such as `TooltipParams(formatterJS=JS(code))`. Its ordinary alternative `formatter="{b}: {c}"` remains a template string; supplying both alternatives refuses. Executable callbacks still require explicit permission: R `Trust(TRUE)` then `JS(code)`, or Python `with pe.Trust(True): pe.JS(code)`. Ordinary strings are never silently executed. Trust is not stored in archives and no saved declaration grants permission. The existing renderer, scientific mapping guards, callback admission and genuine native paint acknowledgements remain authoritative.

## Coverage and qualification

[The single native authority](../../inst/schema/echarts-option-6.1.0.json), [coverage inventory](../../inst/config/plotengine-coverage-1.0.0.json), generated code and installed signatures are independently inspectable. Coverage and qualification remain explicitly incomplete where the native source/path, semantic documentation or runtime test is pending. Generated signatures alone are not product acceptance. See [migration status](MIGRATION.md).

[Full typed vocabulary and installed help](docs/PARAMS-REFERENCE.md) / [Native applicability](docs/NATIVE-NAME-CONFIGURATION.md) / [AutoPlots source capability dispositions](docs/AUTOPLOTS-CAPABILITY-COVERAGE.md).


<!-- native-domain-api -->

## Additional supplied-data plot types

`Choropleth`, `GeoPoints`, `GeoBubbles`, `GeoRoutes`, `ThemeRiver`, `PictorialBar`, `EffectScatter`, `MatrixHeatmap`, `PolarLines`, `PolarBars`, `PolarScatter`, and `FlowGL` have explicit R/Python signatures. Grouped, stacked, stepped and smoothed charts are `Bars`, `Areas` and `Lines` parameters. `MapDefinition` is the local geographic-resource utility. [Actual visuals and independent programs](docs/NATIVE-DOMAINS.md) / [source-backed capability status](../../inst/examples/plotengine/domains/CAPABILITIES.json).

These constructors retain the existing `Update`, `Display`, `Save`, `Open`, and `Export` lifecycle. Native-domain data replacement uses explicit full replacement; a presentation edit never silently resends observations. FlowGL is continuously animated, so a final paint or Snapshot acknowledgment is not synthesized or promised. Constructor-owned map identities and supplied matrix categories cannot be replaced by a style object.

## Grouped chart display configuration

Standalone `Display(charts, ...)` composes existing charts. Inside a chart constructor,
use `DisplayParams=DisplayParams(type="grid", columns=1, gap=12)` in R or
`DisplayParams=pe.DisplayParams(type="grid", columns=1, gap=12)` in Python.
The explicit fields cover single/grid/tabs/sections, diagrams, widths, ids, spacing,
responsive breakpoints, aspect ratios, panel height and the tab-strip label.
`DisplayBreakpointParams(max_width=700, layout=...)` and
`DisplayAspectParams(id="panel", ratio=1.5)` supply typed nested values.
Raw `display` strings, anonymous display lists/dictionaries, misspelled fields and
ineffective mode/field combinations refuse. Partitioning requires one supplied group
column on supported families; unrelated relationships are never inferred.
See [complete display parameters](docs/DISPLAY-PARAMS.md).
