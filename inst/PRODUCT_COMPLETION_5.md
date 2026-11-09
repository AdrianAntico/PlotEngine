> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Product Completion 5.0: reliable editing through one lifecycle

Runtime integration: `7ec8c7764e9b912b08044ca2f57716d84c7a0016`.
Baseline: `8376ed3d19ed1fc4bc1c51765e287de6f52243c0`.
Status: **PARTIAL; Product-Ready 8+ is not demonstrated.**

## Run the installed workflow

```r
library(PlotEngine)
source(system.file("examples", "product-completion-5.R",
                   package = "PlotEngine"))
views <- product_completion_5("my-analysis")
views$report
```

Use a fresh output directory. This uses existing mixed layers, a secondary axis,
a registered scientific design, irregular supplied-time playback, a nested process
with feedback, a 3D surface and tabs. It reopens the editable report, clears font
choices through named arguments, adds a hover callback to a styled player,
saves/reopens it again and exports local assets. No preparation envelope or manual
widget construction is required. Data remain supplied illustrative observations.

[Runnable example](examples/product-completion-5.R) | [Settled rendered report](pc5/report.png)
| [Editable player rendering](pc5/player.png) | [Source-bound receipts](pc5/RESULTS.json).

## Working improvements

- Clearing `font_family` reaches root and axis text for retained/native charts.
  Native 2D/3D presentation also supports clearing `font_size`, `background` and
  `foreground`; scene text receives a valid fallback font. An explicit native
  override in the same call still wins. Native tooltip precision can be removed.
- Materializing lazy presentation overlays creates absent object paths correctly;
  a future frame no longer treats an absent text object as an array index. Callback
  changes retain the existing full-binding fallback, supplied data and future edits.
- Reduced motion suppresses autoplay and enabling that preference pauses playback.
  Explicit Play remains available. Replacement controls retain corresponding focus.
  Removal disconnects motion/resize listeners and the last player's DOM observer.
- Frame operations retain their delegated engine revision. An actual ECharts
  `finished` event can now advance the correct receipt to `render_finished`.
  Model application continues to be reported separately.
- Failed replacement initialization reports the current instance and original
  engine exception. If selection cannot be read, `selection` is null and
  `selection_error` explains why. Recovery does not capture selection from an
  incomplete engine; a valid complete chart can recover and resume linked frames.

```r
chart <- Bars(prepared, "region", "value", title = "Supplied results",
              labels = TRUE, font_family = "Georgia")
chart <- vi_customize(chart, font_family = NULL)
# Native intent remains authoritative.
chart <- vi_customize(chart, font_family = NULL,
                      native = list(textStyle = list(fontFamily = "Arial")))
```

Maintained AutoPlots `R/PlotFunctions_NEW.R` supplies the comparison: its prepared
bar task uses `Bar(dt=prepared, PreAgg=FALSE, XVar="region", YVar="value",
ShowLabels=TRUE, title.text="Supplied results")`. VI retains that familiar
supplied-table/variable workflow and extends its same object into mixed layers,
editable compositions and live updates. This is a source-level task comparison,
not a new timed competitive study. Legacy `R/PlotFunctions.R` was excluded.
Some detailed title/subtitle/caption placement still requires native options.

## Evidence and attribution

The [results](pc5/RESULTS.json) bind each receipt to its actual source. There are
**51 passing browser checks across the integration increments**, not 51 independent
checks of the final source. Final runtime `7ec8c77` has **27 actual Shiny checks**:
23 coordinated styling/selection/callback/value checks plus 4 incomplete-engine
failure/recovery checks. Earlier focus, motion, re-registration and demonstration
receipts retain their earlier source identities. No historical acceptance is moved.

- Installed full existing suite at `09acae4`: **4,229 expectations, 435 tests, zero
  failures/warnings/skips**. It was not repeatedly rerun after each minor change.
- Final affected R surface at `230aaf8`: **345 focused expectations**, zero
  failures/warnings/skips, plus the installed example. Its R tree is unchanged in `7ec8c77`;
  the subsequent change is the separately browser-tested JS recovery guard.
