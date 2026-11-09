> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Direct supplied-table evolution

Runtime `8c8b0ea`, integrated main `1b777d1e89357a42a5baa41566ff8cda46da2320`.

`vi_evolution(builder, table, time="t", keys="id", scenario="model", frame_registry=registry)` creates a normal player in one call. The same named raw-table roles work in `vi_proxy(...,frames=table)` and `vi_bind_frames(proxy,table,...)`. Existing supplied/relationship frame containers remain supported; role arguments with those containers refuse explicitly. All conversion delegates one ownership snapshot to the existing `vi_prepare_frames` semantic helper. No analytical estimates or duplicate data model is introduced.

Run `shiny::runApp(system.file("examples/direct-evolution-app.R",package="PlotEngine"))`. Seventeen new installed expectations and six actual Shiny checks pass: exact typed date/scenario seeking, current-frame R customization, raw-table rebinding with current-key preservation, explicit empty state and returning observations, same instance, exact binary64/signed zero and caller isolation. Registry ordering and empty states are supplied, not completed or inferred. Advanced relationship/state-kind/entity-registry semantics continue through the existing owner structures.
