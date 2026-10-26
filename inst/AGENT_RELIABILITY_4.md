# Agent Reliability 4.0

This increment improves the existing catalog and shared specification workflow. It adds no compiler, renderer, registry or analytical estimator.

## Discover, bind, render and modify

```r
library(VisualizationIntelligence)
library(data.table)
root <- system.file("ar4", package="VisualizationIntelligence", mustWork=TRUE)
tables <- readRDS(file.path(root,"inputs","network.rds"))
hits <- vi_discover("returned network diffusion summaries", compact=TRUE,
                   executable=TRUE, data_refs=names(tables))
card <- Filter(function(x) x$id=="experience.network", hits)[[1]]
route <- card$constructors[[1]]
route$bindings       # Dataset names, exact column mappings and declared kinds.
card$field_contract  # Literal settings versus columns and external references.
spec <- route$minimal_spec
vi_spec_validate(spec, data=tables)
view <- vi_spec_render(spec, data=tables, render=FALSE)
children <- spec$children
children[[1]] <- vi_spec_patch(children[[1]],
  args=list(title="Returned numeric state counts"))
modified <- vi_spec_modify(spec, children=rev(children))
vi_spec_render(modified, data=tables)
```

Run the installed portable demonstration with a new output directory:

```r
example <- system.file("examples","agent-reliability.R",
                       package="VisualizationIntelligence",mustWork=TRUE)
system2(file.path(R.home("bin"),"Rscript"),
        c(shQuote(example),shQuote("network-review")))
```

It registers a semantic design, constructs and modifies the same board, checks supplied-column equality, and exports initial/modified HTML, the portable specification, designs and inspection results. The shipped snapshots are actual previously executed public package outputs, not fresh package calls on the reader's machine. Their manifests identify versions, public calls, supplied versus computed fields and limits.

`data_refs` filters only exact external names already available to the caller. It does not inspect tables, rename columns, infer meanings or validate scientific results. Full and compact cards both carry the same binding requirements. For a changed specification, use the existing `vi_spec_validate()` and `vi_spec_inspect()` interfaces.

Important distinctions:

- `data` is a dataset name; `mapping` values are column names. `args$title` is literal text. An exact `list(data_ref="name")` inside arguments refers to an external object.
- Numeric ordinates cannot represent categorical node states without a separately supplied numeric representation. The network example uses returned numeric counts, not invented state codes.
- `design` is a registered name with `designs=registry`. It is not the design object itself.
- `frames$time`, `keys` and `scenario` are column references. Selecting a supplied time is a separate operation; absent times do not imply interpolation. In `vi_prepare_frames`, a constant supplied state meaning belongs in metadata, while `state_kind` names a column.
- `vi_spec_modify` replaces complete child/layer lists; `vi_spec_patch` merges named fields. A board's title belongs on its child charts or exported page, not an unsupported board argument.
- FinancialIntelligence 0.4.4 omits `mc$summary$se`. VI now preserves missingness as `NA` and `se_status="not_supplied"`; it does not estimate a standard error from payoffs.

## Frozen fresh-agent results

Baseline: `0104a91bca1b5db81553d75bc574330f81974ff5`.
Fresh successor: `d64288bbdf145f0b1c36cef007c58461c842e9f8`.

Four fresh participants per phase each handled three frozen tasks, with no prior attempts or solution history. Eleven cases had byte-identical inputs in both phases: ten package experiences plus an explicitly synthetic 3D/scenario case. Financial was blocked during baseline projection and is reported separately. Task text was unchanged. Within-participant carryover and nondeterministic agent behavior limit causal conclusions.

| First declared API attempt | Baseline | Successor |
|---|---:|---:|
| Construction, comparable cases | 10/11 | 11/11 |
| Modification, comparable cases | 10/11 | 10/11 |

These are first API-attempt outcomes, with rendered checks reported separately below. Successful retries never replace a failed initial attempt. Financial construction and modification both returned on the successor using the preserved actual returns, but this is an **unpaired recovered-input case**.

The baseline inquiry failure was missing optional edge labels after heterogeneous supplied records were represented as a data.table. Codex's successor omits optional missing text without inventing a label. The baseline network modification attempted categorical states on a numeric axis. The successor chose numeric counts but exposed a different runtime failure: design patches retained first-frame series when groups changed. Its failed first modification and successful static-scene recovery remain preserved; a later narrow runtime correction does not alter the score.

