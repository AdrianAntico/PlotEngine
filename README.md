# VisualizationIntelligence

**Prepared data. A visual identity. An experience you can keep editing.**

**Milestone 3 candidate:** [Named responsive layouts, spans, nested compositions and facets](docs/MILESTONE-3-LAYOUTS.md). Four charts remain Display(a, b, c, d, columns=2). Advanced diagrams reuse the same retained lifecycle. Dedicated branch; coordinated integration pending.

## Lines and bars — supplied patterns, installed output

![Installed multiseries lines, endpoint names, missing gap intact](man/figures/lines-bars-atlas/observed-python/desktop/line-comparison.png)

![Installed ranked bars in the supplied order](man/figures/lines-bars-atlas/observed-python/desktop/bar-ranked.png)

Two to six lines can name themselves at the last point. Narrow widths keep the legend and hide those names. Short bar charts label values outside the bar. Missing observations stay missing. Bands, waterfalls, ranges, and scenario frames use the columns you supply.

[R and Python programs, concept references, screenshots, and limitations](inst/examples/lines-bars-atlas) · [Gallery](GALLERY.md#lines-and-bars).

## Points — supplied coordinates, direct color and size

![Installed supplied cloud, one missing y kept](man/figures/points-atlas/observed-python/desktop/point-cloud.png)

![Installed score and mass on the supplied scales](man/figures/points-atlas/observed-python/desktop/point-bubble.png)

Circles follow the theme paper, stay solid through 48 rows, and ease only after that. Color and size are supplied columns. A viewport under 420 pixels can hide point labels and keep the points. Missing coordinates stay missing.

[R and Python programs, the concept reference, screenshots, and limitations](inst/examples/points-atlas) · [Gallery](GALLERY.md#points-scatter-and-bubble) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Distributions — supplied bins, summaries, and diagnostics

![Installed category counts, one missing count kept](man/figures/distributions-atlas/observed-python/desktop/hist-counts.png)

![Installed five-number summaries](man/figures/distributions-atlas/observed-python/desktop/boxes.png)

Category counts keep a missing bin empty. R histograms use the supplied widths. Boxes draw the five supplied numbers, and R can add supplied outliers. Densities, residual origins, calibration diagonals, and quantile pairs use the coordinates you pass. The residual axis pad is display space, snapped to a short decimal.

[R and Python programs, the concept reference, screenshots, and limitations](inst/examples/distributions-atlas) · [Gallery](GALLERY.md#distributions) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Part to whole — supplied slices, stages, and indicators

![Installed channel values, name and value on each slice](man/figures/part-whole-atlas/observed-python/desktop/pie-shares.png)

![Installed Nocturne donut](man/figures/part-whole-atlas/observed-python/desktop/donut.png)

Up to six slices name themselves and hide the extra legend. A hole is a donut. A rose keeps the same outer radius. More than six slices keep a scroll legend, including a supplied zero that has no arc. Below 420 pixels the values move inside and the legend stays. R funnels keep the supplied stage order. R gauges print the supplied indicator on the caller's domain, with no percent and no inferred target.

[R and Python programs, screenshots, and limitations](inst/examples/part-whole-atlas) · [Gallery](GALLERY.md#part-to-whole) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Hierarchies — supplied containment and radial depth

![Installed Studio treemap, Methods 46, Field 28, Archive 18, Hold 8](man/figures/hierarchy-atlas/observed-r/desktop/treemap-shallow.png)

![Installed Nocturne sunburst, Portfolio 100 and the same four branches](man/figures/hierarchy-atlas/observed-r/desktop/sunburst-shallow.png)

R treemaps name each parent and print the supplied value on each leaf. R sunbursts keep that value as the angle and use ring radius for depth. Sibling color distinguishes branches. A zero has no area. A missing value is refused. There is no Python treemap or sunburst constructor.

[R programs, screenshots, and limitations](inst/examples/hierarchy-atlas) · [Gallery](GALLERY.md#hierarchies) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Networks and flows — supplied endpoints and weights

![Installed Studio network, with the zero link and the 7.25 link](man/figures/relations-atlas/observed-r/desktop/network-circular.png)

![Installed Editorial flows, including Hold at zero](man/figures/relations-atlas/observed-r/desktop/sankey-flows.png)

Networks draw the supplied nodes and directed links. Short names on a circular layout rotate around the ring. A long placed name stays horizontal and points back into the frame. Up to twelve supplied weights print on the links, and a zero stays zero. Hover names the endpoints and that weight. Sankey ribbons use the same supplied weights. Node order is first-seen. The caption states that no aggregation, balancing, or conservation is inferred.

[R and Python programs, screenshots, and limitations](inst/examples/relations-atlas) · [Gallery](GALLERY.md#networks-and-flows) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## States and transitions — supplied directions and weights

![Installed Studio transition matrix, with the self-transition of 2 and Review to Hold at 0](man/figures/transitions-atlas/observed-r/desktop/states-studio/matrix.png)

![Installed Aurora process, with the supplied returns route](man/figures/transitions-atlas/observed-r/desktop/scene-layered/scene.png)

R transition boards keep every supplied cell in the matrix, including a self-transition and a zero, and draw the other weights on directed arcs. The focused state is the one named in `focus`. Holding lines leave a supplied gap open. Scene boards place the supplied process in groups, and an explicit relationship color stays on that route. Python draws the same state table as rounded chips, including the self-loop.

[R and Python programs, screenshots, and limitations](inst/examples/transitions-atlas) · [Gallery](GALLERY.md#states-and-transitions) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Parallel coordinates — supplied axes and their own ranges

![Installed Studio coordinates, with alpha 0 and beta 0](man/figures/parallel-atlas/observed-r/desktop/small-studio.png)

![Installed Editorial axis names](man/figures/parallel-atlas/observed-r/desktop/long-editorial.png)

Each variable keeps the axis and the range it was given. A zero stays on that axis. A missing coordinate is refused, because the lines would otherwise bridge it. Hover names the row and prints the supplied coordinates. Below 420 pixels a long axis name breaks under the axis, and the stored name stays the supplied label. There is no matching Python constructor.

[R program, screenshots, and limitations](inst/examples/parallel-atlas) · [Gallery](GALLERY.md#parallel-coordinates) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Scientific geometry — supplied vectors, intervals, compositions, and grids

![First call: supplied vectors on Studio, with the first arrow from (0, 0) to (2, 0)](man/figures/geometry-atlas/observed-r/desktop/vectors-minimal.png)

![The same arrows on Nocturne. Only the theme changed.](man/figures/geometry-atlas/observed-r/desktop/vectors-theme-nocturne.png)

R draws supplied vector endpoints, supplied interval bounds, supplied ternary components, and a supplied grid with its cross-sections. A zero-length vector has no shaft. An interval with both endpoints empty is a point. A ternary point that does not sum to 1 stays at its supplied projection. A missing grid cell stays missing. The first call passes those columns and nothing else. Studio, a title, a height, the mark size, and a table of the supplied values come from the resolver. The six themes are Studio, Nocturne, Editorial, Aurora, Copper, and Ink. The same rows keep the same coordinates when only the theme changes. Python draws the same interval table and has no constructor for planar vectors, ternary coordinates, or this surface board. A two-column surface board shares one frame. An omitted height uses a 372-pixel square for these four cells. An explicit height of 560 keeps that square at 240. An equal-aspect square is not stretched across the page, and a dispatched vector selection does not change the captured stroke.

[R and Python programs, screenshots, and limitations](inst/examples/geometry-atlas) · [Gallery](GALLERY.md#scientific-geometry) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Scientific 3D — supplied surfaces, points, paths, and vectors

![First call: a supplied saddle on Studio. The color scale sits beside the surface.](man/figures/spatial3d-atlas/observed-r/desktop/surface-minimal.png)

![The same grid on Nocturne. Only the theme changed.](man/figures/spatial3d-atlas/observed-r/desktop/surface-nocturne.png)

R and Python draw a supplied surface, a supplied point cloud, a supplied path, and supplied vector endpoints on the vendored ECharts-GL scene. The first call passes those columns and nothing else. Studio, a perspective camera at distance 180, realistic shading on a generated surface, and a 720-pixel stage come from the resolver. The six themes are Studio, Nocturne, Editorial, Aurora, Copper, and Ink. The same rows keep the same coordinates when only the theme changes. A missing surface cell stays missing. R refuses an incomplete grid. Python does not add cells. A vector magnitude is the supplied endpoint difference and is not normalized. The direction mark is an origin dot and an endpoint diamond at those coordinates. These pictures are captured rendered views. A native GL image export is still withheld because that PNG omits the scene.

[R and Python programs, screenshots, and limitations](inst/examples/spatial3d-atlas) · [Gallery](GALLERY.md#scientific-3d) · [Family coverage](inst/examples/visual-excellence/FAMILY-COVERAGE.md).

## Areas and Heatmaps — richer visuals, simpler controls

| Actual installed Area | Actual installed Heatmap |
|---|---|
| ![Area: clear boundary, transparent fade, supplied missing-data gap](man/figures/visual-excellence-2/area-after.png) | ![Heatmap: supplied values, gaps and native color scale](man/figures/visual-excellence-2/heatmap-after.png) |

Create → Customize → Save remains the workflow. Areas now keep a clear boundary without permanent marker clutter; named fill opacity/gradient edits are reusable and targeted. Heatmaps accept familiar data/x/y/value calls, explicit domains and cell borders, with readable sparse labels and native collision hiding. Supplied numbers and missingness stay intact. R Heatmaps now use untextured continuous color cells and native contrast-aware labels; explicit pattern and label overrides remain available.

[Actual atlases, conceptual targets, R/Python code and limitations](inst/examples/visual-excellence-2) · [Before/after and themed gallery](GALLERY.md#areas-and-heatmaps-visual-excellence-20).

![Actual installed VI: a complete Nocturne experience with coordinated navigation, native area zoom, supplied plan, unit trade-offs and intensity](man/figures/spectacular-defaults/nocturne.png)

**A finished experience, not four disconnected charts.** The same visual identity now carries through the canvas, cards, tabs, legends, tooltips and supplied-state navigation. Chart-aware labels, native hover, useful dense-series zoom and image export remain available by default; scientific values are supplied, never inferred by VI.

Create charts with `theme="nocturne"`, put them in `Display(...)`, then customize and save the ordinary retained result. No dashboard configuration or theme registration is required. [Six complete themes and before/after](GALLERY.md#complete-experiences-six-visual-identities) · [Runnable R/Python experiences](inst/examples/spectacular-defaults).

These screenshots use explicit display fixtures. The linked scientific World uses existing public-producer states with its scope stated alongside the example. Native overrides retain precedence.

## Equipped where it helps. Quiet where it matters.

![Actual installed VI: Minimal, Fully Loaded and Adaptive on the same 120 supplied observations at390px](man/figures/fully-loaded/medium-line-narrow.png)

**Good defaults should respond to the chart, not require a profile.** A short bar chart stays compact. Crowded Cartesian charts gain native range navigation as the available width demands it; widening reverses the control state. Semantic charts offer native image export where it produces a useful image. Explicit choices still win.

[Compare15 families, three strategies and both widths](GALLERY.md#equipped-without-overloading-the-science) · [Run the installed R/Python experiments](inst/examples/fully-loaded). These are real browser screenshots, including remaining resize-after-hover overflow; they are evidence, not polished mockups. Native GL image export is withheld automatically because its downloaded PNG was observed to omit the3D scene.

```python
chart = vi.Lines(
    data=prepared_signal,
    x="timestamp",
    y=["observed", "supplied_plan"],
    theme="nocturne",
)

# Optional. Ordinary creation needs no interaction profile.
tailored = chart.customize(
    zoom=False,
    show_symbol=True,
)
tailored.save("signal.vi")
```

```r
chart <- Lines(
  data = prepared_signal,
  x = "timestamp",
  y = c("observed", "supplied_plan"),
  theme = "nocturne"
)

tailored <- vi_customize(
  chart,
  zoom = FALSE,
  show_symbol = TRUE
)
vi_save(tailored, "signal.rds")
```

The examples consume your prepared columns; VI does not calculate a plan, fit a distribution or infer uncertainty. [Executable fixtures and scope](inst/examples/fully-loaded/README.md) accompany the comparison.

## Start with a finished chart

**Python**

```python
import polars as pl
import visualization_intelligence as vi

sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun"],
    "revenue": [42., 58., 51., 72., 68., 84.],
    "plan": [48., 54., 60., 66., 72., 78.],
})

chart = vi.Bars(
    data=sales,
    x="month",
    y="revenue",
    layers=[
        vi.layer(
            y="plan",
            name="Plan",
        ),
    ],
    theme="nocturne",
    title="Performance, in perspective",
    y_label="Revenue",
    width=940,
    height=480,
)
chart.export(path="performance.html")
chart.save(path="performance.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

sales <- data.table(
  month=c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue=c(42, 58, 51, 72, 68, 84),
  plan=c(48, 54, 60, 66, 72, 78)
)

chart <- Bars(
  data=sales,
  x="month",
  y="revenue",
  layers=list(
    vi_layer(
      y="plan",
      name="Plan"
    )
  ),
  theme="nocturne",
  title="Performance, in perspective",
  y_label="Revenue",
  width=940,
  height=480
)
vi_save(
  x=chart,
  file="performance.html"
)
vi_save(
  x=chart,
  file="performance.rds"
)
```

## Create → Customize → Save

![Actual installed Python reusable Research theme and named Plan edit](man/figures/api-simple/python-research.png)

Use a curated name directly with `theme=`. Derive a reusable theme value when you
need your own visual identity; ordinary callers never need a registry. Themes
change presentation, never supplied values or scientific authority.

**Python**

```python
research = vi.theme(
    "research",
    extends="nocturne",
    colors=["#FFB454", "#67D4BF"],
    font_size=15,
)
research.save("research.json")
research = vi.theme("research.json")
chart = vi.Bars(
    data=sales,
    x="month",
    y="revenue",
    theme=research,
    layers=[vi.layer(
        y="plan",
        name="Plan",
        line_width=6,
        line_type="dashed",
        symbol_size=10,
    )],
    title="Research performance",
    y_label="Revenue",
    width=940,
    height=480,
)
chart = chart.customize(
    series="Plan",
    line_width=4,
    title="Revised research",
)
chart.save("research.vi")
reopened = vi.open_chart("research.vi")
```

**R**

```r
research <- vi_theme(
  "research",
  extends="nocturne",
  colors=c("#FFB454", "#67D4BF"),
  font_size=15
)
vi_save(research, "research.json")
research <- vi_theme("research.json")
chart <- Bars(
  data=sales,
  x="month",
  y="revenue",
  theme=research,
  layers=list(vi_layer(
    y="plan",
    name="Plan",
    line_width=6,
    line_type="dashed",
    symbol_size=10
  )),
  title="Research performance",
  y_label="Revenue",
  width=940,
  height=480
)
chart <- vi_customize(
  chart,
  series="Plan",
  line_width=4,
  title="Revised research"
)
vi_save(chart, "research.rds")
reopened <- vi_open("research.rds")
```

Edits return a new retained value: keep the return. `series=` selects one exact
name, or a stable native id when names repeat; missing or ambiguous targets refuse.
Other series and supplied rows are preserved. `research.inspect()` in Python and
`print(research)` in R show the reusable definition. Save refuses an existing path
unless `overwrite=True` / `overwrite=TRUE` is explicit. A custom theme is a value,
not a session-global name: pass `theme=research` or `theme="research.json"` in a new
process. Built-in names are always available.

For specialized ECharts properties, `native=vi.options(...)` / `native=vi_options(...)`
remain the explicit escape hatch. Existing `design=`, immutable registries,
positional `dt/XVar/YVar`, scientific compositions and Living Scientific Worlds
remain supported. [Theme reference](THEMES.md) · [API reference](inst/HIGHLEVEL_API_0_3_0.md).

## Choose a visual identity

| Studio: clear and professional | Nocturne: crisp on navy |
|---|---|
| ![Studio](man/figures/visible-experience/studio.png) | ![Nocturne](man/figures/visible-experience/nocturne.png) |
| **Editorial: warm paper and serif** | **Aurora: mint on deep teal** |
| ![Editorial](man/figures/visible-experience/editorial.png) | ![Aurora](man/figures/visible-experience/aurora.png) |
| **Copper: warm contrast** | **Ink: restrained monochrome** |
| ![Copper](man/figures/visible-experience/copper.png) | ![Ink](man/figures/visible-experience/ink.png) |

All six use **identical supplied data, title, series, axes and dimensions**. Change `theme="nocturne"` to any name above. The [visual gallery](GALLERY.md#six-designs-one-dataset) shows the native-theme baseline, inheritance, targeted overrides and five chart-aware defaults directly alongside executable code.

## Make it yours, then reuse it

![Before: Nocturne; after: inherited research colors and a targeted dashed Plan line](man/figures/visible-experience/inheritance-overrides.jpg)

Start from a design, change its reusable definition, then override just the line you mean. The two supplied series and their values stay unchanged. The original registry remains unchanged too.

<details><summary>Executable Python customization (continue from the sales table above)</summary>

```python
registry = vi.designs().register(
    name="research",
    extends="nocturne",
    colors=["#FFB454", "#67D4BF"],
    font_size=15,
)
registry.export(path="research.json")
reused_registry = vi.DesignRegistry.open(path="research.json")
custom = vi.Bars(
    data=sales,
    x="month",
    y="revenue",
    layers=[
        vi.layer(
            y="plan",
            name="Plan",
        ),
    ],
    title="Performance, in perspective",
    y_label="Revenue",
    design="research",
    registry=reused_registry,
    width=940,
    height=480,
)
reviewed = custom.customize(
    native=vi.options(**{
        "series[1].lineStyle.width": 6,
        "series[1].lineStyle.type": "dashed",
        "series[1].symbolSize": 10,
    }),
)
reviewed.save(path="research.vi")
vi.open_chart(path="research.vi").export(path="research.html")
```

</details>

<details><summary>Executable R customization (continue from the sales table above)</summary>

```r
registry <- vi_design_register(
  registry=vi_designs(),
  name="research",
  extends="nocturne",
  settings=list(
    colors=c("#FFB454", "#67D4BF"),
    font_size=15
  )
)
vi_design_export(
  registry=registry,
  path="research.json"
)
reused_registry <- vi_design_import(path="research.json")
custom <- Bars(
  data=sales,
  x="month",
  y="revenue",
  layers=list(
    vi_layer(
      y="plan",
      name="Plan"
    )
  ),
  title="Performance, in perspective",
  y_label="Revenue",
  design="research",
  registry=reused_registry,
  width=940,
  height=480
)
reviewed <- vi_customize(
  chart=custom,
  native=vi_options(
    `series[1].lineStyle.width`=6,
    `series[1].lineStyle.type`="dashed",
    `series[1].symbolSize`=10
  )
)
vi_save(
  x=reviewed,
  file="research.rds"
)
vi_save(
  x=vi_open(file="research.rds"),
  file="research.html"
)
```

</details>

**Discover before guessing:** `vi.designs().inspect("nocturne")` / `vi_design_inspect(vi_designs(), "nocturne")` expose definitions; `vi.option_keys("tooltip")` / `vi_config_keys("tooltip")` list native keys. `vi.options()` / `vi_options()` build literal native paths with zero-based component indices. Explicit native overrides win. Registry JSON saves the reusable design; `.vi` / `.rds` saves the editable visualization.

[Full visual gallery](GALLERY.md) | [Complete runnable R/Python showcase](inst/examples/visible-experience/README.md) | [Theme reference](THEMES.md) | [Python API](python/README.md)

## One product, four ways to work

| Start here | Python | R | Choose it for |
|---|---|---|---|
| Familiar chart | `Bars`, `Lines`, `Areas`, `Points`, `Forest`, `Sankey`, `Network` | `Bars`, `Lines`, `Areas`, `Points`, `Forest`, `Sankey`, `Network` | A prepared table and named arguments |
| Compose and customize | `layer`, `Mixed`, `Display`, `Tabs`, `Sections`, `design` | `vi_series`, `Mixed`, `vi_board`, `vi_tabs`, `vi_sections`, `vi_design` | Mixed series, axes, reusable presentation and layouts |
| Living scientific experience | `World`, `Chart.evolve`, `LiveSession` | `vi_world`, `vi_evolution`, Shiny proxies | Supplied states, scenarios, stable identities and genuine paint-aware updates |
| Native engine access | `Chart(option)` and `native=` | `vi_chart(option)` and `native=` | Full ECharts options and deliberate advanced extensions |

These paths interoperate. Retained charts can be composed, restyled, saved and reopened. Native options remain available when a named convenience is insufficient. R and Python signatures differ; each gallery card shows the actual call for its language.

## Living Scientific Worlds

Supply the mathematical states. VI represents them, links views and makes exploration reversible. It does not estimate, optimize, interpolate scientific states or turn a parameter into calendar time.

```python
world = vi.World(
    prepared,
    vi.Points(
        dt=prepared.head(3),
        XVar="real",
        YVar="imag",
        group="frequency",
    ),
    time="shift",
    scenario="direction",
    keys="frequency",
    guide={"heading": "chapter", "point": ["note_x", "note_y", "note"]},
    interval=850,
    caption="Supplied FFT coefficients; shift is not time.",
)
world.save('world.vi')
world.export('world.html')
```

```r
world <- vi_world(
  prepared,
  Points(
    dt=prepared[1:3],
    XVar="real",
    YVar="imag",
    group="frequency"
  ),
  time="shift",
  scenario="direction",
  keys="frequency",
  guide=list(
    heading="chapter",
    point=c("note_x", "note_y", "note")
  ),
  interval=850,
  caption="Supplied FFT coefficients; shift is not time."
)
vi_save(
  x=world,
  file="world.rds"
)
vi_save(
  x=world,
  file="world.html"
)
```

`prepared` contains the supplied states and cue columns; the complete source-bound programs and fixtures are in the [scientific cookbook](inst/examples/product-gallery/README.md#scientific-worlds). State-bound notes, viewports, linked identities, scenarios and playback reuse the same chart/specification lifecycle.

![Actual Fourier supplied-state navigation](man/figures/product-gallery/fourier.gif)

![Actual assumed-probability supplied-state navigation](man/figures/product-gallery/probability.gif)

![Actual deterministic allocation traversal](man/figures/product-gallery/decision.gif)

These previews were refreshed through the current installed package from the same qualified supplied states. They record selected supplied states and reverse navigation. They are not fabricated interpolation or a playback-rate benchmark. Fourier coefficients come from MathematicsIntelligence; probability states come from ProbabilityEngine; deterministic frontiers come from DecisionIntelligence. **Shift/location/traversal are not calendar time. Central distribution mass is not a confidence interval. Decision uncertainty is unavailable.** A dated allocation-with-uncertainty flagship requires qualified producer outputs and is not claimed here.

## Design once, reuse deliberately

```python
research = vi.design(mode='dark', style='scientific', colors='#38bdf8',
    harmony='analogous', fill='gradient', spacing='roomy')
chart = vi.Bars(sales, 'month', 'revenue', design=research, legend='bottom')
registry = vi.DesignRegistry().register('research', **research)
registry.export('designs.json')
```

```r
research <- vi_design(mode='dark', style='scientific', colors='#38bdf8',
  harmony='analogous', fill='gradient', spacing='roomy')
chart <- Bars(sales, 'month', 'revenue', design=research, legend='bottom')
registry <- vi_design_register(vi_design_registry(), 'research', settings=research)
vi_design_export(registry, 'designs.json')
```

Semantic mode, palettes, harmony, typography, spacing, labels and interactions are reusable values. Explicit native overrides retain their authority. Registries are portable JSON, not mutable global package state. See [Python design and live APIs](python/README.md) and R help for `vi_design`, `vi_design_register`, `vi_customize` and `vi_resolve_config`.

## Agent-friendly, without a second renderer

Python `vi.discover('supplied uncertainty across scenarios')` returns compact guidance from the existing capability catalog. Inspect real constructor signatures with `help(vi.Forest)` or R `args(Forest)`. Shared specifications keep external data references separate from the portable mapping/configuration; agents use the same constructors, edits, archives and live lifecycle as humans.

`Chart.inspect()` describes the **retained** recipe and last captured supplied position; it is not fresh live-browser telemetry. `data_refs` and `data(ref)` expose retained prepared tables without archive surgery. `Composition.edit_view()` and `LiveSession.customize(view=...)` target nested views; unaffected live views need not be resent. A changed R/Python object alone is not a live update.

For live Python use the public `LiveSession` update/seek/step/rewind/play methods and `wait_painted(receipt)`. For R use Shiny's existing VI proxy/bind/update/snapshot APIs. Paint acknowledgment comes from native renderer completion, not an invented timer. A live snapshot requires a settled, paused supported state and can refuse unsettled operations. Camera, zoom, focus and arbitrary native edits are not an atomic scientific snapshot.

## Breadth, with honest boundaries

- Ordinary charts, mixed/grouped/stacked series, multiple axes, supplied uncertainty and diagnostics.
- Networks, flows, process scenes, native hierarchy/tree/calendar/radar/parallel families.
- 3D points, paths, surfaces and supplied vector geometry through the pinned native assets.
- Boards, tabs, sections, linked selections, supplied scenarios and saved editable worlds.
- Native JavaScript customization remains opt-in and subject to callback admission. Opening an untrusted archive does not authorize arbitrary code.

The [gallery](GALLERY.md) labels named constructors, native-option examples and R-only adapters. A pictured capability is not automatically full R/Python parity, accessibility qualification or competitive acceptance.

## Install and reproduce

From an authorized checkout, install Python with `python -m pip install ./python`; install R with `R CMD INSTALL .` after its declared dependencies. Python does not require R. ECharts assets are bundled for offline exports. Check [python/README.md](python/README.md) for supported input types and dependency details.

Run the [gallery commands](inst/examples/product-gallery/README.md) in clean output directories. Example fixtures are explicit illustrative prepared data; scientific fixtures retain producer source identities and limitations. The same folder contains an automated documentation/source/asset check. Historical galleries and prior evidence remain available in [GALLERY-HISTORICAL.md](GALLERY-HISTORICAL.md) and [README-HISTORICAL.md](README-HISTORICAL.md).

This is active private development, not a release announcement or self-awarded readiness score. See the existing [capability catalog](inst/catalog/README.md) for breadth and remaining roadmap.
