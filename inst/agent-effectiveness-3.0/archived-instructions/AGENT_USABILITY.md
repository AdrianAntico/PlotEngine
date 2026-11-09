# Archived instructions. Not current. Current discovery is Discover().

# Agent usability 2.0

Discover from declared intent, supplied roles and representation, then use the existing shared specification. No column-name inference, scientific estimation, second registry or compiler is involved.

```r
library(PlotEngine)
d <- data.table::data.table(term=c("A","B"), effect=c(.8,1.3), lower=c(.6,1.1), upper=c(1,1.6))
card <- vi_discover("compare supplied effect intervals", limit=1,
  roles=c("label","estimate","lower","upper"), input_kind="table",
  interactions="multi_view", executable=TRUE, compact=TRUE)[[1]]
spec <- card$constructors[[1]]$minimal_spec
spec$data <- "effects"
vi_spec_render(spec, data=list(effects=d))
changed <- vi_spec_modify(spec, style=list(mode="dark", style="scientific", colors="#38bdf8"))
vi_spec_inspect(changed)
vi_spec_render(changed, data=list(effects=d))
```

`roles` declares available constructor roles, not column names. `input_kind` distinguishes ordinary tables from prepared distributions, networks, hierarchies and processes. Interaction filters use declared `tooltip`, `multi_view`, `supplied_frames` and `identity_selection` coverage. Unknown interaction/input-kind names refuse explicitly; incompatible requirements return no result. Related capabilities are curated complementary suggestions, not inferred relationships. Compact cards retain required inputs/arguments, exact shared templates and limitations. Default full descriptions remain available.

## Runnable advanced workflow

Run `Rscript` on the installed `examples/agent-usability.R` with a new output directory, using the library containing this package. Locate it with:

```r
system.file("examples", "agent-usability.R", package="PlotEngine", mustWork=TRUE)
```

The script writes four portable exports, specifications, inspection results, byte measurements and an RDS readback fixture:

- Supplied effect intervals, then changed estimate mapping and dark semantic styling.
- Supplied posterior boundaries and draws, preserving explicit level meaning (not inferred probability coverage).
- A board of supplied vectors, positions and energy with exact irregular scenario/time navigation. Physical selection links the two ordinary point views by supplied identity; absent entities retain latent selection. The vector view does not claim selection support.

[Workflow source](examples/agent-usability/workflow.R) uses only `data.table` fixtures and existing `vi_discover`, `vi_spec_modify`, `vi_spec`, `vi_spec_inspect` and `vi_spec_render`. No inferred intermediate states. [Evidence and screenshots](examples/agent-usability/README.md).

## Measurement boundaries

Three prospective examples compare UTF-8 JSON bytes for the identical filtered result set, full versus compact, with no whitespace, auto-unboxing and digits=17. Token counts are unmeasured. The basic example needs one discovery and one render call; a style modification needs one modify and one render call. These are explicit recipe calls, not a claim that internal calls or human cognitive effort decreased. Complex composition uses more calls and is shown in full rather than hidden behind another agent framework.

Compatibility is declared coverage, not analytical validation. Not all catalog records have executable templates. The existing 23 templates remain compatible. Current demonstrations do not qualify broad concurrency, sustained memory, GPU behavior or accessibility; earlier source-bound results remain separate.
