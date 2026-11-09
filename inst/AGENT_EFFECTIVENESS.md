# Agent effectiveness

Current discovery is `Discover()`. `Discover()` lists families, operations, and themes. `Discover("Lines")` returns parameter names, required names, roles, and one example.

```r
library(PlotEngine)
index <- Discover()
card <- Discover("Lines")
d <- data.table::data.table(quarter=c("Q1","Q2"), actual=c(42,53))
chart <- Lines(d, x="quarter", y="actual")
```

```python
import plotengine as pe
import polars as pl
index = pe.Discover()
card = pe.Discover("Lines")
d = pl.DataFrame({"quarter": ["Q1", "Q2"], "actual": [42, 53]})
chart = pe.Lines(d, x="quarter", y="actual")
```

Supplied values stay unchanged. If a call is refused, read the error and call `Discover()` again rather than guessing a name. Earlier measured attempts are archived in `agent-effectiveness-3.0/` and are not instructions for the current package.
