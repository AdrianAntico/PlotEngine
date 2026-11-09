> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Product Completion1.1

Implemented in the existing scene/widget/live model:

- Self-referencing relationships, automatically routed backward feedback, explicit `route="feedback"`, directed cubic connectors, and empty scenes with finite bounds.
- Selectable nested groups. Linked scenes and opt-in ordinary Cartesian charts match typed supplied keys, independently of repeated display labels, row order or container-local indexes.
- `vi_selection(chart,keys,kind,mode)` enables ordinary chart identity mapping without forcing row-object transport. `vi_select(proxy,entities,kind,selected,replace)` takes supplied values or composite-key tables. `selection` is a named scene argument.
- Selected keys remain latent when absent and are selected when they return, including after an empty scene. Group selection applies to new supplied members on each frame. Explicit clear/reset clears linked intent.
- `vi_update_many(proxies,charts,frames,index,...)` preflights construction and browser targets, applies models in one event-loop turn, and defers acknowledgements to a common batch receipt. Callers wait for matching applied batch ids. Readback retains receipts.
- `vi_events(selection=...)` exposes a coherent selection/restoration event. Native dispatchAction calls still run on ECharts with native selectors/options, followed by identity coordination. A selected group covers its descendants until that group intent is cleared; no tri-state exclusion model is introduced.
- One idempotent live attachment for raw charts, scenes, retained charts, compositions and Shiny. Selection notifications resolve the current instance after a remount rather than retaining a disposed chart.

Run the portable example with `shiny::runApp(system.file("examples","process-review",package="PlotEngine"))`. It uses prepared workflow nodes/relationships, nested groups, duplicate readable labels, retries/feedback, two differently ordered views, a linked bar view and public frame controls. Scientific values and structures are supplied; no relationship/estimate/frame is inferred.

Selection uses unique engine names because ECharts native selectedMap is name-based. Visible labels remain the supplied ordinal labels. Native callbacks still receive native context: use `params.data.viLabel` for the readable scene label and `params.name` for its stable engine identity. Ordinary identity-enabled charts add one internal string dimension; existing scientific columns, their order and explicit x/y mappings remain.

Remaining boundaries: arbitrary engine/JavaScript side effects cannot be rolled back; a batch can report partial and requires known complete charts for recovery. Multi-output Shiny observers must coordinate by receipt; no cross-session transaction. Ordinary selection convenience supports ungrouped direct primary-table Cartesian series; transformed/grouped/native-dataset identity mapping requires explicit upstream/native handling. Direct calls to ECharts outside VI's public APIs are not promised synchronized semantic selection state. Latent selections persist until explicit clear, so consumers should clear obsolete selection intent when changing data domains. Browser/platform, accessibility, high-load/concurrency/long-running memory and independent exact-new-source acceptance remain outside this scoped builder qualification. Existing POSIXct, int64 and explicit htmlwidgets serializer limits remain.

No Workstation/AutoPlots change, dependency upgrade, release promotion or new evaluation framework.
