# R data-only update presentation

`Update(chart, data = next_data)` sends a complete chart through the existing widget, column serializer, and acknowledgment lifecycle. `State(chart)` reads the retained chart. It is not a claim that a browser repainted.

For plain numeric value-axis Cartesian charts, an update can reuse one compiled presentation when the specification, metadata, row count, schema, and existing range-aware reading policy agree. It retains a presentation key and option, not another observation table. New data still go through the supported structural and transport checks, and current metadata is transmitted.

Changed precision, notation, mappings, styles, row counts, or metadata recompile. Data-dependent color or size, grouping, category or time axes, and specialized views use the full path. No global result cache or new browser lifecycle is introduced. Explicit native datasets and series data also retain full compilation.

```r
library(PlotEngine)
d <- data.frame(x = 1:32, y = (1:32) / 10)
chart <- Lines(d, x = "x", y = "y")
next_data <- d
next_data$y <- next_data$y + 0.1
chart <- Update(chart, data = next_data)
State(chart)
```

A native patch is not the exported data replacement. Shiny's R event loop remains synchronous. Presentation reuse does not promise nonblocking arbitrary R loops or universal latency budgets. Live proxy commands are not exported; replace the retained chart with `Update`.
