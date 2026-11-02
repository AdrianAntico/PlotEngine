# VisualizationIntelligence gallery

Historical gallery. Not current product guidance. The `vi` and `vi-dark` themes and the family list below describe an earlier page. The current gallery is [GALLERY.md](GALLERY.md). The current first call is [README.md](README.md).

The [README](README.md) is the landing page. This file is the full gallery: every picture is an installed widget, and every example is runnable R.

A row is marked **Native** when the series is an ECharts type drawn through `vi_create` or `vi_chart`. It is marked **VI** when the package adds a theme, a layout, a supplied geometry, or a multi-chart composition on top of that engine.

## What this gallery does and does not cover

The rendering engine is Apache ECharts 6.1.0. A native option can request series types that have no dedicated constructor. A family is listed as demonstrated only when a screenshot on this page came from the installed widget.

Demonstrated native families: bar, line, scatter, pie, candlestick, heatmap, graph, treemap, sunburst, sankey, funnel, gauge, custom, radar, boxplot, calendar heatmap, and tree.

Demonstrated VI enhancements: the `vi` and `vi-dark` themes, layered process scenes, boards, tabs, sections, supplied vector fields, supplied contour paths, supplied field cross-sections, supplied interval fans, linked charts, a transition-system board, parallel-coordinate ensembles, evolution playback over supplied frames, matched-vertex motion between supplied 3D frames, and analytical boards drawn from returned Intelligence-package outputs.

Cartesian 3D is a VI adapter over ECharts-GL 2.1.0, which is vendored beside the ECharts 6.1.0 pin. The series types `surface`, `scatter3D`, and `line3D` are GL series. `vi_surface_3d()`, `vi_points_3d()`, `vi_path_3d()`, and `vi_vectors_3d()` arrange the rows you supply. A function passed to `vi_evolution()` rebuilds one of those charts for each supplied frame. Globe, bar3D, graphGL, and ray-marched volume are not included.

Not demonstrated: geographic maps (no GeoJSON is registered), globe, bar3D, graphGL, and volume rendering. Pictorial bar, theme river, and the Apache data-transform example pages are also absent. Do not read this gallery as a copy of every page at https://echarts.apache.org/examples/en/.

# VisualizationIntelligence

