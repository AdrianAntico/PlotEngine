# Supplied scenario/time navigation

Run `source(system.file("examples/scenario-evolution.R",package="VisualizationIntelligence"))` for the ordinary board, or `Rscript scenario-evolution.R NEW_DIRECTORY` for a portable offline display. Run `shiny::runApp(system.file("examples/scenario-evolution-app.R",package="VisualizationIntelligence"))` for the public R/Shiny commands.

Both views consume the same supplied scientific frames and stable identities. Scenarios have irregular times and unequal registries; Baseline time2 is explicitly empty. Playback stays inside the chosen scenario. No states are calculated or interpolated. The Shiny example demonstrates `vi_seek(p,time=.25,scenario="Stress")`, a later partial-key seek, exact-key refusal/recovery, and current-frame customization. Saved widgets restart from the authored initial state.

`browser-results.json` records focused builder observations: nine standalone browser checks, five Shiny/browser checks,51 installed evolution expectations and17 integrated surface expectations. The file is evidence of these scoped checks, not Product-Ready8+ or independent acceptance.
