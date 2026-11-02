# Themes without ceremony

**Create → Customize → Save.** Omit `theme` on `Bars`, `Lines`, `Areas`, and
`Points`, or pass `theme="nocturne"`. Both apply the same installed design in R
and Python. `data=`, `x=`, and `y=` name the supplied mapping. Existing positional
calls and `design=` still work; supply each role once.

Derive a value with Python `vi.theme("research", extends="nocturne", colors=[...], font_size=15)`
or R `vi_theme("research", extends="nocturne", colors=c(...), font_size=15)`.
Pass that value as `theme=research`. Inspect with `research.inspect()` / `print(research)`.
Save with `research.save("research.json")` / `vi_save(research, "research.json")`;
reopen with `vi.theme("research.json")` / `vi_theme("research.json")`.
The same existing portable design JSON stores a single flattened definition;
no global registration or external parent file is needed. Multi-entry advanced
registry files require explicit registry APIs. Custom names are not global variables.

Style the existing `layer` / `vi_layer` directly: `name`, `line_width`, `line_type`
(`solid`, `dashed`, `dotted`), `symbol_size`, `show_symbol`, `opacity` and explicit
native overrides. Revise one existing line with
`chart.customize(series="Plan", line_width=4)` /
`vi_customize(chart, series="Plan", line_width=4)`. A stable id disambiguates duplicate
names. These are presentation edits, with no aggregation or estimation.

