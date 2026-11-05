# PlotEngine implementation closure ? historical baseline

**Development candidate; not release-cleared or independently certified.** Main was neither created nor updated. The complete predecessor history remains on `codex/public-api-replacement`.

Current successor: [performance and visual qualification](PLOTENGINE-PERFORMANCE-VISUAL.md). The results below remain attached to their original source.

## Tested source and installed results

Runtime: `08664496e10ea8e29fda73691b0f1376991e81a6`, tree `ebe62735788ce39497c4f1adbcb8b6804a5ef201`. Subsequent documentation changes preserve its R, Python and native runtime trees.

| Boundary | Result |
| --- | --- |
| Clean installed Python 3.12, complete frozen-source suite | 901 passed; one optional-dependency skip |
| Fresh R 4.5.2 own-package install, complete frozen-source suite | 758 tests; 8,629 passing expectations; 13 external-package skips; zero failures, errors or warnings |
| Installed R namespace | All 1,958 bindings retrieved without errors |
| Mapping inventory | 14,484 accounted for: 14,483 source/signature/constructor-serialization passes; one native clear-only declaration (`InsideDataZoomStyle.textStyle`) |
| Original 10,360 mappings | 10,342 supported samples; five corrected method-parameter artifacts; ten engine-type/nonconfiguration records; two inert upstream GL defaults; one clear-only declaration |
| Original 1,137 outstanding mappings | All have explicit source-specific dispositions in the machine-readable audit |
| Constructors / supplied families / Cartesian layers | 980 / 33 / seven; no constructor added by the final finite-Pick correction |

The mapping ledger deliberately retains `complete:false`: sampled constructor admission/serialization is not exhaustive native rendering of each union arm or property. All accepted Python keyword conflicts use the deterministic trailing underscore rule. No retired methods or exported package aliases were restored.

Python dependencies were installed offline into a new environment without system site packages. R used a fresh own-package library and the existing dependency library. This is Windows R 4.5.2 / Python 3.12 qualification, not a new Linux/macOS or closed cross-platform dependency qualification.

## The two reported blockers

**R lazy loading.** The successful Q4 and failing Q5 serialized function records were identical apart from five native-encoding-header bytes: `UTF-8` versus `ASCII`. Q5 inherited invalid Windows `C.UTF-8` and fell back to ASCII. The group-title function contained an unmarked Unicode/mojibake literal. A diagnostic copy changing only the stream header deserialized successfully; the original failed. Production source now uses an explicit Unicode escape. An immutable source build under the original ASCII locale, with normal byte compilation, loads the corrected function in a fresh UTF-8 consumer. All 1,958 bindings load; 141 installed grouped/display expectations pass. No installed database was patched, no error suppressed and byte compilation remains enabled.

**Forest inspector.** ECharts preprocesses queried media, but not its queryless default, so generated graphic shorthand did not create the actual default graphic component. Empty graphic arrays were also merge no-ops. The compiler now uses canonical `graphic.elements`, a stable generated graphic id and native `ignore` visibility. Twelve final installed Python/Chrome cases pass across Nocturne/Editorial, default/GridStyle/caller media, original/reopened charts and desktop ? phone ? desktop. The inspector returns visibly, its rows match every supplied observation, the plot stays in bounds and chart instances remain unchanged. At narrow widths the same native group becomes a compact table below the plot, with reserved space and explicit anchors; it remains visible and readable. Caller media remains authoritative. Four installed R theme/reopen cases and actual Python live GridStyle/theme/capture/save/fresh-process reopen cycles also pass with visible mobile rows and the same engine within each mount.

## Native, lifecycle and scientific acceptance

