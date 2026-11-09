> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# High-level visualization0.2.0

Start with a prepared envelope from the native data helpers. Constructors retain a copied envelope and revalidate it whenever you inspect, render or save. Scientific packages supply their results; these functions do not fit models or calculate uncertainty.

```r
library(PlotEngine)
p <- vi_prepare_data(
  data.frame(quarter=c("Q1","Q2"),actual=c(80,110),planned=c(90,100),margin=c(.18,.23)),
  metadata=list(source=list(id="supplied-quarterly-results"),units=list(
    list(ref=vi_ref("actual"),unit="USD"),
    list(ref=vi_ref("planned"),unit="USD"),
    list(ref=vi_ref("margin"),unit="ratio"))))
chart <- vi_compose(p,"quarter",list(
  vi_series("actual","bar"),
  vi_series("planned","line"),
  vi_series("margin","area",axis=1L)),title="Supplied quarterly results")
chart <- vi_reference(chart,100,series="actual",labels="Supplied target")
vi_widget(chart)
vi_style(chart,vi_theme("midnight",font_size=14))
vi_save(chart,"quarterly.html")
saveRDS(chart,"quarterly.rds") # full prepared tables, metadata and specification
restored <- readRDS("quarterly.rds")
vi_widget(restored) # revalidates before rendering
```

Saved HTML is a rendered delivery artifact; retain the RDS object for the full scientific metadata and original tables. Full HTML-to-prepared reconstruction is not promised. Native time axes plot milliseconds even though owned wire text retains six fractional timestamp digits.

For long-series output from `vi_prepare_series()`, use `vi_grouped()` to emit a separate named series per declared group. `vi_plot()` refuses multiple declared groups rather than joining them into one line. Grouped stacks use signed native stacking; numeric/time coordinates must match exactly across groups. Prepare alignment explicitly with owner-approved data helpers.

Use `vi_network()`/`vi_sankey()` for prepared node/link tables, `vi_treemap()`/`vi_sunburst()` for explicitly additive supplied hierarchies, and `vi_candlestick()`/`vi_funnel()`/`vi_gauge()`/`vi_heatmap()` for the supplied roles described in their installed help. Structural domain violations refuse; constructors do not aggregate, repair, clip, balance or infer missing values.

`vi_series()` and `vi_interval()` are reusable components, not a piping language. `vi_theme()` makes a reusable presentation object; `vi_style()` applies it to the same retained chart. `series_options`/`options` admit distinct native customization without allowing silently remapped data or axes. `vi_chart()` provides direct native ECharts option access when you deliberately need a different mapping or an unwrapped capability.

Inspect `vi_capabilities()` and `vi_capability_catalog()` for implemented subsets, exact source references, limits and the explicit roadmap. Installed working examples: `system.file("examples","capabilities-0.2.0.R",package="PlotEngine")`. See `catalog/OVERVIEW-0.2.0.md` and `benchmarks/autoplots-maintained-0.2.0.json` for coverage and actual maintained-task comparisons.
