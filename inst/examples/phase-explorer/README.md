# Supplied phase-space explorer (integration in progress)

Run the installed `examples/phase-explorer.R` for a static three-view board. The companion workflow defines ordinary chart builders for the shared VI player; dynamic integration is pending its public builder support.

The fixtures are newly authored illustrative coordinates, not an estimated dynamical system. The vector field contains supplied endpoints. Observed A and simulated B have different irregular observation times. At each selected exact time, only supplied states are marked. Time 6 is an explicitly registered empty state. Full trajectories remain visible as context; their connecting lines are visual paths, not inferred intermediate observations. No numerical integration, transition estimation, forecasting or nearest-state replacement occurs.

The views share persistent path identities and preserve frame metadata. Fixed coordinate bounds permit visual comparison. Native scientific charts remain ordinary `vi_chart` objects with the existing lifecycle. This example introduces no public model, player or renderer.

Verification so far: 14 installed builder expectations passed. Static HTML generation succeeded. Browser `file:` navigation was blocked; actual browser rendering and shared-player navigation have not yet been verified for this example. Do not transfer earlier scientific-adapter browser results to this unfinished workflow.
