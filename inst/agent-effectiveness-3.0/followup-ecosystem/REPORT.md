# Ranking ecosystem construction report

Completed using only installed public discovery, projection, spec, design, inspection and export APIs. No estimators were run. No package implementation, other attempt directories, parent reports or FROZEN_TASKS.json were read. No Git changes or external transmission.

## Attempts and first outcomes

- Initial shell inspection encountered an environment issue: requested working directory was ignored (shell opened at C:\); explicit Set-Location was denied by the restricted process. Escalated read/run access succeeded. This was an environment access failure, not an API construction failure. No automatic approval rejection occurred.
- 01-discover.R: public discovery/help and input structure, exit 0.
- 02-guidance.R: maintained experience guidance, installed public example and canonical ranking values, exit 0.
- 03-routing.R: executable discovery template, projection help, installed ecosystem-agent example and public signatures, exit 0.
- 04-build.R: first actual chart construction succeeded. First component title/legend modification and reordered-board rendering succeeded. Both exports succeeded, exit 0. Evidence: attempt-04.stdout contains FIRST_CONSTRUCTION_SUCCESS, FIRST_MODIFICATION_SUCCESS, INPUTS_IDENTICAL: TRUE and ALL_MAPPINGS_RETAINED: TRUE.

Every attempted R script starts with source('bootstrap.R'). All four scripts and corresponding attempt-01 through attempt-04 stdout/stderr files are retained. Bootstrap calls are recorded in calls.jsonl.

## Public material consulted

R help: vi_discover, vi_spec, vi_spec_render, vi_design_register, vi_design_registry, vi_export and vi_experience_tables. Installed public HUMAN_AGENT_EXPERIENCE.md; examples/human-agent-experience.R; examples/ecosystem-agent.R (read, not sourced). Public function signatures for vi_spec, vi_spec_patch, vi_spec_modify, vi_spec_inspect, vi_experience_tables, vi_board. Discovery intent: ranking package returns, compact=TRUE, executable=TRUE.

## Construction and modification

vi_experience_tables('experience.ranking', inputs$ranking) copied canonical supplied returns into comparison, pairs, settings and interval data.tables. These projection outputs were not rebuilt or replaced. All original supplied inputs remained identical to original_inputs.

The discovered five-view board uses point scores/P(best), expected rank, pair probabilities, independence/copula best probabilities and supplied copula intervals. Registered project design ranking-science uses scientific styling with Arial and blue/orange colors. Initial board uses two columns.

The first component title changed from Returned point scores and P(best) to Supplied point order and best probabilities; its legend moved from bottom to top. vi_spec_patch retained its mapping. vi_spec_modify reordered children from 1,2,3,4,5 to 1,5,2,3,4, placing supplied copula intervals next to point/P(best). Assertions verified every mapping retained under the new order. Final board also uses two columns.

## Analytical limits and recovery

Independence intervals cannot be inferred: only best probabilities are supplied for that setting, without interval endpoints, uncertainty draws or an authorized estimation model. A probability alone does not determine an uncertainty interval. The public projection explicitly does not calculate independence intervals. Recovery was to retain the supplied copula interval view and show independence probabilities only as point values; no analytical values were invented. The inputs are synthetic contract-shaped returns, not independently executed or validated estimator results. A ranking does not authorize a decision.

## Deliverables and verification

All paths below are relative to this report directory:
- initial/index.html and final/index.html: portable exports with assets, notices, README and SHA-256 manifests.
- initial-spec.json, initial-spec.rds, final-spec.json, final-spec.rds: dataset-external specifications.
- design-registry.json and design-registry.rds: explicit reusable registry.
- projected-tables.rds and readback.rds: supplied projection outputs plus reproducible spec/registry bundle.
- initial-inspection.txt and final-inspection.txt: public spec inspection results.
- verify-bundles.py and bundle-verification.json: all manifest file sizes and SHA-256 hashes checked for both bundles.

Public render and inspection succeeded. Actual browser rendering, interactions and visual layout are intentionally left for the parent's independent verification; no browser pass is claimed here. There are no remaining construction blockers.
