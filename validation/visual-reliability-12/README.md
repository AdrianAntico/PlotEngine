# PlotEngine 12.0: targeted visual reliability

## Native HTML tooltips

ECharts retains the last transformed HTML tooltip box after hiding it, and default animated movement can cross an old wider viewport during resize. The supplied installed R baseline at 390 px produced document scroll width 1,069 px.

The existing shared presentation pipeline now adds a scoped default native class: invisible tooltip boxes use display:none, and visible confined content is bounded and internally scrollable. Default native tooltip movement is immediate. No page overflow suppression, clipping, formatter replacement, data change, new renderer or paint acknowledgment was introduced. Explicit className, transitionDuration, position, appendTo, confine and extraCssText values retain precedence; richText mode is unchanged. Explicit custom tooltip classes/styles remain caller-owned.

Installed Python: 17 focused tests pass, including native callbacks, native-array/targeting preservation and exact caller overrides. Installed R: 10 focused tests / 1,013 assertions pass, no errors/failures. R runtime source is unchanged; the canonical renderer asset is shared with Python.

Actual Chrome: 16 Python cases across Nocturne/Studio/Editorial/Journal and 8 R cases across Nocturne/Journal; widths 1,100 -> 390 -> 768 -> 1,100. Hover/show, rich HTML links, hiding, resizing and saved/reopened compositions preserve engines and scientific bit patterns. Document scroll width never exceeds viewport width in the settled cases. A vertical scrollbar can make document scroll width smaller than innerWidth. Long rich HTML remains accessible through the tooltip's own scrolling. This is native completion/DOM evidence, not compositor or general accessibility certification.

[Machine-readable source-specific results](TOOLTIP.json). The initial browser assertion incorrectly required document scroll width to equal innerWidth; corrected to reject only actual overflow. The first R fixture had malformed quoted JavaScript; its original exports/logs remain external and the corrected fixture changes only quoting. Earlier stale-asset source-test failure and all raw attempts remain preserved.

3D investigation is tracked separately; tooltip success does not imply responsive GL qualification. No independent readiness score or certification.

Final installed shared-native live patch verification also toggles confine, applies exact caller class/position/transition settings, clears them and returns to automatic containment. Four additional hover/resize cases at 1,100/390/768/1,100 remain render_finished with the same engine and no document overflow. These final live-hook checks use the new Python wheel; the earlier R static/archive cases bind the preceding shared renderer (identical containment, before the added live hook). Final R asset installation is verified with the subsequent combined source.


## Generated 3D phone viewports

Final installed source: `711243f` (full SHA/tree in [FINAL.json](FINAL.json)). The Python/R generated phone media branch now uses 24 px on each side instead of the former 100 px left / 36 px right (R could reserve still more based on label room). ECharts GL clips labels to its own viewport; allocating the margin outside that viewport removed the Z labels. Camera distance 220, box proportions 72/72/50, domains, fonts, observations and precision are unchanged by this correction. Caller-authored native media and explicit camera/domain values retain their values.

| Before at 390 px | Corrected at 390 px |
| --- | --- |
| ![Z labels clipped](3d-before-390.png) | ![Z labels visible](3d-after-390.png) |

![Installed R Surface3D, supplied values and visible axes at 390 px](3d-R-surface-390.png)

Final focused installed qualification: **22 Python tests pass; 10 R tests / 233 assertions pass**, no failures/errors/skips in these focused runs. An earlier R invariant pass covers another 1,013 assertions. These are targeted runs, not a new complete-suite claim. Previous 11.0 full-suite evidence remains source-specific.

Actual Chrome covers 24 R/Python Points3D, Surface3D and Bar3D cases at 1,100 -> 390 -> 768 -> 1,100 px, fresh saved/reopened exports, stable engines, unchanged domains and native data bits. Six independent native readbacks retain negative-zero `8000000000000000` and adjacent-double `3ff0000000000001`. Physical rotation changes the native camera without replacing the engine. Explicit native alpha 30, beta 25, distance 300 and X domain [-1,2] remain exact at 390/1,100 px. A small physical linked-selection / supplied-interval smoke test also passes. These geometry checks and inspected screenshots are distinct from declaration or synthetic-ACK evidence.

The original maintained 200-replacement workload completes natively in **8.0142 s**, versus 11.0's 8.0433 s in a separate ordered replay. R construction/dispatch is 7.4317 s. Final values and the engine are unchanged. Native events can coalesce; no 200-distinct-paint, causal speedup, memory-plateau or five-second claim.

All 53 canonical Python package files match wheel/installed bytes. The R archive contains all 149 critical R/configuration/runtime files with no mismatches; its installed renderer matches Python after declared text EOL normalization. No schema, generator, theme registry, chart family, data engine or dependency was changed. Existing 33-family and 32-theme galleries remain intact.

Reproduce the installed three-family exports with an external evidence directory:

```text
python validation/visual-reliability-12/reproduce_3d.py /absolute/external/evidence
Rscript validation/visual-reliability-12/reproduce_3d.R /absolute/external/evidence
```

### Remaining boundaries

- Explicit native layouts/cameras can still clip at phone widths; they are not silently changed. Very long custom axis labels, arbitrary orientations and all scientific scenes are not generally qualified.
- A separate pre-existing generated-media issue remains: after phone -> desktop, the native display box can retain phone proportions (72/72/50 versus initial 48/48/120 in this fixture). It also appears in the preserved pre-change baseline. Supplied coordinates and axis domains remain exact. This bounded change corrects phone viewport clipping; it does not claim to close every 3D media-restoration case.
- Custom tooltip classes/CSS, explicitly unconfined placement or explicit transform animation remain caller-owned; defaults do not defeat native overrides. The default tooltip cases tested here have no settled horizontal overflow.
- Capture remains last acknowledged retained recipe/selection, not atomic camera/zoom/native edit capture. No broad accessibility, cross-platform or independent readiness certification.

The initial Python final build raced archive extraction and was retried only after extraction completed. The R archive's complete critical-file manifest was checked before use. First failed helper/fixture attempts and all original logs remain in external evidence; none were rewritten as successful receipts. Runtime scope is the shared tooltip presentation and existing R/Python generated phone viewport defaults only.
