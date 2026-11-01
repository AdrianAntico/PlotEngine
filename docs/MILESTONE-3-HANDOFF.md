# Milestone 3 — integration handoff

## Candidate identity and ownership
Branch: **codex/vi-milestone-3**. Tested local runtime implementation commit: **fd057eab5503e453c28bc300df87dcf9da0fd50f**; tree **3d044313c744a8a2b9ee028ebc9667a99fa6bf46**. Parent/accepted checkpoint: **c9e6ca3fe34945311722aaa6177e1460753f0789**. The handoff/screenshots/reproduction successor preserves runtime bytes. Obtain the final candidate identity with git rev-parse HEAD or the delivered branch link.

Canonical private runtime publication: **e87bc9fa29c13fc35db58b2248c9ce7d18019287**, with exactly the same runtime tree **3d044313c744a8a2b9ee028ebc9667a99fa6bf46** and accepted checkpoint parent. Local commits remain preserved. Git command-line transport stalled; the authenticated GitHub connector published exact-tree equivalents without moving main.

**Not merged into main.** Codex owns composition/layout; Grok owns chart families/geometry/Evolution; Dots owns themes/tokens. No native renderer JS, theme registry/token or analytical mathematics changed. Shared file seams are narrow composition forwarding, not another authority.

## Implemented
- Simple counted and automatic minimum-width grids.
- Named diagrams with rectangular row/column spans, relative track weights, dot holes and bento layouts.
- Nested Display/Tabs/Sections and scoped container breakpoints, with phone stacking.
- Child-declared/native-structure sizing, plus explicit aspect-ratio leaf viewports without axis edits.
- Mixed-family and observed free-scale facet composition.
- Stable saved panel IDs, shared or targeted customization and layout-only retained reflow.
- Exact source values/identities; existing linked selection/control contracts.
- Targeted live chart edits through existing protocols, preserving unaffected engines/revisions.
- Complete authored layout save/reopen; Python observed selection capture/reopen through existing lifecycle.
- Public bilingual examples, discovery guidance and installed scientific layouts.

See [API guide](MILESTONE-3-LAYOUTS.md) and [reproducible programs](../inst/examples/milestone-3).

## Evidence
[Machine-readable summary and hashes](MILESTONE-3-EVIDENCE.json).

49 affected installed Python tests;227 installed R expectations (38 new milestone,90 composition,32 appearance,44 facets,23 partition).55 Git/wheel/installed Python resources;80 R source/archive files;21 affected R function/formal pairs exact. Shared basis resources use the existing setup.py mapping from inst/config; explicit text EOL normalization is recorded, wheel/install bytes and raw assets are exact.

36 exact-candidate native cases: six themes × R/Python ×1420/820/390px.4320 typed value witnesses preserve signed zero, one ULP, missingness and corresponding identities; native R/Python arrays match on the common fixture. Six scientific cases retain native engines and414 supplied surface/interval/component witnesses. Surface row-major y/x ordering is existing owner compiler behavior, not layout reordering. R tagged native interval caps/bodies and Python custom rows use their existing representations. Two standalone aspect checks and eight automatic/facet/reflow/tab cases supplement the matrix.

Physical Python/R identity selection → nested target title edit genuinely paints target, preserves all engines/other revisions and exact data. Python observed snapshot/save/fresh-page reopen retains layout, title and selected unit. Selection-only origin paint remains an owner limitation: propagation is observed but model_applied is not promoted to render_finished. Later genuine presentation paint is a distinct event.

