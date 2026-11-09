> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied density profiles across scenarios

The installed example compares a supplied prior profile and two supplied model-result profiles across two scenarios. `density_board()` partitions the supplied table with `vi_partition_series()` and composes ordinary `vi_area()` charts with `Display()`. Each panel is its own chart.

Every ordinate is a literal fixture value. VI does not fit, normalize, compute a posterior, rank models or integrate areas. Lines between supplied coordinates are visual connections only. Zero ordinates remain zero. The example sets the same explicit x limits [-3, 3] and y limits [0, 0.45] on every panel.

Run after installing the matching checkout:

```r
source(system.file("examples", "supplied-density", "workflow.R", package="PlotEngine"))
density_board(NULL)                 # all six scenario/profile panels
density_board("alternative")      # three profiles in one supplied scenario
```

```text
Rscript supplied-density.R NEW_EXPORT_DIRECTORY
Rscript supplied-density-app.R 29109
```

`density_board(NULL)` returns six independent charts. `density_board("alternative")` returns the three profiles in that supplied scenario. Partition metadata keeps the source-row indexes and the supplied scenario. This example is not a density estimator.

Executed source `e0aeeae26640dac527bf41ce02f677b250aacfee`: 20 installed expectations, 14 live Shiny/browser checks and 6 portable readback checks passed. `browser-results.json` records exact values and source attribution. `alternative.png` is the settled live scenario view; `six-panels.png` is the portable comparison. The first screenshot caught native entrance animation; settled rendering was checked before publication. Live source-row indexes refer to the selected scenario input, while the six-panel export retains full fixture row indexes. No broad performance or human usability claim is made.
