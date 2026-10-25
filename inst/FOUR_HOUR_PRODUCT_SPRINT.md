# Four-hour VisualizationIntelligence product sprint

Implemented source through `7ce6c0b48c5b67cf41f34d22c7d8c702ccd5d296`; main is active development. Historical acceptance remains bound to its original source. No release promotion or blanket competitive-superiority score is asserted.

## Ordinary charts and composition

```r
library(VisualizationIntelligence)
library(data.table)
d <- data.table(month=c("Jan","Feb","Mar"), revenue=c(12,18,15), rate=c(.2,.3,.25))
p <- vi_bar(d, "month", "revenue", labels=FALSE,
  layers=list(vi_layer("rate", "line", axis="right", color="#c43b52", line_type="dashed")),
  secondary_label="Supplied rate", legend="bottom")
vi_render(p)
```

Long tables can use `vi_bar(data, x, y, group="channel", stack=TRUE)`. Ordinary axis mapping accepts `axis="left"`/`"right"` or `y_axis=c("left","right")`; native numeric indexes remain available. Named layer styles include color, line type, symbol, bar width and labels. Native root/series options and JavaScript remain available. Multiple supplied interval bands and forest intervals consume supplied endpoints, not estimated statistics.

## Supplied evolution and scenarios

`vi_evolution(chart, frames)` uses supplied frame registries. Direct supplied tables also work in one call: `vi_evolution(builder, table, time="t", keys="id", scenario="model", frame_registry=registry)`. The same raw roles work in `vi_proxy` and `vi_bind_frames`, delegating one snapshot to the existing owner helper. `chart` can also be an ordinary R function receiving one supplied frame and returning a retained or native chart. The same chart works standalone, on a board, or through Shiny proxies. Time controls expose exact irregular supplied states; scenario controls and play/step remain within the selected scenario. `vi_seek(proxy,time=...,scenario=...)` uses exact supplied keys. Playback uses a uniform display interval, not scientific interpolation or elapsed-time simulation.

## Comparable panels and meaningful identity links

```r
facets <- vi_facet(function(part) vi_bar(part,"month","value",group="channel",stack=TRUE),
  by="region", data=prepared_table, columns=3, scales="fixed")
```

This partitions before construction, avoiding an invalid global chart with repeated grouped categories. Typed facet IDs, consistent group colors, shared categories/ranges and exact input-row metadata stay available. `facets$facets$charts` are ordinary charts for `vi_update_many`; match evolving panels by `facets$facets$ids`.

Use `vi_selection(chart,"entity",scope="entity")` for repeated entities. Grouped marks, absent/returning entities and nested process groups retain the same supplied identity semantics. Boards, tabs, sections and facets accept `link="observations", link_mode="selection"` to share identities without native positional tooltip/zoom actions. Default `link_mode="all"` preserves native linking; use it when the positional relationship is intended.

Existing boards/report sections can be whole tab entries: `vi_tabs(list(Overview=board, Details=sections), link="entities", link_mode="selection")`. Composed entries default to auto height; fixed-height composed entries scroll. Mobile player controls reserve their actual height without clipping the chart; removing controls restores the authored height. Tabs also provide Arrow/Home/End navigation, roving focus, labelled tab/panel relationships and a named `label=` argument through the same reveal/resize lifecycle. This is scoped keyboard usability rather than a full accessibility audit.

## Live customization without another grammar

```r
vi_update(proxy, color_by="region", size_by="mass", label_by="id",
  tooltip_fields=c("id","mass"), size_range=c(10,36))
vi_update(proxy, label_by=NULL)  # Explicit removal
```

`description=` on `vi_customize`/`vi_update` sets caller-authored accessible text; explicit NULL restores native generation. Native overrides/callbacks stay available through `native=`, `vi_patch`, `vi_events` and `vi_action`. Changes are queued; `vi_state()` reports browser acknowledgement. Full chart updates reuse the browser instance. Ordinary mappings use column transport; callback compatibility can require object rows. No Plot Studio implementation is needed for these VI capabilities.

## Runnable installed examples

Run `source(system.file("examples/NAME.R",package="VisualizationIntelligence"))` for portable displays. Owner app scripts such as phase-explorer, operating-points, supplied-forest, response-surface, supplied-density, supplied-compositions, joint-posterior, transport-3d, staged-flows and hierarchy-intervals start their own Shiny server: run their installed path with Rscript (and optional port), as shown in their corresponding README. The direct-evolution, dynamic-outputs, live-aesthetics, entity-evolution and scenario-evolution app scripts return a Shiny app object and support `shiny::runApp(system.file("examples/NAME-app.R",package="VisualizationIntelligence"))`. Do not wrap a self-running owner script in another runApp call.

