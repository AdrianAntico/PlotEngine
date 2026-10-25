# Supplied staged cohort flows

This complete supplied-state workflow uses the existing Sankey and ordinary bar APIs. A scenario selector replaces supplied flow records; a stage selector inspects independently supplied population counts. Stable node IDs distinguish repeated Continue/Exit labels across stages. Flow IDs and original order are retained in source metadata; no individual-level path correspondence is inferred from aggregate flows.

Widths encode supplied nonnegative counts. VI does not estimate transitions, normalize, balance, verify conservation or predict populations. Native Sankey supports directed acyclic graphs with positive supplied flow; this example is not a cyclic network, empty-flow or negative-flow renderer. The population panel uses separate supplied records rather than recalculating counts from link weights.

Run installed `staged-flows.R NEW_DIRECTORY` or `staged-flows-app.R 29145`. Verified on `095ee04a52fa906f2f890a07f9b1c72badb7ce68`: 15 installed expectations, 13 actual Shiny/browser checks and 5 portable readback checks. `browser-results.json` preserves exact-source outcomes and earlier limitations. `intervention.png` shows the unobscured chart; `edge-tooltip.png` shows exact supplied ribbon counts. The named authored description prevents native NaN node text in this example; it is not general accessibility qualification.

## Run the installed workflow

```r
library(VisualizationIntelligence)
rscript <- file.path(R.home("bin"), "Rscript")
# Portable saved board:
system2(rscript, c(shQuote(system.file("examples", "staged-flows.R",
  package="VisualizationIntelligence")), "staged-flows-output"))
# Standalone Shiny script; stop it with Ctrl+C in the launching terminal:
system2(rscript, c(shQuote(system.file("examples", "staged-flows-app.R",
  package="VisualizationIntelligence")), "29153"))
```

Open `http://127.0.0.1:29153/` for the app. Choose another free port if needed. The script starts its own Shiny app; do not wrap it in a second `shiny::runApp()` call. Static export writes into the chosen output directory. Shiny is a suggested dependency for the interactive example.