VisualizationIntelligence 0.3.0 draws [Apache ECharts](https://echarts.apache.org/) 6.1.0 charts from R. Pass a `data.table`, or a native ECharts option, and the installed htmlwidget renders it. The figures on this page are screenshots and one animation of that widget.

An omitted theme uses the built-in theme `vi`. `vi_controls(theme = "vi-dark")` selects the matching dark theme. A field you set replaces that default.

The [Apache ECharts example gallery](https://echarts.apache.org/examples/en/) is the rendering reference for the same engine. A VI chart is the R call below its picture: a table or a native option, the harbor theme already applied, and supplied rows left as supplied. Linked pages, scene transitions, vector fields, contour paths, and a transition-system board are ordinary public calls.

Prepared charts draw the rows, units, and currentness you supply. Fitting, binning, and missing scene entities stay with the caller. A caption such as `Source: quarters; currentness: unknown` is the metadata from the example, printed by the chart.

This development candidate uses the selected hybrid API: named constructors, composable layers and full native ECharts access. See [the public API](inst/API_DIRECTION_0_3_0.md), [live updates](inst/LIVE_UPDATE_1_0.md), [scene/selection workflows](inst/PRODUCT_COMPLETION_1_1.md) and the [capability catalog](inst/catalog/OVERVIEW-0.3.0.md). Exact engineering results and limitations are separate from release qualification; AnalyticsWorkstation integration remains a separate migration.

## Look first

Previews use one width. The light and dark cafe charts lead. Each picture is the installed widget for the example under the same name.

### Cartesian

<p>
<img src="man/figures/vi-hero.png" width="240" alt="Cafe orders: navy revenue bars and an amber visits line">
<img src="man/figures/vi-hero-dark.png" width="240" alt="The same cafe orders on the dark theme">
<img src="man/figures/vi-bars.png" width="240" alt="Actual and planned quarterly bars">
<img src="man/figures/vi-mixed.png" width="240" alt="Bars, a line, a margin band, a target line, and a peak label">
<img src="man/figures/vi-grouped.png" width="240" alt="North and South lines, with a gap in North at week 2">
<img src="man/figures/vi-zoom.png" width="240" alt="Line chart with a zoom slider and toolbox">
</p>

### Distribution and uncertainty

<p>
<img src="man/figures/vi-histogram.png" width="240" alt="Histogram of supplied ticket bins in minutes">
<img src="man/figures/vi-residuals.png" width="240" alt="Residual scatter around zero against supplied fitted values">
<img src="man/figures/vi-interval.png" width="240" alt="Estimate, observations, and a supplied prediction band">
</p>

### Partitions, flows, and measures

<p>
<img src="man/figures/vi-heatmap.png" width="240" alt="Heatmap of supplied regional differences">
<img src="man/figures/vi-candlestick.png" width="240" alt="Supplied open, close, low, and high prices">
<img src="man/figures/vi-sankey.png" width="240" alt="Sankey of supplied flows">
<img src="man/figures/vi-network.png" width="240" alt="Network laid out at supplied coordinates">
<img src="man/figures/vi-treemap.png" width="240" alt="Treemap of a supplied budget hierarchy">
<img src="man/figures/vi-sunburst.png" width="240" alt="Sunburst of the same supplied budget">
<img src="man/figures/vi-funnel.png" width="240" alt="Funnel of supplied stage volumes">
<img src="man/figures/vi-gauge.png" width="240" alt="Midnight gauge at -10 degrees Celsius">
<img src="man/figures/vi-pie.png" width="240" alt="Donut of shop, web, and wholesale orders">
<img src="man/figures/vi-custom.png" width="240" alt="Custom series drawing supplied score ranges">
</p>

### Scenes and pages

<p>
<img src="man/figures/vi-scene.png" width="240" alt="Layered scoring pipeline with orthogonal connectors">
<img src="man/figures/vi-scene.gif" width="240" alt="The scoring pipeline animating as Review appears">
<img src="man/figures/vi-board.png" width="240" alt="Board with lines, a heatmap, and a funnel">
<img src="man/figures/vi-tabs.png" width="240" alt="Tabs with Regions selected, showing the regional order lines">
<img src="man/figures/vi-sections.png" width="240" alt="Open sections: regional lines, then the scoring pipeline">
</p>

### Supplied geometry and linked views

<p>
<img src="man/figures/vi-flow.png" width="240" alt="Supplied flow arrows with two phase trajectories">
<img src="man/figures/vi-contours.png" width="240" alt="Supplied contour paths: one outer boundary and two disconnected modes">
<img src="man/figures/vi-linked.png" width="240" alt="Linked revenue bars and visits line sharing one category axis">
<img src="man/figures/vi-transitions.png" width="240" alt="Transition matrix, directed graph, holding curve, and population curve">
</p>

### Native families and ensembles

<p>
<img src="man/figures/vi-radar.png" width="240" alt="Radar of two supplied release scores">
<img src="man/figures/vi-boxplot.png" width="240" alt="Boxplots of supplied batch spreads">
<img src="man/figures/vi-calendar.png" width="240" alt="January calendar heatmap of supplied counts">
<img src="man/figures/vi-tree.png" width="240" alt="Left-to-right tree of a supplied method hierarchy">
<img src="man/figures/vi-parallel.png" width="240" alt="Parallel coordinates of a supplied parameter ensemble">
<img src="man/figures/vi-evolution.png" width="240" alt="Supplied-state bar chart with frame controls">
<img src="man/figures/vi-surface.png" width="240" alt="Supplied density grid and two cross-section lines">
<img src="man/figures/vi-fan.png" width="240" alt="Supplied interval fan and simulation trajectories">
</p>

### Cartesian 3D

<p>
<img src="man/figures/vi-surface-3d.png" width="240" alt="Supplied response surface with two modes">
<img src="man/figures/vi-surface-3d-dark.png" width="240" alt="The same response surface on the dark theme">
<img src="man/figures/vi-points-3d.png" width="240" alt="Two supplied point clouds sized and colored by a supplied column">
<img src="man/figures/vi-paths-3d.png" width="240" alt="Two supplied state paths, one orbit and one lift">
<img src="man/figures/vi-vectors-3d.png" width="240" alt="Supplied planar rotation with a mark on each endpoint">
<img src="man/figures/vi-evolution-3d.png" width="240" alt="Supplied forecast density at baseline time 1, with frame controls">
<img src="man/figures/vi-network-evolution.png" width="240" alt="Supplied Data, Fit, and Report roles with frame controls">
<img src="man/figures/vi-motion-board.png" width="240" alt="Six views of one supplied state: density, field, trajectories, process, transitions, and outcomes">
</p>

## Supplied flow field

<img src="man/figures/vi-flow.png" width="720" alt="Navy arrows for a supplied flow field, with amber and teal phase trajectories">

**VI.** Endpoints and path vertices are the rows you pass. The arrows are the segment from each start to each end. The dashed lines keep the supplied order of each trajectory. Nothing in between is filled in.

<details>
<summary>Copy this example</summary>

```r
field <- data.table::data.table(
  id = sprintf("v%02d", 1:12),
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2),
  xend = c(0.35, 1.05, 1.70, 2.45, 0.60, 1.20, 1.85, 2.40, 0.55, 1.20, 1.75, 2.40),
  yend = c(0.55, 0.65, 0.55, 0.25, 1.25, 1.25, 0.85, 0.65, 1.75, 1.45, 1.40, 1.65)
)
flow <- VisualizationIntelligence::vi_vector_field(
  field, "x", "y", "xend", "yend", id = "id",
  title = "Supplied flow field and phase trajectories",
  x_label = "State x (m)", y_label = "State y (m)",
  xlim = c(-0.2, 3.2), ylim = c(-0.2, 2.3),
  metadata = list(
    source = list(id = "illustrative upstream export"),
    currentness = "unknown",
    meaning = "Endpoints supplied by the owner. Observed A and simulated B stay separate paths."
  )
)
flow$option$title$subtext <- "Source: illustrative upstream export; currentness: unknown"
paths <- list(
  "observed A" = list(color = "#e07a2f", x = c(0.10, 0.35, 0.70, 1.05, 1.30), y = c(0.15, 0.45, 0.80, 1.02, 1.12)),
  "simulated B" = list(color = "#0e8f7a", x = c(2.90, 2.55, 2.20, 1.85, 1.60), y = c(1.90, 1.65, 1.35, 1.13, 1.05))
)
for (name in names(paths)) {
  path <- paths[[name]]
  flow$option$series[[length(flow$option$series) + 1L]] <- list(
    id = name, name = name, type = "line", smooth = FALSE,
    symbol = "circle", symbolSize = 7,
    lineStyle = list(width = 2.5, type = "dashed", color = path$color),
    itemStyle = list(color = path$color),
    data = Map(function(x, y) list(x, y), path$x, path$y)
  )
}
VisualizationIntelligence::vi_render(flow, width = 960, height = 540)
```

</details>

## Supplied contour paths

<img src="man/figures/vi-contours.png" width="720" alt="A navy outer contour and two amber inner contours that do not touch">

**VI.** Each path is the vertex order you supply, including the repeated first point that closes it. The two inner paths share a level label and stay separate polygons.

<details>
<summary>Copy this example</summary>

```r
contours <- data.table::data.table(
  path = c(rep("outer", 10), rep("mode A", 7), rep("mode B", 7)),
  level = c(rep("90% supplied mass", 10), rep("50% supplied mass", 14)),
  x = c(-2, -1.5, -0.3, 1, 2, 2.2, 1.5, 0.2, -1.1, -2,
        -1, -0.6, 0.1, 0.5, 0.2, -0.4, -1,
        0.5, 0.7, 1.25, 1.6, 1.35, 0.8, 0.5),
  y = c(-1, -2, -2.1, -1.4, -0.2, 1, 2.1, 2.3, 1.5, -1,
        -0.6, -1.1, -0.8, 0, 0.5, 0.3, -0.6,
        0.8, 0.3, 0.4, 1, 1.6, 1.5, 0.8)
)
chart <- VisualizationIntelligence::vi_contour_geometry(
  contours, "x", "y", "path", "level",
  title = "Supplied joint uncertainty: disconnected modes",
  x_label = "Parameter alpha", y_label = "Parameter beta",
  xlim = c(-2.5, 2.6), ylim = c(-2.5, 2.7),
  metadata = list(
    source = list(id = "illustrative supplied boundary export"),
    currentness = "unknown",
    uncertainty = list(meaning = "Owner-labelled boundaries. No density is calculated here.")
  )
)
chart$option$title$subtext <- "Source: illustrative supplied boundary export; currentness: unknown"
VisualizationIntelligence::vi_render(chart, width = 960, height = 540)
```

</details>

## Linked revenue and visits

<img src="man/figures/vi-linked.png" width="760" alt="Two charts of the same months, linked so a hover on one highlights the other">

**VI.** `link` puts both charts in one ECharts group and connects them. Hovering a month on either panel shows that month on the other. The picture is the resting page.

<details>
<summary>Copy this example</summary>

```r
orders <- data.table::data.table(
  month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue = c(42, 48, 45, 61, 58, 72),
  visits = c(320, 340, 300, 410, 390, 460)
)
meta <- list(
  source = list(id = "orders"), currentness = "unknown",
  units = list(
    list(ref = VisualizationIntelligence::vi_ref("revenue"), unit = "USD"),
    list(ref = VisualizationIntelligence::vi_ref("visits"), unit = "count")
  ),
  limitations = "Literal illustrative inputs for the README."
)
revenue <- VisualizationIntelligence::vi_create(
  orders, "month", "revenue", type = "bar", title = "Revenue", metadata = meta
)
visits <- VisualizationIntelligence::vi_create(
  orders, "month", "visits", type = "line", title = "Visits", metadata = meta
)
VisualizationIntelligence::vi_board_html(VisualizationIntelligence::vi_board(list(
  VisualizationIntelligence::vi_panel(revenue, height = "420px"),
  VisualizationIntelligence::vi_panel(visits, height = "420px")
), columns = 2, link = "cafe"))
```

</details>

## Supplied transition system

<img src="man/figures/vi-transitions.png" width="760" alt="Four coordinated views of one supplied transition system, focused on Active">

**VI.** One call draws the matrix, the directed graph, the holding curve, and the population curve. A focus highlights that state's outgoing edges and draws that state's curves. Explicit zeros stay visible. Pairs you leave out stay out.

<details>
<summary>Copy this example</summary>

```r
states <- data.table::data.table(
  id = c("active", "paused", "completed"),
  label = c("Active", "Paused", "Completed")
)
transitions <- data.table::data.table(
  from = c("active", "active", "active", "paused", "paused", "paused", "completed"),
  to = c("active", "paused", "completed", "active", "paused", "completed", "completed"),
  value = c(0.7, 0.3, 0, 0.2, 0.6, 0.2, 1)
)
holding <- data.table::data.table(
  state = c("active", "active", "active", "active", "paused", "paused", "paused", "paused"),
  duration = c(0, 0.5, 2, 5, 0, 0.5, 2, 5),
  value = c(0, 0.4, 0.22, 0.03, 0, 0.1, 0.3, 0.12)
)
populations <- data.table::data.table(
  state = rep(c("active", "paused", "completed"), each = 4),
  time = rep(c(0, 1, 2.5, 5), 3),
  value = c(100, 70, 52, 36, 0, 30, 34, 28, 0, 0, 14, 36)
)
views <- VisualizationIntelligence::vi_transition_views(
  states, transitions, holding, populations,
  focus = "active",
  value_label = "Supplied interval probability",
  holding_label = "Supplied density",
  population_label = "Supplied population",
  time_label = "Elapsed days",
  value_limits = c(0, 1),
  metadata = list(
    source = list(id = "illustrative upstream export"),
    currentness = "unknown",
    meaning = "Supplied probabilities, densities, and counts. Absent pairs stay absent."
  )
)
VisualizationIntelligence::vi_board_html(
  VisualizationIntelligence::vi_board(views, columns = 2)
)
```

</details>

## Native families and a parallel ensemble

**Native.** Radar, boxplot, calendar heatmap, and tree are ordinary ECharts series. The harbor theme supplies the type, the ink, and the spacing. A field in the option replaces that default.

<img src="man/figures/vi-radar.png" width="720" alt="Navy and amber radar of Clarity, Coverage, Stability, Speed, and Fit">

Two supplied score vectors. The fill is the series color at low opacity.

<details>
<summary>Copy this example</summary>

```r
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_chart(list(
  title = list(text = "Supplied review scores"),
  legend = list(top = 36),
  radar = list(
    center = c("50%", "58%"), radius = "78%",
    indicator = lapply(c("Clarity", "Coverage", "Stability", "Speed", "Fit"), function(name) {
      list(name = name, max = 100)
    })
  ),
  series = list(list(
    type = "radar", symbolSize = 7,
    lineStyle = list(width = 2),
    areaStyle = list(opacity = 0.16),
    data = list(
      list(value = c(82, 74, 91, 68, 88), name = "Release A"),
      list(value = c(70, 86, 77, 80, 73), name = "Release B")
    )
  ))
)), width = 720, height = 460)
```

</details>

<img src="man/figures/vi-boxplot.png" width="720" alt="Three boxplots of supplied five-number summaries in minutes">

Five numbers per batch. The chart does not compute quartiles from raw rows.

<details>
<summary>Copy this example</summary>

```r
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_chart(list(
  title = list(text = "Supplied batch spreads"),
  grid = list(left = 48, right = 24, top = 72, bottom = 40),
  xAxis = list(type = "category", data = list("North", "Central", "South")),
  yAxis = list(type = "value", name = "Minutes"),
  series = list(list(
    type = "boxplot",
    data = list(
      c(12, 18, 24, 31, 44),
      c(9, 16, 22, 29, 40),
      c(14, 21, 27, 36, 52)
    )
  ))
)), width = 720, height = 480)
```

</details>

<img src="man/figures/vi-calendar.png" width="760" alt="January 2026 calendar heatmap in the harbor scale">

One count per supplied day. Days you leave out stay blank.

<details>
<summary>Copy this example</summary>

```r
days <- as.Date("2026-01-01") + 0:30
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_chart(list(
  title = list(text = "Supplied January counts"),
  visualMap = list(
    min = 0, max = 12, calculable = FALSE, orient = "horizontal",
    left = "center", bottom = 8,
    inRange = list(color = c("#e8eef6", "#1d4e89"))
  ),
  calendar = list(
    range = "2026-01", top = 64, left = 64, right = 20, bottom = 52,
    cellSize = list("auto", 28), yearLabel = list(margin = 40)
  ),
  series = list(list(
    type = "heatmap", coordinateSystem = "calendar",
    data = lapply(seq_along(days), function(i) {
      list(as.character(days[[i]]), as.integer((i * 3) %% 13))
    })
  ))
)), width = 760, height = 360)
```

</details>

<img src="man/figures/vi-tree.png" width="720" alt="Method tree with the root label to the left of its node">

The root label sits to the left of the node. Leaf labels sit to the right. The hierarchy is the list you pass.

<details>
<summary>Copy this example</summary>

```r
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_chart(list(
  title = list(text = "Supplied method tree"),
  series = list(list(
    type = "tree", left = 108, right = 120, top = 64, bottom = 28,
    symbol = "circle", symbolSize = 12, orient = "LR", expandAndCollapse = FALSE,
    label = list(position = "left", verticalAlign = "middle", align = "right", distance = 10),
    leaves = list(label = list(
      position = "right", verticalAlign = "middle", align = "left", distance = 10
    )),
    data = list(list(name = "Model", children = list(
      list(name = "Linear", children = list(list(name = "OLS"), list(name = "Ridge"))),
      list(name = "Tree", children = list(list(name = "Boosted"), list(name = "Bagged")))
    )))
  ))
)), width = 720, height = 420)
```

</details>

**VI.** Parallel coordinates for a supplied ensemble. Axis scales are the display mapping. The numbers on the rows are unchanged.

<img src="man/figures/vi-parallel.png" width="760" alt="Eight supplied draws on alpha, beta, and gamma, split into cohorts A and B">

<details>
<summary>Copy this example</summary>

```r
ensemble <- data.table::data.table(
  draw = sprintf("d%02d", 1:8),
  cohort = rep(c("A", "B"), each = 4),
  alpha = c(0.2, 0.4, 0.55, 0.7, 0.35, 0.5, 0.62, 0.8),
  beta = c(1.1, 0.9, 1.4, 1.2, 0.7, 0.85, 1.05, 0.6),
  gamma = c(3, 4, 3.5, 5, 2.5, 3.2, 4.4, 3.8)
)
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_parallel(
  ensemble, c("alpha", "beta", "gamma"), id = "draw", group = "cohort",
  title = "Supplied parameter ensemble",
  labels = c("alpha", "beta", "gamma")
), width = 760, height = 460)
```

</details>

## Evolution over supplied frames

**VI.** `vi_evolution()` plays the frames you register. The picture is frame 1, with the controls that seek the other two. Frame 2 is an explicit empty state: time 2 is in the registry and has no rows. The player does not fill it.

<img src="man/figures/vi-evolution.png" width="720" alt="Bar chart of supplied states with Previous, Play, and Next controls">

<details>
<summary>Copy this example</summary>

```r
states <- data.frame(
  time = c(1L, 1L, 3L, 3L), id = c("A", "B", "A", "C"), value = c(2, 4, 6, 8)
)
frames <- VisualizationIntelligence::vi_prepare_frames(
  states, "time", "id", frame_registry = data.frame(time = 1:3)
)
chart <- VisualizationIntelligence::vi_selection(
  VisualizationIntelligence::vi_bar(
    VisualizationIntelligence::vi_frame_data(frames, 1),
    "id", "value", title = "Supplied states", x_label = "State", y_label = "Value"
  ),
  "id"
)
VisualizationIntelligence::vi_evolution(
  chart, frames,
  labels = c("Initial", "Empty supplied state", "Recovery"),
  interval = 800, width = 720, height = 440
)
```

</details>

## Supplied field and cross-sections

**VI.** `vi_surface_views()` draws the supplied grid and the two selected lines. The rate 0.3 / shift 0 cell is absent, so that cross-section breaks. The rate 0.1 / shift -1 cell is an explicit missing value, not a zero. Nothing is interpolated.

<img src="man/figures/vi-surface.png" width="760" alt="Supplied density grid with the selected row and column outlined, and the two cross-section lines">

<details>
<summary>Copy this example</summary>

```r
field <- data.table::data.table(
  rate = c(0.1, 0.2, 0.3, 0.4, 0.5, 0.1, 0.2, 0.3, 0.4, 0.5, 0.1, 0.2, 0.4, 0.5,
    0.1, 0.2, 0.3, 0.4, 0.5, 0.1, 0.2, 0.3, 0.4, 0.5),
  shift = c(-2, -2, -2, -2, -2, -1, -1, -1, -1, -1, 0, 0, 0, 0,
    1, 1, 1, 1, 1, 2, 2, 2, 2, 2),
  value = c(0, 0.02, 0.04, 0.03, 0, NA, 0.15, 0.32, 0.18, 0.04, 0.06, 0.28, 0.36, 0.08,
    0.02, 0.12, 0.27, 0.2, 0.06, 0, 0.01, 0.05, 0.04, 0.01)
)
views <- VisualizationIntelligence::vi_surface_views(
  field, "rate", "shift", "value",
  x_values = c(0.1, 0.2, 0.3, 0.4, 0.5), y_values = c(-2, -1, 0, 1, 2),
  at_x = 0.3, at_y = 0,
  x_label = "Supplied rate", y_label = "Supplied shift",
  value_label = "Supplied joint density", domain = c(0, 0.6),
  palette = c("#f1f5f9", "#60a5fa", "#172554")
)
VisualizationIntelligence::vi_board_html(
  VisualizationIntelligence::vi_board(views, columns = 1)
)
```

</details>

## Supplied interval fan

**VI.** `vi_interval_fan()` draws the interval endpoints you supply. The bands connect adjacent rows. The trajectories underneath are a separate supplied table. The package does not estimate quantiles or fill a path.

<img src="man/figures/vi-fan.png" width="760" alt="Supplied 90 and 50 percent interval bands above three supplied trajectories">

<details>
<summary>Copy this example</summary>

```r
summary <- data.table::data.table(
  time = c(0, 0.5, 2, 5, 9),
  estimate = c(10, 12, 16, 21, 25),
  lower90 = c(7, 8, 9, 10, 8),
  upper90 = c(14, 17, 24, 35, 44),
  lower50 = c(9, 10, 13, 16, 18),
  upper50 = c(12, 14, 20, 28, 34)
)
paths <- data.table::data.table(
  draw = rep(c("draw-1", "draw-2", "draw-3"), each = 5),
  time = rep(c(0, 0.5, 2, 5, 9), 3),
  value = c(10, 11, 14, 17, 20, 10, 13, 18, 24, 32, 10, 12, 17, 22, 27)
)
interval <- function(id, lo, hi, level) {
  list(
    id = id, target = VisualizationIntelligence::vi_ref("estimate"),
    lower = VisualizationIntelligence::vi_ref(lo), upper = VisualizationIntelligence::vi_ref(hi),
    kind = "prediction", level = level
  )
}
prepared <- VisualizationIntelligence::vi_prepare_data(summary, list(
  source = list(id = "illustrative supplied scenario results"),
  uncertainty = list(
    interval("outer", "lower90", "upper90", 0.9),
    interval("central", "lower50", "upper50", 0.5)
  )
))
fan <- VisualizationIntelligence::vi_interval_fan(
  prepared, "time", "estimate", c("outer", "central"),
  title = "Supplied predictive intervals",
  palette = c("#64748b", "#2563eb"),
  native = list(
    xAxis = list(name = "Supplied time (days)", min = 0, max = 9),
    yAxis = list(min = 0, max = 45)
  )
)
trajectories <- VisualizationIntelligence::vi_line(
  paths, "time", "value", group = "draw",
  title = "Supplied simulation trajectories",
  x_label = "Supplied time (days)", y_label = "Supplied value (units)",
  x_min = 0, x_max = 9, y_min = 0, y_max = 45
)
VisualizationIntelligence::vi_board_html(
  VisualizationIntelligence::vi_board(list(fan = fan, trajectories = trajectories), columns = 1)
)
```

</details>

## Supplied spatial states

**VI, on ECharts-GL.** These constructors return a `vi_chart`. A field you pass through `native` replaces the matching default. Dragging rotates the box, the wheel zooms, and a frame that repeats the authored camera keeps the pose you are holding. The package does not fit a surface, estimate a density, or insert vertices.

The z title is drawn on the axis. The x and y titles sit in the margin: the GL name offset for those two axes falls inside the box. The box is a cube in view space. Set `xlim`, `ylim`, and `zlim` when the columns share a unit and a small range should stay small. A surface requires one complete rectangular grid, in first-appearance x and y order. A missing or repeated pair is refused. A registered empty frame draws the axes and omits the series.

### Response surface

<img src="man/figures/vi-surface-3d.png" width="720" alt="Supplied response surface, light theme, two modes colored from navy to amber">

<img src="man/figures/vi-surface-3d-dark.png" width="720" alt="The same supplied response surface on vi-dark">

**VI.** `vi_surface_3d()` colors by the supplied z column. The wireframe is the supplied grid. The second picture is `vi_controls(theme = "vi-dark")`.

<details>
<summary>Copy this example</summary>

```r
xs <- seq(-3, 3, length.out = 41)
ys <- seq(-3, 3, length.out = 41)
response <- data.table::CJ(x = xs, y = ys, sorted = FALSE)
response[, z := exp(-((x - 1)^2 + (y + 0.4)^2) / 0.8) +
  0.65 * exp(-((x + 1.1)^2 + (y - 0.9)^2) / 1.1)]
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_surface_3d(
  response, "x", "y", "z",
  title = "Supplied response",
  x_label = "Parameter 1", y_label = "Parameter 2", z_label = "Response"
), width = 960, height = 640)
```

</details>

### Point cloud

<img src="man/figures/vi-points-3d.png" width="720" alt="Two supplied clusters, point size and color taken from a supplied density column">

**VI.** `vi_points_3d()` draws one mark per supplied row. `size_range` is a linear visual scale of that column. `size_range = NULL` uses the column as pixel size. Neither scale estimates a volume.

<details>
<summary>Copy this example</summary>

```r
k <- seq_len(280)
ang <- k * 0.41
rad <- (k %% 40) / 40
cloud <- data.table::data.table(
  x = c(1 + rad * cos(ang), -1.1 + rad * 0.85 * cos(ang * 1.2)),
  y = c(-0.4 + rad * sin(ang), 0.9 + rad * 0.85 * sin(ang * 1.2)),
  z = c(0.15 + ((k * 17) %% 100) / 100, 0.2 + ((k * 13) %% 100) / 120)
)
cloud[, density := exp(-((x - 1)^2 + (y + 0.4)^2)) +
  0.7 * exp(-((x + 1.1)^2 + (y - 0.9)^2))]
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_points_3d(
  cloud, "x", "y", "z", color = "density", size = "density",
  title = "Supplied sample",
  x_label = "Parameter 1", y_label = "Parameter 2", z_label = "Draw",
  point_size = 8, size_range = c(5, 16)
), width = 960, height = 640)
```

</details>

### State paths

<img src="man/figures/vi-paths-3d.png" width="720" alt="Navy orbit and amber lift, each a supplied sequence of vertices">

**VI.** `vi_path_3d()` keeps the vertex order and the first-appearance order of the path ids. The line connects those vertices. It does not integrate a differential equation.

<details>
<summary>Copy this example</summary>

```r
t <- seq(0, 4 * pi, length.out = 72)
orbits <- data.table::data.table(
  path = rep(c("orbit", "lift"), each = length(t)),
  x = c(sin(t), 0.45 * sin(t)),
  y = c(cos(t), 0.45 * cos(t)),
  z = c(t / (4 * pi), t / (2 * pi))
)
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_path_3d(
  orbits, "x", "y", "z", "path",
  title = "Supplied state paths",
  x_label = "State 1", y_label = "State 2", z_label = "State 3"
), width = 960, height = 640)
```

</details>

### Dynamical field

<img src="man/figures/vi-vectors-3d.png" width="720" alt="Supplied rotation in the plane, each segment ending in a dot, on shared axis limits">

**VI.** `vi_vectors_3d()` draws each supplied pair of endpoints as its own `line3D` and marks the end. `lines3D` is not used: that GL series lays out globe and geo3D only, so a cartesian vector would not draw. The shared limits keep the small vertical component from filling the cube.

<details>
<summary>Copy this example</summary>

```r
field <- data.table::CJ(
  x = seq(-2, 2, length.out = 6), y = seq(-2, 2, length.out = 6), sorted = FALSE
)
field[, `:=`(z = 0, xe = x - 0.45 * y, ye = y + 0.45 * x, ze = 0.35 * sin(x))]
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_vectors_3d(
  field, "x", "y", "z", "xe", "ye", "ze",
  title = "Supplied dynamical field",
  x_label = "State 1", y_label = "State 2", z_label = "State 3",
  xlim = c(-3, 3), ylim = c(-3, 3), zlim = c(-3, 3)
), width = 960, height = 640)
```

</details>

### Forecast density over supplied frames

<img src="man/figures/vi-evolution-3d.png" width="720" alt="Baseline time 1 forecast density, with scenario and frame controls">

<img src="man/figures/vi-evolution-3d-next.png" width="720" alt="The same widget after Next, showing baseline time 2">

**VI.** The frame player accepts a function from one supplied frame to a chart. The mass column is computed before `vi_prepare_frames()`. Baseline time 3 is in the registry and has no rows, so that frame has axes and no surface. The second picture is the installed widget after Next. A browser check then set the camera alpha to 61 and clicked Previous; alpha read back as 61, with beta 40 and distance 180.

<details>
<summary>Copy this example</summary>

```r
bin <- seq(-2, 2, length.out = 15)
horizon <- 1:8
density <- data.table::CJ(outcome = bin, horizon = horizon, sorted = FALSE)
frames_dt <- data.table::rbindlist(lapply(c(1L, 2L), function(step) {
  part <- data.table::copy(density)
  part[, `:=`(
    scenario = "baseline", time = step,
    mass = dnorm(outcome, mean = 0.15 * horizon, sd = 0.35 + 0.12 * step)
  )]
  part
}))
alt <- data.table::copy(density)
alt[, `:=`(scenario = "alternative", time = 1L, mass = dnorm(outcome, mean = -0.35, sd = 0.55))]
frames_dt <- rbind(frames_dt, alt)
frames_dt[, `:=`(
  id = paste(scenario, time, outcome, horizon, sep = "|"),
  time = as.integer(time)
)]
registry <- data.table::data.table(
  scenario = c("baseline", "baseline", "baseline", "alternative"),
  time = c(1L, 2L, 3L, 1L)
)
frames <- VisualizationIntelligence::vi_prepare_frames(
  frames_dt, "time", "id", scenario = "scenario", frame_registry = registry
)
VisualizationIntelligence::vi_evolution(
  function(frame) {
    VisualizationIntelligence::vi_surface_3d(
      frame, "outcome", "horizon", "mass",
      title = "Supplied forecast density",
      x_label = "Outcome", y_label = "Horizon", z_label = "Density"
    )
  },
  frames,
  labels = c("Baseline, time 1", "Baseline, time 2", "Baseline, empty time 3", "Alternative, time 1"),
  interval = 700, width = 960, height = 560
)
```

</details>

### Supplied relationships

<img src="man/figures/vi-network-evolution.png" width="720" alt="Data, Fit, and Report with the supplied-frame controls on the first state">

**VI.** This is the existing process scene and the existing frame player. Frame 2 supplies Data and Report only. The picture is frame 1.

<details>
<summary>Copy this example</summary>

```r
nodes <- data.frame(
  time = c(1L, 1L, 1L, 2L, 2L),
  id = c("data", "fit", "report", "data", "report"),
  x = c(150, 330, 510, 180, 470),
  y = c(160, 160, 160, 168, 108),
  width = 100, height = 42,
  label = c("Data", "Fit", "Report", "Data", "Report"),
  stringsAsFactors = FALSE
)
links <- data.frame(
  time = c(1L, 1L, 2L),
  id = c("data-fit", "fit-report", "data-report"),
  from = c("data", "fit", "data"),
  to = c("fit", "report", "report"),
  stringsAsFactors = FALSE
)
node_frames <- VisualizationIntelligence::vi_prepare_frames(nodes, "time", "id")
link_frames <- VisualizationIntelligence::vi_prepare_frames(
  links, "time", "id", frame_registry = data.frame(time = 1:2)
)
related <- VisualizationIntelligence::vi_prepare_relationship_frames(
  node_frames, link_frames, "from", "to"
)
VisualizationIntelligence::vi_evolution(
  VisualizationIntelligence::vi_process_scene(
    related, x = "x", y = "y", width = "width", height = "height", label = "label",
    transition = FALSE, title = "Supplied relationships",
    x_range = c(40, 620), y_range = c(40, 280)
  ),
  related, labels = c("Three supplied roles", "Fit absent"),
  interval = 700, width = 960, height = 480
)
```

</details>

On this machine, building a 20,000-point chart averaged 3 ms over 10 calls, and a 60 by 60 surface averaged 8 ms. In headless Chrome with the GPU left on, `setOption` of those same widgets returned in 44 ms and 50 ms, and the `finished` event followed at 49 ms and 53 ms. A `viewControl` update finished in about 30 ms. `performance.memory.usedJSHeapSize` stayed at 64,000,000 bytes across that second paint.

## Supplied mathematical motion

This example explicitly opts into `native=list(viVisualMotion="matched-vertices")`. Ordinary 3D updates snap to supplied coordinates. During an opted-in glide, native model/callback coordinates can describe transient visual paint; full supplied-value readback/callback qualification for that mode remains open.

<img src="man/figures/vi-motion-board.png" width="720" alt="Baseline time 1: a centered density, a horizontal field, two trajectories, and the matching process, transitions, and outcomes">

<img src="man/figures/vi-motion-board-mid.png" width="720" alt="First paint toward baseline time 2: the player and the matrix already name time 2, and the 3D charts are captioned as visual paint of the previous supplied coordinates">

<img src="man/figures/vi-motion-board-landed.png" width="720" alt="Baseline time 2 after the glide: the shifted density, rotated field, advanced trajectories, and the supplied process, transitions, and outcomes">

**VI, on ECharts and ECharts-GL.** One supplied `scenario` and `time` drives six charts. The density is a `surface`. The field is one `line3D` per supplied segment plus the endpoint `scatter3D`. The trajectories are `line3D`. The process scene is the existing graph. The matrix is a native heatmap. The outcomes are a native line. D3 is not part of this build.

The 3D series glide when the next frame repeats their ids and their vertex count. The paint between those frames is visual. The frame that commits is the option built from the supplied rows. During the paint, each of those charts shows the caption "Visual paint. The supplied frame is the seek target." A path or point vertex carries that seek target beside the drawn coordinates. A surface keeps array rows, so its color scale stays on the height. While the phase is visual, the chart element also keeps `__viSuppliedRows`, the seek-target triples for every gliding series, including the surface. `getOption()` during the glide still returns the visual coordinates. After commit, snap, init, merge, or dispose that field is cleared. The player, the heatmap, and the line name the seek target immediately. When the glide commits, the caption leaves and the option is the supplied frame. A path whose vertex count changes, a series that appears or disappears, `native = list(viVisualMotion = FALSE)`, and a browser set to reduced motion all replace the chart immediately, with no caption.

In headless Chrome with the GPU left on, Next returned in 78.5 ms while the density center was still the previous supplied height. A later read during the glide was between the two supplied heights, and the committed center matched the supplied center. The live camera survived a later seek: alpha was set to 61, the next supplied frame committed, and alpha still read 61. `performance.memory.usedJSHeapSize` stayed at 23,100,000 bytes. The glide lasts 1500 ms and paints about every 100 ms. More than 8,000 matched vertices snap instead of gliding. The runnable script is `inst/examples/mathematical-evolution.R`.

<details>
<summary>Copy this example</summary>

```r
# From the package root. The script builds every table with data.table,
# then prints the board when you run the file itself.
source("inst/examples/mathematical-evolution.R")
VisualizationIntelligence::vi_board_html(motion_board)
```

</details>

## Presentation readings

A default bar label reads the returned number. The series keeps that number. The reading uses four significant digits when the values are well separated, and it adds digits, up to twelve, when a smaller gap would make distinct values look the same. `tooltip_digits = 6` keeps six digits in the tooltip. An explicit `series_options` label formatter, or `label_by`, still replaces the reading. `labels = FALSE` hides it. A suffix appears only when the column declares a unit.

The loadings below are the StructuralIntelligence returns from `inst/examples/structural-decomposition.R`. The first picture draws the full returned values and they collide. The second picture is the earlier four-significant-digit reading. The current reading of the same returns is in [Adaptive presentation](#adaptive-presentation).

<img src="man/figures/vi-present-loadings-before.png" width="720" alt="Returned structural loadings with full-precision labels colliding across strong and mild bars">

<img src="man/figures/vi-present-loadings.png" width="720" alt="The same returned loadings with short readings above each bar">

Under that four-digit reading, strong and mild x2 both read 1.001. Both x2 loadings are the same returned number, 1.00051438116481. Both x3 readings are 0.9051. y2 reads 0.8575 and 0.8806. y3 reads 0.7857 and 0.8027. The tooltip still carries six digits. On a narrow panel, a reading that would cover its neighbor can be omitted. The omitted value stays in the series and in the tooltip.

`vi_design()` is the registered semantic design. These four panels are professional, scientific analogous navy, minimal monochromatic navy, and dark presentation complementary blue. No second theme system is involved. The scientific color scale of a heatmap stays the scale you pass unless the design itself supplies colors. Distinct scene fills stay distinct: the gold Repair label is dark ink, and the navy Need label is light ink.

<img src="man/figures/vi-present-designs.png" width="720" alt="Professional, scientific, minimal, and dark presentation styles on the same returned loadings">

<img src="man/figures/vi-present-relations.png" width="720" alt="Need, Claim, and Repair connected to Result, with separated relationship labels and dark ink on the gold node">

The runnable script is `inst/examples/presentation-reading.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/presentation-reading.R")
presentation_loadings
VisualizationIntelligence::vi_board_html(presentation_board)
presentation_relations
```

</details>

## Adaptive presentation

The current default chooses the reading from the values on the axis, a declared unit, and an explicit formatter. Four significant digits remain the floor. The ceiling is twelve. The pictures in this section were captured when the ceiling was eight. A pair past eight digits, a title that clipped near 350px, and a quiet color bar that printed 0 are continued in [Visual excellence](#visual-excellence). Scientific notation is used for a nonzero magnitude below 0.001 or at least one million. A probability or percent suffix requires the declared unit `probability`, `proportion`, `percent`, or `%`. Currency tokens such as `USD` print grouped digits and cents, and the declared unit text is the suffix. Other declared units stay on the axis title. An explicit formatter, `label_by`, `labels = FALSE`, `tooltip_digits`, `label_overlap`, and a native axis formatter all win over the default.

These pictures use supplied display fixtures from `inst/examples/adaptive-presentation.R`, except the structural pair, which uses the returned loadings. The left or upper picture is the previous four-digit reading. The right or lower picture is the current reading.

Supplied loadings 1.0005, 1.0015, 0.90505, and 0.90515. The four-digit reading prints 1, 1.002, 0.9051, and 0.9052. The current reading prints 1.0005, 1.0015, 0.90505, and 0.90515.

<img src="man/figures/vi-adapt-close-before.png" width="720" alt="Supplied loadings 1.0005, 1.0015, 0.90505, and 0.90515 printed as 1, 1.002, 0.9051, and 0.9052">

<img src="man/figures/vi-adapt-close-after.png" width="720" alt="The same supplied loadings printed as 1.0005, 1.0015, 0.90505, and 0.90515">

The returned structural loadings are a separate case. Strong and mild x2 are both 1.00051438116481, so they share 1.0005. x3 is 0.905132608570116 on both scenarios and reads 0.90513. y2 reads 0.85755 and 0.88063. y3 reads 0.78571 and 0.80274. The series keeps the returned doubles. The tooltip keeps six digits.

<img src="man/figures/vi-adapt-structural-before.png" width="720" alt="Returned structural loadings with the four-digit reading, x2 shown as 1.001 on both scenarios">

<img src="man/figures/vi-adapt-structural-after.png" width="720" alt="The same returned loadings reading 1.0005, 0.90513, 0.85755, 0.88063, 0.78571, and 0.80274">

A quiet supplied sigma, 0.01207444, 0.01207490, 0.01207502, and 0.01207470, with a visual axis pad. The previous lower tick prints 0.011974440000000001. The current tick prints 0.01197444. The line stays flat because those four values sit inside the pad.

<img src="man/figures/vi-adapt-quiet-before.png" width="720" alt="Quiet sigma axis with a lower tick of 0.011974440000000001">

<img src="man/figures/vi-adapt-quiet-after.png" width="720" alt="The same quiet sigma axis with the lower tick printed as 0.01197444">

Category names longer than 16 characters wrap on a space, up to three lines. The full name stays the category value.

<img src="man/figures/vi-adapt-names-before.png" width="720" alt="Four long stage names on one line under each bar">

<img src="man/figures/vi-adapt-names-after.png" width="720" alt="The same stage names wrapped onto two lines">

Supplied prices 10.45058, 5.573526, and 4.877058 with a declared USD unit. These are the closed-form call, put, and forward figures, drawn here as a supplied fixture. The current labels read 10.45 USD, 5.57 USD, and 4.88 USD, and the axis ticks carry USD. `tooltip_digits = 6` keeps the supplied values.

<img src="man/figures/vi-adapt-money-before.png" width="720" alt="Supplied prices labeled 10.45, 5.574, and 4.877">

<img src="man/figures/vi-adapt-money-after.png" width="720" alt="The same prices labeled 10.45 USD, 5.57 USD, and 4.88 USD">

A long relationship label wraps on underscores in the painted scene. The edge still stores `NECESSARY_FOR_THE_CLAIM`. REALIZES and REPAIRS stay one word. The gold Repair label uses dark ink and the navy Need label uses light ink.

<img src="man/figures/vi-adapt-scene-before.png" width="720" alt="Need, Claim, and Repair joined to Result, with NECESSARY_FOR_THE_CLAIM on one line">

<img src="man/figures/vi-adapt-scene-after.png" width="720" alt="The same scene with NECESSARY_FOR_THE_CLAIM wrapped across lines">

The same four supplied charts sit on one board. At about 1,360px the board keeps two columns. At a 700px viewport the frame stacks into one column and the cell height stays 420px. At about 350px the stack remains readable: the fifth digits, the wrapped stage names, the USD suffix, and the quiet tick are still there. In this capture a long chart title stays on one line, so the cell clips its ends. The later wrap is in [Visual excellence](#visual-excellence).

<img src="man/figures/vi-adapt-board-before.png" width="720" alt="Two-column board with four-digit readings, unwrapped stage names, and prices without a USD suffix">

<img src="man/figures/vi-adapt-board-after.png" width="720" alt="The same two-column board with fifth-digit readings, wrapped names, USD suffixes, and a cleaned quiet axis">

<img src="man/figures/vi-adapt-board-narrow.png" width="420" alt="The adaptive board stacked in one column at a 700px viewport">

<img src="man/figures/vi-adapt-board-mobile.png" width="280" alt="The adaptive board stacked at about 350px, with long titles clipped at the cell edge">

A supplied surface, `sin(pi x) cos(pi y)`, still paints in WebGL. Axis titles sit with a margin of 10. A quiet z range keeps ticks at the 0.012074 scale. In this capture the color-bar ends of a range that small print as 0. [Visual excellence](#visual-excellence) prints those ends.

<img src="man/figures/vi-adapt-surface.png" width="640" alt="Supplied sine-cosine surface painted in the 3D view">

Choosing the reading sorts the finite values once when the chart is built. Twenty calls on 20,000 values took 0.09 seconds. A later data-only update can keep the digit policy from that build. In these captures, differences past the eighth significant digit can still share a reading. The ceiling is now twelve, and a gap past twelve digits can still share a reading. The stored series value stays exact.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/adaptive-presentation.R")
adaptive_close_chart
adaptive_board
```

</details>

## Visual excellence

A minimal chart keeps a long title, a close pair, a quiet color bar, and a crowded note inside the frame. These pictures are installed renderings of `inst/examples/visual-excellence.R`. The series are supplied fixtures. The stored values stay exact. An explicit formatter, `label_by`, `labels = FALSE`, `tooltip_digits`, `label_overlap`, and a native axis or title formatter still take precedence.

The title is "Supplied comparison of returned loadings across the two identified scenarios". At about 350px the earlier title stayed on one line and the cell clipped it to "n of returned loadings across the two". The same chart now wraps the full title onto three lines. The bars still read 0.6994 and 0.2495, because those supplied loadings, 0.6994252916263269 and 0.24949630119201216, are well separated. The caption stays "Source: unspecified; currentness: unknown".

<img src="man/figures/vi-excel-title-before.png" width="280" alt="At about 350px the long title is clipped to the middle of the sentence">

<img src="man/figures/vi-excel-title-after.png" width="280" alt="The same 350px chart with the full title wrapped onto three lines">

Supplied readings 1.234567891 and 1.234567899. The earlier ceiling of eight printed both as 1.2345679. The current reading prints 1.234567891 and 1.234567899. Digits rise only far enough to separate values above float dust, and they stop at twelve. A well-separated pair stays at four digits. Trailing zeros are not added.

<img src="man/figures/vi-excel-digits-before.png" width="720" alt="Two bars both labeled 1.2345679">

<img src="man/figures/vi-excel-digits-after.png" width="720" alt="The same bars labeled 1.234567891 and 1.234567899">

A quiet supplied surface uses z = 0.01207444 + 5.8e-7 * x on a 10 by 10 grid, so the range runs from 0.01207444 to 0.01207502. The earlier color bar printed 0 at both ends while the z ticks stayed near 0.012074. The current ends print 0.01207502 and 0.01207444. On a range this fine the slider is omitted, so those ends appear once. The surface keeps the supplied grid.

<img src="man/figures/vi-excel-surface-before.png" width="640" alt="Quiet surface whose color bar prints 0 at both ends">

<img src="man/figures/vi-excel-surface-after.png" width="640" alt="The same surface with color-bar ends 0.01207502 and 0.01207444">

At 640 by 420, the relationship labels "Necessary condition for the claim" and "Realized path under the model" wrap onto two lines. The note reads in full: "Supplied note: the full relationship stays available when the painted line wraps inside the frame." The earlier note stopped at "wraps". An underscore label such as `NECESSARY_FOR_THE_CLAIM` still breaks on the underscore.

<img src="man/figures/vi-excel-scene-before.png" width="520" alt="Narrow scene with one-line relationship labels and a note cut off at wraps">

<img src="man/figures/vi-excel-scene-after.png" width="520" alt="The same scene with wrapped relationship labels and the full note">

The same two charts sit on a board. At a 390px viewport both titles wrap, and the close pair stays distinct.

<img src="man/figures/vi-excel-board-before.png" width="280" alt="Mobile board with both long titles clipped and both readings printed as 1.2345679">

<img src="man/figures/vi-excel-board-after.png" width="280" alt="The same mobile board with wrapped titles and readings 1.234567891 and 1.234567899">

`vi_design(style = "scientific")` on a supplied line uses the scientific mark from the existing design registry: open circles, a solid grid, and the registry type. The readings are 0.12, 0.28, 0.31, 0.47, 0.46, and 0.62.

<img src="man/figures/vi-excel-scientific.png" width="720" alt="Scientific design line with open circles and a solid grid">

A gap past twelve digits can still share a reading. A data-only update can keep the digit policy from the build. A very long title can still meet the plot when the chart did not already reserve caption room. A long series can still hide a reading that has no free cell. A 350px axis name can still sit near wrapped categories. Explicit formatters, and a native title width or overflow, skip the automatic wrap. Narrow stage names and a quiet surface at about 420px are continued in [Visual product](#visual-product). Upright names, a horizontal reading, and a shared-target graph are in [Visual maturity](#visual-maturity).

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/visual-excellence.R")
excellence_digits_chart
excellence_title_chart
excellence_surface
excellence_scene
excellence_scientific
VisualizationIntelligence::vi_board_html(excellence_board)
```

</details>

## Visual product

A narrow frame keeps long stage names and a quiet surface readable. These pictures are installed renderings of `inst/examples/visual-product.R`. The series are supplied fixtures. The designs come from `vi_design()`. Stored values stay exact.

Six stage names at about 360px: Calibration window, Held out sample, Quiet regime, Reported total, Decision point, and Reserve case. The earlier frame drew those names across one another, so only a couple remained readable. The same chart now turns each name, and the axis title Stage name sits beneath them. The bars still read 3.2, 2.8, 2.1, 4.4, 1.6, and 3.9.

<img src="man/figures/vi-product-names-before.png" width="280" alt="At about 360px, long stage names overwrite one another">

<img src="man/figures/vi-product-names-after.png" width="280" alt="The same chart with each stage name turned and the axis title beneath them">

The quiet surface uses z = 0.01207444 + 5.8e-7 * x. At about 420px the earlier frame clipped the z ticks and laid the color bar across the x axis. The color bar now sits under the title. Its ends read 0.01207444 and 0.01207502. The z ticks stay on that scale.

<img src="man/figures/vi-product-surface-before.png" width="360" alt="Narrow quiet surface with clipped z ticks and a color bar across the x axis">

<img src="man/figures/vi-product-surface-after.png" width="360" alt="The same surface with the color bar under the title and z ticks on the 0.012074 scale">

Below 420px, a crowded category axis uses this layout. Around 700px, a long name wraps on spaces when the cell can hold the longest word. Short categories stay on one line. A hover reading follows the same precision policy as the axis, through twelve digits. When the reader asks for reduced motion, the default animation stops. A focused chart and a focused board cell draw a blue outline.

A category cell narrower than its longest word can still leave neighbors close. A quiet 3D tick can still meet the frame edge. An explicit formatter or an explicit rotation still takes precedence. Upright names, horizontal names, quiet-surface titles, and a shared-target graph continue in [Visual maturity](#visual-maturity).

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/visual-product.R")
product_names_chart
product_science
product_dark
product_surface
```

</details>

## Visual maturity

Long names, quiet-surface titles, and a graph that shares a target, at the widths where the previous frame was hard to read. These pictures are installed renderings of `inst/examples/visual-maturity.R`. The series are supplied fixtures. A bar uses `vi_design(style = "scientific")`. Stored values stay exact.

Six stage names at about 360px: Calibration window, Held out sample, Quiet regime, Reported total, Decision point, and Reserve case. The previous frame turned each name about 65 degrees, and a name longer than sixteen characters broke onto two lines, so neighbors ran together. The same chart now stands each name on one upright line. The axis title Stage name stays beneath them. The bars still read 3.2, 2.8, 2.1, 4.4, 1.6, and 3.9.

<img src="man/figures/vi-product-names-after.png" width="280" alt="At about 360px, long stage names turned 65 degrees and running into their neighbors">

<img src="man/figures/vi-mature-names.png" width="280" alt="The same chart with each stage name upright on one line and the axis title beneath them">

The same six names on a horizontal bar at about 420px. Each name keeps one line on the left. The values at the bar ends are the supplied rows: Calibration window 3.2, Held out sample 2.8, Quiet regime 2.1, Reported total 4.4, Decision point 1.6, and Reserve case 3.9.

<img src="man/figures/vi-mature-horizontal.png" width="360" alt="Horizontal bars with each stage name on one line at the left">

The quiet surface uses z = 0.01207444 + 5.8e-7 * x. At about 420px the previous frame kept the color-bar ends and the z ticks, and left the axis titles off the picture. The same surface now places y under the color bar and x in the lower left. The color bar still ends at 0.01207444 and 0.01207502. The z ticks stay on that scale. The z name stays on the axis, beside the series mark. The camera distance stays 180. Open space remains under the color bar.

<img src="man/figures/vi-product-surface-after.png" width="360" alt="Narrow quiet surface with readable z ticks and the axis titles off the picture">

<img src="man/figures/vi-mature-surface.png" width="360" alt="The same surface with y under the color bar and x in the lower left">

At about 640px, a graph keeps its own frame. Alpha source and Beta source both reach Shared target, and those two edges stay apart. Shared target continues to Later step. The supplied flows are 4, 7, and 3. Curve and layout distance are display-only. The source, target, and flow stay on the edge. These four names fit on one line. A longer node label can wrap at 96px, and a Sankey node label can wrap at 108px.

<img src="man/figures/vi-mature-network.png" width="520" alt="Four supplied nodes, with two separated edges into Shared target">

Preparing the narrow category layout for 480 labels, 200 times, took 0.06 seconds. Assigning a curve to 4,000 edges that share one target, 50 times, took 1.29 seconds.

An upright name can still sit close to its neighbor when the cell is narrower than the letter height. A horizontal name wider than 128px can still leave the left column. An explicit formatter or an explicit rotation still takes precedence. A gap past twelve digits can still share a reading, and a data-only update can keep the digit policy from the build. The quiet surface still has open space under the color bar, and a tick can still meet the frame. Reduced motion still snaps to the supplied state. These checks are not a full accessibility audit.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/visual-maturity.R")
maturity_names
maturity_horizontal
maturity_surface
maturity_network
```

</details>

## Visual readiness

Dark-canvas text, supplied readings, a narrow stage chart, a quiet surface, and playback controls. These pictures are installed renderings of `inst/examples/visual-maturity-8.R`. The series are supplied demonstration values. They are not new estimates from the Intelligence packages.

Orders and conversion on background `#0f172a`. The previous frame painted the title in the light muted ink. A pixel reading of that title band peaked at luminance about 105, color `(92, 107, 128)`. The same chart now paints the title `#f1f5f9`. The same band peaks at luminance about 244, color `(241, 245, 249)`. The bars still read 42, 53, and 68. Saving that chart and opening it again paints the same background and the same title.

<img src="man/figures/vi-ready-dark-before.png" width="360" alt="Orders and conversion on a dark canvas with a dim title">

<img src="man/figures/vi-ready-dark-after.png" width="360" alt="The same chart with a light title, axis names, and tick labels">

Midnight names already used a light title. The axis names move from the older muted blue toward `#d6dee8`.

<img src="man/figures/vi-ready-midnight-before.png" width="360" alt="Midnight theme before the brighter axis names">

<img src="man/figures/vi-ready-midnight-after.png" width="360" alt="Midnight theme with brighter axis names">

The light chart keeps the report ink. Its background stays white.

<img src="man/figures/vi-ready-light.png" width="360" alt="The same orders chart on a white ground with dark text">

One dark board holds four supplied readings. Ranking scores are 2.4, 1.05, and 0.95. Probabilities are 0.1659, 0.2326, and 0.6015. Terminal prices are call 10.45058 and put 5.573526, drawn as `$10.45058` and `$5.573526`. The dollar axis uses two places on a round tick, so 12 reads `$12.00`. The quiet forecast runs from 0.01207444 to 0.01207502.

<img src="man/figures/vi-ready-board.png" width="720" alt="Dark board of supplied ranking scores, probabilities, dollar prices, and a quiet forecast">

Six stage names at 400px stand on one upright line: Calibration window, Held out sample, Quiet regime, Reported total, Decision point, and Reserve case. The bars still read 3.2, 2.8, 2.1, 4.4, 1.6, and 3.9. The axis title Stage name stays beneath them.

<img src="man/figures/vi-ready-narrow.png" width="280" alt="Upright stage names on a dark canvas at 400px">

The quiet surface uses z = 0.01207444 + 5.8e-7 * x and the dark control theme. The page ground is `#0f172a`. The color bar ends at 0.01207444 and 0.01207502. Z ticks stay on that scale. The camera distance stays 180.

<img src="man/figures/vi-ready-surface.png" width="480" alt="Quiet surface on a dark ground with both color-bar ends visible">

Playback controls sit on the same dark ground. Previous, Play, and Next are present. The status line reads State 1 of 2.

<img src="man/figures/vi-ready-controls.png" width="480" alt="Dark playback controls above a supplied bar frame">

Building an 8,000-row line option three times took 1.53 seconds. Lifting dark text on that option, 200 times, took 0.10 seconds. Four dark point clouds created 8 canvases. Disposing each one set `data-vi-gpu-released` to 1. In that browser pass, `usedJSHeapSize` stayed at 20,500,000. An earlier pass on the same page stayed at 60,300,000. Those numbers are JavaScript heap readings. They are not a GPU memory measurement. The renderer calls `WEBGL_lose_context` before `chart.dispose()`.

A quiet z tick can still meet the z title. A nonzero dollar amount that would round to zero at six decimals is written in scientific form, such as `$4.0e-7`. An explicit formatter or an explicit color still takes precedence. A value that is the same double as its neighbor still shares a reading. `prefers-reduced-motion` skips matched-vertex glide in the installed script. This window did not time that glide in the browser. These checks are not a full accessibility audit.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/visual-maturity-8.R")
ready_orders
ready_board
ready_narrow
ready_surface
ready_player
ready_reopened
```

</details>

## Shared rendering

The same ECharts 6.1.0, ECharts-GL 2.1.0, and VI scripts paint this page for Python and for R. `inst/examples/cross-language/render_gallery.py` builds the page with Polars and Pandas. Opening `inst/examples/cross-language/index.html` from the package tree loads the vendored scripts and calls `VisualizationIntelligence.mount` and `VisualizationIntelligence.designPatch`. Codex owns the Python package API. This page is the shared renderer.

Polars supplies the stage totals 3.2, 2.8, 2.1, 4.4, 1.6, and 3.9. The dark scientific design uses background `#0f172a`, foreground `#f1f5f9`, and Georgia. A browser reading of the title band peaked at luminance about 244, color `(241, 245, 249)`. The scenario control seeks from Baseline to Reserve case and the six values stay the same. Selecting the identity `Held out sample` returns that key. Resizing the chart from 472px to 280px keeps those labels. At a 390px viewport the six stage names still fit.

<img src="man/figures/vi-shared-stages.png" width="480" alt="Dark stage bars with playback controls, all six stage names, and the Reserve case title">

<img src="man/figures/vi-shared-narrow.png" width="280" alt="The same stage chart at a narrow viewport, with the six names still readable">

Pandas supplies the quiet-forecast readings. The line ends at 0.01207444 and 0.01207502. The shared formatter prints those two strings, and it prints `$10.45058`, `$5.573526`, and `$12.00` for the supplied currency checks.

<img src="man/figures/vi-shared-reading.png" width="480" alt="Light scientific line of the supplied quiet forecast from 0.01207444 to 0.01207502">

The spatial view is a supplied tetrahedron. The camera distance is 180. The chart reads four vertices back: `(0, 0, 0)`, `(1, 0, 0)`, `(0.5, 0.8660254037844386, 0)`, and `(0.5, 0.28867513459481287, 0.8164965809277259)`. The axis window is padded so the corner vertex stays inside the box.

<img src="man/figures/vi-shared-spatial.png" width="480" alt="Four supplied tetrahedron vertices in a dark 3D box">

An R htmlwidget of three of those stage values, saved with `vi_render()` and opened in the same browser, paints the title at the same luminance. The widget binding is unchanged.

<img src="man/figures/vi-shared-r-widget.png" width="640" alt="R htmlwidget bar chart on the dark theme with calibration, held-out, and quiet-regime bars">

In that browser pass the page protocol was `file:`, `HTMLWidgets` was absent, and a matched-vertex update set the motion phase to visual while reduced motion was off. The pass did not time the glide through to the supplied frame. Color harmony and chart-builder series rewrites stay with the language that builds the chart. A quiet z tick can still meet its title. The padded 3D origin can still crowd a zero against the axis minimum. These checks are not a full accessibility audit.

<details>
<summary>Copy this example</summary>

```python
python inst/examples/cross-language/render_gallery.py
```

Open `inst/examples/cross-language/index.html` from the package tree.

</details>

### Python package

`visualization_intelligence` builds this page. Polars supplies two stage frames, Baseline and Reserve case, with the totals 3.2, 2.8, 2.1, 4.4, 1.6, and 3.9. Pandas supplies the quiet-forecast readings. `Points3D` supplies the tetrahedron. The page inlines Codex's `python-mount.js` host and loads the same ECharts 6.1.0, ECharts-GL 2.1.0, and VI scripts. Opening it does not start R.

`design(mode="dark", style="scientific")` paints background `#0f172a`, foreground `#f1f5f9`, Georgia, and the registered theme `vi-dark`. A browser reading of the title band peaked at luminance 244.4, color `(241, 245, 249)`. The frame control seeks from Baseline to Reserve case and the six values stay the same. Selecting the package identity `node:19:character:character16:VHeld out sample` highlights Held out sample, and that bar stays 2.8. Resizing the chart from 945px to 280px keeps the labels. At a 390px viewport the six stage names still fit.

<img src="man/figures/vi-shared-python-stages.png" width="720" alt="Python package dark stage bars on Reserve case, with Held out sample selected and all six names visible">

<img src="man/figures/vi-shared-python-narrow.png" width="280" alt="The same Python stage chart at a narrow viewport, with the six names still readable">

The quiet line ends at 0.01207444 and 0.01207502. The shared formatter prints those two strings.

<img src="man/figures/vi-shared-python-reading.png" width="480" alt="Light scientific line of the supplied quiet forecast, with y ticks from 0.0120744 to 0.0120751">

The tetrahedron camera distance is 180 and the point size is 18. The chart reads four vertices: `(0, 0, 0)`, `(1, 0, 0)`, `(0.5, 0.8660254037844386, 0)`, and `(0.5, 0.28867513459481287, 0.8164965809277259)`. The padded z origin can still crowd 0 against -0.15.

<img src="man/figures/vi-shared-python-spatial.png" width="480" alt="Four supplied tetrahedron vertices in a dark 3D box from the Python package">

`design()` carries contrast, spacing, labels, and quiet interaction, and paints the same canvas as `designPatch`. Color harmony stays in `design()`. A native option still wins. This package page calls `VisualizationIntelligence.mount`. It does not define HTMLWidgets. The shared page above loads the scripts directly.

<details>
<summary>Copy this example</summary>

```python
python inst/examples/cross-language/render_package_gallery.py
```

Open `inst/examples/cross-language/package/index.html` from the repository tree. The generator needs `visualization_intelligence` on `PYTHONPATH` or `VI_PYTHON_SRC`.

</details>

### Trust boundary and paint

Imported specifications are data. The default refuses executable JavaScript. `vi_config(trust = TRUE)` and `vi.configure(trust=True)` permit callbacks and custom executable renderers for that session or context, and only when the developer trusts the code source. `from_spec` and `vi_spec_render` refuse a `{javascript:}` node with `SPEC_CALLBACK`, including a forged `trust` field, until that opt-in. One session does not change another. Saved specifications do not store the setting. Saved HTML marks functions the host already admitted with `"trust":"host"`. The renderer compiles that marker, and it compiles htmlwidgets' own marked strings. An envelope without `trust:"host"` throws `VI_CALLBACK` and does not mount. `"trust":"host"` records authorization. It is not a sandbox.

In Chrome, a portable Python page built with `on_click=vi.JS(...)` and a tooltip formatter compiled the formatter. Calling it returned `VALUE-42`. The registered click handler set `window.viHit` to `ran:Q1`. The same page with `"trust":"forged"` threw `VI_CALLBACK: untrusted JavaScript was refused`, left `window.viHit` unset, and created no chart. The page text contains no `eval(`.

An R export of `vi_chart(..., tooltip formatter = htmlwidgets::JS(...), vi_on("click", ...))` did the same: the formatter returned `VALUE-42` and the click handler set `ran:Q1`. `vi_spec_render` of a native `{javascript:}` tooltip refused with `SPEC_CALLBACK` before a widget existed.

With the developer setting, a Python page built after `vi.configure(trust=True)` compiled the formatter and returned `VALUE-42`. The click handler set `ran:Q1`, `data-vi-render` was `ready`, and the console was empty. Reapplying that same admitted callback left the formatter returning `VALUE-42` and `ready`. An update that carried `trust: true` was refused with `VI_CALLBACK: untrusted JavaScript was refused`. The chart stayed `ready`, the forged function did not run, and the original formatter still returned `VALUE-42`. The same page with the trust marker removed, with `trust: true`, and with `trust: "forged"` each set `data-vi-render` to `VI_CALLBACK`, set `data-vi-error` to the refusal, and left an uncaught `VI_CALLBACK` error. None of those three reported `ready`. `from_spec` and `vi_spec_render` of a native node `{javascript, trust: true}` both refused with `SPEC_CALLBACK`. An R export built after `vi_config(trust = TRUE)` returned the same `VALUE-42` and `ran:Q1` with `ready`. A copied Python context admitted a callback while the caller stayed refused. Two Shiny sessions in one process did the same: enabling trust on one left the other refusing `vi_on`.

A series type `not-a-real-series` mounted with `data-vi-render="VI_RENDER_SERIES"`, status `failed`, and stage `not_applied`. A later `VisualizationIntelligence.update` to a bar series reported `ready` and status `applied`. A bar series with an empty `data` array stayed `ready` and `mounted`. One `Points3D` chart had two canvases. After `dispose()`, `data-vi-gpu-released` was `1`, the canvas count was `0`, and `data-vi-render` was cleared. That `1` is a WebGL context release, not a measurement of GPU memory.

The same six stage values, 3.2, 2.8, 2.1, 4.4, 1.6, and 3.9, were read back from an R `Bars` export and from the Python package page. Both used background `#0f172a`, Georgia, and theme `vi-dark`. The Python page also kept the quiet-forecast ends 0.01207444 and 0.01207502, the tetrahedron vertices, camera distance 180, and point size 18. At a 1280px window the stage chart was 1233px wide, then 280px, and the six values stayed put. All three package charts reported `ready`. R's `Bars` constructor draws hatched bars and value labels. Python's `Bars` constructor draws the design fill. The supplied numbers and the shared canvas tokens are the same.

<img src="man/figures/vi-shared-python-fidelity.png" width="720" alt="Python package page with dark stage bars on Reserve case, the quiet forecast line, and the tetrahedron">

<img src="man/figures/vi-shared-r-stages-fidelity.png" width="720" alt="R Bars chart of the same six stage values on the dark scientific canvas">

## Analytical experiences

These boards call installed package outputs and draw those returned values. Layered scene positions are a reading of the returned edges. The packages do not supply x and y.

Called here: ScopingIntelligence 0.2.1, NetworkIntelligence 0.3.0, ProbabilityEngine 2.5.3, ForecastIntelligence 0.5.1, MathematicalIntelligence 0.3.0, DecisionIntelligence 0.1.5, RankingIntelligence 0.4.0, MeasurementIntelligence 0.5.0, StructuralIntelligence 0.1.0, SurveyIntelligence 0.1.0, and FinancialIntelligence 0.4.4. The frontier fixture also loads ResponseIntelligence 0.3.6. These are the installed copies. The GitHub checkouts of the five newer packages are ahead of these installs, and the examples call only the installed functions that returned.

Each of the five newer boards also compiles one `vi_spec("Bars", ...)` with `vi_spec_render(..., render = FALSE)`. The same eleven experiences are records in capability catalog 0.3.0. `vi_discover()` returns a board specification and the required inputs. `vi_experience_tables()` copies the package returns into those tables. Where a gallery bar prints a number, that print is a short reading. The series value is the returned number. The tooltip shows six digits.

`examples/ecosystem-agent.R` discovers the ranking, mathematical, structural, survey, and forecast records from those same returns. The ranking board below is that discovered specification. A following `vi_spec_modify()` changes the title and leaves the returned probabilities in place. The same run writes `man/figures/vi-discovered-mathematical.png`, `vi-discovered-structural.png`, and `vi-discovered-survey.png`. The structural discovery figure was recaptured with the four-digit reading: strong beta reads 0.6994 and mild beta reads 0.2495, while the series keeps 0.6994252916263269 and 0.24949630119201216. In that capture, a reading that would cover its neighbor is omitted. The current reading of the returned loadings is in [Adaptive presentation](#adaptive-presentation).

<img src="man/figures/vi-discovered-ranking.png" width="720" alt="Discovered ranking board from the returned point, P(best), expected rank, pairwise probabilities, and copula interval">

<img src="man/figures/vi-discovered-ranking-title.png" width="720" alt="The same returned point and P(best) after the discovered chart title was replaced">

Installed ForecastIntelligence has no `fi_msgarch`. Installed NetworkIntelligence has no `ni_example_network`; the diffusion graph is the edge table in the example. Installed SurveyIntelligence GREG takes no auxiliary regressor. `fi_cross_method` and the portfolio book (`fi_book`, `fi_joint_simulate`, `fi_portfolio_risk`) were not called. One earlier `fi_cross_method` probe took about 47 seconds and returned a PDE value near 16.4 beside the closed form 10.45058, so that comparison is not on this board.

### Inquiry architecture — ScopingIntelligence

<img src="man/figures/vi-inquiry-scope.png" width="720" alt="Simpler-path inquiry: layered conditions, paths, outcome, and goal, with feasibility and cost-rank bars">

<img src="man/figures/vi-inquiry-scope-infeasible.png" width="720" alt="Infeasible original inquiry: a refuted condition, an open repair, and the contain path">

**ScopingIntelligence, drawn by VI.** Three gold graphs share one player: simpler path, infeasible original, and missing knowledge. Node color is the returned status. The short mark is `set` for established, `open` for unresolved, `named` for declared, `proposed`, `alt` for alternative, and `refuted`. Edge color is the returned relation. The drawn label is the short reading: `needs` for `NECESSARY_FOR`, `realizes` for `REALIZES`, and `repairs` for `REPAIRS`. The full relation stays on the edge row. The title is the returned terminal and the best feasible path. The replacement reason stays with the scene and is not drawn on the chart. Needs and repairs stay on the edge row and are drawn by color, navy and gold, because those strokes share a small condition block. Teal realizes edges keep the word where the stroke is long. A color key sits under the graph. The edge geometry is unchanged. The bars are returned outcome feasibility and path cost rank for all three inquiries at once.

On the simpler graph the terminal is `original_achievable`, `o_v1` is feasible, and `p_patch` replaces `p_rewrite` because its cost is low rather than extreme. On the infeasible graph the terminal is `original_infeasible_intent_preserving_search` and the best returned path is `p_contain`. The missing-knowledge frame leaves `o_site` blocked. The runnable script is `inst/examples/inquiry-scope.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/inquiry-scope.R")
VisualizationIntelligence::vi_board_html(scope_board)
```

</details>

### Diffusion on a known graph — NetworkIntelligence

<img src="man/figures/vi-network-diffusion.png" width="720" alt="Certain diffusion at step 0: ada infected, with components, state counts, reach, and betweenness">

<img src="man/figures/vi-network-diffusion-step.png" width="720" alt="Certain diffusion at step 1: ada recovered, ben and cio infected">

**NetworkIntelligence, drawn by VI.** The graph is seven named nodes and five undirected edges passed to `ni_graph`. `ni_diffusion` returns the state at each step. `ni_centrality` and `ni_components` return degree, betweenness, and the component partition. `ni_diffusion_ensemble` returns reach frequency. The claim class on the certain run is `ASSOCIATIVE`. Edge weight is not the transmission probability. S, I, and R counts are a reshape of the returned trajectory.

The player steps the certain run (`p_transmit = 1`, three steps, seed 1) and the partial run (`p_transmit = 0.5`, four steps, seed 2). At step 0 only ada is I. At step 1 ada is R and ben and cio are I. The component picture stays put: three components, giant ada–ben–cio–dax, eve–fox, and gia alone. Betweenness is 2 at ben and 0 elsewhere. Reach is drawn from the ensemble frequencies, rounded to four decimals on the bar. The runnable script is `inst/examples/network-diffusion.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/network-diffusion.R")
VisualizationIntelligence::vi_board_html(network_board)
```

</details>

### Probability geometry — ProbabilityEngine

<img src="man/figures/vi-probability-geometry.png" width="720" alt="Standard, truncated, and affine normal laws: density, cdf, survival, hazard, quantiles, a density surface, and a 3D density path">

<img src="man/figures/vi-probability-motion-mid.png" width="720" alt="The density path is still the previous scale while the player names scale 0.9 and the chart is captioned as visual paint">

**ProbabilityEngine, drawn by VI.** `pe_revision`, `pe_pdf`, `pe_cdf`, `pe_sf`, `pe_hazard`, `pe_quantile`, `pe_moments`, `pe_truncate`, and `pe_transform` supply the ordinates. The laws are a standard normal, the same law truncated to [-1.5, 1.5], and the affine image Y = 0.4 + 1.2X. The hazard panel keeps finite ordinates. The surface is `pe_pdf` over x and scale. The path is the same density at scales 0.6, 0.9, 1.25, and 1.6.

The path passes `viVisualMotion = "matched-vertices"`. Ordinary 3D charts, including the surface on this board, keep the default and snap. On the first paint toward scale 0.9 the player and the title name that scale, the drawn left endpoint is still the previous density, and the caption says the paint is visual. The vertex also carries the seek target. After the glide the caption leaves and the drawn endpoint matches the supplied density. Reduced motion snaps to the next scale with no caption. The runnable script is `inst/examples/probability-geometry.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/probability-geometry.R")
VisualizationIntelligence::vi_board_html(probability_board)
```

</details>

### Regime forecast — ForecastIntelligence

<img src="man/figures/vi-regime-forecast.png" width="720" alt="Separated series with two identified regimes, the returned transition matrix, and returned sigma from 1.387 to 1.398. The axis pad is visual.">

<img src="man/figures/vi-regime-forecast-quiet.png" width="720" alt="Quiet series with one regime, no transition matrix, and returned sigma from 0.012074 to 0.012075. The axis pad is visual.">

**ForecastIntelligence, drawn by VI.** Both series are deterministic inputs. `fi_fit_markov_switching` returns the regime path, `p_stay`, and a transition matrix only when the fit identifies one. `fi_garch_fit` and `fi_garch_forecast` return the sigma path.

The separated series is identified as `REGIME_STRUCTURE_IDENTIFIED`, two regimes, `p_stay` 0.9775. The heatmap cells are that returned matrix, rounded to four decimals, with the from-state on the vertical axis. The quiet series is `NO_REGIME_STRUCTURE`, one regime, `p_stay` 1, and the fit returns no transition matrix, so the panel is the stay probability alone. Returned sigma on the separated series runs from 1.38670731 to 1.39846558. Returned sigma on the quiet series runs from 0.01207444 to 0.01207502. The y window adds a pad around those returned ends, and the chart title says that pad is visual. The sigma values themselves are unchanged. The runnable script is `inst/examples/regime-forecast.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/regime-forecast.R")
VisualizationIntelligence::vi_board_html(forecast_board)
```

</details>

### Linear structure — MathematicalIntelligence

<img src="man/figures/vi-mathematical-structure.png" width="720" alt="RK4 and Euler phase portrait, state against time, eigenvalues, eigenvectors, and step sensitivity">

**MathematicalIntelligence, drawn by VI.** The derivative and the matrix are inputs. `mathi_ode` returns the RK4 and Euler states. `mathi_eigensystem` returns the eigenpairs. `mathi_step_sensitivity` returns the derivative of `cos(40x)` at 0.2 across the requested step scales.

The phase title prints the returned Euler-versus-RK4 max absolute gap, about 0.024 on this grid. The eigenvalues are real, near -0.673 and -0.327, and the returned residual is about 1e-16. The eigenvector panel draws each returned vector from the origin. The sensitivity panel draws the returned derivatives; the relative spread on these scales is about 0.73. The runnable script is `inst/examples/mathematical-structure.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/mathematical-structure.R")
VisualizationIntelligence::vi_board_html(math_board)
```

</details>

### Returned frontier — DecisionIntelligence

<img src="man/figures/vi-decision-frontier.png" width="720" alt="Returned resource-outcome frontier, declining marginal outcome, and three trusted selections">

**DecisionIntelligence, drawn by VI.** `aq_opt_build_frontier` on the direct-spend fixture returns 29 states. `aq_opt_select` at requested resources 8, 12, and 16 lands on those states: interpolated false, trusted true, outcomes about 14.75, 17.37, and 19.11. The curves are the returned outcome and marginal, ordered by resource for reading. A selected state is not permission to act. The runnable script is `inst/examples/decision-frontier.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/decision-frontier.R")
VisualizationIntelligence::vi_board_html(frontier_board)
```

</details>

### Ranking stability — RankingIntelligence

<img src="man/figures/vi-ranking-stability.png" width="720" alt="Point scores beside P(best), pairwise probabilities, independence against a supplied copula, and the returned copula interval">

**RankingIntelligence 0.4.0, drawn by VI.** `rk_fixture_point_vs_uncertainty` supplies the items. `rk_rank`, `rk_p_best`, `rk_expected_rank`, and `rk_p_gt` return the order, the probability of being best, the expected rank, and the pairwise probabilities, each probability call at `n_grid = 256`. The point order is noisy_star 2.4, solid_a 1.05, solid_b 0.95. Independence P(best) is noisy_star 0.1659, solid_a 0.2326, solid_b 0.6015. Expected rank is noisy_star 2.373, solid_a 1.777, solid_b 1.849. The point leader is noisy_star, the P(best) leader is solid_b, and the expected-rank leader is solid_a. The heatmap is the returned pairwise matrix, rounded to four decimals, on the domain 0 to 1.

The Gaussian correlation is an input, not a fixture output: the off-diagonals are 0.85, 0.20, and 0.15. `rk_p_best_gaussian_copula` at 2000 draws and seed 11 returns noisy_star 0.0095, solid_a 0.0095, solid_b 0.981, with standard errors 0.002169, 0.002169, and 0.003053. The forest draws the returned interval ends q025 0.005249, 0.005249, 0.975 and q975 0.01375, 0.01375, 0.987. Independence on `rk_p_best` is true. Independence on the copula return is false. No interval is drawn for the independence probabilities. `rk_ranking_revision` reports `is_decision_authorization` false. A ranking is not a decision authorization.

`rk_fixture_heterogeneous` needs ProbabilityEngine. Its point order and its P(best) order agree: gamma, then normal, then student. Returned P(best) is normal 0.1452, gamma 0.7549, student 0.09981. The point scores are gamma 2, normal 0.4, student 0. Hover a bar, a heatmap cell, or a forest interval to read the returned value. Printed bar labels are a short reading; the series keeps the returned number, and the tooltip shows six digits. The whole ranking block returned in about 0.01 seconds. The runnable script is `inst/examples/ranking-stability.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/ranking-stability.R")
VisualizationIntelligence::vi_board_html(ranking_board)
```

</details>

### Measurement architecture — MeasurementIntelligence

<img src="man/figures/vi-measurement-architecture.png" width="720" alt="Returned reliability, variance shares, corrected item-total correlations, and finite abilities from the fictional measurement examples">

**MeasurementIntelligence 0.5.0, drawn by VI.** `meas_example` supplies the scale, proxy, ratings, and IRT tables. The package message is that all of them are fictional demonstration data. `meas_cronbach`, `meas_split_half`, `meas_icc`, `meas_dimensionality`, `meas_item_total`, `meas_proxy`, `meas_rasch_fit`, `meas_2pl_fit`, and `meas_qualify_downstream` return the artifacts. Each scale call passes `item_cols` and `respondent_id`. The ratings ICC uses `respondent_id = "target_id"`.

Returned scale alpha is 0.9600814. Split-half Spearman-Brown is 0.9061362. Scale ICC(1) is 0.8429789. Proxy correlation is 0.9523810. Ratings ICC(1) is 0.25. The chart categories are the short names alpha, split-half, scale icc1, proxy r, and ratings icc1. The first variance share is 0.9012848, the unidimensional hint is true, and the math residual max is about 1.63e-15. The qualification relation is `QUALIFIES` and the confidence is `not_established`. Alpha is not construct validity. A high alpha is not proof of unidimensionality. The proxy correlation is not causal. ICC(1,1) is not ICC(2,1) or ICC(3,1).

Ten Rasch abilities are non-finite and are omitted. The ability panel is a scatter, so those respondents are gaps. Rasch item difficulties are all 0, and their missing standard errors are not drawn. Every 2PL discrimination is 1.71. The amber points are the returned 2PL EAP abilities. EAP is not the Rasch MLE. The block returned in about 0.25 seconds. The runnable script is `inst/examples/measurement-architecture.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/measurement-architecture.R")
VisualizationIntelligence::vi_board_html(measurement_board)
```

</details>

### Structural decomposition — StructuralIntelligence

<img src="man/figures/vi-structural-decomposition.png" width="720" alt="Returned loadings and beta for two supplied indicator tables, beside three supplied indicator series">

**StructuralIntelligence 0.1.0, drawn by VI.** The only calculator called is `sti_fit_sem`. The indicator tables are supplied. Strong and mild fits return. The weak table is refused with code `WEAKLY_IDENTIFIED` and the message that measurement is too weak for a directed latent path claim. No zero beta is drawn for that refusal.

Strong beta is 0.6994253. Mild beta is 0.2494963. Strong loadings on x are 1, 1.001, and 0.9051. Strong loadings on y are 1, 0.8575, and 0.7857. Mild loadings on x match the strong table. Mild loadings on y are 1, 0.8806, and 0.8027. Both accepted fits report `claimed_signal` true, `claimed_identifiable` true, and `pca_path` false. The line is the supplied strong x1, strong y1, and mild y1 series. Factor scores were not returned, and the title says so. The block returned in about 0.03 seconds. The runnable script is `inst/examples/structural-decomposition.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/structural-decomposition.R")
VisualizationIntelligence::vi_board_html(structural_board)
```

</details>

### Population totals — SurveyIntelligence

<img src="man/figures/vi-survey-population.png" width="720" alt="Supplied stratum weights, returned population totals, and the change in the Horvitz-Thompson standard error">

**SurveyIntelligence 0.1.0, drawn by VI.** The sample, weights, strata, and PSUs are supplied: twelve responses, weights that sum to 280, three strata, and two PSUs in each stratum. `svi_ht_total`, `svi_hajek_total`, and `svi_greg_total` return the totals. A second Horvitz-Thompson call omits stratum and PSU. Installed GREG takes no auxiliary regressor. Its returned `method_note` is `stratum_hajek`.

When the weights sum to 280, HT, Hajek, and GREG all return total 3815, standard error 741.6703, and N-hat 280. The same HT call without stratum and PSU still returns 3815, with standard error 556.3847. The picture is that change in the returned standard error. No interval is constructed from it.

When every weight is doubled and `n_pop` stays 280, HT returns 7630, Hajek returns 3815, and GREG returns 7630. Each of those three standard errors is 1483.3405. N-hat is 560. HT without stratum and PSU returns 7630 with standard error 1125.1568. The note `stratum_hajek` does not mean the GREG total equals the Hajek total on this heavy design. The weight bars are the design. The other bars are returned estimates. The runnable script is `inst/examples/survey-population.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/survey-population.R")
VisualizationIntelligence::vi_board_html(survey_board)
```

</details>

### Claim, sensitivity, and path risk — FinancialIntelligence

<img src="man/figures/vi-financial-claim.png" width="720" alt="Eighty returned discounted payoffs, a grid of closed-form call values, call put and forward, analytic and finite-move greeks, and two returned probability measures">

**FinancialIntelligence 0.4.4, drawn by VI.** The claim is a terminal call at spot 100, strike 100, rate 0.05, volatility 0.20, and horizon 1. `fi_bs` returns call 10.45058, put 5.573526, and forward 4.877058. `fi_claim_sensitivities` returns the analytic greeks and the finite moves: delta 0.6368307 and 0.6461246, vega 37.52403 and 37.57037, theta -6.414028 and -6.411157, rho 53.23248 and 53.29960. The pairing is finite `dV_dstate` with delta, `dV_dvol` with vega, `dV_dtime` with theta, and `dV_drate` with rho.

`fi_claim_mc` at 80 paths and seed 11 returns mean 9.035011, median 2.510192, and standard error 1.4613. The Monte Carlo mean is a separate return from the closed form. Each cell of the heatmap is one more `fi_bs` call, spots 80 to 120 by 10 and volatilities 0.10, 0.15, 0.20, 0.30, and 0.40. The cell at spot 100 and volatility 0.20 equals the closed-form call. The returned grid runs from 0.1475703 to 32.23429. The color scale uses that returned range. Cell labels are off, because a full returned value does not fit the cell; hover reads it.

`fi_risk` is called on the returned payoffs with `alpha = 0.95` and the process axis set true. The definition is `MARK_TO_MODEL_VS_MEAN` and the convention is `POSITIVE_LOSS`. Returned volatility is 12.98832, downside probability is 0, VaR is 0, expected shortfall is 0, and the hitting measure is 0.46250. The probability chart draws only downside probability and hitting, on 0 to 1, because volatility would flatten those two probabilities. Volatility, VaR, and expected shortfall stay in the title. A zero VaR on this definition is not a claim of no risk. A price is not permission to trade. The package calls in this example took 28 seconds, almost all of it the 80-path claim. In headless Chrome, `performance.memory.usedJSHeapSize` read 64,000,000 bytes after this board. Printed bar labels are a short reading. The series keeps the returned number, and the tooltip shows six digits. The runnable script is `inst/examples/financial-claim.R`.

<details>
<summary>Copy this example</summary>

```r
source("inst/examples/financial-claim.R")
VisualizationIntelligence::vi_board_html(financial_board)
```

</details>

## Available in this version

- Native ECharts options: bars, lines, pies, radar, boxplot, calendar heatmap, tree, two axes, zoom, a toolbox, and click handlers.
- Prepared charts: bars, lines, areas, scatters, histograms, densities, QQ plots, residuals, calibration and ROC coordinates, intervals, heatmaps, candlesticks, Sankey, networks, treemaps, sunbursts, funnels, and gauges.
- A custom series whose painter is a JavaScript function you register by name.
- Boards, tabs, and sections.
- Process scenes from the nodes, edges, and groups you supply, including a transition when the next scene replaces the current chart.
- Supplied vector fields and contour paths. Vertices and endpoints stay yours; the chart draws the segments.
- A board `link` that connects the panels' tooltips.
- A transition-system board: matrix, directed graph, holding curve, and population curve from one supplied registry.
- A supplied scalar field with the two selected cross-sections (`vi_surface_views()`). Absent cells and explicit missing values stay broken on the line.
- A supplied interval fan (`vi_interval_fan()`) beside separately supplied trajectories.
- Parallel coordinates for a supplied numeric ensemble (`vi_parallel()`).
- Evolution playback over supplied frames (`vi_evolution()`), including an explicit empty frame. A function from a supplied frame to a chart rebuilds a cartesian 3D view for each registered state.
- Cartesian 3D for supplied grids, point clouds, paths, and endpoint vectors (`vi_surface_3d()`, `vi_points_3d()`, `vi_path_3d()`, `vi_vectors_3d()`), drawn by vendored ECharts-GL 2.1.0.
- Matched-vertex motion between supplied 3D frames. The same scenario and time can drive a surface, a field, trajectories, a process scene, a heatmap, and a line. The 3D vertices glide; the committed option is the supplied frame. During the glide the caption says the paint is visual and the supplied frame is the seek target. `__viSuppliedRows` holds those seek-target triples, including surfaces, and is cleared when the supplied frame commits. `getOption()` during the glide still returns the visual coordinates.
- Analytical boards for a returned scoping graph, an associative diffusion, probability geometry, a regime forecast, a linear structure, a direct-spend frontier, a ranking under independence and a supplied copula, a measurement architecture, a structural decomposition, design-based population totals, and a terminal-call claim. Each example calls the installed package that produced the numbers.
- Renderer updates on a chart that is already open: `merge`, `reset`, and `replace`.

Copy any fenced example into a new R session. Each one calls `VisualizationIntelligence::` and, where the input is a table, builds a `data.table`.

## Playback from Shiny

The evolution example above is the standalone player. `vi_bind_frames()`, `vi_seek()`, `vi_play()`, and `vi_pause()` drive the same frames on a chart that is already open. The browser object those calls use is `window.VisualizationIntelligence`.

## Install

From a local source tree, into a library you choose:

```r
install.packages("path/to/VisualizationIntelligence", repos = NULL, type = "source")
```

R >= 4.1.0. The package imports htmlwidgets, data.table, htmltools, jsonlite, and tools. ECharts 6.1.0 is pinned inside the package. ECharts-GL 2.1.0 is vendored beside it for cartesian 3D. The shared page in [Shared rendering](#shared-rendering) opens those same files without an R process.

## Cafe orders

<img src="man/figures/vi-hero.png" width="720" alt="Cafe orders: blue revenue bars and an orange visits line on a second axis">

**Native.** A native option plus a `data.table` payload. `yAxisIndex = 1L` stays the JSON number `1`. The click handler is JavaScript passed through `vi_on()`, not a string stored inside the option.

<details>
<summary>Copy this example</summary>

```r
orders <- data.table::data.table(
  month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue = c(42, 48, 45, 61, 58, 72),
  visits = c(320, 340, 300, 410, 390, 460)
)
payload <- VisualizationIntelligence::vi_payload(orders, id = "orders")
option <- list(
  title = list(text = "Cafe orders"),
  legend = list(top = 34),
  tooltip = list(trigger = "axis"),
  xAxis = list(type = "category"),
  yAxis = list(
    list(type = "value", name = "Revenue", nameTextStyle = list(align = "left")),
    list(type = "value", name = "Visits", nameTextStyle = list(align = "right"))
  ),
  series = list(
    list(type = "bar", name = "Revenue", encode = list(x = "month", y = "revenue")),
    list(
      type = "line", name = "Visits", yAxisIndex = 1L,
      encode = list(x = "month", y = "visits")
    )
  ),
  animation = FALSE
)
VisualizationIntelligence::vi_render(
  VisualizationIntelligence::vi_chart(
    option,
    VisualizationIntelligence::vi_controls(on = VisualizationIntelligence::vi_on(
      "click",
      "function(params) { console.log(params.name); }"
    ))
  ),
  payload,
  width = 960,
  height = 540
)
```

</details>

## Cafe orders, dark

<img src="man/figures/vi-hero-dark.png" width="720" alt="Cafe orders on the dark theme: highlighted revenue bars and an amber visits line">

**Native.** The same option. `theme = "vi-dark"` selects the dark background, the night palette, and the title glow. The click handler is unchanged.

<details>
<summary>Copy this example</summary>

```r
orders <- data.table::data.table(
  month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue = c(42, 48, 45, 61, 58, 72),
  visits = c(320, 340, 300, 410, 390, 460)
)
payload <- VisualizationIntelligence::vi_payload(orders, id = "orders")
option <- list(
  title = list(text = "Cafe orders"),
  legend = list(top = 34),
  tooltip = list(trigger = "axis"),
  xAxis = list(type = "category"),
  yAxis = list(
    list(type = "value", name = "Revenue", nameTextStyle = list(align = "left")),
    list(type = "value", name = "Visits", nameTextStyle = list(align = "right"))
  ),
  series = list(
    list(type = "bar", name = "Revenue", encode = list(x = "month", y = "revenue")),
    list(
      type = "line", name = "Visits", yAxisIndex = 1L,
      encode = list(x = "month", y = "visits")
    )
  ),
  animation = FALSE
)
VisualizationIntelligence::vi_render(
  VisualizationIntelligence::vi_chart(
    option,
    VisualizationIntelligence::vi_controls(
      theme = "vi-dark",
      on = VisualizationIntelligence::vi_on(
        "click",
        "function(params) { console.log(params.name); }"
      )
    )
  ),
  payload,
  width = 960,
  height = 540
)
```

</details>

## Orders by channel

<img src="man/figures/vi-pie.png" width="480" alt="Donut chart of Shop, Web, and Wholesale orders">

**Native.** Pie is a native ECharts series drawn with `vi_render()`.

<details>
<summary>Copy this example</summary>

```r
slices <- data.table::data.table(
  channel = c("Shop", "Web", "Wholesale"),
  orders = c(46, 32, 18)
)
VisualizationIntelligence::vi_render(list(
  title = list(text = "Orders by channel"),
  tooltip = list(trigger = "item"),
  series = list(list(
    type = "pie",
    radius = c("38%", "66%"),
    center = c("50%", "56%"),
    data = lapply(seq_len(nrow(slices)), function(i) {
      list(name = slices$channel[[i]], value = slices$orders[[i]])
    })
  )),
  animation = FALSE
), width = 720, height = 520)
```

</details>

## Actual and planned

<img src="man/figures/vi-bars.png" width="720" alt="Grouped bars of actual and planned revenue by quarter">

**VI.** `vi_bars()` reads a prepared table. Apply the report theme afterwards with `vi_style()`.

<details>
<summary>Copy this example</summary>

```r
quarters <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    quarter = c("Q1", "Q2", "Q3", "Q4"),
    actual = c(80, 110, 128, 105),
    planned = c(90, 100, 120, 115)
  ),
  list(
    source = list(id = "quarters"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("actual"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("planned"), unit = "USD")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_bars(
  quarters, "quarter", c("actual", "planned"),
  title = "Actual and planned"
)
chart <- VisualizationIntelligence::vi_style(
  chart,
  VisualizationIntelligence::vi_theme("report"),
  options = list(animation = FALSE)
)
VisualizationIntelligence::vi_widget(chart, width = 960, height = 540)
```

</details>

## Revenue and margin

<img src="man/figures/vi-mixed.png" width="720" alt="Actual bars, planned line, margin area, a dashed target, and a Peak label on Q3">

**VI.** One prepared table, three series, a reference line at 100, and a label on Q3. Margin uses the second value axis, so its band fills that panel.

<details>
<summary>Copy this example</summary>

```r
wide <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    quarter = c("Q1", "Q2", "Q3", "Q4"),
    actual = c(80, 110, 128, 105),
    planned = c(90, 100, 120, 115),
    margin = c(0.18, 0.23, 0.26, 0.21)
  ),
  list(
    source = list(id = "mixed"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("actual"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("planned"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("margin"), unit = "ratio")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_compose(
  wide, "quarter",
  list(
    VisualizationIntelligence::vi_series("actual", "bar"),
    VisualizationIntelligence::vi_series("planned", "line"),
    VisualizationIntelligence::vi_series("margin", "area", axis = 1L)
  ),
  title = "Revenue and margin",
  theme = VisualizationIntelligence::vi_theme("report")
)
chart <- VisualizationIntelligence::vi_reference(
  chart, 100, series = "actual", labels = "Target",
  options = list(lineStyle = list(color = "#7654a7", type = "dashed"))
)
chart <- VisualizationIntelligence::vi_annotation(chart, "Q3", 128, "Peak", series = "actual")
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 560
)
```

</details>

## Regional orders

<img src="man/figures/vi-grouped.png" width="720" alt="North and South order lines. North has no point at week 2">

**VI.** Long data from `vi_prepare_series()`. The missing North week stays a gap.

<details>
<summary>Copy this example</summary>

```r
long <- VisualizationIntelligence::vi_prepare_series(
  data.table::data.table(
    week = c("W1", "W2", "W3", "W4", "W5"),
    North = c(7, NA, 9, 11, 10),
    South = c(6, 7, 10, 9, 12)
  ),
  id = "week",
  measure = c("North", "South"),
  units = c(North = "count", South = "count"),
  metadata = list(
    source = list(id = "regions"),
    currentness = "unknown",
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_grouped(
  long, "week", "value", type = "line",
  title = "Regional orders",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 540
)
```

</details>

## Supplied bins

<img src="man/figures/vi-histogram.png" width="720" alt="Histogram of supplied bins from 0 to 60 minutes, counted in tickets">

**VI.** You supply the bin edges, the closure, and the counts. The chart does not choose a bin width.

<details>
<summary>Copy this example</summary>

```r
bins <- VisualizationIntelligence::vi_prepare_distribution(
  data.table::data.table(
    lower = c(0, 10, 20, 30, 40, 50),
    upper = c(10, 20, 30, 40, 50, 60),
    count = c(2, 8, 15, 11, 6, 2),
    closure = "[)"
  ),
  "histogram",
  list(
    source = list(id = "ticket-bins"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("lower"), unit = "minutes"),
      list(ref = VisualizationIntelligence::vi_ref("upper"), unit = "minutes"),
      list(ref = VisualizationIntelligence::vi_ref("count"), unit = "tickets")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_distribution(bins, "histogram", title = "Supplied bins")
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 540
)
```

</details>

Density and QQ use the same constructor. A box, correlation, or violin table can be prepared and stored. Histogram, density, and QQ are the distribution charts this version draws.

<details>
<summary>Density, QQ, and a stored box shape</summary>

```r
density <- VisualizationIntelligence::vi_prepare_distribution(
  data.table::data.table(x = c(0, 1, 2, 3), y = c(0.1, 0.4, 0.4, 0.1)),
  "density",
  list(
    source = list(id = "density"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("x"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("y"), unit = "1/USD")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
VisualizationIntelligence::vi_distribution(density, "density", title = "Supplied density")
```

```r
qq <- VisualizationIntelligence::vi_prepare_distribution(
  data.table::data.table(
    position = c(0.25, 0.5, 0.75),
    theoretical = c(-0.67, 0, 0.67),
    observed = c(-0.4, 0.1, 0.8)
  ),
  "qq",
  list(
    source = list(id = "qq"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("theoretical"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("observed"), unit = "USD")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
VisualizationIntelligence::vi_distribution(qq, "qq", title = "Supplied quantiles")
```

```r
box <- VisualizationIntelligence::vi_prepare_distribution(
  data.table::data.table(
    lower_whisker = 1, q1 = 2, median = 3, q3 = 4, upper_whisker = 6
  ),
  "box",
  list(
    source = list(id = "box"),
    currentness = "unknown",
    limitations = "Literal illustrative inputs for the README."
  )
)
box$metadata$shape
```

</details>

## Supplied residuals

<img src="man/figures/vi-residuals.png" width="720" alt="Residual scatter around zero against supplied fitted values">

**VI.** Residuals, calibration, and ROC coordinates are drawn as you supply them. The chart does not fit a line or compute a rate.

<details>
<summary>Copy this example</summary>

```r
residuals <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    fitted = c(2, 4, 6, 8, 10, 12, 14, 16),
    residual = c(-1.2, 0.4, 0.8, -0.3, 0.2, -0.6, 0.9, -0.1)
  ),
  list(
    source = list(id = "residuals"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("fitted"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("residual"), unit = "USD")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_diagnostic(
  residuals, "fitted", "residual", kind = "residuals",
  title = "Supplied residuals"
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 540
)
```

</details>

<details>
<summary>Calibration and ROC coordinates</summary>

```r
rates <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(predicted = c(0.2, 0.5, 0.8), observed = c(0.1, 0.55, 0.7)),
  list(
    source = list(id = "rates"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("predicted"), unit = "rate"),
      list(ref = VisualizationIntelligence::vi_ref("observed"), unit = "rate")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
VisualizationIntelligence::vi_diagnostic(
  rates, "predicted", "observed", kind = "calibration",
  title = "Supplied calibration"
)
```

```r
roc <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(threshold = c(0.1, 0.4, 0.9), detection = c(0.2, 0.6, 0.95)),
  list(
    source = list(id = "roc"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("threshold"), unit = "rate"),
      list(ref = VisualizationIntelligence::vi_ref("detection"), unit = "rate")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
VisualizationIntelligence::vi_diagnostic(
  roc, "threshold", "detection", kind = "roc",
  title = "Supplied ROC coordinates"
)
```

</details>

## Supplied prediction interval

<img src="man/figures/vi-interval.png" width="720" alt="Line, points, and a connected prediction band at level 0.8">

**VI.** The band is the lower and upper columns in the table. `vi_interval()` connects adjacent rows. `vi_uncertainty()` draws the same supplied endpoints on their own.

<details>
<summary>Copy this example</summary>

```r
interval_meta <- list(
  source = list(id = "forecast"),
  currentness = "unknown",
  units = list(
    list(ref = VisualizationIntelligence::vi_ref("estimate"), unit = "USD"),
    list(ref = VisualizationIntelligence::vi_ref("observed"), unit = "USD"),
    list(ref = VisualizationIntelligence::vi_ref("lower"), unit = "USD"),
    list(ref = VisualizationIntelligence::vi_ref("upper"), unit = "USD")
  ),
  uncertainty = list(list(
    id = "prediction",
    target = VisualizationIntelligence::vi_ref("estimate"),
    lower = VisualizationIntelligence::vi_ref("lower"),
    upper = VisualizationIntelligence::vi_ref("upper"),
    kind = "prediction",
    level = 0.8
  )),
  limitations = "Literal illustrative inputs for the README."
)
forecast <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    step = 1:6,
    estimate = c(10, 12, 13, 16, 15, 18),
    observed = c(9, 12, 12, 15, 16, 17),
    lower = c(8, 10, 11, 14, 13, 15),
    upper = c(12, 15, 16, 19, 17, 21)
  ),
  interval_meta
)
chart <- VisualizationIntelligence::vi_compose(
  forecast, "step",
  list(
    VisualizationIntelligence::vi_series("estimate", "line"),
    VisualizationIntelligence::vi_series("observed", "scatter")
  ),
  intervals = list(VisualizationIntelligence::vi_interval("estimate", "prediction", connect = TRUE)),
  x_type = "value",
  title = "Supplied prediction interval",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 560
)
```

</details>

<details>
<summary><code>vi_uncertainty()</code></summary>

```r
interval_meta <- list(
  source = list(id = "forecast"),
  currentness = "unknown",
  units = list(
    list(ref = VisualizationIntelligence::vi_ref("estimate"), unit = "USD"),
    list(ref = VisualizationIntelligence::vi_ref("lower"), unit = "USD"),
    list(ref = VisualizationIntelligence::vi_ref("upper"), unit = "USD")
  ),
  uncertainty = list(list(
    id = "prediction",
    target = VisualizationIntelligence::vi_ref("estimate"),
    lower = VisualizationIntelligence::vi_ref("lower"),
    upper = VisualizationIntelligence::vi_ref("upper"),
    kind = "prediction",
    level = 0.8
  )),
  limitations = "Literal illustrative inputs for the README."
)
forecast <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    step = 1:6,
    estimate = c(10, 12, 13, 16, 15, 18),
    lower = c(8, 10, 11, 14, 13, 15),
    upper = c(12, 15, 16, 19, 17, 21)
  ),
  interval_meta
)
VisualizationIntelligence::vi_uncertainty(
  forecast, "step", "estimate", "prediction",
  connect = TRUE, title = "Supplied prediction interval"
)
```

</details>

## Supplied differences

<img src="man/figures/vi-heatmap.png" width="720" alt="Blue-to-orange heatmap. South week 3 is absent and North week 4 is missing">

**VI.** The color domain is the one you pass. An absent South/week-3 row and a missing North/week-4 value both stay empty.

<details>
<summary>Copy this example</summary>

```r
cells <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    week = factor(c("W1", "W2", "W3", "W4", "W1", "W2", "W4"), levels = c("W1", "W2", "W3", "W4")),
    region = factor(c("North", "North", "North", "North", "South", "South", "South"), levels = c("North", "South")),
    difference = c(-2, 1, 3, NA, 0, -1, 4)
  ),
  list(
    source = list(id = "cells"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("difference"), unit = "USD")),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_heatmap(
  cells, "week", "region", "difference",
  domain = c(-3, 4),
  colors = c("#1d4e89", "#f8fafc", "#e07a2f"),
  title = "Supplied differences",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 540
)
```

</details>

## Supplied prices

<img src="man/figures/vi-candlestick.png" width="720" alt="Candlesticks for six supplied sessions, green up and red down">

**VI.** Open, close, low, and high come from the table. The value axis starts from the chart default, so the candles sit in the upper part of the panel.

<details>
<summary>Copy this example</summary>

```r
prices <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    day = as.Date(c("2026-01-02", "2026-01-05", "2026-01-06", "2026-01-07", "2026-01-08", "2026-01-09")),
    open = c(102, 108, 105, 112, 109, 114),
    close = c(108, 104, 111, 109, 115, 112),
    low = c(100, 102, 103, 107, 108, 110),
    high = c(110, 110, 114, 114, 117, 118)
  ),
  list(
    source = list(id = "prices"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("open"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("close"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("low"), unit = "USD"),
      list(ref = VisualizationIntelligence::vi_ref("high"), unit = "USD")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_candlestick(
  prices, "day",
  title = "Supplied prices",
  theme = VisualizationIntelligence::vi_theme("report"),
  series_options = list(itemStyle = list(
    color = "#09846f", color0 = "#b33d53",
    borderColor = "#09846f", borderColor0 = "#b33d53"
  ))
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 540
)
```

</details>

## Supplied flows

<img src="man/figures/vi-sankey.png" width="720" alt="Sankey from Inbound into Research and Delivery, then to Complete">

**VI.** `vi_sankey()` draws the supplied nodes and links.

<details>
<summary>Copy this example</summary>

```r
flow_nodes <- data.table::data.table(
  id = c("in", "research", "delivery", "out"),
  label = c("Inbound", "Research", "Delivery", "Complete")
)
flow_links <- data.table::data.table(
  source = c("in", "in", "research", "delivery"),
  target = c("research", "delivery", "out", "out"),
  flow = c(7.25, 4.75, 7.25, 4.75)
)
network <- VisualizationIntelligence::vi_prepare_network(
  flow_nodes, flow_links,
  list(
    source = list(id = "flow"),
    currentness = "unknown",
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_sankey(
  network, weight = "flow", label = "label",
  title = "Supplied flows",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 560
)
```

</details>

## Supplied positions

<img src="man/figures/vi-network.png" width="720" alt="Four nodes at supplied x and y positions, with the same flows as links">

**VI.** `layout = "none"` keeps the coordinates on the node table.

<details>
<summary>Copy this example</summary>

```r
placed <- data.table::data.table(
  id = c("in", "research", "delivery", "out"),
  label = c("Inbound", "Research", "Delivery", "Complete"),
  x = c(0, 1, 1, 2),
  y = c(1, 0, 2, 1)
)
flow_links <- data.table::data.table(
  source = c("in", "in", "research", "delivery"),
  target = c("research", "delivery", "out", "out"),
  flow = c(7.25, 4.75, 7.25, 4.75)
)
placed_net <- VisualizationIntelligence::vi_prepare_network(
  placed, flow_links,
  list(
    source = list(id = "placed-flow"),
    currentness = "unknown",
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_network(
  placed_net, label = "label", weight = "flow",
  layout = "none", x = "x", y = "y",
  title = "Supplied positions",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 560
)
```

</details>

## Supplied allocation

<img src="man/figures/vi-treemap.png" width="720" alt="Treemap of Budget split into Research and Delivery">

<img src="man/figures/vi-sunburst.png" width="520" alt="Sunburst of the same Budget hierarchy">

**VI.** Child values sum to their parent. The hierarchy records that relationship; the chart does not invent a remainder.

<details>
<summary>Treemap</summary>

```r
hierarchy <- VisualizationIntelligence::vi_prepare_hierarchy(
  data.table::data.table(
    id = c("root", "research", "delivery", "lab", "field", "local", "remote"),
    parent = c(NA, "root", "root", "research", "research", "delivery", "delivery"),
    label = c("Budget", "Research", "Delivery", "Lab", "Field", "Local", "Remote"),
    value = c(100, 40, 60, 25, 15, 35, 25)
  ),
  roots = "root",
  additive = TRUE,
  metadata = list(
    source = list(id = "budget"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("value"), unit = "USD")),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_treemap(
  hierarchy, label = "label",
  title = "Supplied allocation",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 960, height = 560
)
```

</details>

<details>
<summary>Sunburst</summary>

```r
hierarchy <- VisualizationIntelligence::vi_prepare_hierarchy(
  data.table::data.table(
    id = c("root", "research", "delivery", "lab", "field", "local", "remote"),
    parent = c(NA, "root", "root", "research", "research", "delivery", "delivery"),
    label = c("Budget", "Research", "Delivery", "Lab", "Field", "Local", "Remote"),
    value = c(100, 40, 60, 25, 15, 35, 25)
  ),
  roots = "root",
  additive = TRUE,
  metadata = list(
    source = list(id = "budget"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("value"), unit = "USD")),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_sunburst(
  hierarchy, label = "label",
  title = "Supplied allocation",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 720, height = 640
)
```

</details>

## Supplied stages

<img src="man/figures/vi-funnel.png" width="420" alt="Funnel from Visit through Start and Verify to Complete">

**VI.** `vi_funnel()` draws the supplied stage volumes.

<details>
<summary>Copy this example</summary>

```r
stages <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    stage = c("Visit", "Start", "Verify", "Complete"),
    volume = c(1000, 680, 520, 210)
  ),
  list(
    source = list(id = "stages"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("volume"), unit = "count")),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_funnel(
  stages, "stage", "volume", sort = "none",
  title = "Supplied stages",
  theme = VisualizationIntelligence::vi_theme("report")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, VisualizationIntelligence::vi_theme("report"), options = list(animation = FALSE)),
  width = 720, height = 560
)
```

</details>

## Shop temperature

<img src="man/figures/vi-gauge.png" width="390" alt="Dark gauge with the needle at -10 degrees Celsius, scale from -40 to 60">

**VI.** One row, an explicit minimum, and an explicit maximum.

<details>
<summary>Copy this example</summary>

```r
indicator <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(label = "Temperature", temperature = -10),
  list(
    source = list(id = "temperature"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("temperature"), unit = "degC")),
    limitations = "Literal illustrative inputs for the README."
  )
)
midnight <- VisualizationIntelligence::vi_theme("midnight")
chart <- VisualizationIntelligence::vi_gauge(
  indicator, "temperature", min = -40, max = 60, label = "label",
  title = "Shop temperature", theme = midnight,
  series_options = list(detail = list(formatter = "{value} degC")),
  controls = VisualizationIntelligence::vi_controls(theme = "vi-dark")
)
VisualizationIntelligence::vi_widget(
  VisualizationIntelligence::vi_style(chart, midnight, options = list(animation = FALSE)),
  width = 720, height = 520
)
```

</details>

## Supplied score ranges

<img src="man/figures/vi-custom.png" width="720" alt="Horizontal range bars for North, South, and West">

**Native.** The painter is a real JavaScript function. `register_series` registers it by name, and the series points `renderItem` at that name. `update = "reset"` replaces the option on the same chart instance when this widget is drawn again.

<details>
<summary>Copy this example</summary>

```r
painter <- htmlwidgets::JS(paste0(
  "function(params, api) {",
  "var y = api.value(1);",
  "var a = api.coord([api.value(0), y]);",
  "var b = api.coord([api.value(2), y]);",
  "return {type:'rect', shape:{",
  "x:Math.min(a[0], b[0]), y:a[1] - 16, width:Math.abs(b[0] - a[0]), height:32",
  "}, style:api.style()};}"
))
ranges <- data.table::data.table(
  lane = c("North", "South", "West"),
  start = c(18, 30, 12),
  end = c(74, 62, 48)
)
option <- list(
  title = list(text = "Supplied score ranges"),
  tooltip = list(trigger = "item"),
  xAxis = list(type = "value", min = 0, max = 100, name = "Score"),
  yAxis = list(type = "category", data = as.list(ranges$lane)),
  series = list(list(
    type = "custom",
    name = "Range",
    renderItem = "viRange",
    data = lapply(seq_len(nrow(ranges)), function(i) {
      list(
        value = c(ranges$start[[i]], i - 1, ranges$end[[i]], i - 1),
        itemStyle = list(color = c("#1d4e89", "#e07a2f", "#0e8f7a")[[i]])
      )
    })
  )),
  animation = FALSE
)
VisualizationIntelligence::vi_render(
  VisualizationIntelligence::vi_chart(option, VisualizationIntelligence::vi_controls(
    update = "reset",
    register_series = list(name = "viRange", render = painter)
  )),
  width = 960,
  height = 480
)
```

</details>

## Revenue, with zoom

<img src="man/figures/vi-zoom.png" width="720" alt="Revenue line with a data-zoom slider at about 70 percent and toolbox icons">

**Native.** A line option with `vi_zoom_options()` and `vi_toolbox_options()`.

<details>
<summary>Copy this example</summary>

```r
orders <- data.table::data.table(
  month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue = c(42, 48, 45, 61, 58, 72),
  visits = c(320, 340, 300, 410, 390, 460)
)
payload <- VisualizationIntelligence::vi_payload(orders, id = "orders")
option <- c(
  list(
    title = list(text = "Revenue, with zoom"),
    tooltip = list(trigger = "axis"),
    grid = list(top = 72, left = 28, right = 24, bottom = 72, containLabel = TRUE),
    xAxis = list(type = "category"),
    yAxis = list(type = "value", name = "Revenue", nameTextStyle = list(align = "left")),
    series = list(list(
      type = "line", name = "Revenue",
      encode = list(x = "month", y = "revenue")
    )),
    animation = FALSE
  ),
  VisualizationIntelligence::vi_zoom_options(start = 0, end = 70),
  VisualizationIntelligence::vi_toolbox_options()
)
VisualizationIntelligence::vi_render(option, payload, width = 960, height = 540)
```

</details>

## One page, three charts

<img src="man/figures/vi-board.png" width="760" alt="A two-column board: regional lines and a heatmap above a funnel">

**VI.** Below 720 pixels the board stacks to one column. Give the page more width than that when you want the columns.

<details>
<summary>Copy this example</summary>

```r
long <- VisualizationIntelligence::vi_prepare_series(
  data.table::data.table(
    week = c("W1", "W2", "W3", "W4", "W5"),
    North = c(7, NA, 9, 11, 10),
    South = c(6, 7, 10, 9, 12)
  ),
  id = "week", measure = c("North", "South"),
  units = c(North = "count", South = "count"),
  metadata = list(source = list(id = "regions"), currentness = "unknown", limitations = "Literal illustrative inputs for the README.")
)
grouped <- VisualizationIntelligence::vi_grouped(
  long, "week", "value", type = "line",
  title = "Regional orders", theme = VisualizationIntelligence::vi_theme("report")
)
cells <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(
    week = factor(c("W1", "W2", "W3", "W4", "W1", "W2", "W4"), levels = c("W1", "W2", "W3", "W4")),
    region = factor(c("North", "North", "North", "North", "South", "South", "South"), levels = c("North", "South")),
    difference = c(-2, 1, 3, NA, 0, -1, 4)
  ),
  list(
    source = list(id = "cells"), currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("difference"), unit = "USD")),
    limitations = "Literal illustrative inputs for the README."
  )
)
heat <- VisualizationIntelligence::vi_heatmap(
  cells, "week", "region", "difference",
  domain = c(-3, 4), colors = c("#1d4e89", "#f8fafc", "#e07a2f"),
  title = "Supplied differences", theme = VisualizationIntelligence::vi_theme("report")
)
stages <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(stage = c("Visit", "Start", "Verify", "Complete"), volume = c(1000, 680, 520, 210)),
  list(
    source = list(id = "stages"), currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("volume"), unit = "count")),
    limitations = "Literal illustrative inputs for the README."
  )
)
funnel <- VisualizationIntelligence::vi_funnel(
  stages, "stage", "volume", title = "Supplied stages",
  theme = VisualizationIntelligence::vi_theme("report")
)
board <- VisualizationIntelligence::vi_board(list(
  VisualizationIntelligence::vi_panel(grouped, height = "400px"),
  VisualizationIntelligence::vi_panel(heat, height = "400px"),
  VisualizationIntelligence::vi_panel(funnel, height = "400px")
), columns = 2)
VisualizationIntelligence::vi_board_html(board)
```

</details>

Printing a board, a set of tabs, a set of sections, or a chart layout opens the HTML. The examples call `vi_board_html()`, `vi_tabs_html()`, `vi_sections_html()`, and `vi_layout_widget()`.

## Tabs and sections

<img src="man/figures/vi-tabs.png" width="720" alt="Tabs with Regions selected, showing the regional order lines">

<img src="man/figures/vi-sections.png" width="720" alt="Open sections: regional lines, then the scoring pipeline">

**VI.** Tabs and sections place the same charts as a board. The picture shows Regions selected, then both sections open.

<details>
<summary>Tabs</summary>

```r
long <- VisualizationIntelligence::vi_prepare_series(
  data.table::data.table(
    week = c("W1", "W2", "W3", "W4", "W5"),
    North = c(7, NA, 9, 11, 10),
    South = c(6, 7, 10, 9, 12)
  ),
  id = "week", measure = c("North", "South"),
  units = c(North = "count", South = "count"),
  metadata = list(source = list(id = "regions"), currentness = "unknown", limitations = "Literal illustrative inputs for the README.")
)
grouped <- VisualizationIntelligence::vi_grouped(
  long, "week", "value", type = "line",
  title = "Regional orders", theme = VisualizationIntelligence::vi_theme("report")
)
scene <- VisualizationIntelligence::vi_scene(
  data.table::data.table(
    id = c("orders", "customers", "join", "clean", "score", "dashboard"),
    label = c("Orders", "Customers", "Join", "Clean", "Score", "Dashboard"),
    group = c("sources", "sources", "prepare", "prepare", "model", "publish")
  ),
  data.table::data.table(
    id = c("orders-join", "customers-join", "join-clean", "clean-score", "score-dashboard"),
    source = c("orders", "customers", "join", "clean", "score"),
    target = c("join", "join", "clean", "score", "dashboard"),
    route = "orthogonal",
    label = c("extract", "extract", "fit", "train", "publish")
  ),
  data.table::data.table(
    id = c("sources", "prepare", "model", "publish"),
    label = c("Sources", "Prepare", "Model", "Publish")
  ),
  layout = "layered", title = "Scoring pipeline",
  transition = FALSE, style = list(route = "orthogonal")
)
VisualizationIntelligence::vi_tabs_html(VisualizationIntelligence::vi_tabs(
  list(Regions = grouped, Pipeline = scene),
  height = "460px"
))
```

</details>

<details>
<summary>Sections</summary>

```r
long <- VisualizationIntelligence::vi_prepare_series(
  data.table::data.table(
    week = c("W1", "W2", "W3", "W4", "W5"),
    North = c(7, NA, 9, 11, 10),
    South = c(6, 7, 10, 9, 12)
  ),
  id = "week", measure = c("North", "South"),
  units = c(North = "count", South = "count"),
  metadata = list(source = list(id = "regions"), currentness = "unknown", limitations = "Literal illustrative inputs for the README.")
)
grouped <- VisualizationIntelligence::vi_grouped(
  long, "week", "value", type = "line",
  title = "Regional orders", theme = VisualizationIntelligence::vi_theme("report")
)
scene <- VisualizationIntelligence::vi_scene(
  data.table::data.table(
    id = c("orders", "customers", "join", "clean", "score", "dashboard"),
    label = c("Orders", "Customers", "Join", "Clean", "Score", "Dashboard"),
    group = c("sources", "sources", "prepare", "prepare", "model", "publish")
  ),
  data.table::data.table(
    id = c("orders-join", "customers-join", "join-clean", "clean-score", "score-dashboard"),
    source = c("orders", "customers", "join", "clean", "score"),
    target = c("join", "join", "clean", "score", "dashboard"),
    route = "orthogonal",
    label = c("extract", "extract", "fit", "train", "publish")
  ),
  data.table::data.table(
    id = c("sources", "prepare", "model", "publish"),
    label = c("Sources", "Prepare", "Model", "Publish")
  ),
  layout = "layered", title = "Scoring pipeline",
  transition = FALSE, style = list(route = "orthogonal")
)
VisualizationIntelligence::vi_sections_html(VisualizationIntelligence::vi_sections(list(
  Regions = list(grouped),
  Pipeline = list(scene)
), height = "420px", open = TRUE))
```

</details>

## Scoring pipeline

<img src="man/figures/vi-scene.png" width="720" alt="Layered pipeline: Sources, Prepare, Model, and Publish, with orthogonal labeled connectors">

**VI.** The still is one scene, with animation off. Nodes, edges, and groups are the whole diagram. A layered layout places anything that does not already have both coordinates.

<img src="man/figures/vi-scene.gif" width="720" alt="Animation of the same pipeline as a Review step appears between Score and Dashboard">

The animation is one live chart. `transition = TRUE` sets `update = "reset"` and ECharts `universalTransition`. The first scene is drawn, then the second scene replaces it on that same instance. In Shiny, return the next `vi_render()` from the same output. Two separate calls in the console are two widgets. The GIF frames are those two installed renders, in that order.

<details>
<summary>The still</summary>

```r
nodes <- data.table::data.table(
  id = c("orders", "customers", "join", "clean", "score", "dashboard"),
  label = c("Orders", "Customers", "Join", "Clean", "Score", "Dashboard"),
  group = c("sources", "sources", "prepare", "prepare", "model", "publish")
)
edges <- data.table::data.table(
  id = c("orders-join", "customers-join", "join-clean", "clean-score", "score-dashboard"),
  source = c("orders", "customers", "join", "clean", "score"),
  target = c("join", "join", "clean", "score", "dashboard"),
  route = "orthogonal",
  label = c("extract", "extract", "fit", "train", "publish")
)
groups <- data.table::data.table(
  id = c("sources", "prepare", "model", "publish"),
  label = c("Sources", "Prepare", "Model", "Publish")
)
VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_scene(
  nodes, edges, groups,
  layout = "layered", title = "Scoring pipeline",
  transition = FALSE, style = list(route = "orthogonal")
), width = 960, height = 560)
```

</details>

<details>
<summary>The two scenes in the animation</summary>

```r
groups <- data.table::data.table(
  id = c("sources", "prepare", "model", "publish"),
  label = c("Sources", "Prepare", "Model", "Publish")
)
first <- VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_scene(
  data.table::data.table(
    id = c("orders", "customers", "join", "clean", "score", "dashboard"),
    label = c("Orders", "Customers", "Join", "Clean", "Score", "Dashboard"),
    group = c("sources", "sources", "prepare", "prepare", "model", "publish")
  ),
  data.table::data.table(
    id = c("orders-join", "customers-join", "join-clean", "clean-score", "score-dashboard"),
    source = c("orders", "customers", "join", "clean", "score"),
    target = c("join", "join", "clean", "score", "dashboard"),
    route = "orthogonal"
  ),
  groups,
  layout = "layered", title = "Scoring pipeline",
  transition = TRUE, style = list(route = "orthogonal")
), width = 960, height = 560)
second <- VisualizationIntelligence::vi_render(VisualizationIntelligence::vi_scene(
  data.table::data.table(
    id = c("orders", "customers", "join", "clean", "score", "review", "dashboard"),
    label = c("Orders", "Customers", "Join", "Clean", "Score", "Review", "Dashboard"),
    group = c("sources", "sources", "prepare", "prepare", "model", "model", "publish")
  ),
  data.table::data.table(
    id = c("orders-join", "customers-join", "join-clean", "clean-score", "score-review", "review-dashboard"),
    source = c("orders", "customers", "join", "clean", "score", "review"),
    target = c("join", "join", "clean", "score", "review", "dashboard"),
    route = "orthogonal"
  ),
  groups,
  layout = "layered", title = "Scoring pipeline",
  transition = TRUE, style = list(route = "orthogonal")
), width = 960, height = 560)
second
```

</details>

## Update a chart that is already open

`merge` calls `setOption` on the current instance. `reset` replaces the option on that same instance when the renderer and theme are unchanged. `replace` disposes and creates the chart again. `replace_merge` is sent only with `merge`, and one component name stays a JSON array.

`group` and `connect = TRUE` join charts with `echarts.connect()`. `register_theme` runs before init.

<details>
<summary>Copy this example</summary>

```r
orders <- data.table::data.table(month = c("Jan", "Feb", "Mar"), revenue = c(42, 48, 45))
payload <- VisualizationIntelligence::vi_payload(orders, id = "orders")
option <- list(
  xAxis = list(type = "category"),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", encode = list(x = "month", y = "revenue"))),
  animation = FALSE
)
controls <- VisualizationIntelligence::vi_controls(
  renderer = "canvas",
  theme = "paper",
  register_theme = list(name = "paper", theme = list(backgroundColor = "#ffffff")),
  init = list(useDirtyRect = TRUE),
  group = "orders",
  connect = TRUE,
  update = "merge",
  replace_merge = "series",
  on = VisualizationIntelligence::vi_on(
    "click",
    "function(params) { console.log(params.name); }",
    query = list(seriesType = "bar")
  )
)
VisualizationIntelligence::vi_render(
  VisualizationIntelligence::vi_chart(option, controls),
  payload,
  width = 640,
  height = 360
)
```

</details>

## Prepare a table

These helpers reshape and describe tables. `vi_prepare_pareto()` records absolute shares on the prepared table. Draw those columns with one of the chart constructors above.

<details>
<summary>Copy this example</summary>

```r
raw <- data.table::data.table(
  region = c("South", "North", "North"),
  day = as.Date(c("2026-01-02", "2026-01-03", "2026-01-10")),
  orders = c(6, 7, NA_real_),
  returns = c(1, 0, 2)
)
info <- VisualizationIntelligence::vi_column_info(raw)
picked <- VisualizationIntelligence::vi_select_columns(raw, c("region", "day", "orders"))
ordered <- VisualizationIntelligence::vi_order_rows(picked, "region")
leveled <- VisualizationIntelligence::vi_order_categories(ordered, "region", levels = c("North", "South"))
marked <- VisualizationIntelligence::vi_missing_indicators(leveled, "orders")
weeks <- VisualizationIntelligence::vi_calendar_groups(marked, "day", "week", "week")
long <- VisualizationIntelligence::vi_pivot_longer(
  raw, c("region", "day"), c("orders", "returns"),
  units = c(orders = "count", returns = "count")
)
wide <- VisualizationIntelligence::vi_pivot_wider(long, c("region", "day"))
totals <- VisualizationIntelligence::vi_group_summary(
  data.table::data.table(region = c("North", "North", "South"), orders = c(7, 9, 6)),
  "region", "orders", "sum", "omit"
)
stats <- VisualizationIntelligence::vi_group_statistics(
  data.table::data.table(region = c("North", "North", "South"), orders = c(7, 9, 6)),
  "region",
  list(orders_sum = list(column = "orders", method = "sum")),
  "omit",
  units = c(orders = "count"),
  source = list(id = "regions")
)
prepared <- VisualizationIntelligence::vi_prepare_data(
  raw,
  list(
    source = list(id = "orders"),
    currentness = "unknown",
    units = list(
      list(ref = VisualizationIntelligence::vi_ref("orders"), unit = "count"),
      list(ref = VisualizationIntelligence::vi_ref("returns"), unit = "count")
    ),
    limitations = "Literal illustrative inputs for the README."
  )
)
VisualizationIntelligence::vi_validate_data(prepared)
payload <- VisualizationIntelligence::vi_data_payload(prepared, id = "orders")
pareto <- VisualizationIntelligence::vi_prepare_pareto(
  data.table::data.table(id = c("A", "B", "C"), score = c(6, 3, 1)),
  "score", 2L, "absolute",
  list(
    source = list(id = "scores"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("score"), unit = "USD")),
    limitations = "Literal illustrative inputs for the README."
  )
)
list(weeks = weeks, wide = wide, totals = totals, stats = stats$data, pareto = pareto$data, rows = nrow(payload$dataset))
```

</details>

## A prepared line, a layout, and a file

`vi_plot()` is the retained line, bar, area, or scatter. `vi_layout()` places complete charts side by side and does not share a scale. `vi_save()` writes HTML plus the local widget files next to it.

<details>
<summary>Copy this example</summary>

```r
prepared <- VisualizationIntelligence::vi_prepare_data(
  data.table::data.table(month = c("Jan", "Feb", "Mar"), revenue = c(42, 48, 45)),
  list(
    source = list(id = "orders"),
    currentness = "unknown",
    units = list(list(ref = VisualizationIntelligence::vi_ref("revenue"), unit = "USD")),
    limitations = "Literal illustrative inputs for the README."
  )
)
chart <- VisualizationIntelligence::vi_plot(prepared, "month", "revenue", type = "line", title = "Revenue")
option <- VisualizationIntelligence::vi_plot_option(chart)
layout <- VisualizationIntelligence::vi_layout(list(chart, chart), ncol = 2L, height = 420)
tags <- VisualizationIntelligence::vi_layout_widget(layout)
file <- tempfile(fileext = ".html")
VisualizationIntelligence::vi_save(chart, file)
list(title = option$title$text, file = file)
```

</details>

## Build an option from parts

<details>
<summary>Copy this example</summary>

```r
series <- VisualizationIntelligence::vi_series_spec(
  "bar", data = c(42, 48), name = "Revenue"
)
option <- VisualizationIntelligence::vi_cartesian_option(
  series,
  VisualizationIntelligence::vi_axis_spec("category", "Month", data = c("Jan", "Feb")),
  VisualizationIntelligence::vi_axis_spec("value", "USD"),
  title = "Revenue"
)
colors <- VisualizationIntelligence::vi_palette("okabe_ito", 3)
theme <- VisualizationIntelligence::vi_theme_options("light", palette = colors)
marks <- VisualizationIntelligence::vi_mark_line_options(100, labels = "Target")
kept <- VisualizationIntelligence::vi_array(42)
list(title = option$title$text, colors = unname(colors), mark = names(marks), first = kept[[1L]])
```

</details>

`vi_array()` keeps a length-one vector as a JSON array. A length-one number such as `yAxisIndex = 1L` should stay a bare number, so leave that as `1L`.

## Check an option before you draw it

`vi_resolve_config()` stacks defaults, a theme, a family, a reusable fragment, and your option. `vi_clear()` removes a key. `vi_null()` writes JSON null. `vi_replace()` substitutes a whole value. `vi_config_validate()` checks the result against the pinned ECharts 6.1.0 schema.

<details>
<summary>Copy this example</summary>

```r
family <- VisualizationIntelligence::vi_config_family("cartesian")
reusable <- VisualizationIntelligence::vi_config_reuse("paper", list(backgroundColor = "#ffffff"))
override <- VisualizationIntelligence::vi_series_override(
  "Revenue",
  list(itemStyle = list(color = VisualizationIntelligence::vi_null()))
)
fresh <- VisualizationIntelligence::vi_replace(list(
  type = "bar", name = "Revenue",
  data = VisualizationIntelligence::vi_array(c(42, 48))
))
resolved <- VisualizationIntelligence::vi_resolve_config(
  user = list(
    title = list(text = "Revenue"),
    tooltip = list(trigger = "axis", confine = VisualizationIntelligence::vi_clear()),
    series = list(fresh)
  ),
  family = family,
  reusable = list(reusable),
  series = list(override),
  theme = VisualizationIntelligence::vi_theme("report"),
  defaults = VisualizationIntelligence::vi_presentation_defaults(),
  clear = "legend"
)
checked <- VisualizationIntelligence::vi_config_validate(resolved$option)
keys <- VisualizationIntelligence::vi_config_keys("tooltip")
schema <- VisualizationIntelligence::vi_config_schema()
paper <- VisualizationIntelligence::vi_config_theme(
  option = list(backgroundColor = "#ffffff"),
  name = "paper"
)
list(title = resolved$option$title$text, schema = schema$echarts, theme = paper$name, trigger = "trigger" %in% keys, checked = checked)
```

</details>

## Find a capability

The catalog describes chart families and their status. A record is discovery, not a promise that a constructor exists. Draw with the functions above.

<details>
<summary>Copy this example</summary>

```r
catalog <- VisualizationIntelligence::vi_capability_catalog("0.2.0")
found <- VisualizationIntelligence::vi_capabilities(search = "bar")
list(version = catalog$catalog_version, matches = length(found))
```

</details>

`print()` on a payload, a controls object, or a `vi_chart` prints one contract line. `print()` on a catalog search prints the matching records.

<details>
<summary>Print the contract line</summary>

```r
payload <- VisualizationIntelligence::vi_payload(
  data.table::data.table(month = "Jan", revenue = 42),
  id = "orders"
)
controls <- VisualizationIntelligence::vi_controls(update = "merge", replace_merge = "series")
chart <- VisualizationIntelligence::vi_chart(list(
  xAxis = list(type = "category", data = list("Jan")),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", data = c(42)))
), controls)
writeLines(capture.output(print(payload)))
writeLines(capture.output(print(controls)))
writeLines(capture.output(print(chart)))
```

</details>

## Shiny

The package does not import shiny. The host application supplies it. These two calls build the output container and the render function.

<details>
<summary>Copy this example</summary>

```r
output_binding <- VisualizationIntelligence::visualizationintelligenceOutput("orders", height = "420px")
renderer <- VisualizationIntelligence::renderVisualizationintelligence({
  VisualizationIntelligence::vi_render(list(
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(42, 48)))
  ))
})
list(output = output_binding, renderer = renderer)
```

</details>

## Where the rules live

[`CONTRACT.md`](CONTRACT.md) is the rendering contract, also installed at `system.file("CONTRACT.md", package = "VisualizationIntelligence")`. This README shows the calls that work on the public surface. When a call changes, this page changes with it.

## Configuration 0.3.0

`vi_resolve_config()` turns defaults, a theme, reusable fragments, a chart
family, series overrides, and explicit user options into one native ECharts
option. Absent paths can be filled. Explicit NULL stays JSON null. `vi_clear()`
and `clear` remove a path. Same-layer disagreements and unknown schema keys
are reported or refused. The option is passed to the existing renderer.
`vi_chart()` and the chart constructors are unchanged.

```r
resolved <- vi_resolve_config(
  family = "cartesian",
  theme = vi_theme("midnight"),
  series = vi_series_override("Actual", list(itemStyle = list(color = "#b33d53"))),
  user = list(series = list(list(type = "bar", name = "Actual", data = c(80, 110))))
)
vi_render(resolved$option)
```

The rules and the Codex call are in `inst/CONFIGURATION_0_3_0.md`. Working
examples are in `inst/examples/configuration-0.3.0.R`. Option keys come from
the pinned ECharts 6.1.0 schema, not from one R argument per property.

## License

VisualizationIntelligence is AGPL-3.0-or-later. The bundled ECharts 6.1.0 file is Apache-2.0. Its license ships at `inst/htmlwidgets/lib/echarts-6.1.0/LICENSE`.

