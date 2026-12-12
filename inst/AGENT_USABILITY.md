# Agent usability

Call `Discover()` for the families, operations, and themes the installed package exports. Call `Discover("Lines")` for one constructor's parameter names, required names, data roles, and a one-line example.

```r
library(PlotEngine)
Discover()
Discover("Lines")
```

```python
import plotengine as pe
pe.Discover()
pe.Discover("Lines")
```

Construct with the returned roles and typed `*Params` values. `Update` edits a chart. `Display` composes charts. `Save` and `Open` keep it. `Export` writes HTML. An omitted argument inherits. `NULL` or `None` clears that one property.

The task guide is `dev/fixtures/guidance/tasks.md`. Historical discovery notes are archived under `agent-effectiveness-3.0/` and are not the current API.
