# Scientific follow-up construction report

Completed using installed public VisualizationIntelligence R APIs, canonical inputs$states data.table, and bootstrap.R first in every R script. No supplied table was rebuilt, replaced or modified. No implementation source or other attempt/report folders were read.

## Outcome

- Initial portable board: initial/index.html (vector field left, position scatter right), exact baseline/time 0.
- Final portable board: final/index.html (position scatter left, vector field right), exact alternative/time 2, resolved by vi_frame_index to index 5. Titles and colors changed through vi_spec_patch, frames and child order through vi_spec_modify.
- Both views share scientific-states playback_group, explicit scenario/time/id roles and simulated-state metadata; scientific project design is registered and applied before frame construction.
- Position scatter has supplied id entity selection. Discovery does not advertise identity_selection for vector fields, so it was not claimed or enabled there. Shared playback coordinates both views; cross-view vector identity selection is outside this demonstrated scope.
- Alternative/time 1 is absent. Exact lookup refused with: frame_key: every queried tuple must identify a supplied frame. Recovered explicitly to supplied alternative/time 2; no nearest state or analytical values inferred.
- Irregular supplied times and changing membership are preserved by the public supplied-state player. Playback cadence is presentation timing, not proportional elapsed time or interpolation. These are simulated states, not observations.

## Attempts and verification

01-discover.R and 02-routes.R/03-position-help.R consulted public discovery, signatures, help and installed examples only.
First construction attempt: 04-construct.R FAILED before rendering: Error: columns: simulated. I had used state_kind='simulated' as a vi_prepare_frames argument; the correct supported route is metadata=list(state_kind='simulated'). This failure and all script/output evidence remain unchanged.
Recovered construction: 05-construct-recovery.R succeeded, including vi_spec_validate(initial)=TRUE and both portable exports.
First modification attempt, in 05-construct-recovery.R, SUCCEEDED. No modification retry was necessary.
identical(inputs,original_inputs) was TRUE after initial construction, final modification and exports; asserted with stopifnot. verification.rds preserves this and the exact-index/refusal evidence.
Each execution has attempt-NN.stdout and attempt-NN.stderr; calls.jsonl records traced public API calls. Early shell reads initially failed because the shell was at C:/ and sandbox path access was denied. Assigned-folder reads and execution subsequently succeeded through reviewed escalation; no pending blocker remains.

## Consulted help

help(vi_discover), help(vi_spec), help(vi_spec_render), help(vi_design_register), help(vi_selection), help(vi_evolution); public args signatures for vi_spec, vi_spec_patch, vi_spec_modify, vi_design_register, vi_evolution, vi_export, vi_prepare_frames, vi_frame_index, vi_scatter; vi_discover supplied-state/scatter/start cards; installed HUMAN_AGENT_EXPERIENCE.md, examples/human-agent-experience.R and examples/phase-explorer.R. No example datasets were substituted for supplied inputs.

## Deliverables and limits

initial-spec.json and initial-spec.rds; final-spec.json and final-spec.rds; design-registry.json and design-registry.rds; verification.rds; absent-time1.txt; initial/ and final/ portable export trees with local assets; scripts 01-05 and their attempt outputs.
This establishes public-R compilation/export and exact state refusal/recovery, not observed browser interaction success. Parent independently verifies actual browser output. No live browser update acknowledgement is claimed: the final export is a newly compiled portable rendering of the changed external-data specification.
