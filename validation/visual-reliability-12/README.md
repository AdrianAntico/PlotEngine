# PlotEngine 12.0: targeted visual reliability

## Native HTML tooltips

ECharts retains the last transformed HTML tooltip box after hiding it, and default animated movement can cross an old wider viewport during resize. The supplied installed R baseline at 390 px produced document scroll width 1,069 px.

The existing shared presentation pipeline now adds a scoped default native class: invisible tooltip boxes use display:none, and visible confined content is bounded and internally scrollable. Default native tooltip movement is immediate. No page overflow suppression, clipping, formatter replacement, data change, new renderer or paint acknowledgment was introduced. Explicit className, transitionDuration, position, appendTo, confine and extraCssText values retain precedence; richText mode is unchanged. Explicit custom tooltip classes/styles remain caller-owned.

Installed Python: 17 focused tests pass, including native callbacks, native-array/targeting preservation and exact caller overrides. Installed R: 10 focused tests / 1,013 assertions pass, no errors/failures. R runtime source is unchanged; the canonical renderer asset is shared with Python.

Actual Chrome: 16 Python cases across Nocturne/Studio/Editorial/Journal and 8 R cases across Nocturne/Journal; widths 1,100 -> 390 -> 768 -> 1,100. Hover/show, rich HTML links, hiding, resizing and saved/reopened compositions preserve engines and scientific bit patterns. Document scroll width never exceeds viewport width in the settled cases. A vertical scrollbar can make document scroll width smaller than innerWidth. Long rich HTML remains accessible through the tooltip's own scrolling. This is native completion/DOM evidence, not compositor or general accessibility certification.

[Machine-readable source-specific results](TOOLTIP.json). The initial browser assertion incorrectly required document scroll width to equal innerWidth; corrected to reject only actual overflow. The first R fixture had malformed quoted JavaScript; its original exports/logs remain external and the corrected fixture changes only quoting. Earlier stale-asset source-test failure and all raw attempts remain preserved.

3D investigation is tracked separately; tooltip success does not imply responsive GL qualification. No independent readiness score or certification.

Final installed shared-native live patch verification also toggles confine, applies exact caller class/position/transition settings, clears them and returns to automatic containment. Four additional hover/resize cases at 1,100/390/768/1,100 remain render_finished with the same engine and no document overflow. These final live-hook checks use the new Python wheel; the earlier R static/archive cases bind the preceding shared renderer (identical containment, before the added live hook). Final R asset installation is verified with the subsequent combined source.
