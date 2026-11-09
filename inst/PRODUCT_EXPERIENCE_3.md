# From prepared data to an editable analytical display

Active calls are `Discover()`, the exported chart constructors, typed `*Params`, `Update()`, `Display()`, `Save()`, `Open()`, and `Export()`.

```r
library(PlotEngine)
library(data.table)
Discover()
d <- data.table(region = c("North", "South"), orders = c(42, 68), rate = c(.12, .23))
chart <- Bars(d, x = "region", y = "orders", TitleParams = TitleParams(text = "Orders"))
chart <- Update(chart, TitleParams = TitleParams(text = "Supplied orders"))
board <- Display(list(orders = chart, rate = Lines(d, x = "region", y = "rate")), columns = 2L)
Save(board, "analysis.rds")
reopened <- Open("analysis.rds")
reopened <- Update(reopened, TitleParams = TitleParams(text = "Reopened"))
Export(reopened, "portable-display")
```

`Discover()` lists exported families, operations, and themes. `Discover("Bars")` returns that constructor's parameter names, required names, roles, and one example. `Update` edits a retained chart or display. `Display` composes charts. `Save` writes an editable R archive, including supplied data. It does not capture an unrequested browser session. `Open` reads that archive. `Export` writes the portable HTML bundle. Existing files require explicit overwrite where the operation demands it.

Typed `*Params` author presentation. An omitted argument inherits. `NULL` clears that one property. Axis text uses `AxisParams` and `LabelParams`. A second series uses `y` and `y_axis` on the constructor. `Theme()` and the `theme=` argument select a registered theme.

The earlier specification compiler, design-registry mutators, and live proxy commands are not exported. Do not call them. Archived demonstrations under `examples/` that still contain those names are historical records, not the current workflow.

Native overlap avoidance is family-dependent; it is not a promise of collision-free arbitrary diagrams or 3D labels. Rebuilding large preloaded collections still serializes their supplied frames. RDS is an R-native editable format. General accessibility, production concurrency and sustained GPU/heap qualification remain open. No scientific estimates or intermediate analytical states are calculated by PlotEngine.
