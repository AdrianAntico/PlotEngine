# Baseline ecosystem agent task

Completed through the frozen installed VisualizationIntelligence package, supplied bootstrap, public discovery/projection/specification APIs, and public help/examples. No estimator was run and no input was reconstructed.

## Attempts and documentation

- The first shell read used an explicit workdir, but the execution environment resolved relative file paths under C:/; it failed to find TASK.txt/bootstrap.R/run.py. Recovered with absolute paths. No R ran during that failure.
- 01-discover.R: first public discovery call vi_discover() failed because intent is required. The failure is retained in attempt-01.stderr/stdout.
- 02-help.R: inspected input structure and public help for vi_discover, vi_spec, vi_experience_tables, vi_design_registry, vi_spec_modify, vi_export. Recovery used an explicit intent. Broad wording returned experience.ranking third.
- 03-details.R: refined intent to ranking uncertainty stability, which returned experience.ranking first. Read installed HUMAN_AGENT_EXPERIENCE.md and examples/human-agent-experience.R; inspected public function signatures via args().
- 04-projection.R: inspected discovered board specification, read installed examples/ecosystem-agent.R (did not execute its estimators), and projected existing inputs$ranking using vi_experience_tables.
- 05-build.R: first construction succeeded; first component modification succeeded; both validations returned TRUE. No construction or modification retry was needed.

All R executions source bootstrap.R first and ran through the provided run.py. Every script and stdout/stderr pair is retained. Public calls are retained in calls.jsonl.

## Result and evidence

The registered research design uses light/scientific settings, a blue/orange palette, and 14-point font size. Initial board uses the discovered five-view specification: point scores and best probabilities, expected ranks, pairwise probabilities, independence/copula comparison, and supplied copula intervals.

The final component title is Point score and P(best); its legend changes from bottom to top. An identical() assertion verifies the component mappings were retained. Children were rearranged from 1,2,3,4,5 to 1,2,4,5,3, retaining two columns and all views. The copula interval component remains unchanged.

vi_spec_inspect reports five children, external data, and no live update. Both initial and final specifications validate. Export generated actual HTML, local assets, manifests and licenses. Browser visual inspection is delegated to the parent as requested; no browser quality claim is made here.

05-build.R ends with identical(inputs, original_inputs) TRUE and both HTML files present. Projection preserves point order B,A, scores 8,9, best probabilities .6,.4, expected ranks 1.4,1.6, pair matrix entries, and the named copula probabilities/intervals.

## Scientific limits

These are synthetic contract-shaped returns, not new ranking estimator execution or evidence of empirical ranking performance. Independence best probabilities contain only estimates, with no supplied interval endpoints, draws, sample sizes, or uncertainty model sufficient to determine intervals. The projection explicitly copies returned fields and does not estimate missing uncertainty. Copula endpoints apply to the supplied copula return and cannot be transferred to the independence result. Therefore no independence intervals were inferred; the supplied copula interval view is retained. A ranking is not decision authorization.

The initial discovered first-chart title says expected rank stays in the table even though the board also contains a dedicated expected-rank view. The final title is shortened and avoids that inconsistency. No package or repository changes were made.

## Deliverables

All paths below are relative to this baseline-ecosystem directory:

- initial/index.html — initial portable display
- final/index.html — revised portable display
- initial-spec.json and final-spec.json — external-data specifications
- designs.json — portable registered design
- specs-and-data.rds — initial/final specs, projected data.tables, registry
- 01-discover.R through 05-build.R — preserved attempted scripts
- attempt-01 through attempt-05 stdout/stderr and calls.jsonl — execution evidence

No execution blocker remains. Independent browser verification remains with the parent.
