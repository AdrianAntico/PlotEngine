# Supplied hierarchy with explicit companion intervals

Run installed `hierarchy-intervals.R output-directory` for a portable board, or `hierarchy-intervals-app.R 29155` for scenario/branch selection.

`points.csv` is a distinct upstream export of declared additive nonnegative point contributions, explicit parent values and stable node IDs. `intervals.csv` is a separate supplied uncertainty result with matching node IDs. The workflow never strips uncertainty from a prepared envelope: the existing family refusal stays intact. Point area does not encode uncertainty. The companion interval chart always remains present, including points with explicitly absent intervals. Duplicate Delivery labels preserve different IDs.

No estimates, summation, normalization, pooling, coverage inference, additivity calculation or consistency claims are added by this example. Existing hierarchy structural/native representation safeguards remain. Branch selectors use exact supplied labels; no click-to-link claim. The reference is synthetic, not a statistical model or production allocation recommendation. Authored chart description is a scoped text alternative, not full accessibility qualification.

Exact installed/rendered source: `022b273987541048a8bcfa205cfa053e7bf18368`. 19 installed expectations, 13 actual Shiny-browser checks and 5 portable readback checks passed. See `browser-results.json` and `alternative.png`. Earlier test-accessor and display diagnostics remain in the local sprint evidence; independent expected values were unchanged.

## Run the installed workflow

```r
library(VisualizationIntelligence)
rscript <- file.path(R.home("bin"), "Rscript")
# Portable saved board:
system2(rscript, c(shQuote(system.file("examples", "hierarchy-intervals.R",
  package="VisualizationIntelligence")), "hierarchy-intervals-output"))
# Standalone Shiny script; stop it with Ctrl+C in the launching terminal:
system2(rscript, c(shQuote(system.file("examples", "hierarchy-intervals-app.R",
  package="VisualizationIntelligence")), "29159"))
```

Open `http://127.0.0.1:29159/` for the app. Choose another free port if needed. The script starts its own Shiny app; do not wrap it in a second `shiny::runApp()` call. Static export writes into the chosen output directory. Shiny is a suggested dependency for the interactive example.
