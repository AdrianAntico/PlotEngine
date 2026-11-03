# Theme integrity closure 3.0

Base: `19a4be48cacc24a64887440ea1902e5f63d46119`, tree `7792eb0b4a3c43f441ae14d441c191138318c7e6`. The enclosing commit binds this source and evidence. No constructor, renderer, scientific admission, Group/Display architecture, theme catalog, or product gallery changes.

## Implemented

The exact [Issue 1 handoff](https://github.com/AdrianAntico/VisualizationIntelligence/issues/1#issuecomment-6588182949) reproduced on installed baseline: Surface3D with zlim(-1,3) and `{value} m`, followed by dark design and customization, emitted a mixed named/unnamed zAxis3D container and refused subsequent customization. The theme readability pass now paints each actual axis, retains object/array shape, preserves all components, and applies authored typography per component. No schema or validation bypass.

The Calendar gap report concerns the retained Cartesian Date-axis formatter, not the native Calendar heatmap. Its two-line day/year formatter reserves nameGap=60. Both generic and registered theme paint now preserve that family spacing. Explicit native nameGap still wins. Installed R and Python agree at 60 for Nocturne, Studio and Editorial. Dates and values are unchanged.

## Spatial defaults decision

R's low-level `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d` explicitly call `.vi_spatial_present`, whose NULL design maps to Studio. Its existing spatial-presentation tests distinguish that default from explicit Nocturne. This is a source-established low-level compatibility choice. Public Surface3D and Python's public 3D constructors default to Nocturne. We preserve this distinction and explicit Studio/Editorial/legacy choices rather than silently reinterpreting old archives or editing constructors. R callers can request `design='nocturne'` through the existing interface. Unifying low-level defaults would require a coordinated compatibility decision at that constructor/helper boundary.

## Installed acceptance

Run `fixtures.R <isolated-R-library> <new-output-directory>` and `fixtures.py <new-output-directory>` with the installed Python library on PYTHONPATH. They exercise identical four-row coordinates, Surface3D/Points/Path/Vectors, all three selected themes, customization in between theme applications, exact series data, supplied bounds, save/reopen and portable export. R also exports an asymmetric spatial Display. Every fixture passed. The R native override probe preserves axis color, 23px ticks and 25px names across all three themes.

`browser.js` captured 60 installed views (five families, three themes, two languages, 1200/390px), with no page errors. This is bounded browser coverage, not exhaustive pixel inspection or a quality score. Pixel inspection concentrated on surface, points and Date charts in light/dark/editorial styles. Final-source R re-exports were exercised at 768px and 390px by `controls.js`; the final source change only handles absent typography subobjects. Actual camera drag and the accessible native reset returned alpha/beta to their authored values with unchanged series and the same instance. Native Date zoom/restore and PNG export passed in both hosts. The reopened R two-panel Display mounted two charts without horizontal page overflow at 390px. Theme switches in these fixtures are host-level rebuilds; no same-instance theme-switch claim is made.

New R integrity checks: 55 expectations. Existing secondary-axis, dense Parallel, scientific-label, theme-transition and native-override checks: 716 expectations passed. Python native-theme persistence and transitions: 13 tests passed. The spatial-presentation suite has two pre-existing R expectation failures, reproduced identically on baseline and candidate (old Studio point color and old assumption that Surface3D default differs from Nocturne). Two analogous Python default-theme expectations also fail; no Python production source changed. Initial Python temporary-directory errors were resolved by a task-local pytest basetemp. No all-suite-green claim.

## Historical responsive witness and benchmark

The exact [Issue 13 comment](https://github.com/AdrianAntico/VisualizationIntelligence/issues/13#issuecomment-6560960000) and its immutable [recheck evidence](https://github.com/AdrianAntico/AnalyticsEcosystemGuide/tree/11825c355817a73592008312ff4d0f76dcd2d85e/product-readiness/ecosystem-readiness-tracker-1.0/evidence/grok-bot-vi-competitive-red-team-1.0-recheck-130d3d3) were retrieved. The published tree contains result ledgers and readbacks, but no T3 executable harness or data; its report says the harness was copied from an earlier local run. Exact T3 reproduction remains unverified pending that fixture. Current Date-chart source/currentness captions and toolbox are visibly separate at 390px, but this is not substituted for the historical witness.

AutoPlots main was reverified at `fd94ec27898eaadb01b1351044cb1fab1591bae3`, unchanged from the preceding source-grounded comparison. Maintained sources: [PlotFunctions_NEW.R](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/PlotFunctions_NEW.R), [theme_helpers.R](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/theme_helpers.R), [revised_echarts4r_functions.R](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/revised_echarts4r_functions.R). Prior identical-observation ten-dimension Parallel evidence remains in `tools/visual_acceptance_v2`. It showed crowded AutoPlots mobile dimension labels versus VI's vertical mobile presentation. That comparison is carried evidence, not rerun or a claim of universal superiority. This closure does not alter accepted Parallel styles.

## Genuine remaining limits

- Exact historical T3 fixture/data are absent from its published evidence. Owner: originating acceptance harness/Grok; provide the original source to rerun it faithfully.
- The supplied four-row Surface3D witness with zlim(-1,3) exposes initial-camera clipping at desktop and a hidden depth axis at phone width in both hosts. Camera rotation/reset work, and domains/formatters remain present. This intersects the existing native spatial-plate fitting/camera policy; no geometry or runtime workaround was introduced. Owner: coordinated Dots presentation/Codex spatial fitting interface. Actual unfavorable screenshots are retained.
- This bounded closure does not certify every theme/family, live theme-state retention, selection/brush protocols, or previously reported ungrouped-R Parallel segment completeness. Codex owns that missing-segment functionality; no dimensions or observations were suppressed.
- Grok owns any source-bound product screenshot regeneration. This file is a handoff, not evidence of an external message having been sent.

Evidence JSON distinguishes native interaction outcomes and viewports; test logs preserve failures. The separate self-contained Library report embeds original screenshot bytes without retouching.
