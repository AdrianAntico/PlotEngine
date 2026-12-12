> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Product Maturity 6.0

Status: **PARTIAL; Product-Ready 8+ is not demonstrated.**

Integrated implementation: `7c99a6926cc441da19ef9ab76db0f2add2777473`.
Package-test correction: `6d958a0f73dc3225726bbd7b903b65aa2f5d6799` (runtime unchanged).
Baseline: `be054b8593c0cc8644b3ef38b12375b036e5dcc5`.
Resource correction: `7fa9e4032fb09cccd87495b91db2b462223b600e`.
Grok's concurrent `2017372` axis/network/gallery work is normally merged and preserved.
Dots' supplied scientific and identity structures remain authoritative.

## Run the installed product

```r
library(PlotEngine)
source(system.file("examples", "product-maturity-6.R",
                   package = "PlotEngine"))
views <- product_maturity_6("my-analysis") # Fresh destination.
views$layout
# Actual public R/Shiny delayed-mount, batch, update and removal example:
shiny::runApp(system.file("examples", "product-maturity-6-live-app.R",
                         package = "PlotEngine"))
```

The workflow creates mixed charts, irregular supplied-time playback, scientific
3D and a nested process, saves/reopens the report and retained chart layout,
customizes them through named arguments, and exports local browser assets.
Missing parent directories are created. Ordinary layout export needs no manual
widget conversion. Invalid/missing/HTML input to `vi_open()` gives useful errors.
[Rendered report](pm6/report.png) | [Editable player](pm6/player.png)
| [Source-bound results](pm6/RESULTS.json) | [Existing readiness dimensions](pm6/readiness.csv).

## Reliability and scientific state

- Removed widgets dispose ECharts, controls, resize/motion/event handlers and
  references. The supported htmlwidgets class binding avoids per-static-widget
  global resize/slide closures when ResizeObserver is available. Hidden charts
  and synchronous moves retain their engines. Explicit remounts report identity.
- Queued receipts are distinct from application. Monotonic mount deadlines are
  checked before target readiness, including a blocked event loop followed by a
  late-ready target. No expired batch mutates its peers. Fresh updates recover.
- R readiness requires application to the current engine. Removal invalidates
  readiness while retaining the authored recipe; remount alone does not prove an
  old update applied. Queued ACKs do not discard a subsequently applied revision.
- An existing unmapped view joining a linked identity group adopts its selection
  without emptying its peers. Explicit reset remains distinct from preservation.
- Opt-in matched-vertex 3D motion exposes supplied versus interpolating state.
  Requested `state(id, TRUE)` includes the exact supplied target while native
  coordinates are intermediate. Completed paint waits for the target. Successive
  visual updates cancel prior RAFs and expose superseded paint; native edits
  settle pending motion. Default 3D motion remains off. No analytical estimation.

## Measured workloads

Receipts retain every checkpoint and their actual source; baseline adverse
observations are not Product passes. Values are single-machine engineering
measurements, not controlled competitive or GPU-driver certifications.

- Baseline: 40 removed ordinary widgets retained 40 engines; forced-GC heap grew
  from 11.51 MB to 125.19 MB and listeners from 31 to 711. Eight removed 3D widgets
  retained eight engines. The integrated resource workload measures 200 ordinary
  and 32 3D removals, registry counts, heap, nodes and listeners at eight checkpoints.
  See [all checkpoints](pm6/resource-main.json), including residual 3D heap growth.
- Actual installed 100-frame/50,000-observation 2D scatter player (animation disabled): 200 navigations and 40
  presentation edits reused one engine/control strip. All eight batches retained
  692 nodes and 48 listeners. Forced-GC heap varied around 12.4-12.9 MB after warmup;
  removal left 50 nodes, 28 listeners and 7.70 MB. Navigation/style work totalled
  about 3.41 seconds. This is bounded evidence, not proof of indefinite stability.
- Ten constructed charts forwarded through the public R update API with click
  callbacks took 7.69 seconds before and 5.13 after avoiding redundant event-only
  configuration (33% lower wall time in these individual runs). Construction and
  update are both included; this is not a callback latency benchmark. Remaining
  resolver/merge hot spots were supplied to Grok, without rewriting that owner.

## Qualification and remaining limits

The installed full suite at `6d958a0f73dc3225726bbd7b903b65aa2f5d6799` passed **4,339 expectations**,
with zero failures, warnings or skips. R CMD check completed with **zero errors,
zero warnings and three NOTEs**: historical evidence tar paths, the existing
private htmlwidgets JSON helper, and data.table NSE bindings. The LICENSE-file
metadata NOTE is resolved. The initial stale metadata assertion failure is preserved.

The **40 passing browser checks** exercise runtime `7c99a6926cc441da19ef9ab76db0f2add2777473`;
the test-only successor has identical R/JS/assets. The results manifest binds
installed checks and browser receipts to source.
Exact implementation browser checks include overlapping batches and independent
outputs, 50 interleaved R/Shiny updates, callback replacement, delayed mounts,
removal/remount recovery, timeout refusal, linked selection adoption, precise 3D
paint state, large-player navigation, and saved/reopened portable workflows.
No prior Dots/Grok acceptance is transferred to this source.

Player control descriptions name their chart, atomic status announcements become
quiet during playback, touch controls reach 44px at a 390px viewport, and Home/End
navigation retains focus. This is not a screen-reader or WCAG certification.
Visual inspection found weak dark-theme axis contrast in the installed report;
the reproduction was sent to Grok and is retained, rather than hidden by a theme override.

Windows R 4.5.2 and Edge were exercised. Unicode save/reopen/export passed under
an explicit UTF-8 test locale; a forced ASCII locale cannot translate those paths.
VI does not change a consumer's locale. POSIXct/int64 limitations remain.
Long-duration GPU/device stability, legacy browsers without ResizeObserver,
additional OS/runtime combinations, and independent production acceptance remain
unqualified. Mount timeout bounds waiting, not synchronous JavaScript execution;
multi-output application is ordered but cannot promise transactional engine rollback.

Apache-2.0 terms and LICENSE bytes are unchanged; DESCRIPTION now references that file.
Historical evidence and its source identities are preserved. Payload 0.1.1,
update 1.0.0, configuration 0.3.0, ECharts 6.1.0 and ECharts-GL 2.1.0 stay pinned.
AnalyticsWorkstation, AutoPlots, other Intelligence packages and commercial code
were not modified. The appended readiness rows are scoped engineering judgments
under the existing ten dimensions, not independent Product-Ready 8+ acceptance.
