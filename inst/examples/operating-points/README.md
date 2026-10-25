# Explore supplied model operating points

A complete workflow over the existing frame builders, shared player, ordinary native charts and export/live-update lifecycle. It adds no plotting grammar, statistical estimator or public alias.

Run installed `examples/operating-points.R NEW_EXPORT_DIRECTORY` for the portable coordinated views, or `examples/operating-points-app.R [PORT]` for the Shiny example. Select a model scenario and one of its exact supplied thresholds. The ROC point, precision/recall point and four confusion-count cells update together while retaining their chart instances.

![Actual supplied model and threshold selection](model-b.png)

Every rate, precision/recall ordinate, threshold and count comes from `states.csv`. Decimal ordinates are supplied rounded values, not inferred fractions. VI computes no rates, totals, AUC, preferred threshold, model ranking or future outcomes. Dashed context lines are visual guides, not additional threshold states. These illustrative supplied results are explicitly marked simulated; they establish no deployment-generalization claim.

The example preserves separate model-scenario and result-entity identities, supplied threshold order, unit references, source and selected-state metadata. Native cell labels and tooltips identify actual versus predicted classes explicitly.

13 installed expectations, 16 actual Shiny/browser checks and 5 portable-player checks passed on the source recorded in `browser-results.json`. `REFERENCE.md` states independent literal reference values. Original fixture-role/units admission diagnostics and initial label-layout observations remain preserved locally. No broad prior acceptance or large-scale performance credit is transferred to this example.
