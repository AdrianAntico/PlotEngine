# Responsive visual acceptance — 2026-11-02

This is task-owned acceptance evidence, not the product README/gallery. No product gallery files or scientific constructors were replaced. The candidate preserves the concurrent supplied-outlier, grouped-layer, path-order, transition replay and scene-workflow commits.

## Reusable changes

- Numeric Parallel charts with at least five dimensions use native phone/tablet media rules: alternate dimension names above/below, wrap long words, retain every dimension, reserve header/legend room, and compact large/small tick labels. Every second tick label is suppressed; ticks, bounds and supplied values are unchanged. Tooltips retain supplied values.
- Dense traces use deterministic row-count tiers: through 240 rows width 1/opacity .22; through 1000 rows .9/.12; above 1000 rows .8/.06. Smaller existing tiers remain. Explicit stroke/opacity choices win.
- Explicit axis typography/formatters propagate into generated responsive branches, including subsequent theme changes. Explicit native media remains authoritative.
- Quiet themes clear previous Cartesian axis glow. Python Candle charts reserve enough left margin for their axis title; explicit native margins win. R Candle theme refresh distinguishes authored colors from the previous theme's generated paint.

No data normalization, dimension removal, aggregation, geometry, interaction protocol, playback, or composition architecture changes are included.

Final installed focused gates: 19 Python tests and 330 R assertions passed. The R total spans responsive/theme tests and the preserved grouped-layer, path-order, distribution and transition integration tests. The final endpoint alignment was also inspected at 390 and 768 pixels. Earlier failing override/glow/integration cases were corrected before publication.

## Matrix and actual visual review

`results/matrix.csv` records 29 representative maintained families × 32 themes × two installed hosts. Constructor checks cover all 1,856 combinations. Browser stratification covers 432 cases per host at 1200, 768 and 390 pixels: every family in Nocturne/Journal/Blueprint, Parallel in every theme, plus one rotating family per theme. Other combinations are explicitly browser-untested. This is not an exhaustive enumeration of every constructor or scientific configuration.

`results/*-browser.json` records mounted charts, dimensions, root foreground/background contrast, horizontal page overflow and JavaScript errors. Root text contrast is not proof of axis, tooltip, control or series contrast. A mounted canvas is not proof of faithful geometry. The matrix's pixel column identifies individually inspected final captures; other captures are not visually certified. Separate dense six/ten-dimensional comparison and interaction screenshots are included in the accessible original-pixel report.

The full matrix was rendered after reconciliation with `7d8f7ad4e120b3a2b5a482e8faae99a833ef98f6`; the later `ce6835aaf66c9dbc0b24e99d06a9417684777b36` transition/scene changes are preserved and receive focused reconciliation checks. Do not relabel the full sweep as execution of later code. Later targeted captures identify their scope separately.

The Candle/transition/scene reconciliation subset passed 96 constructor/theme cases and 33 browser cases per host with no browser errors or page overflow. The final six/ten-dimensional Parallel captures use the installed endpoint-alignment correction. All dense-comparison source observations remain identical.

The initial and final sweeps exposed Python World frame-style rejection and intermittent Surface/Bar3D native GL errors. Final full-sweep counts: World 9, Bar3D 6, Surface 3 cases with errors; R 0. No horizontal page overflow occurred in either sweep. Isolated Surface/Bar3D pages settled without errors; that does not erase sweep failures. World also failed in the preceding installed baseline. See lifecycle evidence for exact messages.

## AutoPlots comparison

Maintained source reference: `AdrianAntico/AutoPlots` at `fd94ec27898eaadb01b1351044cb1fab1591bae3`, including `R/PlotFunctions_NEW.R`, `R/theme_helpers.R`, and `R/revised_echarts4r_functions.R` (`e_parallel_full`). The same `parallel-data.json` supplies 640 illustrative observations to installed AutoPlots and both VI hosts. No row sampling or data fitting is performed. Comparison uses six and ten dimensions, 600-pixel chart height and the same desktop/tablet/mobile viewport sizes, with AutoPlots dark/royal/chatgpt themes. Constructor defaults retain their own native domains; VI did not change domains to obtain a better-looking comparison.

