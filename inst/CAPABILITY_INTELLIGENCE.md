# Analytical intent to a real VI visualization

`vi_discover()` reads the existing authoritative 0.3.0 capability catalog. It returns compact declared matches, explicit input roles, public-constructor specifications, runnable workflows and limitations. No language model, column-name guessing, scientific estimation, extra registry or MCP server is involved.

```r
library(VisualizationIntelligence)
hits <- vi_discover("compare supplied effect intervals")
spec <- hits[[1]]$constructors[[1]]$minimal_spec
# Replace example column names explicitly if your table uses different names.
chart <- vi_spec_render(spec, data=list(supplied=effects), render=FALSE)
vi_render(chart)
modified <- vi_spec_modify(spec, args=list(title="Supplied treatment effects"))
vi_spec_render(modified, data=list(supplied=effects))
```

The catalog remains `catalog/visualization-capabilities-0.3.0.json`; its RDS is a checksum-bound derived cache. Existing capability IDs, historical evidence and statuses remain intact. `discovery` version 1.0.0 appends controlled intent phrases, typed role descriptions, dimensions/geometry, constructor-specific `visualizationintelligence.spec` version 1.0 templates, workflow paths, customization/composition/state routes and source-backed ecosystem mappings. Stable IDs with one executable constructor resolve through Codex's compiler; ambiguous IDs require the exact returned constructor. No executable R expression is stored in discovery templates.

## Runnable installed demonstrations

Run `Rscript <installed-package>/examples/intent-discovery.R NEW_OUTPUT_DIRECTORY`. It discovers and constructs supplied effect intervals, ternary compositions, surface maps and exact sections, vector geometry, forecast interval fans and contour boundaries, plus an ordinary shared-spec comparison board and supplied-state evolution. Output includes portable HTML bundles, JSON specifications and RDS readback inputs. [Source](examples/intent-discovery.R). [Actual browser evidence](examples/intent-discovery/README.md).

For actual upstream outputs, run `Rscript <installed-package>/examples/ecosystem-discovery.R NEW_OUTPUT_DIRECTORY` with ProbabilityEngine and MathematicalIntelligence installed explicitly. This evaluates their public functions upstream and passes their returned ordinates/trajectory unchanged into the same discovered VI specifications. It does not make either package a VI dependency. [Source](examples/ecosystem-discovery.R).

All 16 scientific sprint workflows are linked from discovery records, including example-only composed capabilities. [Complete runnable workflow index](FOUR_HOUR_PRODUCT_SPRINT.md). Historical transition and ensemble workflows remain distinct from new scientific adapters. A `WORKFLOW_ONLY` match directs to an existing workflow rather than pretending it is a standalone shared-spec constructor. `CATALOG_ONLY` records preserve the wider maintained inventory; they do not manufacture executable templates. Default discovery excludes roadmap/deferred records; `include_unavailable=TRUE` retains their explicit status.

## Ecosystem mapping evidence

Canonical ownership is read from AnalyticsEcosystemGuide `b9c23aa35102c4570a462c0ff6d57a1219f67c5f`, `ECOSYSTEM_ARCHITECTURE.md`. Exact package SHAs, public output paths, explicit field projections and limits are recorded on catalog entries:

- ProbabilityEngine `pe_pdf`: supplied evaluation coordinates and returned density ordinates ? distribution chart. Density is not atom mass.
- MathematicalIntelligence `mathi_ode`: `payload$times` and a selected `payload$y` column ? trajectory. Numerical solver output does not establish scientific state meaning.
- ForecastIntelligence `predict.fi_forecast_fit`: supplied date/group/target and prediction columns ? line; interval meaning remains supplied upstream.
- DecisionIntelligence `aq_opt_build_frontier`: `states$resource`, `outcome`, `state_id` ? paired view. Rendering is not an optimization decision or execution authorization.
- ScopingIntelligence node/edge accessors: stable IDs, statements, canonical directional relations/status/lifecycle ? explicit process projection. Automatic conversion is a future adapter opportunity, not implemented or inferred here.

The five current canonical mappings are source-inspected. The optional runtime example separately records installed package versions; installed packages without a verified RemoteSha receive no execution credit for a canonical SHA. Refusals and owner limitations must remain visible. No other package was modified.

## Boundaries

Matching is deterministic lexical retrieval over declared metadata, not exhaustive natural-language understanding. Minimal templates require explicit external supplied inputs and may require an existing prepared network/hierarchy/distribution envelope. Rendering compatibility, identity linking, native extensions, themes and evolution remain constructor-specific. An example or discoverability result does not establish broad Product-Ready 8+, accessibility, performance or scientific qualification. Existing arbitrary filled-ring/holes and opt-in 3D motion-readback limits remain unchanged.
