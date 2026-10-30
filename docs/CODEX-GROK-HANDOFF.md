# Codex → Grok: VI engineering handoff
Date: 2026-10-30. Knowledge transfer only. Codex engineering and its scheduled continuation are paused until the user resumes; preserve usage until November 4. Grok may continue the existing plot-family improvements and examples. A full layout/grid sprint or architectural rewrite requires a separate assignment.

## 1. Authenticated source and preservation

Repository: **AdrianAntico/VisualizationIntelligence**, private, default branch **main**.
Verified remote implementation baseline:
- Commit `1dc3f9a2703b7421d63242b72125f93045e66435`
- Tree `569ed58e8cc94184092aaf16158b8d03d56f3781`
- Parent `0d88a743135cb50757bf23c851d3b38ba88f5de9`
- Equivalent tested local Heatmap commit `98e0f139a6eec5ca139c2eccedb3c31895b499b3`.
This handoff's documentation commit is a successor, not a new runtime candidate.

**Unfinished implementation is NOT pushed, committed or qualified as a release.**
Local branch `codex/vi-lines-bars-atlas` at
`C:/Users/Bizon/.codex/workspaces/vi-lines-bars-atlas` has HEAD exactly the baseline above. Its origin is a LOCAL repository (`C:/Users/Bizon/.codex/workspaces/vi-living-worlds`), not GitHub. Do not mistake a local push for canonical publication.
Tracked changes: `R/design_registry.R`, `R/highlevel_configure.R`, `R/quickstart_defaults.R`, `python/src/visualization_intelligence/charts.py` (9 insertions/5 deletions at inspection).
Untracked: `inst/examples/lines-bars-atlas/`, `man/figures/lines-bars-atlas/`, `python/tests/test_bar_labels.py`, `python/tests/test_line_markers.py`, `tests/testthat/test-line-markers.R`.
Do not discard, silently commit, normalize, clean or overwrite these files.

Grok's separate checkout `C:/Users/Bizon/Documents/GitHub/VisualizationIntelligence-data-only` was clean at `a8199489bef509f920f7b12967553006ad6e6400` / tree `280966f369adb0e3a57815ddd2f89bd8563b65df`. It is older than main; authenticate/reconcile before development. Many historical Codex worktrees share a Git common directory. Preserve their refs and dirty material; do not mass-reset them.

Local evidence root: `C:/Users/Bizon/.codex/workspaces/competitive-engineering/evidence`.
- `vi-heatmap-clarity/`: completed baseline source/installed/native tests, PUBLICATION.json, BROWSER.json, HANDOFF.md, failures and published-source.bundle.
- `vi-visual-excellence-2/`: completed Area/Heatmap atlas evidence.
- `vi-lines-bars-atlas/`: unfinished work, packages, original failures, native captures and PAUSED-CHECKPOINT.json.
- Earlier source-specific histories remain in CURRENT.md; its pause heading is current. Older “pending header authorization” text is historical: bounded header repair was authorized and completed.
No new Dots transfer is authorized by this handoff. Existing independent disposition remains pending. Do not inspect evaluator private files, chats or hidden answers.

## 2. Architecture and extension map

Prepared data is trusted: R **data.table**, Python **Polars**. VI represents supplied science; analytical packages own estimation, optimization, uncertainty and transformations. Preserve binary64, signed zero, ULP distinctions, missing gaps, supplied order, identities and units. Do not add scans, conversions, copies or validation authorities for styling.

| Responsibility | R | Python |
|---|---|---|
| Familiar creation and family compilation | R/public_families.R, highlevel_named.R, highlevel_create.R, highlevel_families.R, public_relationships.R | charts.py, advanced.py |
| Six-theme registry/design/native styling | R/design_registry.R, design_native.R, highlevel_themes.R | design.py |
| Named immutable customization/configuration | R/highlevel_customize.R, highlevel_configure.R, config_resolve.R, native_options.R | core.py, charts.py |
| Adaptive defaults/navigation | R/quickstart_defaults.R, adaptive_presentation.R, frame_presentation.R | charts.py, design.py, core.py |
| Composition/containers | R/public_families.R (Display), composition.R, board.R, highlevel_layout.R | experience.py (Composition/Display/Tabs/Sections), display.py |
| Supplied-state Worlds/guides | R/world.R, evolution.R, evolution_edit.R, guide.R | experience.py, guide.py |
| Identity/selection and live lifecycle | R/selection.R, shiny.R, live_update.R, world_snapshot.R | live.py, core.py |
| Saved/shared specification | R/agent_spec.R, export.R, widget.R | spec.py, core.py |
| Public discovery | R/capability_catalog.R, capability_discovery.R | discovery.py, __init__.py |

