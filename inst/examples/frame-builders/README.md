> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Existing native charts in the supplied-state player

Run `source(system.file("examples/frame-builders.R",package="PlotEngine"))`, or `Rscript frame-builders.R NEW_DIRECTORY` to export it offline. The R function receives one existing selected frame and returns an ordinary native `vi_chart`. The same interface accepts existing scientific adapter calls; no new rendering or analytical data model is required.

The example includes an explicit empty state, nextafter/negative-zero values, native tooltip callback and actual same-instance playback. R/Shiny proxies accept the same function with supplied frames; `vi_bind_frames`, `vi_update_frame` and multi-output frame batches retain registered event handlers and current supplied metadata. Functions are evaluated in R, not transmitted to the browser. Keep their captured settings stable; rebind after changing them. Missing native metadata stays unknown.

Five actual offline/browser checks pass.28 focused installed builder expectations cover callback retention, multi-output messages, exact current native template, one builder evaluation per registered state and unknown-metadata handling;51 existing evolution expectations pass. The phase-space workflow adds a separate scientific end-to-end example using this seam.
