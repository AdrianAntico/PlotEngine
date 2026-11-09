> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Follow one supplied entity across many marks

Run `source(system.file("examples/entity-evolution.R",package="PlotEngine"))` for the linked process/stacked-observation/scatter board. Run `shiny::runApp(system.file("examples/entity-evolution-app.R",package="PlotEngine"))` for named R selection, registered absent identities and callback integration. `Rscript entity-evolution.R NEW_DIRECTORY` saves the offline board.

`vi_selection(chart,"entity",scope="entity")` explicitly permits repeated supplied identities. Selecting one process entity selects all its ordinary and grouped marks. Default `scope="row"` continues to require unique row identities. Display labels and typed identities are independent; caller names and tooltip mappings survive. Connection bands are not assigned an artificial single entity.

The shared player visits supplied times0,3,6,9. Model disappears at3, every view is explicitly empty at6, and returning rows/groups change order at9. Selection remains latent and reselects every matching mark on return, using the same instances. A bound supplied entity registry also permits `vi_select()` for a known temporarily absent identity; unknown identities still refuse.

Eight standalone and five Shiny/browser checks pass. The Shiny test uses real public showTip and a physical selection toggle after the render-finished receipt; changing the R object alone is not counted as live success. Native column arrays and callback-compatible object rows both retain nextafter/negative-zero witnesses. Full ARIA text filtering remains renderer-owner work: native descriptions can still include internal key/value dimensions.
