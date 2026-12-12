# PlotEngine

PlotEngine draws supplied observations. It does not estimate a forecast, a density, or an interval.

Use the installed package. In Python, `import plotengine as pe`. In R, `library(PlotEngine)`.

Start with `Discover()`. It lists chart families, operations and themes. `Discover("Lines")` returns that constructor's parameter names, required names, data roles and one example. Do not request the full docstring when the parameter list is enough.

Construct with a supplied table and typed `*Params` values. An omitted argument inherits. `None` in Python and `NULL` in R clears that one property. A raw option dictionary is refused. `XAxisParams(type="category")` or `type="time"` selects the axis when the default is the other one.

`Update` changes a retained chart. `Display` composes charts. `Save` and `Open` keep the editable chart. `Export` writes HTML. `Assets(path)` copies the browser runtime, and `Mount(chart)` is the record a host page passes to `VIR.mount` or `VIPython.mount`. A drag resize stays in the browser until `chart.capture_size(record)` or `CaptureSize(chart, record)` stores it.

The task guide is `dev/fixtures/guidance/tasks.md`. The interface decision is `docs-site/source/docs/AGENT-INTERFACE.md`.
