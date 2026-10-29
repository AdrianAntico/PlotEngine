# VisualizationIntelligence

**Prepared data. Finished charts. Living scientific worlds.**

VisualizationIntelligence brings a concise R/Python API, native ECharts and ECharts-GL access, and editable linked scientific experiences into one lifecycle. Start with a table and variable names. Add layers, reusable designs, supplied-state motion and interactions as the question grows.

![Actual installed VI chart families](man/figures/product-gallery/overview.jpg)

[Themes and first chart](THEMES.md) · [Visual gallery](GALLERY.md) · [Runnable R/Python cookbook](inst/examples/product-gallery/README.md) · [Python API](python/README.md) · [Capability catalog](inst/catalog/README.md) · [Scientific-world guides](inst/examples/spectacular-worlds/GUIDES.md)

## A table, a chart, a finished result

Python uses Polars; R uses data.table. No preparation envelope or explicit widget is required for ordinary plotting.

```python
import polars as pl
import visualization_intelligence as vi

sales = pl.DataFrame({'month':['Jan','Feb','Mar'], 'revenue':[12,18,15]})
chart = vi.Bars(sales, 'month', 'revenue', title='Revenue', y_label='USD')
chart.export('revenue.html')       # standalone browser display
chart.save('revenue.vi')          # editable retained chart
reopened = vi.open_chart('revenue.vi')
reopened.customize(title='Revenue, reviewed').export('reviewed.html')
```

```r
library(data.table)
library(VisualizationIntelligence)

sales <- data.table(month=c('Jan','Feb','Mar'), revenue=c(12,18,15))
chart <- Bars(sales, 'month', 'revenue', title='Revenue', y_label='USD')
vi_save(chart, 'revenue.html')
vi_save(chart, 'revenue.rds')
reopened <- vi_open('revenue.rds')
vi_save(vi_customize(reopened, title='Revenue, reviewed'), 'reviewed.html')
```

The [executable cookbook](inst/examples/product-gallery/README.md) runs 30 Python and 34 R examples through the installed public packages, save/reopen checks and native browser rendering. Counts describe this gallery, not a claim that language APIs are identical.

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
world = vi.World(prepared,
    vi.Points(prepared.head(3), 'real', 'imag', group='frequency'),
    time='shift', scenario='direction', keys='frequency',
    guide={'heading':'chapter', 'point':['note_x','note_y','note']},
    interval=850, caption='Supplied FFT coefficients; shift is not time.')
world.save('world.vi')
world.export('world.html')
```

```r
world <- vi_world(prepared,
  Points(prepared[1:3], 'real', 'imag', group='frequency'),
  time='shift', scenario='direction', keys='frequency',
  guide=list(heading='chapter', point=c('note_x','note_y','note')),
  interval=850, caption='Supplied FFT coefficients; shift is not time.')
vi_save(world, 'world.rds')
vi_save(world, 'world.html')
```

`prepared` contains the supplied states and cue columns; the complete source-bound programs and fixtures are in the [scientific cookbook](inst/examples/product-gallery/README.md#scientific-worlds). State-bound notes, viewports, linked identities, scenarios and playback reuse the same chart/specification lifecycle.

![Actual Fourier supplied-state navigation](man/figures/product-gallery/fourier.gif)

![Actual assumed-probability supplied-state navigation](man/figures/product-gallery/probability.gif)

![Actual deterministic allocation traversal](man/figures/product-gallery/decision.gif)

These previews record actual native browser renders at selected supplied states, including reverse navigation. They are not fabricated interpolation or a playback-rate benchmark. Fourier coefficients come from MathematicsIntelligence; probability states come from ProbabilityEngine; deterministic frontiers come from DecisionIntelligence. **Shift/location/traversal are not calendar time. Central distribution mass is not a confidence interval. Decision uncertainty is unavailable.** A dated allocation-with-uncertainty flagship requires qualified producer outputs and is not claimed here.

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