R native assets live under `inst/htmlwidgets/`, including ECharts6.1.0, GL2.1.0 and vi-live; Python packaged counterparts under `python/src/visualization_intelligence/assets/`. Pinned copies must stay synchronized. Grok owns renderer infrastructure; do not introduce another renderer, registry, router, state machine or persistence authority.

**Themes:** Studio (clean light), Nocturne (dark analytical), Editorial (warm publication), Aurora (luminous accent), Copper (warm mineral), Ink (restrained high contrast). Actual registry values, not these descriptions, are authoritative. Existing themes span native chart title/grid/legend/tooltip/series plus composition canvas/cards/tabs/controls. Family styling respects native overrides. No theme implies certified accessibility.
Python `vi.theme("my_theme", extends="nocturne", colors=[...])` returns an immutable reusable value; `inspect()`, `save(path)`, `vi.theme(path)` inspect/persist/reopen it. R `vi_theme(..., extends=..., colors=...)` supports reusable values/files through the existing design machinery; use THEMES.md for exact advanced inspection/export/import calls. Custom themes are values/files, not global registrations. Legacy registry/native and dt/XVar/YVar/design APIs remain supported.

**Primary API:** Create → Customize → Save. Use multiline named data/x/y/theme calls. Python `chart.customize(series="alpha", line_width=4)`, `chart.save(path)`, `vi.open_chart(path)`; R `vi_customize(chart, series="alpha", line_width=4)`, `vi_save`, `vi_open`. Return values are retained/immutable: keep them.
Python retained compositions use `edit_view(view=0,...)`; live sessions use `customize(view=0,...)`. Display takes chart arguments, not an invented ncols API. Nested tuple/list selectors already exist. Native positional arrays replace, not arbitrary recursive merge. Explicit native/media choices remain highest priority.

**Live/saved:** Existing expected-context → admission → ACK → actual native finished → capture/archive lifecycle. Targeted presentation patches should not resend data/rebuild unaffected views. Explicit full-view replacement has different semantics and may resend/reset; never silently substitute it. Chart.inspect is retained readback, NOT fresh live state. Observed paused snapshot preserves acknowledged position/roots/edits; it is not atomic camera/zoom/native-edit/tab/focus capture. R live is asynchronous; use acknowledged public lifecycle. Saved state is already the persistence authority.

## 3. Completed work: do not restart

- Area transparent gradients, quiet permanent markers, named fill_opacity/area_gradient and targeted retained/live edits; native overrides win.
- Heatmap data/x/y/value, explicit color domains, missing-cell gaps, cell borders, horizontal key, sparse native collision-aware labels.
- Latest R Heatmap refinement removes automatic decorative hatch and heavy label outlines, retains ARIA descriptions/native contrast, separates row axis title; explicit hatch/ink/gap overrides win.
- Six complete theme compositions, theme switching/glow reset, reusable customization, named styles, responsive native navigation, legend-return-auto and navigator-spacing continuation.
- Bounded header fitting through existing renderer at narrow widths. Long Python heading702.044→201.683px; R caption/plot gap -17.5→+26.5px. Explicit/rich/multiple/custom layouts remain caller-owned.
- Supplied-state World playback/linked views, typed state preservation across prepared-frame edits, latent selected roots, targeted data/layer edits, plain state-bound explanations/point callouts, save/reopen/edit and native paint.
- Published README/GALLERY show actual themes and installed output; concepts remain clearly marked NOT VI output.

Latest Heatmap evidence:56 source+56 installed R expectations,39 function bindings,8 real parent/candidate narrow/desktop native cases. Earlier Area/Heatmap:34 Python tests,37 R expectations, actual live/theme/save-reopen and source bindings. These are builder engineering checks; do not relabel as independent acceptance. Historical independent findings apply only to their exact sources. No package-wide score8/9/10, all-suite-green, superiority, accessibility, resource or production claim.

## 4. Unfinished Lines/Bars: first priority

**Intent:** dense Line clarity without losing supplied points/gaps; signed/orientation-aware Bar labels; coherent actual atlases, reusable defaults and linked interaction.

Implemented locally:
- Dense unkeyed Lines >48 compiled observations quiet permanent symbols. Sparse/keyed point-selection charts retain markers; explicit choices win. R resolves keys before final compiler attachment and respects resolved scientific-theme symbols.
- Python Bar auto labels use native outside placement, like R: horizontal +/- endpoints and vertical +/- endpoints.
- Mixed overlays keep automatic Bar value labels quiet; explicit labels/native overrides remain.
- No smoothing, sampling, imputation, aggregation or data mutation. Unequal grouped R density behavior uses existing maximum length; exact per-group cross-language parity is not established.

