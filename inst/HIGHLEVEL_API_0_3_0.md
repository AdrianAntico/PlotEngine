> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Recommended public API: Create → Customize → Save

Use familiar `Bars`, `Lines`, `Areas`, `Points` with named `data`, `x`, and `y`.
Omitting `theme` applies nocturne. Passing it selects that design:
R: `Bars(data=d, x="month", y="revenue", theme="nocturne")`.
Python: `vi.Bars(data=d, x="month", y="revenue", theme="nocturne")`.
Old `dt/XVar/YVar` aliases remain, but conflicting aliases refuse `VI_ARGUMENT`.

Python `vi.theme(name, extends=..., colors=..., font_size=...)` and R
`vi_theme(name, extends=..., colors=..., font_size=...)` return reusable values.
Pass the value as `theme=`; `theme="path.json"` reopens a single saved definition.
Python `theme.inspect()` / R `print(theme)` expose the selected definition.
Python `theme.save(path)` / R `vi_save(theme,path)` use existing portable design JSON.
No implicit global registration. Legacy R `vi_theme("report"/"midnight"/"paper"/"presentation")`
keeps its existing typed preset behavior. `theme` and `design` are alternatives.

`layer` / `vi_layer` map supplied columns and accept direct `name`, `line_width`,
`line_type`, `show_symbol`, `symbol_size`, `opacity`; native options win on construction.
`Chart.customize(series="Plan", line_width=4)` / `vi_customize(chart, series="Plan", line_width=4)`
target one exact series name or stable id; ambiguity/missing targets refuse `VI_SERIES`.
Use named line styling for ordinary edits, native ECharts properties for specialized ones.
Retain the returned value. Save/reopen uses `chart.save`/`open_chart` and `vi_save`/`vi_open`.
No scientific estimation, observation validation or new persistence authority is introduced.

