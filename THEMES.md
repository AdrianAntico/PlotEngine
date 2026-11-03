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

The [README](README.md#themes) contains the installed render of every registry theme
and the executable R and Python calls. Curated gallery and advanced native/registry
controls follow.

# A finished first chart

Ordinary `Bars`, `Lines`, `Areas`, and `Points` start with **nocturne** when you omit `theme` and `design`, in both languages. Pass `theme="studio"` when you want the light studio canvas. The legacy presets `report`, `midnight`, `paper`, and `presentation` apply in R only when you pass them. Python raises `VI_DESIGN` for those four names. `vi_theme()` without `extends` or `colors` still builds one of those four presets. Lower-level R builders such as `vi_treemap()`, `vi_heatmap()`, `vi_sankey()`, `vi_funnel()`, and `vi_gauge()` default to that preset. The short constructors, including `Treemap()`, apply nocturne when you omit the design. Calling `vi_treemap()` directly keeps the legacy preset until you pass `theme=`. Public `Surface3D()`, `Vectors()`, `Forest()`, and `Ternary()` also apply nocturne when the design is omitted. Python `Points3D`, `Path3D`, and `Vectors3D` do the same. R `vi_points_3d()`, `vi_path_3d()`, and `vi_vectors_3d()` still apply studio when `design` is omitted. Pass `design="nocturne"` on those three when the chart should match the Python call.

The nocturne toolbox sits at top 74, with item size 17 and item gap 12. R short constructors also attach the subtitle `Source: unspecified; currentness: unknown` when the table has no source metadata. That one line moves the toolbox to 81. Python does not attach that subtitle, so the toolbox stays at 74. An explicit `native` toolbox `top` replaces either number. Do not read the compact token 18 as the published first call.

The installed registry has 32 themes. Each picture is the same Bars chart of counter takings, drawn by the installed package with that theme name. Mode, fill, type, palette, and background are read from the installed design. Explicit `native` fields are merged after the theme, so a field you set stays. `customize(theme=)` / `vi_customize(chart, theme=)` changes the theme on a retained chart that accepts it. Saved and reopened charts keep the theme that was on the object.

<!-- generated-theme-catalog:start -->

### Light professional

#### `studio`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#FAFCFF`.

Palette: `#147D92`, `#AD5426`, `#6A66B5`, `#358068`, `#B95276`, `#707A37`.

Python `theme="studio"`. R `theme="studio"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="studio"`.

![studio](man/figures/readme-m6/theme-studio.png)

#### `journal`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#FFFDF7`.

Palette: `#8D3038`, `#376978`, `#726431`, `#725E90`.

Python `theme="journal"`. R `theme="journal"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="journal"`.

![journal](man/figures/readme-m6/theme-journal.png)

#### `gazette`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#F0EFE9`.

Palette: `#283B45`, `#A14729`, `#5A6835`, `#7A4E68`.

Python `theme="gazette"`. R `theme="gazette"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="gazette"`.

![gazette](man/figures/readme-m6/theme-gazette.png)

#### `folio`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#FAF4EF`.

Palette: `#8D426A`, `#276D67`, `#A45B29`, `#5D5695`.

Python `theme="folio"`. R `theme="folio"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="folio"`.

![folio](man/figures/readme-m6/theme-folio.png)

#### `atlas`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#EEF3EC`.

Palette: `#2B6B58`, `#AF542A`, `#3C6A99`, `#8B5678`.

Python `theme="atlas"`. R `theme="atlas"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="atlas"`.

![atlas](man/figures/readme-m6/theme-atlas.png)

#### `letterpress`

light professional. Fill `flat`. Type `Consolas, monospace` at 14. Background `#F7F1DE`.

Palette: `#5E4630`, `#9B342C`, `#346D66`, `#7A5A8C`.

Python `theme="letterpress"`. R `theme="letterpress"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="letterpress"`.

![letterpress](man/figures/readme-m6/theme-letterpress.png)

#### `contrast-light`

light professional. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#003F77`, `#9C3100`, `#006338`, `#702B91`.

Python `theme="contrast-light"`. R `theme="contrast-light"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="contrast-light"`.

![contrast-light](man/figures/readme-m6/theme-contrast-light.png)

#### `porcelain`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#F3F6FF`.

Palette: `#385EA0`, `#AE573D`, `#4B7A69`, `#87549E`.

Python `theme="porcelain"`. R `theme="porcelain"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="porcelain"`.

![porcelain](man/figures/readme-m6/theme-porcelain.png)

#### `linen`

light professional. Fill `gradient`. Type `Georgia, serif` at 14. Background `#F7F5ED`.

Palette: `#677738`, `#A75D39`, `#407784`, `#885D83`.

Python `theme="linen"`. R `theme="linen"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="linen"`.

![linen](man/figures/readme-m6/theme-linen.png)

#### `arctic`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#EFF9FC`.

Palette: `#146A96`, `#A84C55`, `#397D66`, `#6B5AB1`.

Python `theme="arctic"`. R `theme="arctic"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="arctic"`.

![arctic](man/figures/readme-m6/theme-arctic.png)

#### `bauhaus`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#FFF6E5`.

Palette: `#B32D35`, `#265AA8`, `#8D6C00`, `#286C51`.

Python `theme="bauhaus"`. R `theme="bauhaus"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="bauhaus"`.

![bauhaus](man/figures/readme-m6/theme-bauhaus.png)

#### `orchid`

light professional. Fill `gradient`. Type `Georgia, serif` at 14. Background `#F8EFFC`.

Palette: `#8539A1`, `#227A7B`, `#B04D5C`, `#727229`.

Python `theme="orchid"`. R `theme="orchid"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="orchid"`.

![orchid](man/figures/readme-m6/theme-orchid.png)

### Dark professional

#### `nocturne`

dark professional. Fill `gradient`. Type `Segoe UI, system-ui, sans-serif` at 14. Background `#100C2A`.

Palette: `#4992FF`, `#7CFFB2`, `#FDDD60`, `#FF6E76`, `#58D9F9`, `#DD79FF`.

Python `theme="nocturne"`. R `theme="nocturne"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="nocturne"`.

![nocturne](man/figures/readme-m6/theme-nocturne.png)

#### `contrast-dark`

dark professional. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#000000`.

Palette: `#6FDFFF`, `#FFD468`, `#AAEF90`, `#F4A6DF`.

Python `theme="contrast-dark"`. R `theme="contrast-dark"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="contrast-dark"`.

![contrast-dark](man/figures/readme-m6/theme-contrast-dark.png)

#### `signal`

dark professional. Fill `flat`. Type `Consolas, monospace` at 14. Background `#171C22`.

Palette: `#FFD35C`, `#88D8FF`, `#F5A5BD`, `#B3E5A0`.

Python `theme="signal"`. R `theme="signal"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="signal"`.

![signal](man/figures/readme-m6/theme-signal.png)

#### `slate`

dark professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#222B36`.

Palette: `#8DC8FF`, `#F5BC80`, `#9AD4BD`, `#D2B7F3`.

Python `theme="slate"`. R `theme="slate"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="slate"`.

![slate](man/figures/readme-m6/theme-slate.png)

#### `velvet`

dark professional. Fill `gradient`. Type `Georgia, serif` at 14. Background `#2B1B30`.

Palette: `#E6AFE5`, `#FFCA94`, `#95DCC9`, `#A7CAFF`.

Python `theme="velvet"`. R `theme="velvet"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="velvet"`.

![velvet](man/figures/readme-m6/theme-velvet.png)

#### `ember`

dark professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#281D21`.

Palette: `#FFAD84`, `#D2BDFF`, `#8ED8C9`, `#F2D77D`.

Python `theme="ember"`. R `theme="ember"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="ember"`.

![ember](man/figures/readme-m6/theme-ember.png)

#### `circuit`

dark professional. Fill `gradient`. Type `Consolas, monospace` at 14. Background `#0E2723`.

Palette: `#81E5B0`, `#EBD28A`, `#96C8FF`, `#ECA6C6`.

Python `theme="circuit"`. R `theme="circuit"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="circuit"`.

![circuit](man/figures/readme-m6/theme-circuit.png)

### Light scientific

#### `editorial`

light scientific. Fill `flat`. Type `Georgia, serif` at 14. Background `#FCF8F0`.

Palette: `#773F66`, `#277A78`, `#9C6634`, `#4B5E87`.

Python `theme="editorial"`. R `theme="editorial"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="editorial"`.

![editorial](man/figures/readme-m6/theme-editorial.png)

#### `laboratory`

light scientific. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#006783`, `#AE4D18`, `#5A6D16`, `#765491`.

Python `theme="laboratory"`. R `theme="laboratory"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="laboratory"`.

![laboratory](man/figures/readme-m6/theme-laboratory.png)

#### `fieldnotes`

light scientific. Fill `flat`. Type `Georgia, serif` at 14. Background `#F4F2E7`.

Palette: `#3E663D`, `#96552A`, `#426F83`, `#815878`.

Python `theme="fieldnotes"`. R `theme="fieldnotes"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="fieldnotes"`.

![fieldnotes](man/figures/readme-m6/theme-fieldnotes.png)

#### `clinical`

light scientific. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#F3FAFA`.

Palette: `#006D77`, `#934F36`, `#695CA6`, `#467833`.

Python `theme="clinical"`. R `theme="clinical"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="clinical"`.

![clinical](man/figures/readme-m6/theme-clinical.png)

### Dark presentation

#### `aurora`

dark presentation. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#08242C`.

Palette: `#57F2CF`, `#9AA8FF`, `#FFC77A`, `#F98DB8`.

Python `theme="aurora"`. R `theme="aurora"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="aurora"`.

![aurora](man/figures/readme-m6/theme-aurora.png)

### Dark scientific

#### `copper`

dark scientific. Fill `gradient`. Type `Georgia, serif` at 14. Background `#251E1A`.

Palette: `#EAA76C`, `#8FD3CD`, `#E9D4A4`, `#A4AEF0`.

Python `theme="copper"`. R `theme="copper"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="copper"`.

![copper](man/figures/readme-m6/theme-copper.png)

#### `blueprint`

dark scientific. Fill `flat`. Type `Consolas, monospace` at 14. Background `#102F50`.

Palette: `#85DFFF`, `#FFCF85`, `#ADE0B0`, `#D1B6FF`.

Python `theme="blueprint"`. R `theme="blueprint"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="blueprint"`.

![blueprint](man/figures/readme-m6/theme-blueprint.png)

#### `observatory`

dark scientific. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#141422`.

Palette: `#B3B4FF`, `#FFBC98`, `#85DDD3`, `#E3A9D5`.

Python `theme="observatory"`. R `theme="observatory"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="observatory"`.

![observatory](man/figures/readme-m6/theme-observatory.png)

### Light minimal

#### `ink`

light minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#223047`, `#64748B`, `#6C7786`, `#475569`.

Python `theme="ink"`. R `theme="ink"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="ink"`.

![ink](man/figures/readme-m6/theme-ink.png)

#### `vellum`

light minimal. Fill `flat`. Type `Georgia, serif` at 14. Background `#FFFEFA`.

Palette: `#4A625E`, `#9A6341`, `#655E8C`, `#3F7085`.

Python `theme="vellum"`. R `theme="vellum"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="vellum"`.

![vellum](man/figures/readme-m6/theme-vellum.png)

#### `swiss`

light minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#C52E32`, `#205C8C`, `#45814D`, `#7754A1`.

Python `theme="swiss"`. R `theme="swiss"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="swiss"`.

![swiss](man/figures/readme-m6/theme-swiss.png)

#### `graphite`

light minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#EFF0F2`.

Palette: `#414C60`, `#6D5A45`, `#456A67`, `#785F7E`.

Python `theme="graphite"`. R `theme="graphite"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="graphite"`.

![graphite](man/figures/readme-m6/theme-graphite.png)

### Dark minimal

#### `silence`

dark minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#15181B`.

Palette: `#CBD5DF`, `#DCC2A5`, `#AED2C7`, `#C9B9D8`.

Python `theme="silence"`. R `theme="silence"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="silence"`.

![silence](man/figures/readme-m6/theme-silence.png)

<!-- generated-theme-catalog:end -->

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
