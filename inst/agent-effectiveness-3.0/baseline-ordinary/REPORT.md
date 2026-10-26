# Ordinary chart task report

Completed the supplied-data board through frozen installed public APIs. All R executions sourced bootstrap.R and used run.py. No implementation source, sibling attempts or protected repositories were inspected or changed.

## Checkpoint: first execution and recovery

The first shell read unexpectedly resolved relative paths under C:/ despite explicit cwd/login:false. Absolute paths and normal reviewed escalation recovered; no denial remained. First actual R discovery (01-discover.R) failed because vi_discover requires intent. Documentation recovery was 02-help.R. The first construction/modification attempt (06-build.R) failed with SPEC_ARGUMENT: unknown constructor arguments: height. The discovered vi_bar route differs from the documented Bars convenience route, whose formals include height. Removing height in a new script produced the first actual modification success in 07-build-recovery.R. That run then failed because vi_spec_validate does not accept designs. 08-validation-recovery.R removed that argument and completed all construction/export steps successfully.

## Documentation and discovery

Looked up public help for vi_discover, vi_spec, vi_spec_modify, vi_spec_render, vi_export, vi_design_registry, vi_board; public argument signatures for spec/design operations and Bars/Lines; installed HUMAN_AGENT_EXPERIENCE.md, examples/human-agent-experience.R, HUMAN_EXPERIENCE_2.md and AGENT_USABILITY.md. Logs retain the lookups.

The natural phrase 'compare quarterly actual planned amounts' with x/y roles returned zero matches. A second query using XVar/YVar also returned zero. Inspecting the compact 'bar' result clarified that discovery declares vi_bar x/y roles even though Bars uses XVar/YVar. The final compatible query used 'bar', x/y roles, table representation, multi_view and identity_selection, executable=TRUE; it returned echarts.bar and its executable template. Thus the first zero result was not evidence that x/y were wrong; lexical matching and the later role mismatch were separate friction points.

## Result

Registered quarterly-science with dark mode, scientific style, cyan/amber palette and font size 15. Initial board: actual amounts and rate side by side. Modified titles, axis labels, amount minimum, legends and labels; changed actual mapping to adjusted; added a planned line and exported that intermediate; removed it; reversed the view order to rate then adjusted amounts in a single column; enabled supplied id selection on both views and board link_mode=selection. Inputs were reused by reference through external data names without reconstructing data tables.

Portable exports (each directory includes local assets, notices and manifest):
- initial-view/index.html
- planned-stage/index.html
- final-view/index.html

Specifications: initial-spec.json/.rds, with_planned-spec.json/.rds, final-spec.json/.rds. Registry: designs.json. Combined reproducible readback: readback.rds. Public inspection outputs: initial-inspection.txt, with_planned-inspection.txt, final-inspection.txt.

## Limits and verification

Requested automatic fitted forecast estimation through vi_discover. analytical.plot_forecast returned ROADMAP/CATALOG_ONLY, no constructors, and explicitly said no scientific estimator in visualization. An explicit vi_spec request refused with SPEC_FAMILY: unknown or ambiguous family; supply one supported public constructor. Recovery retained supplied values only, with no estimated forecast or invented intervals.

08-validation-recovery.R completed validation/render/export for initial, planned-stage and final. 09-inspect-forecast.R retained an additional failed strict identical check across RDS serialization; 10-inspection-recovery.R showed all.equal readback TRUE while the required same-session identical(inputs,original_inputs) remained TRUE. All manifest file existence and SHA-256 checks passed for the three portable exports. Public spec inspection confirmed two children and final columns/link/link_mode arguments. HTML was inspected as an artifact and inventory, not executed in a browser here; parent independent browser verification remains necessary to establish visible rendering and selection behavior.

Every attempted R script remains alongside attempt-01 through attempt-10 stdout/stderr and calls.jsonl. No token or cognitive-effort estimate is claimed. No execution blocker remains; unsupported automatic fitting is the requested product limitation.
