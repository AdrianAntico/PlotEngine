> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied analytical fields and exact cross-sections

`vi_surface_views()` displays supplied joint-density, probability, elasticity or other scalar grid values with two exact selected cross-sections. This is a coordinated workflow over existing heatmap/line primitives, not a new rendering engine. The included synthetic density and intervention-elasticity results are supplied CSV values; VI does not fit, normalize, differentiate, marginalize or infer values.

After installing PlotEngine:

```r
system2(file.path(R.home("bin"), "Rscript"), c(shQuote(system.file("examples", "surface-views.R", package="PlotEngine")), "surface-output"))
# Interactive selectors (requires suggested package shiny):
system2(file.path(R.home("bin"), "Rscript"), shQuote(system.file("examples", "surface-views-app.R", package="PlotEngine")))
```

The app switches supplied result and exact grid row/column through the existing public coordinated update bridge. Saved HTML and RDS are produced by the static example. `density.png` and `elasticity.png` are actual installed Shiny/Edge renderings from the source recorded in `browser-results.json`.

Explicit zero remains a value. Missing and absent cells are distinct in metadata; both break cross-section connections. Supplied row order and units/provenance remain. Native heatmap cells require regular ordered numeric centers; irregular cell widths/filled meshes are outside this adapter. Cross-sections are not conditional densities or marginals. Use a separately supplied result for those meanings.