Actual screenshots are [in the guide](MILESTONE-3-LAYOUTS.md#actual-installed-layouts). No demonstration HTML/CSS was handcrafted; public Display APIs generate the surfaces. The six-theme sheet resizes/labels actual output and is not theme qualification.

## Measurements
Milliseconds, medians of five local warm samples. No competitor comparison. Repeated chart references are intentional for layout scaling; data are fixed12/4-row fixtures. R relayout batches100 calls to exceed timer granularity. These are retained construction/edit costs, not renderer throughput, peak RSS or causal product superiority.

Python:
| Charts | Construct ms | Relayout ms | Target edit ms |
|---|---:|---:|---:|
| 4 | 3.879 | 3.552 | 3.560 |
| 16 | 3.836 | 3.819 | 3.942 |
| 64 | 5.535 | 5.644 | 5.651 |

R4.5.2:
| Charts | Construct ms | Relayout ms | Target edit ms |
|---|---:|---:|---:|
| 4 | 50.000 | 0.000 | 20.000 |
| 16 | 210.000 | 0.000 | 20.000 |
| 64 | 810.000 | 0.000 | 20.000 |

The single observed Python live target/native-paint wall time is in the JSON summary; it includes host transport and rendering and is not a generalized latency budget. R native update correctness is observed; no matched native-paint timing claim is made.

## Reproduce
Use an isolated branch checkout. Existing installed dependencies are reused; do not replace a shared runtime.

~~~sh
python -m pip wheel --no-deps --no-build-isolation ./python -w EXTERNAL/wheels
python -m pip install --no-deps --target EXTERNAL/python-installed EXTERNAL/wheels/visualization_intelligence-0.1.0-py3-none-any.whl
# Set PYTHONPATH to that isolated target.
python -m pytest python/tests/test_layout_milestone3.py python/tests/test_nested_compositions.py python/tests/test_live_view_paths.py python/tests/test_composition_appearance.py python/tests/test_live_display_refresh.py -q
R CMD build --no-manual --no-build-vignettes .
R CMD INSTALL -l EXTERNAL/r-library VisualizationIntelligence_0.3.0.tar.gz
# Add EXTERNAL/r-library to R_LIBS while preserving existing dependency libraries.
python inst/examples/milestone-3/layouts.py EXTERNAL/layouts-python
Rscript inst/examples/milestone-3/layouts.R EXTERNAL/layouts-r
python inst/examples/milestone-3/scientific.py EXTERNAL/scientific-python
Rscript inst/examples/milestone-3/scientific.R EXTERNAL/scientific-r
python inst/examples/milestone-3/benchmark.py EXTERNAL/python-timings.json
Rscript inst/examples/milestone-3/benchmark.R EXTERNAL/r-timings.json
~~~

Run the five affected R test files with library(VisualizationIntelligence) and testthat::test_file(...,stop_on_failure=TRUE). Serve exports on loopback, open an ordinary bento in a real browser, then use verify-browser.js through Playwright CLI. Test physical supplied-unit selection and the existing nested live customize/vi_update routes; never replace native finished with a timer/ACK. Static archives are authored state, not subsequent browser-state capture.

## Architecture / integration seams
- Python experience.py: existing Composition/Display recipe args, named selectors, relayout and Facet.
- Python _layout.py: placement validation/scoped CSS only.
- Python display.py: existing document/mount path wraps CSS-grid panels and aspect viewports.
- Python live.py: placement retained in layout signature/snapshot reconstruction; no new op/protocol.
- R board.R/composition.R: placement/retained children and recursion through existing containers.
- R composition_layout.R: diagram/CSS/inspection/reflow helper functions.
- R public_families.R: Display forwards layout settings only.
- R world.R: two-line layout-board dispatch in existing vi_edit_view; Evolution calculations untouched.
- R highlevel_customize.R: shared board edits forward to existing child customization; no theme resolution changes.
- Existing discovery functions: composition operation guidance, not another catalog.

## Known limitations / owner boundaries
1. Relayout is retained/export/remount only; in-place DOM reorder needs a coordinated transport interface. Existing leaf live updates are implemented and tested.
2. No merged legend/master playback authority. Existing native links and tab controls remain.
3. Python Facet offers free scales; R existing vi_facet also has fixed/free_x/free_y. Explicit native bounds stay authoritative. Facet ordinal IDs are not a changed-registry identity guarantee.
4. Content-aware sizing consumes child/native structure and explicit aspects; it does not infer arbitrary optimal dashboard arrangements or universally qualify scientific axis proportions.
5. R static composition saving does not automatically capture subsequent browser selections. Existing acknowledged player snapshots remain the authority; no new atomic capture is claimed.
6. Existing selection-origin model_applied behavior, hidden-series guard/live zoom/GL/tooltip owner limits remain separate. No unilateral repair, fake paint or full-data-resend substitute.
7. Windows R4.5.2/Python3.12 and dependency reuse only; not a new cross-platform/closed dependency/a11y/RSS/production qualification. No score8/9/10 is self-awarded.

## First failures and recoveries
- First R smoke: panel IDs were shadowed by native widget IDs; renamed internal variable.
- First R tests: duplicate public vi_edit_view was masked by existing world.R function. Replaced duplication with a narrow dispatch to the existing operation; preserved legacy leaf indexing through tabs.
- Facet verifier initially assumed row-wise data / retained visualization types. Actual native R dataset is columnar; corrected the harness against inspected public widget output, not the scientific contract.
- First isolated R test environment hid default htmltools dependencies by replacing R_LIBS_USER. Recovered with an additive R_LIBS own-package library; dependencies unchanged.
- Documentation helper misread baseline UTF-8 as host encoding; restored baseline README bytes and applied only the intended link.
- Wheel binding initially assumed all resources live under python/src. Existing setup.py copies shared basis from inst/config; bound that source with explicit CRLF text normalization. Raw assets and installed wheel bytes remain exact.
- Scientific verifier initially assumed supplied mesh row order and identical interval wrappers. Confirmed owner y/x mesh order and R tagged body/cap representation, then checked exact coordinate associations and endpoints. Original raw browser records remain unchanged.
- R locale and source-archive long-path warnings are retained. Initial source smoke/test errors appear in the execution record; local persisted candidate logs are not reconstructed receipts.

## Safe integration
Do not merge until coordinated authorization. Fetch current main and preserve subsequent Grok/Dots commits. Review the shared-file seams above and integrate by a normal reviewed merge/cherry-pick, not wholesale replacement. Rerun only affected package, layout browser and cross-owner integration checks. Do not start another family/theme gallery or broad mathematical benchmark campaign. Do not force-push or change licenses/settings.

All earlier Codex/Grok worktrees and unfinished historical branches remain untouched. No Dots evaluator material was accessed, no new Dots packet copied and no unrelated repository changes were made.
