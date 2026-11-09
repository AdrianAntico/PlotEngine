> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Four-hour PlotEngine product sprint

Historical sprint record, bound to `7ce6c0b48c5b67cf41f34d22c7d8c702ccd5d296`. It is not current product guidance. Later composition uses `group` and `display`, and `Display`, tabs, and sections. The `vi_facet` call below belongs to this record. Current chart calls are in the README. No release promotion or blanket competitive-superiority score is asserted.

## Ordinary charts and composition

```r
library(PlotEngine)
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

Run `source(system.file("examples/NAME.R",package="PlotEngine"))` for portable displays. Owner app scripts such as phase-explorer, operating-points, supplied-forest, response-surface, supplied-density, supplied-compositions, joint-posterior, transport-3d, staged-flows and hierarchy-intervals start their own Shiny server: run their installed path with Rscript (and optional port), as shown in their corresponding README. The direct-evolution, dynamic-outputs, live-aesthetics, entity-evolution and scenario-evolution app scripts return a Shiny app object and support `shiny::runApp(system.file("examples/NAME-app.R",package="PlotEngine"))`. Do not wrap a self-running owner script in another runApp call.

| Experience | Runnable entry/app | Evidence and actual images |
| --- | --- | --- |
| Complete tabbed workspace | [R entry](examples/tabbed-workspace.R) | [run/limits](examples/tabbed-workspace/README.md) ? [source receipt](examples/tabbed-workspace/browser-results.json) ? [actual image](examples/tabbed-workspace/mobile.png) |
| Direct table/date/scenario evolution | [Shiny app](examples/direct-evolution-app.R) | [run/limits](examples/direct-evolution/README.md) ? [source receipt](examples/direct-evolution/browser-results.json) |
| Dynamic mount, batch, timeout and recovery | [Shiny app](examples/dynamic-outputs-app.R) | [run/limits](examples/dynamic-outputs/README.md) ? [source receipt](examples/dynamic-outputs/browser-results.json) |
| Scenario/time evolution | [R entry](examples/scenario-evolution.R) ? [Shiny app](examples/scenario-evolution-app.R) | [run/limits](examples/scenario-evolution/README.md) ? [source receipt](examples/scenario-evolution/browser-results.json) |
| Mixed layers, axes and uncertainty | [R entry](examples/layered-workbench.R) | [run/limits](examples/layered-workbench/README.md) ? [source receipt](examples/layered-workbench/browser-results.json) |
| Repeated entity/process selection | [R entry](examples/entity-evolution.R) ? [Shiny app](examples/entity-evolution-app.R) | [run/limits](examples/entity-evolution/README.md) ? [source receipt](examples/entity-evolution/browser-results.json) |
| Native frame builders | [R entry](examples/frame-builders.R) | [run/limits](examples/frame-builders/README.md) ? [source receipt](examples/frame-builders/browser-results.json) |
| Supplied-data facets | [R entry](examples/supplied-facets.R) | [run/limits](examples/supplied-facets/README.md) ? [source receipt](examples/supplied-facets/browser-results.json) |
| Named live customization | [Shiny app](examples/live-aesthetics-app.R) | [run/limits](examples/live-customization/README.md) ? [source receipt](examples/live-customization/aesthetics_shiny.json) |
| Identity-only boards/tabs/sections | [R entry](examples/identity-only-links.R) | [run/limits](examples/live-customization/README.md) ? [source receipt](examples/live-customization/aesthetics_shiny.json) |
| Supplied 2D/3D lifecycle | [R entry](examples/dimensional-evolution.R) | [run/limits](examples/dimensional-evolution/README.md) ? [source receipt](examples/dimensional-evolution/browser-results.json) ? [actual image](examples/dimensional-evolution/supplied-3d.png) |
| Surface maps and exact sections | [R entry](examples/surface-views.R) ? [Shiny app](examples/surface-views-app.R) | [run/limits](examples/surface-views/README.md) ? [source receipt](examples/surface-views/browser-results.json) ? [actual image](examples/surface-views/density.png) |
| Supplied interval fans | [R entry](examples/uncertainty-fan.R) ? [Shiny app](examples/uncertainty-fan-app.R) | [run/limits](examples/uncertainty-fan/README.md) ? [source receipt](examples/uncertainty-fan/browser-results.json) ? [actual image](examples/uncertainty-fan/baseline.png) |
| Supplied event-time/risk views | [R entry](examples/event-time-views.R) ? [Shiny app](examples/event-time-views-app.R) | [run/limits](examples/event-time-views/README.md) ? [source receipt](examples/event-time-views/browser-results.json) ? [actual image](examples/event-time-views/incidence.png) |
| Supplied rectangle regions | [R entry](examples/rectangle-regions.R) ? [Shiny app](examples/rectangle-regions-app.R) | [run/limits](examples/rectangle-regions/README.md) ? [source receipt](examples/rectangle-regions/browser-results.json) ? [actual image](examples/rectangle-regions/reference.png) |
| Supplied categorical estimates/intervals | [R entry](examples/supplied-forest.R) ? [Shiny app](examples/supplied-forest-app.R) | [run/limits](examples/supplied-forest/README.md) ? [source receipt](examples/supplied-forest/browser-results.json) ? [actual image](examples/supplied-forest/alternative.png) |
| Supplied phase-space evolution | [R entry](examples/phase-explorer.R) ? [Shiny app](examples/phase-explorer-app.R) | [run/limits](examples/phase-explorer/README.md) ? [source receipt](examples/phase-explorer/browser-results.json) ? [actual image](examples/phase-explorer/phase-simulated.png) |
| Supplied operating-point navigation | [R entry](examples/operating-points.R) ? [Shiny app](examples/operating-points-app.R) | [run/limits](examples/operating-points/README.md) ? [source receipt](examples/operating-points/browser-results.json) ? [actual image](examples/operating-points/model-b.png) |
| Supplied response surface/sections | [R entry](examples/response-surface.R) ? [Shiny app](examples/response-surface-app.R) | [run/limits](examples/response-surface/README.md) ? [source receipt](examples/response-surface/browser-results.json) ? [actual image](examples/response-surface/intervention.png) |
| Supplied density comparison | [R entry](examples/supplied-density.R) ? [Shiny app](examples/supplied-density-app.R) | [run/limits](examples/supplied-density/README.md) ? [source receipt](examples/supplied-density/browser-results.json) ? [actual image](examples/supplied-density/alternative.png) |
| Supplied diagnostics/observation inspection | [R entry](examples/supplied-diagnostics.R) ? [Shiny app](examples/supplied-diagnostics-app.R) | [run/limits](examples/supplied-diagnostics/README.md) ? [source receipt](examples/supplied-diagnostics/browser-results.json) ? [actual image](examples/supplied-diagnostics/model-b.png) |
| Nested analytical lineage | [R entry](examples/analytical-lineage.R) ? [Shiny app](examples/analytical-lineage-app.R) | [run/limits](examples/analytical-lineage/README.md) ? [source receipt](examples/analytical-lineage/browser-results.json) ? [actual image](examples/analytical-lineage/candidate.png) |
| Supplied ternary compositions | [R entry](examples/supplied-compositions.R) ? [Shiny app](examples/supplied-compositions-app.R) | [run/limits](examples/supplied-compositions/README.md) ? [source receipt](examples/supplied-compositions/browser-results.json) ? [actual image](examples/supplied-compositions/alternative.png) |
| Supplied joint boundaries/draws/marginals | [R entry](examples/joint-posterior.R) ? [Shiny app](examples/joint-posterior-app.R) | [run/limits](examples/joint-posterior/README.md) ? [source receipt](examples/joint-posterior/browser-results.json) ? [actual image](examples/joint-posterior/alternative.png) |
| Supplied 3D vectors/paths/particles | [R entry](examples/transport-3d.R) ? [Shiny app](examples/transport-3d-app.R) | [run/limits](examples/transport-3d/README.md) ? [source receipt](examples/transport-3d/browser-results.json) ? [actual image](examples/transport-3d/intervention.png) |
| Supplied staged cohort flows | [R entry](examples/staged-flows.R) ? [Shiny app](examples/staged-flows-app.R) | [run/limits](examples/staged-flows/README.md) ? [source receipt](examples/staged-flows/browser-results.json) ? [actual image](examples/staged-flows/edge-tooltip.png) |
| Hierarchy points with companion intervals | [R entry](examples/hierarchy-intervals.R) ? [Shiny app](examples/hierarchy-intervals-app.R) | [run/limits](examples/hierarchy-intervals/README.md) ? [source receipt](examples/hierarchy-intervals/browser-results.json) ? [actual image](examples/hierarchy-intervals/alternative.png) |
| Opt-in visual 3D motion gallery | [R example](examples/mathematical-evolution.R) | [initial](../man/figures/vi-motion-board.png) ? [mid-glide](../man/figures/vi-motion-board-mid.png) ? [landed](../man/figures/vi-motion-board-landed.png) |

Owner examples retain their own exact-source browser receipts alongside the workflow; their independent evidence is not transferred to newer commits. Existing transition-system, parameter-ensemble, scientific geometry, event-time, rectangle and surface examples remain available. No scientific states, probabilities, estimates, densities or diagnostic statistics are calculated by these workflows.

## Measured performance

For one 20,000-row / 1,000-factor-group constructor workload, replacing repeated full group scans with one indexed partition reduced median construction from **0.35s to 0.10s** and total R allocations from **322,096,152 to 2,333,216 bytes** over seven alternating samples. Native options were identical. This measures R grouping/construction, not widget/browser latency, resident peak memory or cross-package superiority. Reproduction receipt: `examples/layered-workbench/grouped-performance.json`.

## Verification snapshot

Committed `9118750f6be5eaf812ff4b5b8c5e582657ba34d5` passes R CMD check with **2,928 expectations, zero errors/warnings/skips and three notes** (LICENSE metadata, private htmlwidgets serializer, and the 3D surface data.table NSE binding). Later public increments have their own focused installed and actual browser receipts; this earlier package-wide check is not transferred to their newer source. Final-source results are recorded separately when run.

Spatial visual gliding is an explicit opt-in (`native=list(viVisualMotion="matched-vertices")`). Ordinary 3D updates keep supplied coordinate readback immediately. In opted-in motion, native model/callback coordinates can be transient paint; its broader public readback contract remains unqualified. The gallery example explicitly opts in.

## Remaining product-readiness limits

VI-UPDATE-1.0 / Issue #13 remains mandatory and open for independent exact-source product acceptance. Bounded preloaded playback, sustained memory plateau, broader concurrency/timeout/recovery, production serializer/browser coverage and full keyboard/screen-reader/contrast qualification remain material work. Native linked tooltips are positional unless selection-only mode is chosen. Native ARIA descriptions may expose internal key/stack dimensions. Every widget currently includes local GL2.1.0, with an ordinary-export size/parse cost; lazy loading remains renderer work. WebGL is required for 3D; general GL tooltip/selection and orthographic camera qualification are not claimed. No arbitrary contour rings/holes, unbounded forest endpoints, model fitting or inferred missing states. Geographic/remaining extension families remain explicit catalog roadmap items.

AnalyticsWorkstation, AutoPlots and the commercial evaluation engine are outside this sprint.
