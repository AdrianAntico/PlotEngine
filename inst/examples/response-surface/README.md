> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied response-surface explorer

Four coordinated views show one supplied scenario: a Cartesian 3D mesh, a 2D value map and two exact grid cross-sections. The complete workflow reuses `vi_surface_3d()`, `vi_surface_views()` and `vi_update_many()`; it adds no estimator, renderer or data model.

The CSV contains two literal 4-by-4 result grids. Values are illustrative upstream-supplied elasticities, not derivatives computed by VI. Exact exposure/duration selectors choose grid nodes. Mesh faces and connecting lines are visual interpolation, not additional observations, uncertainty bounds, marginals or predictions. All four views retain supplied scenario/source metadata. Axes and color domains are explicitly shared across scenarios.

After installation, run `Rscript response-surface.R NEW_EXPORT_DIRECTORY` for a portable display or `Rscript response-surface-app.R 29115` for live coordinated scenario and cross-section selection. The 3D pane requires WebGL; the companion 2D panes expose the same supplied values without requiring interpretation of a perspective projection.

Executed source `7668d2444dc55379fca2ec8734407e43ed3460e1`: 10 installed expectations, 13 live Shiny/browser checks and 5 portable readback checks passed. `browser-results.json` preserves exact values, source identity and limits; `intervention.png` shows actual rendered output. The initial compact camera clipping and rounded native color endpoint were corrected through explicit example settings; initial diagnostics remain locally preserved. The exact tooltip check is for the 2D map, not an unverified GL item tooltip. No broad WebGL compatibility, performance or accessibility claim is made.
