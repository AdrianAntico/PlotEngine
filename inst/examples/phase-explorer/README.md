> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Explore supplied phase-space states

Run the installed `examples/phase-explorer.R NEW_EXPORT_DIRECTORY` for a portable three-view player, or `examples/phase-explorer-app.R [PORT]` for the Shiny workflow. Both use the same public VI evolution lifecycle and ordinary chart builders; no additional player or data model is introduced.

![Actual selected simulated state](phase-simulated.png)

The fixtures are newly authored illustrative coordinates, not an estimated dynamical system. The vector field contains supplied endpoints. Observed A and simulated B have different irregular observation times. At each selected exact time, only supplied states are marked. Time 6 is an explicitly registered empty state. Full trajectories remain visible as context; their connecting lines are visual paths, not inferred intermediate observations. No numerical integration, transition estimation, forecasting or nearest-state replacement occurs.

The views share persistent path identities and preserve frame metadata. Fixed coordinate bounds permit comparison. Playback advances through the supplied registry at a uniform presentation cadence; it does not encode elapsed-time distances between irregular observations. Builders capture the supplied context once and return normal `vi_chart` objects.

Verification: 14 installed builder expectations, 18 actual Shiny/browser checks and 5 portable-player browser checks passed. Exact values, observed/simulated metadata, registered empty states, coordinated navigation and unchanged instances were checked against `reference.json`. `browser-results.json` records the exact executed source. No large-data throughput or continuous dynamical simulation is claimed.
