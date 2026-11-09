> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied parameter ensembles

`vi_parallel()` adds a public parallel-coordinate view over supplied multivariate observations. The installed workflow pairs it with `vi_scatter()` and public cohort/parameter selectors. These are illustrative upstream candidates, not fitted or posterior estimates computed by VI.

Run against an installed package:

```r
Rscript <- file.path(R.home("bin"), "Rscript")
# Static saved board and semantic RDS readback:
system2(Rscript, c(shQuote(system.file("examples", "parameter-ensemble.R", package="PlotEngine")), "ensemble-output"))
# Interactive Shiny workflow (then visit localhost:28861):
system2(Rscript, shQuote(system.file("examples", "parameter-ensemble-app.R", package="PlotEngine")))
```

Contract: one supplied observation per row; selected numeric variables in axis order; optional typed ID and cohort; source metadata retained. `domains.csv` supplies fixed display ranges. Column-oriented native datasets project only mapped columns and share that snapshot through native cohort filters. There is no normalization, estimation, correlation, density calculation, or new graph/spec model.

Tested combined implementation: `5b81fa9ded8bf0a0f7a79395d0e48129611d4186`, isolated installed R 4.5.2 and ECharts 6.1.0 in Edge. Seven affected installed tests / 50 expectations pass. Ten actual Shiny/browser checks in `browser-results.json` pass: two initial cohorts, selected cohort, exact six supplied rows, drawn lines, same instances, fixed domains, paired coordinates, synchronized metadata and applied updates. `ensemble.png` is the actual selected-cohort output. Static HTML generation and semantic RDS readback also passed; this is not a separate browser-reopen claim.

Original diagnostics are retained locally: the first browser run exposed ignored unnamed native axis arrays, now corrected by array replacement with regression coverage; a later harness attempted chart lookup before mounting and was corrected to wait for mount. Neither is hidden as an initial pass.

## Representation limits

Native ECharts 6.1.0 retains a null coordinate in data but drops its polyline vertex and bridges adjacent axes even with `connectNulls=false`. `native-missing.R`, `native-missing.js`, and `native-missing.png` preserve the engine witness (the scripts contain the original local output paths). Therefore selected missing coordinates receive technical `PARALLEL_MISSING`, not an assertion of analytical invalidity. NaN is likewise unsupported; infinities are refused by transport. Use an appropriate incomplete-observation view rather than silently deleting rows.

This workflow uses explicit selectors, not cross-chart parallel-brush linking. Persistent selection across reordered row positions is not claimed. Large-ensemble performance is not qualified. Line slope across separate axes is not a scientific derivative. Native options and controls remain available.