| Experience | Example |
| --- | --- |
| Complete board/report workspace with shared playback and mobile sizing | `tabbed-workspace.R` |
| Direct table/date/scenario creation and Shiny rebinding | `direct-evolution-app.R` |
| Dynamically mounted outputs, batching, timeout and retry | `dynamic-outputs-app.R` |
| Supplied 2D/3D changes through one player | `dimensional-evolution.R` |
| Scenario/time/empty-state evolution | `scenario-evolution.R`, `scenario-evolution-app.R` |
| Mixed named layers and uncertainty | `layered-workbench.R` |
| Repeated/grouped process/entity selection | `entity-evolution.R`, `entity-evolution-app.R` |
| Native frame builders | `frame-builders.R` |
| Fixed/free supplied-data facets | `supplied-facets.R` |
| Identity-only boards, tabs and sections | `identity-only-links.R` |
| Named live mapping, callbacks and refusal recovery | `live-aesthetics-app.R` |
| Supplied phase trajectories/vectors and state markers | `phase-explorer.R`, `phase-explorer-app.R` |
| Supplied threshold/scenario ROC, PR and counts | `operating-points.R`, `operating-points-app.R` |
| 3D response surface, map and exact cross-sections | `response-surface.R`, `response-surface-app.R` |
| Six-panel supplied density comparison | `supplied-density.R`, `supplied-density-app.R` |
| Supplied diagnostics with reordered/absent observation identities | `supplied-diagnostics.R`, `supplied-diagnostics-app.R` |
| Nested analytical lineage with supplied changing dependencies | `analytical-lineage.R`, `analytical-lineage-app.R` |
| Supplied ternary compositions and selected component inspection | `supplied-compositions.R`, `supplied-compositions-app.R` |
| Supplied joint boundaries, original draws and marginal curves | `joint-posterior.R`, `joint-posterior-app.R` |
| Supplied 3D vector/path/particle evolution | `transport-3d.R`, `transport-3d-app.R` |
| Supplied cohort/stage flows with original counts | `staged-flows.R`, `staged-flows-app.R` |
| Supplied hierarchy point values with explicit companion intervals | `hierarchy-intervals.R`, `hierarchy-intervals-app.R` |
| Supplied categorical estimates/endpoints | `supplied-forest.R`, `supplied-forest-app.R` |

Owner examples retain their own exact-source browser receipts alongside the workflow; their independent evidence is not transferred to newer commits. Existing transition-system, parameter-ensemble, scientific geometry, event-time, rectangle and surface examples remain available. No scientific states, probabilities, estimates, densities or diagnostic statistics are calculated by these workflows.

## Measured performance

For one 20,000-row / 1,000-factor-group constructor workload, replacing repeated full group scans with one indexed partition reduced median construction from **0.35s to 0.10s** and total R allocations from **322,096,152 to 2,333,216 bytes** over seven alternating samples. Native options were identical. This measures R grouping/construction, not widget/browser latency, resident peak memory or cross-package superiority. Reproduction receipt: `examples/layered-workbench/grouped-performance.json`.

## Verification snapshot

Committed `9118750f6be5eaf812ff4b5b8c5e582657ba34d5` passes R CMD check with **2,928 expectations, zero errors/warnings/skips and three notes** (LICENSE metadata, private htmlwidgets serializer, and the 3D surface data.table NSE binding). Later public increments have their own focused installed and actual browser receipts; this earlier package-wide check is not transferred to their newer source. Final-source results are recorded separately when run.

## Remaining product-readiness limits

VI-UPDATE-1.0 / Issue #13 remains mandatory and open for independent exact-source product acceptance. Bounded preloaded playback, sustained memory plateau, broader concurrency/timeout/recovery, production serializer/browser coverage and full keyboard/screen-reader/contrast qualification remain material work. Native linked tooltips are positional unless selection-only mode is chosen. Native ARIA descriptions may expose internal key/stack dimensions. Every widget currently includes local GL2.1.0, with an ordinary-export size/parse cost; lazy loading remains renderer work. WebGL is required for 3D; general GL tooltip/selection and orthographic camera qualification are not claimed. No arbitrary contour rings/holes, unbounded forest endpoints, model fitting or inferred missing states. Geographic/remaining extension families remain explicit catalog roadmap items.

AnalyticsWorkstation, AutoPlots and the commercial evaluation engine are outside this sprint.