- Fourteen final installed R/Python gallery programs render at 1100, 768 and 390px. Images are package-generated, not handcrafted demo HTML or image-generation concepts.
- The original 640-row, ten-axis Parallel fixture and representative Lines, Points, Candles, Tree, vectors and 3D paths retain their separate source-specific witnesses.
- Final Chrome linked selection, targeted styling, live DOM relayout, observed snapshot/save/reopen preserve both engines, explicit shared identities and the unaffected companion revision. The exact README R/Python live applications execute and genuinely paint their edits.
- Physical GL camera dragging changes native camera state with the same chart instance and unchanged supplied surface data. Authored camera/material configuration survives save/reopen. This does not promise automatic persistence of transient camera/zoom/tab state or arbitrary native edits.
- The 100k-row browser witness checks every one of 200,000 native x/y coordinates, including signed zero and `1.0000000000000002`: zero mismatches. Dataset identity survives targeted style updates. Security, serialization, typed arrays/unions and supported family/geometry regressions are included in the complete installed suites. RI production/security code was not modified.

## Performance and remaining acceptance gaps

| Gap / measurement | Exact scope and disposition |
| --- | --- |
| R repeated full replacements | Preserved source-specific `c6797b0` measurement; Bars compiler/update path is unchanged by the Forest-only correction. Migrated 200-update, three-row workload: R loop 105.64s; final genuine native completion 106.20s; same engine and exact final values. The old click hook was not ported, so this is current replacement-API throughput, not a strictly identical historical VI comparison. This remains a material performance gap. |
| Bounded optimization experiment | Fifteen constructors: 7.05s baseline versus 5.48s with a temporary path-normalization shortcut; exact options preserved. The approximately22% gain does not close the throughput gap. The experiment was not shipped; installed/source bytes remain unchanged. |
| Pinned Python transport comparison | Same 100k supplied rows against Git-bound `4017c323`: constructor median 2.206s baseline / 2.200s final under allocation tracing; twenty style calls .404s / .409s; final export .200s. Native-ready observation846ms /785ms, resize observations202?212ms. Single-machine samples, not causal superiority or general frame-rate guarantees; Python-traced peak approximately23.35MB excludes native allocations. |
| Live option-manager collection clearing | Lightweight `media=[]` can report native completion while retaining prior responsive geometry. Final API refuses before sending. Explicit replacement is required. A final actual-browser control retires all queries, restores the35px inset and retains the same engine. No silent full-data resend is substituted. |
| Long R Forest headings | Generated narrow title width/line-height can persist after a return to desktop. The inspector/data restoration passes, but general long-heading restoration is not qualified. Concise headings are used in the executable gallery; explicit complete native media remains available. The original long-heading failure and native readback are retained. |
| Breadth limits | Representative GL camera/material/geometry and native callback/security behavior are verified; every GL shader/property/union arm is not individually browser-qualified. External producer-package cases skipped above remain unqualified here. The original historical T8 generator remains unavailable and no substitute is presented as its regression closure. |

No readiness score, release declaration, performance certification or independent Product-Ready acceptance is assigned.

## Reproduction and evidence

Use the normal package build/install procedures in CONTRIBUTING. Run the complete Python `python/tests` suite using the installed interpreter and `testthat::test_local(..., load_package="installed")` for R. Set `PLOTENGINE_TEST_PYTHON` to the intended installed interpreter; cross-language output uses UTF-8. Run `tools/build_plotengine_readme.py` to reproduce the committed self-contained programs.

Source-specific logs, immutable archives, wheels, R archives/libraries, browser drivers, original failures and exact hashes remain outside the repository in the `plotengine-api-migration/closure-blockers` evidence campaign. Final Forest visibility/full-suite records are in the `mobile-inspector` subdirectory; earlier component and performance records remain in `final-qualification`. Key local records: `FULL-R.{json,rds,log}` (mobile-inspector), `FINAL-FULL-R.{json,rds,log}` (prior source), `FINAL-FULL-PYTHON.{xml,log}`, `FINAL-MAPPINGS-VERIFIED.json`, `FOREST-FINAL-RESULT.json`, `FINAL-DOCUMENTATION-ASSETS.json`, `LINKED-FINAL-RESULT.json`, `GL-FINAL-BROWSER-RESULT.json`, `BENCHMARK-100K-*.json`, and `ORIGINAL-200-RESULT-v2.json`. These filenames are local evidence references, not repository links. The final publication receipt identifies the documentation successor and unchanged tested runtime tree.
