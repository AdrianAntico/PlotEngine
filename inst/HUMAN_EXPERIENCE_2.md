# Human Experience 2.0

This note records the 2.0 task list. The current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `Save()`, `Open()`, and `Export()`. [Product Experience](PRODUCT_EXPERIENCE_3.md) is the short current workflow. The installed `examples/human-experience-2.R` script is an archived demonstration, not the procedure to run.

```r
library(PlotEngine)
Discover("Bars")
chart <- Bars(dt, x = "region", y = c("actual", "planned"), TitleParams = TitleParams(text = "Actual and planned"))
board <- Display(list(orders = Bars(dt, x = "region", y = "actual"), plan = Lines(dt, x = "region", y = "planned")), columns = 2L)
chart <- Update(chart, TitleParams = TitleParams(text = "Revised"))
```

## Tasks the exported constructors cover

| User task | Public call |
|---|---|
| Grouped bars | `Bars(data, x=, y=, group=)` |
| Lines and points | `Lines`, `Points` |
| Heatmap and forest intervals | `Heatmap`, `Forest` |
| Supplied histogram, boxes, surfaces, scenes | `Histogram`, `Boxes`, `Surface3D`, `Scene` |
| Several charts | `Display(list(...), columns=)` |
| Supplied-state playback of a retained chart | `World(data, views=list(chart), time=, keys=)` |
| Presentation | typed `*Params`, `theme=`, `Theme()` |
| Edit, keep, reopen, share | `Update`, `Save`, `Open`, `Export` |

PlotEngine does not compute histogram bins, quartiles, confidence intervals, residuals, or model states. Those remain upstream.

`Discover()` lists exported families and one constructor's roles. A phrase is not a query. No MCP server is included.

Heatmap is a supplied categorical-cell view. Histogram and Boxes represent supplied summaries. `Scene()` keeps supplied coordinates and identities. `Surface3D()` starts at the same display distance as the other Cartesian 3D charts. Full accessibility, general sustained GPU/heap stability, and broad production concurrency qualification remain open.