Observed improvement: VI retains full mobile dimension-name characters on alternating edges and uses short scientific tick labels instead of overlapping long numeric strings. Dense traces are less saturated. AutoPlots phone captures truncate dimension names. Ten long dimensions remain fragmented and crowded in VI; a larger panel is still preferable. These observations do not establish universal superiority.

## Reproduction

Install this repository's R package into an isolated library and Python package into an isolated environment. Required fixture dependencies include data.table/jsonlite/htmlwidgets/htmltools, polars and the installed browser tooling.

From the repository root:

```text
python dev/tools/visual_acceptance/parallel.py <output>/after/python
Rscript dev/tools/visual_acceptance/parallel.R <R-library> <output>/after/r
Rscript dev/tools/visual_acceptance/autoplots.R <AutoPlots-library> <output>/autoplots
python dev/tools/visual_acceptance/matrix.py <output>/final/python
Rscript <output>/final/python/matrix.R <R-library> <output>/final/r <output>/final/python/plan.json
python -m http.server 8876 --bind 127.0.0.1 --directory <output>
```

The matrix fixture reader imports definitions from the maintained gallery generator without executing its main routine or writing its owned files. `browser-matrix.js` is the Playwright-CLI run-code body: substitute HOST/START/END and choose `/matrix/` or `/final/` to match the output directory. Its 120-ms post-mount sampling is a rendering smoke check, not a universal asynchronous render-completion guarantee. Dispose the previous document before changing its viewport.

`live.R` starts Shiny on 8877. `live.py <output>/live` starts the existing Python LiveSession on 8878; writing `{"revision":1}` to that output's live-command.json triggers theme/style/save/reopen. `live-check.js`, `interactions.js` and `controls.js` exercise the installed pages. The latter's optional baseline World check needs an exported preceding-baseline fixture at world-baseline/index.html.

## Lifecycle and scientific evidence

- Public save/reopen assertions preserve exact datasets in both hosts. HTML exports mount after reopening.
- Live theme/style/save-reopen preserves datasets in both hosts. Theme changes remount; no claim of same-instance theme preservation is made.
- Actual mouse range-zoom and native restore return both hosts' zoom ranges from approximately 18.18–81.82 to 0–100, preserving datasets.
- Actual Parallel axis dragging produces a visible brush selection; supplied datasets and axis extents remain unchanged. Native active intervals live in the axis model rather than the option snapshot.
- Mobile independent grids, tabs and sections mount two panels in each host; Python nested Display/Tabs mounts three. Tab activation and resize were exercised. R nested composition was not separately exercised in this campaign.
- Explicit native formatter/font, stroke, opacity, media, margin and shadow precedence have focused regression checks. Existing theme transition tests cover derivation/persistence behavior. These tests do not certify every possible customized theme.

## Remaining issues and ownership

1. **Dots:** ten long dimensions at 390 pixels remain crowded despite complete names. Very narrow text wrapping and cross-family typography need continued visual judgment; no universal acceptance score is assigned.
2. **Codex rendering/parity:** R Parallel captures omit polyline segments across later axes despite intact numeric dataset/encode/domain readbacks. This appears in baseline and current output, including the four-axis maintained fixture, and in the comparable installed AutoPlots R output. Investigate transport/native rendering; do not normalize or drop supplied dimensions to conceal it.
3. **Codex lifecycle/GL:** Python World theme frame operations reject `darkMode` and tooltip axis-pointer type changes with `VI_FRAME_STYLE`. Define the smallest validated presentation contract without relaxing scientific-path guards. Surface/Bar3D sweep GL null-access errors require resize/disposal investigation; isolated successes are not a fix.
4. **Grok:** regenerate product screenshots from the integrated installed package after resolving relevant capability issues. This task did not edit the README, gallery generator, or product screenshots.
5. Newly completed supplied-outlier/path/scene capabilities are preserved and regression-tested where applicable; their full visual configuration space was not added to the fixed 29-family sweep.

Integration must remain non-force and current-head-aware. The accessible report supplies the exact published commit/tree/parent and original screenshot pixels. No PR approval or history rewrite is part of this handoff.