Existing local evidence (not newly rerun for this handoff):
50 source+50 installed Python cases;60 source+60 installed R expectations/34 body-formal pairs;34 Python source/wheel/install bindings. Dependencies reused WindowsR4.5.2, not new closed/cross-platform qualification.
48 final actual native atlas cases; Bar endpoint rectangle checks; dense Line drawing objects326→39 removing287 permanent symbols while retaining3×96 source observations, one gap. This is object count, not runtime/RSS advantage.
Python physical identity31 linked selection → named width4 edit → Copper theme → actual paint → observed capture/save/fresh-browser reopen retained tables/roots/engines. Final mixed-package archive replay was generated, but final mixed fresh-browser replay still needs explicit completion. R physical linked-selection/zoom on its final linked example remains untested. Comprehensive final native-vs-CSV bit comparison/count must still be completed; do not claim a planned7552 count as verified.

Examples/assets are local-only:
`inst/examples/lines-bars-atlas/{atlas.py,atlas.R,linked.py,linked.R,signals.csv,categories.csv,README.md,concept-prompts.json}`.
`man/figures/lines-bars-atlas/`: four actual contact sheets, concepts, before/after and linked replay. Contact sheets resize/label native captures; they do not redraw marks. Concepts are NOT implemented/qualified output.
Root README/GALLERY integration is unfinished. The example README needs encoding review (mojibake observed); do not publish it blindly.
signals.csv:96-row illustrative fixture, alpha gap retained; categories.csv:8 supplied fictional categories/components/reference/percentage values. No measured business, forecast, sentiment, optimization or coverage claims.

Remaining acceptance: review exact diff/native precedence/keyed FALSE case; finish the above focused browser checks and exact values; inspect narrow labels; correct example text; add concise root links/screenshots; freeze exact source/package/assets; audit confidential paths/keys; expected-head nonforce private integration only after review. Keep failure logs and intermediate packages.

## 5. Family roadmap, not new implementation claims

| Family | Status / next safe task | Acceptance constraints |
|---|---|---|
| Areas | Completed atlas; inspect only new actual friction | supplied gaps/stack components, transparent gradient/native precedence/live/save |
| Heatmaps | Completed clarity; future supplied order/calendar/group strips/linked cells | no inferred clustering/binning/zero fill; preserve domain/missingness/cell identity |
| Lines/Bars | Local work above; finish before starting another group | exact rows, gaps/order/signs/reference marks; native endpoints/selection/reopen |
| Scatter/relationships | Existing Points/native color-size mapping; next atlas not implemented here | preserve keys, supplied sizes/colors; no fitted regression/marginals unless owner supplied |
| Distributions | Existing Distribution/Boxes/Diagnostics; next visual atlas pending | consume qualified density/CDF/quantiles; VI must not estimate them |
| Uncertainty | Existing Forest/data-only interval/fan mechanisms | supplied endpoints/signs/domain/clipping/bound-only cases; distribution mass is not confidence |
| Scientific geometry | Existing Scene/3D/path/vector/surface and guides | supplied coordinates, equal-aspect scope, native camera/GL export limits; no invented math |
| Networks/flows | Existing Network/Sankey/Transitions, direct R delegates | supplied edge weights/identities, coherent palette/labels; no invented graph statistics |
| Composed experiences | Existing nested Display/Tabs/Sections/World | coherent control/panel theme, target-only edits, links/capture/save/reopen; full next-phase layout sprint not authorized |

Read maintained AutoPlots LinePlot.PNG/BarPlot.PNG as visual references only. No source edits/runtime dependency; different fixtures/layouts prevent a calibrated superiority claim. No Plotly/Bokeh work.
Qualified MathI FFT, PE assumed-law, Decision frontiers already supply examples: shift/location/traversal are NOT calendar time; PE central mass is NOT confidence; Decision uncertainty unavailable. Full dated monthly/quarterly/annual nonlinear allocation/constraint/uncertainty flagship still needs qualified producer states. Never fabricate or bypass rejected trajectories.

## 6. Known owner issues and limits

