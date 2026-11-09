> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied parameter and decision rectangles

```r
source(system.file("examples", "rectangle-regions.R", package="PlotEngine"))
shiny::runApp(system.file("examples", "rectangle-regions-app.R", package="PlotEngine"))
```

`vi_rectangle_regions()` draws explicit axis-aligned rectangular regions and optional supplied parameter draws using native ECharts markArea/scatter. The example has two supplied scenarios, two supplied joint credible rectangles, and a separately supplied decision constraint. Scenario selection and optional decision-region removal use the existing ordinary chart update lifecycle.

The numeric bounds, typed region/draw identities, input order and upstream meaning/level metadata are preserved. Duplicate display labels do not merge identities. Tooltips expose exact supplied rectangle bounds. No marginal-to-joint inference, probability estimation, point-membership classification or coverage calculation occurs.

Focused installed tests: 20 passing assertions. Actual Edge/ECharts6.1.0 checks: 12 passed for exact draws, actual rectangle vertices, region removal, visible bounds tooltip, same-instance update, current source/scenario/identity/meaning metadata and saved reopening. Screenshots are actual browser output.

Limits: axis-aligned rectangles only, finite complete coordinates, one unique region identity per row. Ellipses, arbitrary polygon rings and holes are not claimed. Points and regions are separate supplied results; visual inclusion is not an inferred statistical coverage guarantee. The fixture is synthetic and not a scientific estimate.
