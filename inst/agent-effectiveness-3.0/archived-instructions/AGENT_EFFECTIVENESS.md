# Archived instructions. Not current. Current discovery is Discover().

# Agent effectiveness 3.0

Start with `vi_discover()` for a short structured guide, then ask for an explicit supplied analytical intent with `compact=TRUE, executable=TRUE`. No column-name guessing or scientific estimation occurs.

```r
library(PlotEngine)
vi_discover()
card <- vi_discover("compare actual planned amounts", compact=TRUE,
  executable=TRUE, input_kind="table", limit=1)[[1]]
route <- card$constructors[[1]]
route$argument_names
spec <- route$minimal_spec
spec$data <- "quarters"
spec$mapping <- list(x="quarter",y="actual")
d <- data.table::data.table(quarter=c("Q1","Q2"),actual=c(42,53),planned=c(45,50))
chart <- vi_spec_render(spec,list(quarters=d),render=FALSE)
changed <- vi_spec_patch(spec,args=list(title="Supplied quarterly amounts"))
vi_spec_render(changed,list(quarters=d))
```

`argument_names` comes from the installed public function signature. It is not another maintained API registry. Column roles go in `mapping`; named settings go in `args`; `layers`, `native`, `interactions`, `frames` and composition `children` are shared-spec fields. `vi_spec_patch` merges named objects; `vi_spec_modify` replaces complete fields, including explicit removal with `list()`.

For `supplied state vectors and positions`, the compact card includes exact frame/scenario binding and `vi_frame_index` guidance. Only supplied tuples are selected; no nearest-state or interpolation inference occurs. Interaction guidance appears only for declared supported interactions.

For `ranking package returns`, the card names `vi_experience_tables`, its required point/best/expected/pairs/copula returns, output references and limits. The inputs remain supplied returns; VI does not construct independence intervals or new rankings.

The implementation is informed by three fresh minimal-context agent attempts on baseline `10b762b6fd49fd21b33473746c7f237ba3e15687`. Original scripts, errors, trace counts and independently checked renders are retained separately. Fresh successor attempts use the same frozen tasks. This is a small development sample, not a general agent-effectiveness study. Smaller JSON alone is not evidence of reduced effort; hidden model tokens and cognitive effort are not measured.


## Actual fresh-agent comparison

The task packet was frozen before implementation (SHA-256 `177875d2855971fa3e0f8c566155359299ae31a4edf0943a1895a11a6ec2865f`). Three fresh agents ran baseline `10b762b6fd49fd21b33473746c7f237ba3e15687`; three different fresh agents received identical packets on exact archive `dab3e220b05548fc9047ea38b680a366ed60ea43`. None received the prior solutions or parent history. Fixtures are newly authored supplied values, not owner estimator execution.

| Task | R executions, baseline → follow-up | Discovery calls | First construction | First modification |
|---|---:|---:|---|---|
| Ordinary composition/design/layers | 10 → 6 | 12 → 5 | failed → passed | failed → passed |
| Scientific scenario/vector/position | 8 → 5 | 7 → 3 | passed → failed, recovered | passed → passed |
| Ranking return experience | 5 → 4 | 5 → 4 | passed → passed | passed → passed |

These are recorded executions and discovery calls, not a randomized efficacy estimate. Other traced public entries include compiler recursion and must not be called independent agent tool calls. Captured stdout bytes were 286,356 → 210,056; ordinary stdout increased. This is neither total context nor tokens. Hidden tokens and cognitive effort were not measured.

First-construction success remained 2/3. All tasks eventually constructed and modified their specifications without replacing supplied inputs. Baseline R success concealed two actual color failures: scatter kept blue and vector design overrode an explicit color. Codex corrected these; replaying the unchanged baseline spec on `dab3e220` produced both requested colors with original coordinates. Follow-up browser verification passed 17 bounded checks over seven exports, including exact values, layer add/remove, physical identity selection, exact irregular scenario/time navigation, latent missing identity, stable chart instances during navigation, and both requested colors. This does not establish live same-instance style editing by the agents: their style edits produced new portable snapshots.

Adverse attempts remain visible in [the evidence directory](agent-effectiveness-3.0/). Scientific follow-up first passed `state_kind="simulated"` as a column name; it recovered using `metadata=list(state_kind="simulated")`. Ordinary follow-up confused discovery roles with high-level argument names. The subsequent guidance correction explicitly accepts declared `XVar`/`YVar` filter aliases for ordinary x/y routes while preserving returned spec mappings; it clarifies constant frame metadata. That correction has focused tests, not a further fresh-agent efficacy claim. A test initially overexpected aliases on unrelated ecosystem routes; its corrected scope is documented in the evidence.

