> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Explore supplied transition systems

This is a new coordinated end-user workflow over existing VI heatmap, graph, line, board and live-update primitives. It is not a new rendering engine, transition estimator or graph model.

## Run with an installed package

- Static: `Rscript transition-system.R OUTPUT_DIRECTORY`.
- Interactive: `Rscript transition-system-app.R 28841`, then visit `http://127.0.0.1:28841`.

Both scripts are installed under `system.file("examples", package="PlotEngine")`; they read bundled CSVs through system.file and use only public VI APIs. Shiny is required for the interactive example. No source() or Workstation changes are needed.

`vi_transition_views(states, transitions, holding, populations, focus=...)` returns a named list of ordinary vi_chart values. Compose with vi_board or replace coordinated live outputs with vi_update_many. Existing vi_customize can customize individual returned views.

## What the workflow adds

![Supplied transition-system scenario inspection](intervention.png)

One typed state focus and one supplied scenario selection update four views together: the matrix, directed network, holding-time curve and population trajectory. The example preserves each live chart instance. Matrix and network retain context while curves show the selected state's supplied observations. State identity is registry-based, so identical display labels do not collapse distinct states.

Transitions use fixed documented from/to/value fields. Matrix columns are targets and rows are sources. Seven supplied matrix records remain seven; absent pairs are not manufactured zeros. An explicit zero remains visible and is retained in the network data. Diagonal transitions remain in the matrix; the network declares that it omits self-transitions and records their original rows. Graph edge width is fixed, not a probability scale. Curve points retain input order and irregular time coordinates.

The Completed state intentionally has no supplied holding records. Selecting it clears that view with a visible message rather than fabricating a zero distribution. Population trajectories still show the supplied Completed observations. The baseline and intervention fixtures are illustrative upstream simulation exports, not empirical estimates or simulations computed by VI.

## Actual execution

Focused installed tests: 2 tests / 22 expectations passed. Actual public Shiny controls passed 12 browser checks: sparse/zero/diagonal handling, graph zero preservation and declared self-transition scope, instance reuse, synchronized metadata, exact holding/population values, empty holding behavior and no page exceptions. `browser-results.json` retains the actual readback. The saved static board was reopened independently in the browser with all four rendered views and current metadata (`static-results.json`). Semantic RDS readback passed.

The screenshots/readback use the combined candidate based on Grok's 4396f69 theme/gallery main update. Earlier pre-theme outputs remain local and are not substituted for these screenshots.

## Scope and limits

VI does not normalize row sums, infer probabilities, fit holding-time distributions, generate future populations or evaluate scenario validity. Typed state keys are checked only for unambiguous representation; duplicate matrix pairs refuse because no aggregation rule is inferred. Numerical values remain supplied. Character/integer identities and duplicate display labels are covered by focused tests; this example is not broad qualification of exotic key classes or extreme rendering domains. Only explicit UI focus/scenario coordination is claimed, not general native-graph cross-selection. No large-data throughput or automatic mathematical model extraction claim is made.
