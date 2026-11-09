> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Permanent incremental update requirement 1.0

Historical requirement record. The installed product now has `chart.update` and `vi_update` for replacing a retained table, including through a live session. This file's "naming candidate, not implemented" sentence describes the inspected commit below, not the current README lifecycle. The broader requirement in this document is not restated as complete.

**VI-UPDATE-1.0: recorded and scheduled; not complete or qualified.** [Engineering issue #13](https://github.com/AdrianAntico/PlotEngine/issues/13). Engineering owner: Codex. Independent acceptance owner: Dots.

External consumers, including AnalyticsWorkstation Plot Studio, must update existing live VI visualizations without unnecessary chart reinitialization. This is a permanent product-readiness requirement. VI owns update/rendering mechanisms and public interfaces. Plot Studio owns its UI, application state and orchestration; it must not implement missing VI rendering capabilities.

## Required behavior

Support data, series, layer, axis, presentation theme and configuration changes; adding/replacing/removing/reordering series; native setOption, appendData where actually supported, and dispatchAction; appropriate state and instance preservation; JavaScript callbacks/events; and a discoverable high-level public update API. Update/vi_update are naming candidates, not implemented exports or a selected final interface.

A retained R chart/specification update and a delivered update to an existing browser instance are distinct operations. vi_config_update/vi_configure alone do not demonstrate live browser changes. Instance reference equality, init/dispose counters, current painted/tooltip data and actual events must establish a live update. setOption(notMerge=true) may reset a model on the same instance; it is not synonymous with disposing/reinitializing the chart.

Use stable component IDs and documented reference mapping, explicit state/reset policies, ordered target delivery, callback replacement/removal and scientific-envelope validation. Reject invalid commands before corrupting live values or metadata; define recovery/rollback for apply-time failures. Do not loosen numerical transmission or existing payload/configuration/prepared-data contracts. Option-based visual theme changes should update in place. Initialization-only engine theme/renderer changes need an explicit supported policy; do not silently ignore them or promise impossible universal reuse.

## Current implementation and evidence

Inspected VI candidate: 746e82e126e169dea2fbcd3507632894bb3405ac; qualified canonical main remains 56708228bae0d43310344dc62cda74df78a2f642. The binding's merge path calls setOption(notMerge=false) and rebinds owned handlers on the existing chart. Default replace deliberately disposes/inits. There is a getChart binding accessor; access to a native instance is not a discoverable public R command/transport API. Normal merge omission does not delete series. The merge path does not apply a new initialization theme/renderer, so complete theme-change semantics are not claimed.

Dots' [preserved live-update report](https://github.com/AdrianAntico/AnalyticsEcosystemGuide/blob/32875167219d87ba42d42fb0167f1e5d2bf843d4/product-readiness/ecosystem-readiness-tracker-1.0/evidence/dots-live-update-2.0-317515b/REPORT.md) demonstrates bounded public Shiny merge reuse, data changes, series addition and state retention on installed317515b. Its native append/removal/action controls are separate foundation evidence, not VI public proxy support. No new live browser execution is claimed by this requirement-recording change. Full scientific metadata atomicity, unsupported-domain refusal, callback lifecycle, external update transport and performance remain to qualify.

## Reuse assessment

| Mechanism | Source-inspected behavior | Reuse decision and limitation |
|---|---|---|
| Native ECharts6.1 | setOption merges/resets models; replaceMerge removes unmatched components by declared identity; dispatchAction acts on a live instance; appendData has restricted series/data domains | Reuse native methods, ID mapping and options instead of writing another rendering engine. Stable IDs/state policy remain VI responsibilities. Unsupported append must refuse or use a declared setOption fallback. |
| echarts4r0.5.1 | echarts4rProxy plus series builders/e_execute sends updates; append/remove/action public helpers and Shiny transport exist | Reuse the proven target-ID/message-handler/proxy pattern, not its piping grammar or dependencies. Preserve correct JS serialization and explicit lifecycle. Dots' older0.5.0 run is separately bounded evidence. |
| echarty1.7.3 | ecs.proxy/ecs.exec dispatch p_merge, p_update, p_replace, p_del_serie, p_append_data, p_dispatch; widget command handler reaches native methods | Reuse explicit command dispatch and transport separation conceptually. ec.upd alone mutates widget options. Native notMerge replacement is not by itself instance recreation. Source inspection is not new browser qualification. |
| pyecharts2.1.0 | Generated templates initialize a named ECharts instance and call setOption; add_js_funcs allows JavaScript injection; notebook rendering is a separate route | Reuse native option/callback expressiveness. Changing a Python object or rendering new HTML is not live-instance reuse; a VI public transport must not be replaced by consumer-authored custom JS. No general pyecharts live-proxy absence or benchmark pass is inferred from these inspected files. |

Pinned source files and SHA-256 are recorded in SOURCE_INSPECTION.json. Comparator status is SOURCE_INSPECTED, not newly executed. Dots must compare the strongest supported native/wrapper route for each applicable task and retain failures, corrections and unsupported domains separately.

## Staged delivery without expanding 0.3.0 acceptance

1. Record the permanent requirement, baseline, engineering issue and prospective controls now.
2. Codex reconciles API/transport, identity, callback, state and metadata semantics with existing renderer/data contracts. Do not freeze Update naming from this document.
3. Implement on an isolated engineering branch for the next dedicated product-readiness capability increment after the current0.3.0 acceptance boundary is resolved. Preserve existing0.3.0 gates and blockers; this requirement does not retroactively add a new acceptance campaign or change current qualified releases.
4. Dots independently ratifies and executes the twenty prospective browser controls. No builder-written manifest counts as independent acceptance.
5. Publish exact implementation SHA, actual public API, independent browser/performance evidence, limitations and readiness disposition. Keep issue13 open until those conditions are met.

PROSPECTIVE_ACCEPTANCE.json lists twenty NOT_RUN cases covering public transport, R/live separation, exact values/metadata, mixed components, add/replace/remove/reorder, state, themes/init-only exceptions, append domains, actions, callbacks, invalid/stale/wrong-target refusal, repeated lifecycle, readback, external consumer boundary, performance and same-task comparators. Dots must predeclare workload/budgets and measure actual completion rather than fixed waits. A successful R-only update, unit suite or native-only test cannot complete the requirement.

Machine-readable authority: REQUIREMENT.json and PROSPECTIVE_ACCEPTANCE.json. This is an additive product requirement and schedule, not a changed rendering wire contract or a new release qualification.

## Prepared-data trust clarification (1.0.1)

Adrian's subsequent architecture direction applies to live updates too: supplied data and estimates are upstream-valid. VI validates target/component references, ordering, storage and transport, preserves explicit upstream refusal and keeps supplied metadata associated with current values. It does not recheck statistical estimates, analytical unit agreement, interval ordering or levels. Prospective LIVE-14 is revised accordingly; it remains NOT_RUN and pending Dots ratification. The permanent live-update requirement and remaining controls stay in place.
