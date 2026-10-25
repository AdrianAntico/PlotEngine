# Supplied staged cohort flows

This complete supplied-state workflow uses the existing Sankey and ordinary bar APIs. A scenario selector replaces supplied flow records; a stage selector inspects independently supplied population counts. Stable node IDs distinguish repeated Continue/Exit labels across stages. Flow IDs and original order are retained in source metadata; no individual-level path correspondence is inferred from aggregate flows.

Widths encode supplied nonnegative counts. VI does not estimate transitions, normalize, balance, verify conservation or predict populations. Native Sankey supports directed acyclic graphs with positive supplied flow; this example is not a cyclic network, empty-flow or negative-flow renderer. The population panel uses separate supplied records rather than recalculating counts from link weights.

Run installed `staged-flows.R NEW_DIRECTORY` or `staged-flows-app.R 29145`. Execution receipt pending.