- Hidden native legend series then next R update can refuse VI_RENDER_SERIES and clear model; issue1 comment6519220130. Filtered model.eachSeries count is an inference, not a qualified repair.
- Lightweight live customize zoom=False may ACK/finish yet retain native navigator/toolbox;6523571109. Explicit full replacement works with data resend/reset; not a lightweight fix.
- Native HTML tooltip hover→resize can overflow, also raw ECharts. Plain richText opt-in works but formatter parity unqualified; no default swap.
- Native GL PNG observed blank scene: automatic export withheld.
- Materialized R widget media precedence differs from retained-chart refresh.
- Header fitting does not solve all explicit/rich/multiple-title/very-short/dense layouts.
Coordinate existing private issue1; preserve native finished as sole paint authority. No fake events/ACK/timers/reinit to pass tests. Earlier renderer approvals were bounded control/selection/cadence, axis-stroke guards and header fitting, not blanket authority. Other owner metadata/replacement/currency work remains separate.

## 7. Reproduction, efficient and source-specific

Do NOT run these as part of reading this handoff. Use an isolated successor and explicit installed libraries when resuming:
```powershell
git -C C:/Users/Bizon/.codex/workspaces/vi-lines-bars-atlas status --short
git -C C:/Users/Bizon/.codex/workspaces/vi-lines-bars-atlas diff -- R python/src
# Python focused tests, using the selected installed wheel environment:
python -m pytest python/tests/test_line_markers.py python/tests/test_bar_labels.py -q
# R, select isolated library before loading:
Rscript -e ".libPaths(c('YOUR_R_LIBRARY',.libPaths()));library(VisualizationIntelligence);testthat::test_file('tests/testthat/test-line-markers.R')"
```
Run tests with explicit source cwd and external evidence output. Read DESCRIPTION for actual package/library identity before commands; scripts above assume package VisualizationIntelligence.

From the example directory, with installed public packages:
```sh
python atlas.py EXTERNAL_OUTPUT/python
Rscript atlas.R EXTERNAL_OUTPUT/r .
python linked.py EXTERNAL_OUTPUT/linked-python
Rscript linked.R EXTERNAL_OUTPUT/linked-r .
```
Use real browser native finished and option/data readback, resize desktop/390px, physical selection/legend/zoom as applicable, save/fresh-process reopen. Preserve first failure and recovery separately; don't overwrite logs.

Local Lines/Bars evidence: PYTHON-source-complete.log, mixed-installed-tests.stdout/stderr, R-source-complete.log, R-installed-complete.log, R-source-RESULT.json, R-installed-RESULT.json, MIXED-PYTHON-BINDINGS.json, MIXED-BROWSER.json/stdout, BAR-GEOMETRY-mixed.stdout, LIVE-SELECT.stdout, LIVE-style.json, LIVE-theme.json, LIVE-capture.json, LIVE-REOPEN.stdout, FINAL-saved-replay.log. Final local wheel/library: wheels-mixed/, installed-mixed/, r-library/. Read raw records; do not add test counts across intermediate reruns.
Earlier failures: unknown theme amethyst refused (use ink); missing build helper dependency recovered via existing pip wheel backend; keyed marker loss fixed; explicit FALSE assertion restored; source/wheel .py EOL comparison corrected symmetrically; linked retained customize(view) refused, recovered using edit_view; environment/encoding/harness failures retained. No guards relaxed. No new broad regressions, cold installs or mathematics qualification needed.

## 8. Next composition phase — design only

Extend existing Composition/Display/nested selectors and R boards, design tokens, frame/spec/ACK/archive. First inventory existing grid/native layouts and saved recipe contracts; identify a concrete asymmetric layout task before proposing API. Prefer optional existing-node layout fields, stable leaf identities and responsive allocation rather than a second layout system. Shared canvas/card/control spacing and scientific narrative should reuse theme values; leaf-only edits must preserve unaffected engines/tables/revisions. Persist layout edits in the same shared specification/archive, not sidecar authority. Acceptance should cover desktop/narrow asymmetry, nested panels, physical links, focus/control behavior, exact supplied geometry, targeted edit and fresh-process restoration. Do not begin full intelligent-layout architecture during this handoff or under the current plot-family delegation.

## 9. Ownership and restart

Grok can immediately inspect/preserve local Lines/Bars, finish focused acceptance, improve examples and continue family visual enhancement within existing architecture. Authenticate remote main and reconcile changes first; commit only reviewed coherent work. Never use git add . in the dirty source. Preserve historical source bundles and failure receipts.

Wait for separate scoped assignment on major layout/grid architecture, estimator/scientific ownership changes, new authority/engine, or widening renderer permissions. Codex resumes only when the user asks; November4 is availability context, not automatic restart authorization. Scheduled continuation stays PAUSED.

No public release/license change/confidential disclosure, protected evaluator/ERCOT/commercial material, DataIntelligence work, AW/AutoPlots/Report/other-owner edits or employer actions. Existing Methodology27/DEC016 contracts remain authoritative. Deliver source/tree/test limitations honestly; no self-awarded score.
