# Supplied horizontal effect comparisons

`vi_forest(data, label, estimate, lower, upper, ...)` draws supplied estimates and horizontal interval endpoints, in supplied row order. The ordinary native chart uses the existing rendering, board, export and live-update lifecycle. It adds no statistical estimator or independent model.

Run installed `examples/supplied-forest.R NEW_EXPORT_DIRECTORY` for a two-scenario portable comparison, or `examples/supplied-forest-app.R [PORT]` for the live scenario selector.

![Actual supplied effects and exact tooltip](alternative.png)

The example uses literal illustrative upstream results. Two rows intentionally share a display label but have distinct typed identities. The reference scenario has one estimate without a supplied interval; it remains a point, never a zero-width interval. The selected scenario supplies all four intervals. The zero reference is explicitly requested by the example; the public adapter defaults to no reference. Interval kind, level, units and provenance remain supplied metadata.

26 focused installed assertions and 14 actual Shiny/browser checks plus 5 portable readback checks passed on the source in `browser-results.json`. These cover endpoint values, duplicate labels, drawn glyph counts, exact tooltip meaning, missing uncertainty, row identity, caller isolation, same-instance updates and saved scenarios. The original missing-label screenshot and typed-condition test diagnostic remain preserved locally.

Limits: finite endpoint pairs, or both endpoints missing. One-sided and infinite bounds need an honest open-ended renderer and explicitly refuse. No pooled result, weighting, significance colouring, transformation, ranking or confidence interval is computed. No automatic linked selection or persistent selection across row reordering is claimed.