See [complete bilingual runnable calls](../README.md#create--customize--save),
[visual gallery](../GALLERY.md) and [theme reference](../THEMES.md).
The established configuration and composition APIs below remain advanced controls.

# Plot creation and parameter management (0.3.0)

Development status: this API is being qualified against the owned configuration
resolver. A successful example is not canonical release qualification. The
0.2.0 release remains the rollback point.

```r
library(PlotEngine)
library(data.table)
d <- data.table(product = c("Cedar", "Pine"), revenue = c(12450, 10820))
chart <- vi_create(d, "product", "revenue")
chart
```

Three arguments create a retained bar chart with descriptive labels, tooltips,
and presentation defaults. No implicit aggregation, sorting, missing-value fill,
or scientific estimation occurs. Missing source/currentness is shown explicitly.
Retain `chart` or `saveRDS(chart, ...)` for the complete scientific envelope;
saved HTML is a visual representation, not an authenticated analytical result.

## Progressive customization

```r
cfg <- vi_config(
  font_size = 15,
  x_axis = vi_axis("Product line", rotate = 20, grid = FALSE),
  y_axis = vi_axis("Revenue (USD)", grid = FALSE),
  legend = vi_legend("bottom"),
  tooltip = vi_tooltip(digits = 0))
chart <- vi_create(d, "product", "revenue", config = cfg,
                   title = "Revenue review", theme = "paper", labels = TRUE)
dark <- vi_configure(chart, theme = "midnight")
```

Common `title`, `theme`, `palette`, and `labels` arguments override a profile only
when supplied. `title = NULL`/`FALSE` hides the main title, retaining analytical
context. `theme = NULL` uses renderer defaults. Component NULL fields inherit.
`zoom = NULL` inherits existing zoom; TRUE requests it; FALSE removes it. Axis
`name_gap = 0` is an explicit zero, not an omitted setting.

Use `vi_configure(chart, ...)` to update the current profile; an explicitly supplied
`config = vi_config(...)` replaces that presentation profile. `vi_config_update()`
returns a new validated profile without modifying the original. Nested fields are
revalidated when charts are inspected, printed or saved. Legacy `vi_style()` on a
configured chart replaces its presentation profile; use `vi_configure()` for
incremental changes. Existing 0.2 constructors remain available and can be adopted
with `vi_configure(existing_chart, config = cfg)`.

## Explicit data policy and composition

```r
weekly <- data.table(week = c(1, 1, 2), region = c("N", "N", "N"),
                     orders = c(2, 4, 8))
line <- vi_create(weekly, "week", "orders", type = "line", group = "region",
                  mode = "aggregate", method = "sum", missing = "reject")
wide <- data.table(quarter = c("Q1", "Q2"), revenue = c(100, 120),
                   conversion = c(.18, .22))
mixed <- vi_create(wide, "quarter", c("revenue", "conversion"),
                   type = c("bar", "line"), y_axis = c(0L, 1L))
```

`vi_data_settings()` is the reusable alternative to direct mode/method/missing
arguments. Supplying both routes refuses even if a direct argument is NULL.
The data owner defines supported unweighted statistics and missingness behavior;
median convenience is not currently supplied. Recorded group-statistics metadata
is displayed as recorded preparation, without verifying caller claims or
recomputing results. Prepared metadata, units and intervals cannot be replaced
silently. Unlike units must use explicit separate axes. Indexes are zero-based.

Use `components = list(vi_series(...), ...)` instead of direct y/type/axis mappings
for reusable components, and `intervals = list(vi_interval(...))` for supplied
uncertainty endpoints. Scientific packages supply estimates and intervals.
`vi_reference()` and `vi_annotation()` retain reference marks; `vi_layout()`
arranges retained charts through the owned board infrastructure.

## Themes, series and native access

The configuration parameter `theme` accepts the presets report, midnight, paper, and presentation, or a theme object. Those names are not the omitted short-constructor design. Reuse a `vi_theme()` object,
or derive an owned `vi_config_theme(extends = ..., option = ...)` theme.
Palette/font/background/foreground controls override inherited theme values.
Axes, legends, labels and tooltips have dedicated typed helpers; series styles
are keyed by exact rendered series name. Unknown targets refuse with available
names. Heatmap palette overrides require at least two colors. Specialized
families retain their geometry, source metadata, and native family interactions.

Ordinary controls cover ordinary presentation. `native_series` is a shared native
series fragment; `native` supplies root options, including specific native series
components. The owner resolver applies all layers together:

1. Explicit root native options.
2. Named per-series style overrides.
3. Shared native series fields.
4. Ordinary family presentation.
5. Admitted chart structure.
6. Theme and renderer defaults.

Native `vi_clear()`, `vi_null()` and `vi_replace()` retain their owner-defined
semantics. Known invalid options refuse. Unknown future options are preserved
and reported by `vi_configuration_report(chart)`; a report does not prove the
browser supports a future option. Native controls cannot replace admitted data,
roles, analytical geometry, units, or required context text. The required-context
title retains an in-canvas placement and refuses obvious transparent/zero-alpha
text or unreadably small fonts. Use another native title component for freely
positioned decorative text. These are bounded ECharts option checks; arbitrary
JavaScript/CSS is outside their presentation guarantee. The raw `vi_chart()` /
`vi_render()` route remains available for a fully native specification.

## Discovery, saving, and scope

`?vi_create`, `?vi_configure`, `?vi_config`, `args(vi_axis)`,
`vi_capabilities()` and `vi_config_keys()` expose the public surface. The catalog
records actual applicability rather than adding a constructor for each gallery
example. Full runnable versions of all eight comparison tasks are in
`inst/examples/highlevel-api-0.3.0.R`; historical candidates and counterexamples
remain under `inst/api-design-0.3.0`.

`vi_save(chart, "chart.html")` writes HTML plus local dependencies. Keep those
assets together. Save/read RDS separately for complete metadata. Numerical display
rounding in tooltips does not round the retained payload.

Limits: no measured human usability study, complete accessibility/contrast audit,
or large-data performance guarantee is claimed. No universal superiority claim
follows from the eight tasks. The 0.3 work does not modify AnalyticsWorkstation or
AutoPlots, and does not authorize their migration.
