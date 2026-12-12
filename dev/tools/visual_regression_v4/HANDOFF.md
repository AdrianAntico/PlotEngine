# Targeted visual regression qualification 4.0

Baseline: `78eb39e6a84faf538aeb03dc46940b317f0caac2`.
Integration base: `b0009ab4249d042e8f135e4731e5fd0f5b8aba75` (Grok documentation only; preserved unchanged).
The commit containing this handoff is the tested theme delta. No runtime, constructor, README, discovery or gallery-generator edits belong to this delta.

## Corrections

- Horizontal LR/RL Tree labels now wrap at a readable 84px measure, centered above their existing nodes. The same paint applies to leaves. This fixes clipped roots and overlapping adjacent tiers in the supplied five-node 390/320px witness. Radial/vertical trees and explicit native label choices retain their behavior. No topology or coordinate edits.
- Dense Parallel mobile captions use a maximum 256px text measure, including 320px hosts. All axes and observations remain present.

## Installed verification

R 4.5.2 and Python 3.12, separately installed libraries. Initial baseline: 842 focused R expectations and 23 Python tests passed. Final focused theme/native-family/native-continuity/runtime checks: 191 R expectations and 36 Python tests passed. These are bounded checks, not a full release suite.

R/Python Surface3D, Points/Path/Vectors3D: Nocturne/Studio/Editorial theme, customize, reapply, save, reopen and export. Native shape, domains, names, formatters and caller overrides remain covered by `test-theme-integrity-v3.R` and native-continuity tests. Calendar/Date spacing and dual-axis presentation passed the selected witnesses. Low-level R spatial Studio compatibility remains intentional; no default contract changed.

The first repeated fixture run correctly refused overwriting its existing archives; the repeat used explicit overwrite on task-owned artifacts. A pytest temporary-directory permission failure was resolved by a new task-local basetemp. Neither was a product failure; original logs remain local.

## Browser scope and matrix

`browser-results.json` records 65 initial browser views; `after-browser-results.json` records 30 targeted final views. These counts do not imply equal visual inspection or universal acceptance. Original PNG hashes are in `screenshot-manifest.json`; selected original pixels are embedded in the accompanying Library report.

| Area | Themes / widths | Outcome and evidence level |
|---|---|---|
| Dense Parallel, grouped and ungrouped | Nocturne; 1200/768/390/320 | Browser output checked. Final completed-render comparison captures supersede initial animation-stage images. Caption correction pixel inspected at320. |
| Tree | Nocturne/Studio/Editorial/Journal;1200/390/320 | Corrected installed output; native labels/overflow inspected. Editorial narrow pixels directly reviewed. Real node clicks check collapse/reopen without instance/data change. |
| Dual axes | Four representative themes;390 | Installed R/Python; native two-axis structure and selected pixels inspected. |
| Calendar/Date | Studio and three spatial-fixture themes | Sparse dates unchanged; Date zoom/restore/export exercised. Selected narrow pixels inspected. |
| Ternary, SurfaceViews, Chord | Four-theme exports; selected Journal/Nocturne/Editorial1200/390 | Installed exports and browser smoke; selected scientific pixels inspected. Current SurfaceViews exports succeed. |
| Network/hierarchy | Journal/Editorial1200/390 | Selected pixels inspected; topology preserved. Not an exhaustive network layout audit. |
| Surface3D/spatial board | Nocturne1200/390; camera768 | Browser rendering, real camera drag/reset, same instance and unchanged series data; two independent board views. Camera clipping on the small four-row surface remains a native/runtime investigation, not solved here. |
| Grids/tabs/sections/nested | Journal | Save/reopen exports; nested1200/390 browser smoke. No claim of exhaustive interactions in every composition. |
| Long title/provenance/toolbox | Nocturne390 | Reconstructed stress case still clips subtitle. Exact historical T3 executable is unavailable; not an exact replay. |

## Parallel observation corrected

An initial 500ms screenshot showed incomplete R polylines. This was premature animation capture, **not a current missing-segment regression**. The unchanged source, installed R binding and exported binding all have SHA256 `29a8ea88255af52ab2fe567b8001d94aa68c2cf9d51baad85949f44a105e7ade`. After rendering settles, both hosts contain640 native polylines and all10 mapped dimensions; 6,400 native values per host match the prepared data exactly, no page errors. See `provenance-results.json` and completed-render PNGs. This agrees with Codex's earlier current-main handoff; it does not repeat or replace that owner's 76,800-comparison campaign.

## Remaining runtime interface finding (Codex)

`extra.R` and `extra.py` reproduce a long title/subtitle at390px while retaining required source/currentness context. `fitCaption` in the existing widget identifies generated toolbar/control media as caller-custom layouts because those branches lack its recognized620/268 title widths or `vi-adaptive-` dataZoom ids. It returns before fitting the long caption. Smallest interface need: reliably distinguish generated header/control media from caller-authored layout media so the existing fitter can operate, while retaining native overrides. No runtime edit or schema bypass was made in this styling lane.

Issue13 comment6560960000 was retrieved again. The published immutable T3 R/Python logs contain status lines, not the original executable/data. The reconstructed long-caption fixture is explicitly a surrogate. Do not label it an exact historical pass or failure.

## AutoPlots comparison

Maintained source `AdrianAntico/AutoPlots@fd94ec27898eaadb01b1351044cb1fab1591bae3`, `R/PlotFunctions_NEW.R` Parallel and Line, `R/theme_helpers.R`, `R/revised_echarts4r_functions.R`. The same `dev/tools/visual_acceptance/parallel-data.json` (640 observations,10 dimensions) feeds both hosts and AutoPlots; no sampling or data changes. Native dark comparison at1200/768/390/320. VI's existing vertical narrow-axis treatment makes dimension names more legible; AutoPlots' horizontal narrow layout truncates names and crowds ticks. Completed-render captures supersede premature images. No universal superiority claim; no new spatial/network AutoPlots campaign was conducted.

## Reproduction

From repository root, install R into `.qualification/v4/r-integration` with `R CMD INSTALL --library=... .`; install Python with `pip install --no-deps --target .qualification/v4/python-integration ./python`, then set PYTHONPATH to that absolute target. Copy this directory's fixtures into `.qualification/v4` (or run them here: outputs remain under `.qualification/v4`).

Run `Rscript dev/tools/visual_regression_v4/after.R`, and the matching `after.py`; `spatial.R` takes installed-library and output-directory arguments, `spatial.py` takes output directory. Other R fixtures take the installed-library argument. Repeated archives require a fresh output directory or explicit overwrite. AutoPlots fixture requires a separate installed AutoPlots library argument. Serve repository root locally on8876 and execute the provided Playwright callbacks against an installed Chromium browser. Wait for completed rendering before interpreting polyline screenshots; callbacks for final captures use a settling interval and native readback.

Theme changes in saved host fixtures recreate charts. Only the explicit camera/tree interaction checks claim same-instance continuity. Browser-native interaction state is not automatically saved into archives. Product README/gallery regeneration remains Grok-owned; no claim that a handoff was sent externally.