Discovery calls recorded by instrumentation were 39 and 18. Manual review verified at least nine redundant exact baseline lookups before changed requirements. No repeats occurred among the 15 directly reconstructable successor literal calls; three dynamic calls were not fully classified. This is incomplete unnecessary-call measurement, not a claim of zero unnecessary calls. Tokens, total model context and cognitive effort were not observable. Smaller output or fewer calls alone is not first-attempt effectiveness. Prior 3.0 results remain historical.

## Rendered evidence and limits

Independent browser captures cover 24 baseline/recovery pages and 28 successor/recovery pages. Source-row checks compare binary64 values without relaxed tolerance: 118 and 127 ordinary mapped series matched the frozen supplied tables exactly. Separate interval, omitted-ability and scene-identity checks passed 7 and 6 assertions respectively. These counts include multiple views and recovery exports, not independent capabilities or agent successes. Custom geometry is checked through its supplied endpoints/identities rather than equating layout coordinates to analytical values.

Physical scenario/time navigation on the successor's coordinated 2D/3D players selected alternative time 3, retained both instances and displayed supplied points `(2,3,5)` and `(3,2,6)`. The first screenshot was taken during transition and is retained as such; finished-paint evidence separately confirms 2D graphic positions. Model acknowledgement is not finished paint. WebGL pixel-level numerical precision was not measured.

Actual rendered witnesses:

- [Ranking before](ar4/renders/ranking-baseline.png) and [after](ar4/renders/ranking-successor.png).
- [Financial actual returns](ar4/renders/financial.png).
- [Supplied inquiry](ar4/renders/inquiry.png).
- [Exact navigation after finished paint](ar4/renders/navigation-finished.png); [earlier in-flight capture](ar4/renders/navigation-inflight.png).
- [Preserved survey clipping](ar4/renders/survey-clipping.png).

Survey estimator labels/subtitles can clip; the agent's readability recovery is separate. The default 3D board tile crops some bottom axes. These exports are not blanket layout or accessibility passes. The network count-player failure is not hidden by successful static board export. No broad Product-Ready 8+ or general model-efficacy claim is made.

## Actual upstream coverage

Public calls executed for RankingIntelligence 0.4.0, MeasurementIntelligence 0.5.0, StructuralIntelligence 0.1.0, SurveyIntelligence 0.1.0, FinancialIntelligence 0.4.4, ProbabilityEngine 2.5.3, ForecastIntelligence 0.5.1, DecisionIntelligence 0.1.5, NetworkIntelligence 0.3.0, MathematicalIntelligence 0.3.0 and ScopingIntelligence 0.2.1. Installed RemoteSha fields were absent: versions and installed DESCRIPTION hashes are recorded, without assigning execution credit to an unverified canonical commit. No upstream repository was modified.

The [frozen task set](ar4/FROZEN_TASKS.json), [first-attempt records](ar4/ATTEMPT_RESULTS.json), [call-measurement limits](ar4/REPEATED_CALL_REVIEW.json), actual input manifests and byte-preserved attempts are under `inst/ar4`. Raw trial scripts retain their original local bootstrap paths for audit; the installed example above is the portable entry point. [SHA256.json](ar4/SHA256.json) verifies delivered evidence bytes. Original local HTML exports and unsuccessful diagnostic records are retained; large duplicated widget dependencies are not copied into this evidence directory.

## Focused implementation checks

The five affected installed suites passed 500 expectations on the final working tree immediately before d642 was committed ([counts](ar4/FOCUSED_TESTS.json)). The portable installed example generated both exports successfully; each painted three charts in the browser ([modified output](ar4/renders/portable-modified.png), [native readback](ar4/browser-portable.json)). This does not transfer the frozen agent results to later runtime successors.

## Narrow integrated correction replay

Exact archived and installed source `5f8ea5bb355eaa7615dc3433700747c36361c35b` successfully renders the original failed network specification with its original input tables and design registry unchanged. Caller column values remained unchanged. Actual scenario/frame controls traversed all nine supplied states: current series names and numeric values matched the saved counts exactly, frame metadata was current and matched the selected keys, completed rendering was observed, and one chart instance was retained. See [source-bound results](ar4/replay-5f8/RESULTS.json), [browser readback](ar4/replay-5f8/BROWSER.json) and [actual output](ar4/renders/network-corrected-5f8.png).

This is a targeted correction replay, not a new fresh-agent attempt. The d642 first-modification failure and all baseline/successor scores remain unchanged. A local browser-harness parse error occurred before navigation; its corrected syntax did not change the application or original specification. Owner-wide installed/browser results are separate from these nine independent frame checks.
