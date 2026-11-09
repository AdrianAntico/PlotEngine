> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Prepared process review

Run `shiny::runApp(system.file("examples", "process-review", package="PlotEngine"))`.

The supplied workflow contains nested source/model groups, directed input/review/approval relationships, a self retry and feedback to input. Two scenes deliberately use different row/entity-index orders and repeated readable labels. The bar chart opts into the same supplied identities with `vi_selection`.

Select the model or a workflow group, then switch between supplied frames. A selected missing model remains latent and is selected when it returns; a selected workflow includes new members. `vi_update_many` applies all three outputs with a common batch receipt. In a consumer, observe `vi_state(proxy)$batch` and wait for matching applied ids; arbitrary engine/JavaScript failures are explicitly partial, not rollback transactions.

Scene native callbacks receive the stable engine identity in `params.name`; use `params.data.viLabel` for the supplied readable label. No statistical result, edge or frame is inferred. Positions and estimates are supplied; optional scene layout is visual placement only.
