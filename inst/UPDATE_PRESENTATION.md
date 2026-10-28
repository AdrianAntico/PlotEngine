# R data-only update presentation

`vi_update(proxy, data = next_data)` still sends a complete chart through the
existing widget, column serializer and acknowledgment lifecycle. Calling it
queues work; `vi_state(proxy)` reports browser application and paint separately.

For plain numeric value-axis Cartesian charts, the proxy can reuse one compiled
presentation when the specification, metadata, row count, schema, and existing
range-aware reading policy agree. It retains a presentation key and option,
not another observation table. New data still go through the supported
structural/transport checks and current metadata is transmitted.

Changed precision/notation, mappings, styles, row counts or metadata recompile.
Data-dependent color/size, grouping, category/time axes and specialized views
use the existing full path. No global result cache or new browser lifecycle is
introduced. Explicit native datasets/series data also retain full compilation.

```r
library(VisualizationIntelligence)
d <- data.frame(x = 1:32, y = (1:32) / 10)
chart <- Lines(d, "x", "y")
# Inside the consumer's existing Shiny server:
proxy <- vi_proxy("chart", session = session, chart = chart)
next_data <- d
next_data$y <- next_data$y + 0.1
vi_update(proxy, data = next_data)
vi_state(proxy)  # A receipt, not an assumption that the queued update painted.
```

`vi_patch()` remains the advanced native-patch route. A data-changing patch
without replacement metadata invalidates metadata readback. It is not equivalent
to a complete retained-chart update. Shiny's R event loop remains synchronous;
presentation reuse does not promise nonblocking arbitrary R loops or universal
latency budgets.
