# Supplied diagnostic exploration

This complete linked workflow displays supplied residual/fitted, quantile-comparison, scale-location and influence coordinates. Each view retains its supplied order and shared observation identities; model changes can reorder observations or omit a diagnostic without relabeling another observation. Model B intentionally omits obs-03 from its influence table.

No coordinates are calculated by VI: not residuals, theoretical quantiles, scale transforms, leverage, influence, scores or significance/outlier flags. There is no inferred reference line or diagnostic threshold. Selection is inspection, not classification.

After installing the source, run `Rscript supplied-diagnostics.R NEW_EXPORT_DIRECTORY` or `Rscript supplied-diagnostics-app.R 29123`. Click a mark to select its observation across the linked views, then change the supplied model. The portable board uses the same public selection/rendering interfaces.

Tested source `48e8c08b258a5876753a8af0ee6d22dd7953f8ce`: 15 installed expectations, 13 live Shiny/browser checks and 5 portable readback checks passed. `browser-results.json` records values, identities and original nonpassing diagnostics. `model-b.png` is actual settled output. The charts share identity-only selection (`group` with `connect=FALSE`); positional tooltips remain local because row orders differ. Full human accessibility remains unqualified: native generated ARIA exposes technical identity keys.
