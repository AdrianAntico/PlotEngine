> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supported updates across dynamically mounted Shiny outputs

Run `shiny::runApp(system.file("examples/dynamic-outputs-app.R",package="PlotEngine"))`.

A supported `vi_update_many()` batch waits for every output to mount before changing a ready peer. The example mounts its late peer after 500ms using Shiny's existing later dependency. A separate absent output times out with an explicit not-applied R receipt. While it waits, an unrelated mounted output remains usable. The consumer can mount the timed-out output and retry through the same public proxy.

Six actual Chromium/Shiny checks pass: no early peer mutation, common batch receipt on mount, independent mounted-output progress, explicit timeout receipt, exact nextafter/signed-zero values after retry and unchanged unrelated chart identity/presentation. This is a focused consumer workflow through the existing queue, not new queue/transaction machinery or sustained concurrency qualification. A post-mutation engine failure remains explicitly partial; there is no arbitrary JavaScript side-effect rollback. Browser script and machine receipt accompany this example.