The [README](README.md#create--customize--save) contains complete executable R/Python
calls. Curated gallery and advanced native/registry controls follow.

# A finished first chart

Ordinary `Bars`, `Lines`, `Areas`, and `Points` start with **nocturne** when you omit `theme` and `design`, in both languages. Pass `theme="studio"` when you want the light studio canvas. The legacy presets `report`, `midnight`, `paper`, and `presentation` apply only when you pass them. `vi_theme()` without `extends` or `colors` still builds one of those four presets. Lower-level R builders such as `vi_treemap()`, `vi_heatmap()`, `vi_sankey()`, `vi_funnel()`, and `vi_gauge()` default to that preset. The short constructors, including `Treemap()`, apply nocturne when you omit the design. Calling `vi_treemap()` directly keeps the legacy preset until you pass `theme=`. Public `Surface3D()`, `Vectors()`, `Forest()`, and `Ternary()` also apply nocturne when the design is omitted. Python `Points3D`, `Path3D`, and `Vectors3D` do the same. R `vi_points_3d()`, `vi_path_3d()`, and `vi_vectors_3d()` still apply studio when `design` is omitted. Pass `design="nocturne"` on those three when the chart should match the Python call.

The nocturne toolbox sits at top 74, with item size 17 and item gap 12. R short constructors also attach the subtitle `Source: unspecified; currentness: unknown` when the table has no source metadata. That one line moves the toolbox to 81. Python does not attach that subtitle, so the toolbox stays at 74. An explicit `native` toolbox `top` replaces either number. Do not read the compact token 18 as the published first call.

The installed registry has 32 themes. The six below are the original named profiles. The README lists every name installed in the package it was built against. Explicit `native` fields are merged after the theme, so a field you set stays. `customize(theme=)` / `vi_customize(chart, theme=)` changes the theme on the retained chart. Saved and reopened charts keep the theme that was on the object.

| Design | Character | Fill |
|---|---|---|
| studio | Clear blue/slate, light professional canvas | Gradient bars |
| nocturne | Navy, cyan and lavender | Gradient bars |
| editorial | Warm paper, Georgia and plum/teal | Solid |
| aurora | Deep teal, mint and restrained luminous headings | Gradient bars |
| copper | Warm dark canvas, copper and cream | Gradient bars |
| ink | Minimal monochrome, white canvas | Solid |

![Actual installed theme gallery](man/figures/first-five-minutes/themes.jpg)

## Start, customize, keep editing

```python
"""Run from any working directory: python themes.py NEW_OUTPUT."""
from pathlib import Path
import sys
import polars as pl
import visualization_intelligence as vi

output = Path(sys.argv[1])
output.mkdir(parents=True, exist_ok=False)
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun"],
    "revenue": [42., 58., 51., 72., 68., 84.],
    "plan": [48., 54., 60., 66., 72., 78.],
})

for name in vi.designs().inspect():
    chart = vi.Bars(
        dt=sales,
        XVar="month",
        YVar="revenue",
        layers=[vi.layer(y="plan", name="Plan")],
        title="A clearer view of performance",
        y_label="Revenue",
        design=name,
        height=480,
    )
    chart.export(output / (name + ".html"))
    chart.save(output / (name + ".vi"))

registry = vi.designs().register(
    "research",
    extends="nocturne",
    colors=["#FFB454", "#67D4BF"],
    font_size=15,
)
chart = vi.Bars(
    dt=sales,
    XVar="month",
    YVar="revenue",
    layers=[vi.layer(y="plan", axis=1)],
    title="Research, your way",
    design="research",
    registry=registry,
    native=vi.options(**{
        "series[1].lineStyle.width": 4,
        "yAxis[1].name": "Plan",
    }),
)
registry.export(output / "designs.json")
chart.save(output / "research.vi")
reopened = vi.open_chart(output / "research.vi")
reopened.customize(title="Research, reopened").export(output / "research.html")
assert reopened.data().equals(sales)
print(vi.option_keys("tooltip"))
```

```r
# Rscript --vanilla themes.R NEW_OUTPUT
library(data.table)
library(VisualizationIntelligence)

output <- commandArgs(TRUE)[[1]]
if (dir.exists(output)) stop("Choose a new output directory")
dir.create(output, recursive=TRUE)
sales <- data.table(
  month=c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue=c(42, 58, 51, 72, 68, 84),
  plan=c(48, 54, 60, 66, 72, 78)
)
registry <- vi_designs()
for (name in names(vi_design_inspect(registry))) {
  chart <- Bars(
    dt=sales,
    XVar="month",
    YVar=c("revenue", "plan"),
    title="A clearer view of performance",
    y_label="Revenue",
    design=name,
    height=480
  )
  vi_save(chart, file.path(output, paste0(name, ".html")))
  vi_save(chart, file.path(output, paste0(name, ".rds")))
}
registry <- vi_design_register(
  registry=registry,
  name="research",
  extends="nocturne",
  settings=list(colors=c("#FFB454", "#67D4BF"), font_size=15)
)
chart <- Bars(
  dt=sales,
  XVar="month",
  YVar="revenue",
  title="Research, your way",
  design="research",
  registry=registry,
  native=vi_options(`series[0].itemStyle.borderRadius`=8)
)
vi_save(chart, file.path(output, "research.rds"))
reopened <- vi_open(file.path(output, "research.rds"))
vi_save(vi_customize(reopened, title="Research, reopened"), file.path(output, "research.html"))
print(vi_config_keys("tooltip"))
```

The complete programs are [themes.py](inst/examples/first-five-minutes/themes.py) and [themes.R](inst/examples/first-five-minutes/themes.R). Run each with a new output directory. Tables are illustrative supplied monthly values, not forecasts or estimates.

## Appropriate controls, without configuration work

Cartesian lines with more than 240 supplied rows get a horizontal inside navigator and a slider. A vertical navigator is also opened when a line, area, or scatter value axis is a thin band, or one sign is a thin tail of a wide range, and the caller did not set that axis limit. A same-sign thin band uses a scaled value axis so the supplied range is readable; the slider explores that range, and an explicit minimum or maximum keeps the caller's domain. Bars keep a zero baseline unless vertical navigation is requested. A candlestick series uses spacing 18 in that same width rule. Ninety-six candles show the slider on a 1440-pixel desktop. Eighteen candles show it on a 390-pixel frame and hide it when the frame is wider than the threshold. A same-sign thin OHLC band opens the vertical navigator and scales the value axis. Narrow frames keep at least 56 pixels beside a vertical slider and 96 pixels under a shown horizontal slider. `zoom` accepts `TRUE`/`True`/`"x"` for the horizontal pair, `"y"` for the vertical pair, `"both"` or `c("x", "y")` for both, and `FALSE`/`False`/`"none"` to remove them. Filter mode is `none`, including the range brush: navigation does not discard supplied observations or recompute them. `vi_navigate()` / `chart.navigate()` stores an authored percent window. `vi_viewport()` / `chart.viewport()` reads that window rather than a transient browser drag. Reset view restores the authored window. Dense lines omit ordinary point symbols; `show_symbol=True` / `TRUE` overrides that decision. Saved charts retain these decisions and can be restyled without rebuilding their scientific data.

Small bar charts show values by default; larger categorical tables suppress the automatic labels. Explicit labels, native media/layout, series styling and interaction settings remain available. These are bounded defaults, not automated scientific analysis or a full label-collision/accessibility guarantee.

## Predictable theme inheritance and native escape hatch

`register(..., extends=...)` and `vi_design_register(..., extends=...)` create a new registry with a flattened snapshot of the parent settings. They do not mutate the parent or establish a dynamic inheritance service. Native ECharts theme values form the base; VI presentation and family defaults follow; authored named choices and explicit native options take precedence. Existing series/layer colors remain specific overrides.

Use Python `vi.option_keys("tooltip")` or R `vi_config_keys("tooltip")` for compact property discovery. Python `vi.options(**{"series[1].lineStyle.width":4})` and R `vi_options(\`series[1].lineStyle.width\`=4)` produce ordinary native options, with zero-based component indices. Partial component customization preserves other series and mappings; explicit empty arrays clear, and full native construction/live replacement remain deliberate full-replacement operations. Inspect resolved options through Python `chart.option`, R `vi_plot_option(chart)` and the existing configuration report.

Advanced supplied-state motion, linked selections, composition, native ECharts/GL access and saved editing continue through the same public chart lifecycle. A theme is presentation, never statistical authority.


## Native ECharts charts and saved designs

Python native charts use the same curated names as prepared-data constructors:

```python
native_chart = vi.Chart({
    "xAxis": {"type": "category", "data": ["A", "B"]},
    "yAxis": {"type": "value"},
    "series": [{"type": "bar", "data": [2., 5.]}],
}).customize(
    design="nocturne",
)
```

`save()` and `open_chart()` preserve registered native theme definitions, including family-specific graph, line, and bar styling. Shared native specifications can declare `design` and semantic `style` alongside native options. Explicit native properties remain authoritative; use `customize(native=vi.options(**{"title.text": "Revised native title"}))` to change one. Registered named themes also survive saved/reopened mixed displays; applying a design does not introduce Cartesian axes into graphs or other non-Cartesian views.
