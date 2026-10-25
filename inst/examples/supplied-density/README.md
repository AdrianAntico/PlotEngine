# Supplied density profiles across scenarios

The installed example compares a supplied prior profile and two supplied model-result profiles across two scenarios. It uses the public partition-first `vi_facet()` builder and ordinary `vi_area()` charts. The static export contains six panels; the Shiny example updates three existing charts together when the supplied scenario changes.

Every ordinate is a literal fixture value. VI does not fit, normalize, compute a posterior, rank models or integrate areas. Lines between supplied coordinates are visual connections only. Zero ordinates remain zero. Shared x limits [-3, 3] and y limits [0, 0.45] make panel comparisons explicit.

Run after installing the matching checkout:

```r
source(system.file("examples", "supplied-density", "workflow.R", package="VisualizationIntelligence"))
density_board(NULL)                 # all six scenario/profile panels
density_board("alternative")      # three profiles in one supplied scenario
```

```text
Rscript supplied-density.R NEW_EXPORT_DIRECTORY
Rscript supplied-density-app.R 29109
```

The scenario selector chooses a supplied table partition. Its output charts retain typed facet identities, exact source-row witnesses and supplied metadata, and use the existing `vi_update_many()` lifecycle. This example adds a complete comparison workflow; it is not a new density estimator or rendering primitive.

Executed source `e0aeeae26640dac527bf41ce02f677b250aacfee`: 20 installed expectations, 14 live Shiny/browser checks and 6 portable readback checks passed. `browser-results.json` records exact values and source attribution. `alternative.png` is the settled live scenario view; `six-panels.png` is the portable comparison. The first screenshot caught native entrance animation; settled rendering was checked before publication. Live source-row indexes refer to the selected scenario input, while the six-panel export retains full fixture row indexes. No broad performance or human usability claim is made.
