# Supplied 3D transport snapshots

Three coordinated views use the existing vector, path and point adapters with the existing exact-state player. Literal inputs provide endpoint pairs, ordered path vertices and persistent particle identities at irregular times 0, 1.5, 4 and an explicit empty state at 7. Observed and supplied intervention scenarios stay distinct. Particle 202 disappears and 404 appears in the intervention snapshot; no absent coordinate is fabricated.

VI computes no velocities, derivatives, integration, trajectories or future states. Path segments and vector segments connect supplied coordinates visually. Endpoint dots identify the supplied vector ends; these are not inferred arrows. No generic 3D identity-selection claim. The player switches supplied records exactly; no nearest time or interpolated analytical state is added.

Run installed `transport-3d.R NEW_DIRECTORY` or `transport-3d-app.R 29143`. WebGL is required. This uses the pinned ECharts/GL renderer and does not claim hardware-independent performance, memory plateau or camera-state persistence. Verified on `2f2c08035954a4a55f2cecc6ed612ad20c0a73e9`: 22 installed expectations, 15 actual Shiny/browser checks and 5 portable readback checks. See `browser-results.json` and `intervention.png`. The record table follows acknowledged browser frame metadata, including native player navigation.