## Run the demonstrated workflows

After installing VI, run each command in a fresh R session. Use a new output directory each time:

```r
script <- system.file("examples/agent-effectiveness/ordinary.R", package="PlotEngine", mustWork=TRUE)
system2(file.path(R.home("bin"), "Rscript"), c(shQuote(script), shQuote("ordinary-output")))
# Substitute scientific.R or ecosystem.R for the other workflows.
```

The scripts use `data.table`, registered designs, shared specs and public modification/export APIs. Each writes initial/final HTML with local assets and JSON/RDS specs. The ordinary script also exports the temporary planned layer; the scientific script preserves absent-state refusal and exact recovery; the ecosystem script uses supplied contract-shaped returns without calculating uncertainty. Scripts are adapted from successful agent programs only to replace task-local bootstrap paths with installed resources and a caller-selected output directory.

- [Ordinary runnable script](examples/agent-effectiveness/ordinary.R) · [actual render](agent-effectiveness-3.0/renders/followup-ordinary_final.png)
- [Scientific runnable script](examples/agent-effectiveness/scientific.R) · [actual render](agent-effectiveness-3.0/renders/followup-scientific_final.png)
- [Ranking runnable script](examples/agent-effectiveness/ecosystem.R) · [actual render](agent-effectiveness-3.0/renders/followup-ecosystem_final.png)
- [Unchanged baseline color replay](agent-effectiveness-3.0/renders/color-replay-dab3e220.png)

Limitations: ranking explanatory subtitles wrap into the plot top at the tested panel width; no blanket typography/accessibility claim. Vector glyph identity selection is not advertised or claimed. Automatic fitting, absent states and unsupplied independence intervals remain unsupported rather than invented. Three development tasks do not establish general agent superiority or Product-Ready 8+ acceptance.

Focused final discovery checks: 429 expectations passed. Clean archive installation `347b715b00911452be29c929bf8effba7c586d5d` ran all three installed examples successfully and verified every evidence-manifest file. Later receipt/documentation commits do not change the tested runtime or transfer fresh-agent execution credit.


## Integrated live-restyling closure

The final agent workflow source is an ancestor of the subsequent owner integration. Independent closure did not rerun fresh agents or unrelated scientific controls:

- Exact `5fa755fb3828876fd7fa1bee238238620f4e68ce`: five predeclared live-state checks passed (scene supplied identities, font/formatter, exact Stress9 values and instances, repeated-restyle state retention, invalid-style recovery).
- Exact `2358fcdfa7d0e8c1daf9b365a2b283fcc044d56f`: those checks plus first-restyle finished contrast passed, but a second restyle after navigation painted dark axis text on a dark background. [Original failed visual witness](agent-effectiveness-3.0/integration-2358fcd/actual-render.png) and actual paint values are preserved.
- Exact `9bf27d894e7bf07c9409b064b3a65b46e3fc8576`: the narrowed Restyle → Stress9 → Restyle case passes all six assertions, including both finished tick paints, axis-name colors, Georgia/formatter, supplied8/9/10, and existing instances/typed scene keys. [Corrected actual render](agent-effectiveness-3.0/integration-9bf27d8/actual-render.png) · [source and assertions](agent-effectiveness-3.0/integration-9bf27d8/RESULTS.json).

Use the maintained public [live Shiny witness](examples/product-experience-3-live-app.R):

```r
shiny::runApp(system.file("examples/product-experience-3-live-app.R",
  package="PlotEngine", mustWork=TRUE))
```

`vi_ready(proxy)` acknowledges current model/collection application; it is not a universal completed-paint guarantee. Requiring `render_finished` for every initial/no-op/linked operation timed out in the harness; those diagnostics remain preserved. Relevant contrast assertions wait for actual bar finished paint and inspect ZRender text fills. Original17 checks and six-agent outcomes remain tied to their own sources, not inherited by these successors.

The2/3 first-construction rate was unchanged, but the failing task changed: ordinary API arguments at baseline, scientific state-kind column/constant confusion on the successor. Discovery now explicitly states that `state_kind` names an existing column and constant supplied meaning belongs in `metadata`; focused tests cover this guidance. No further agent trial was run to improve the score.

Remaining layout limitation: the vertical axis name overlaps long unit tick labels at the tested narrow panel width. Correct contrast and retained semantics do not establish blanket layout/accessibility or Product-Ready8+ qualification. Full owner package-check receipts are separate from this independent narrowed replay.
