> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied scientific visualization examples

Two installed public capabilities: `vi_vector_field()` and `vi_contour_geometry()`.

Run `Rscript scientific-geometry.R OUTPUT_DIRECTORY` after installing this checkout. The script is installed at `system.file("examples", "scientific-geometry.R", package="PlotEngine")`. It reads only bundled CSV fixtures, creates native VI charts, renders/saves HTML and RDS, and verifies semantic RDS readback. Open flow.html and joint.html from the output directory; local HTML dependencies are saved beside them.

## Flow field and phase trajectories

![Rendered field and trajectories](flow.png)

Each arrow uses supplied x/y/xend/yend, in original order. The two overlaid supplied trajectories preserve irregular time values and distinguish observed from simulated states in legend and metadata. Joining points is visual interpolation only; VI does not solve a differential equation or generate states. Arrow tooltips show original endpoint coordinates. Display bounds are explicit in this example.

## Joint uncertainty with disconnected components

![Rendered joint contours](joint.png)

The owner-supplied labelled contour vertices contain a 90% outer component and two disconnected 50% components. VI neither computes these contours nor asserts their statistical validity. Typed path/level tuples preserve component separation and vertex order; closure is supplied by repeating the first vertex. This is not a fitted density surface, 3D mesh or filled polygon renderer.

## Fixture attribution and tests

All three CSVs are illustrative supplied exports, not empirical results or estimates computed by VI. Source and geometry metadata remain on vi_chart and arrive through the generic vi_render live/readback interface. The supplied fields and coordinates are unchanged.

`browser-results.json` records actual saved-HTML Edge/ECharts 6.1.0 results: native arrows, drawn paths, exact CSV coordinate comparisons, disconnected components, endpoint tooltip values, and current metadata. Both screenshots came from those installed examples. Focused package tests cover precision, order, caller isolation, empty data, path names, incomplete geometry refusal and native overrides. The original strict RDS identical() diagnostic failed on representation identity; the example now checks semantic all.equal(), with the original diagnostic retained locally. No expectation about supplied values was relaxed.

## Limits

Requires complete plain numeric coordinates; split discontinuities into supplied paths. Inf/NaN retain native transport refusal. Paths need at least two vertices. Vector IDs and source-row mappings are retained, but these adapters do not claim persistent selection across reordered data. Pixel aspect ratio is not automatically constrained; axis labels/scales are explicit. Native overrides are deliberate caller edits. Large-data throughput, filled regions, raster posterior surfaces and 3D geometry are not qualified by these examples.

## Straight-vector drawing correction

Source `0af22aef2b0a12e6d877f84f678d5b2ef7b5c18d` explicitly sets native `lineStyle.curveness=0`. The earlier ECharts 6.1.0 default was 0.2: endpoints and their tooltips were retained, but the connecting arrows bent. The earlier screenshots/receipts above are preserved and do not establish straight-vector geometry. `vector-straight-results.json` records four focused browser checks on the correction, including all twelve actual segment endpoints and absent curve control points, plus four installed endpoint/ownership expectations. No renderer or supplied coordinates were changed.