- The saved/reopened report rendered its 81 supplied surface points and 4 process
  nodes. The reopened player retained future-frame styling and fired its hover
  callback from actual pointer input. Narrow 390px report width was checked.
- Thirty registrations/navigation cycles kept one engine, one control strip and
  one motion listener. Final removal left zero motion listeners and no controller.
  This is a bounded listener check, not a heap/GPU leak certification.
- Original engine exceptions were deliberately injected/caught in browser checks.
  The [initial recovery failure](pc5/failed-init-before.log) remains preserved.
  Early harness corrections for mount waits, readback container prototypes and
  targeting a moving bar edge are not counted as Product passes or new trials.

### Performance

Same-host 24-frame, 36,000-row workload, five repetitions per build:
previous installed `5f8ea5b` median **0.13s**; final `7ec8c77` median **0.14s**.
No speed improvement is claimed. The earlier 20.77s full-rebind versus 0.16s compact
result remains historical at `5f8ea5b`; the compact path is preserved.
Twenty repeated edits retained the exact original 1,200,694-byte frame wire for
that run. Final style wire was 591 bytes; authored object size grew from 1,296,912 to
1,311,360 bytes. Generated collection identifiers differ across builds, so raw wire
sizes across runs are not scientific-value comparisons. Shared-machine timing and
R object size do not establish production latency or browser heap stability.

[Before](pc5/benchmark-before.json) | [Final](pc5/benchmark-completed.json).

## Source-specific readiness

[Assessment CSV](pc5/readiness.csv) uses the existing ecosystem tracker's 24-column
schema and ten dimensions. These are provisional Codex engineering judgments,
not independent acceptance or an aggregate score. Scores stay on runtime `7ec8c77`.

| Dimension | Score | Material requirement still missing for 8 |
| --- | --- | --- |
| Capability completeness | 7 | Independent representative-task acceptance on this source |
| UI quality | 6 | Dense/narrow 3D layout and independent visual/accessibility acceptance |
| Human usability | 7 | Representative independent human construction/modification evidence |
| API/documentation | 7 | Complete documented task coverage and discoverability acceptance |
| Architecture | 7 | Independent final-source consumer/lifecycle acceptance |
| Scientific correctness | 7 | Independent final-source scientific/temporal witnesses |
| Reliability | 7 | Production concurrency, timeouts, remounts and sustained resources |
| Performance | 7 | Workload budgets and sustained browser heap/GPU measurements |
| Integration | 7 | Independent external-consumer acceptance; Workstation migration separately authorized |
| Maintainability | 7 | Current clean package/CI evidence and maintained failure-state coverage |

Dots' original AR4 outcomes and independent `5f8ea5b` network replay remain unchanged.
This work did not create a new evaluation campaign. VI-UPDATE-1.0/Issue #13 remains
mandatory and PARTIAL; these checks do not close its production-readiness scope.

## Package integrity and remaining limits

Isolated installs succeeded. Root/installed contract sources remain byte-identical.
No payload 0.1.1, update 1.0.0 or configuration 0.3.0 contract version changed.
No fresh full `R CMD check` is claimed on `7ec8c77`. Historical exact `5f8ea5b` check completed
with zero errors/warnings and four inherited notes: long archived evidence paths,
LICENSE metadata, private htmlwidgets serialization and data.table NSE names.
Those are not silently promoted to a clean final-source package check. Licensing
material and terms were preserved; no serializer replacement risks callback or
17-digit transport behavior just to remove a note.

Dense labels, globally optimized complex-process layout, narrow 3D readability,
full accessibility, sustained heap/GPU stability and production-scale concurrency
remain material limits. POSIXct precision and int64 limitations remain. Editable
RDS preserves authored objects, not a live-session checkpoint. Native option
readback includes descriptors and is not a supported executable callback snapshot.

AnalyticsWorkstation and AutoPlots remain at `594781da` and `fd94ec27`, clean and
unchanged. No other Intelligence package or commercial engine was modified.
