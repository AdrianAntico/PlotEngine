> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# High-level API direction: hybrid

The supported direction is familiar named constructors plus composable layers over one retained representation. This is an engineering selection based on the existing 13-task/91-cell competitive study and working implementations, not a claim that human first-use superiority has been measured. Historical study results and scores remain unchanged.

```r
library(PlotEngine)
d <- data.frame(month=c("Jan","Feb","Mar"), sales=c(12,18,16), rate=c(.2,.3,.25))
vi_bar(d, "month", "sales", labels=TRUE, legend="bottom")
vi_area(d, "month", "sales", smooth=TRUE, opacity=.35)
vi_bar(d, "month", "sales", layers=list(vi_layer("rate", "line", axis=1L)))
vi_chart_layers(d, "month", list(vi_layer("sales", "bar"),
  vi_layer("rate", "line", axis=1L, smooth=TRUE)), secondary_label="Rate")
# Existing reusable components and vi_create remain supported:
vi_create(d, "month", layers=list(vi_series("sales", "bar"),vi_series("rate", "line",axis=1L)))
# Native callback access remains unrestricted; auto transport retains object rows.
vi_bar(d, "month", "sales", native=list(tooltip=list(trigger="item",
  formatter=htmlwidgets::JS("function(p){return p.value.month + ': ' + p.value.sales;}"))))
```

Named constructors win for ordinary one-family tasks: direct data and variables, meaningful R formals and no preparation object or nested configuration. A Chart-only API makes a simple bar unnecessarily require a layer. Named-only Mixed/Overlay variants expand the vocabulary for each combination. The hybrid keeps ordinary entry points and promotes reusable components through `layers`; a single `vi_layer` has discoverable type/axis/stack/style settings. `vi_chart_layers` provides the Chart candidate's composition role without introducing case-sensitive aliases or replacing the existing `vi_plot` contract. Native `vi_chart`/`vi_render` remain the complete ECharts route, including custom series, functions, plugins and option-level features.

The existing comparison demonstrates representative tasks in maintained AutoPlots, echarts4r, echarty and pyecharts; it does not prove universal ease or visual superiority. AutoPlots' mature settings and helpers and peer idiomatic approaches remain credible. This increment removes mandatory preparation envelopes, scientific unit compatibility gates and repeated science scans for ordinary retain plotting, preserves existing APIs and adds real layers without a new evaluation framework.

## Prepared data and supplied frames

VI assumes values, estimates and analytical preparation are valid upstream. Only structure, mapping and transport safety are admitted. Dots' frame helpers retain exact supplied rows, scenario/state labels and stable entity registries. `vi_frame_chart(frames, index, x, y)` selects a one-based supplied frame and preserves its metadata. It performs no interpolation, prediction or estimation. A new R chart does not update a live browser instance.

## Incremental browser stage (VI-UPDATE-1.0)

The installed browser dependency exposes `window.PlotEngine`. External JavaScript consumers target an existing VI widget DOM id or element:

```js
const VI = window.PlotEngine;
const c = VI.getChart('plot-id');
VI.update('plot-id', {series: [{id:'sales',type:'bar',data:[12,20,17]}]});
// Explicit native replacement removes absent series; ordinary updates merge.
VI.update('plot-id', {series:[{id:'sales',type:'line',data:[12,20,17]}]},
  {replaceMerge:['series']});
VI.action('plot-id', {type:'dataZoom',start:10,end:90});
VI.append('scatter-id', {seriesIndex:0,data:[[3,6]]});
```

These call native `setOption`, `dispatchAction` and supported `appendData` on the same instance. Option functions stay functions; no callback-string evaluation is introduced. SetOption accepts native settings including notMerge/replaceMerge/lazyUpdate/silent. Runtime theme-like presentation fields can be updated as options; changing an ECharts registered initialization theme/renderer is not claimed to preserve the instance. Append is limited to inline scatter/lines, not dataset-backed plots. Update data with dataset/setOption otherwise. Native errors remain visible and targets/unsupported append inputs refuse before mutation. Callback code is supplied by the consumer and ECharts owns callback lifecycle for option functions; renderer event registration still uses vi_controls.

This is the next practical stage, not completion of Issue13. A discoverable R/Shiny message bridge, atomic scientific metadata/readback synchronization, event replacement, comprehensive state policies and independent performance/acceptance remain scheduled. Plot Studio must consume VI mechanisms rather than supply missing rendering functions. AnalyticsWorkstation and AutoPlots are unchanged.

## Performance and qualification

Profiling identified path-alias recomputation within winner-descendant scans, not data preparation, as the remaining ordinary overhead. The optimization vectorizes the exact same match predicate, computes one alias per lookup and preserves precedence, null/clear/replacement and winner reporting. No mutable data/result cache is used. Seven warm public 1000-row samples: median constructor .80s -> .13s; widget .80s -> .12s. This is a bounded R engineering measurement, not production/browser performance. Exact-source installed/browser results and remaining gaps accompany the implementation receipt.

## Exact installed outcome

Commit `cb11298ce2d3ea3535e7cff1a8d63a2d07b7e157` passes 1581 expectations, zero errors/warnings/failures/skips and the inherited LICENSE note. Eleven retained Edge cases and five new cases pass on its exact installed archive. Actual live witnesses demonstrate same-instance values, zoom/event preservation, option callbacks, axes/background, series addition/replacement/removal, exact binary64, unsupported-append/target refusal and recovery, plus three-point inline scatter append. Frame metadata readback uses zero-tolerance value/attribute equality; data.table process-specific internal pointers are not scientific values. Fresh screenshots include the mixed dual-axis chart.

The exact installed seven-sample 1000-row rerun measures median .12s construction and .12s widget creation, compared with .80s/.80s at64c445c. The earlier development pilot was .13s/.12s. Browser update timing is an observation, not a performance budget or readiness score. Two new-test development failures (an API name collision, then an incorrect expected condition class) were corrected; no production analytical tolerance was relaxed. Historical competitive scores and assessments remain preserved.

Final supplied-frame compatibility source `aebaed708f85bd8c23cf565278dd5dbe0e82c89b` additionally supports `vi_frame_chart(frames, index, x, layers=list(...))`. It passes1583 expectations and the same16 exact-installed browser cases, including frame layers; zero errors/warnings/failures/skips and the inherited LICENSE note. Timings remain attributed tocb11298, whose ordinary constructor/widget/configuration paths are unchanged by this frame-only repair. Issue13 remains incomplete.
