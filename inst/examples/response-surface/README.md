# Supplied response-surface explorer

Four coordinated views show one supplied scenario: a Cartesian 3D mesh, a 2D value map and two exact grid cross-sections. The complete workflow reuses `vi_surface_3d()`, `vi_surface_views()` and `vi_update_many()`; it adds no estimator, renderer or data model.

The CSV contains two literal 4-by-4 result grids. Values are illustrative upstream-supplied elasticities, not derivatives computed by VI. Exact exposure/duration selectors choose grid nodes. Mesh faces and connecting lines are visual interpolation, not additional observations, uncertainty bounds, marginals or predictions. All four views retain supplied scenario/source metadata. Axes and color domains are explicitly shared across scenarios.

After installation, run `Rscript response-surface.R NEW_EXPORT_DIRECTORY` for a portable display or `Rscript response-surface-app.R 29115` for live coordinated scenario and cross-section selection. The 3D pane requires WebGL; the companion 2D panes expose the same supplied values without requiring interpretation of a perspective projection.

Execution receipt pending focused installed/browser checks.
