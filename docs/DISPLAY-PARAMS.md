# Constructor display configuration

Use `DisplayParams` inside a chart constructor. Standalone `Display` continues to
compose independently built charts; `Update` continues to target retained charts.
No new layout state or scientific transformation is introduced.

```r
library(PlotEngine)
sales <- data.table::data.table(month=rep(1:2,2), amount=c(1,2,3,4), region=rep(c("a","b"),each=2))
chart <- Areas(
  data = sales,
  x = "month",
  y = "amount",
  group = "region",
  DisplayParams = DisplayParams(
    type = "grid",
    columns = 1,
    gap = 12
  ),
  theme = "aurora"
)
```

```python
import polars as pl
import plotengine as pe
sales = pl.DataFrame({"month": [1,2,1,2], "amount": [1.,2.,3.,4.], "region": ["a","a","b","b"]})
chart = pe.Areas(
    data=sales,
    x="month",
    y="amount",
    group="region",
    DisplayParams=pe.DisplayParams(
        type="grid",
        columns=1,
        gap=12,
    ),
    theme="aurora",
)
```

`DisplayParams` exposes `type`, `columns`, `layout`, `widths`, `breakpoints`,
`ids`, `gap`, `min_column`, `row_height`, `aspects`, `height`, and `label` in both
languages. Omission retains the existing defaults. `single` keeps supported grouped
series in one chart; `grid`, `tabs`, and `sections` create independent panels.

For a bento layout, supply row strings such as `c("a a", "b b")` in R or
`["a a", "b b"]` in Python. A breakpoint is
`DisplayBreakpointParams(max_width=700, layout=c("a", "b"))` in R or
`pe.DisplayBreakpointParams(max_width=700, layout=["a", "b"])` in Python.
`breakpoints` accepts one such value or a list of them. `aspects` likewise accepts
`DisplayAspectParams(id="a", ratio=1.5)` or a list of those values. These are panel
space constraints, never a rescaling of scientific observations.

Spatial fields require `type="grid"`; `label` is the accessible tab-strip name and
requires `type="tabs"`. Single mode has no independent panel height. Invalid,
misspelled, or incompatible fields refuse. Native caller configuration retains its
existing precedence. A family that cannot partition refuses non-single display
configuration; compose its independently constructed charts using `Display`.

## Cross-family audit

All 33 established chart constructors replace the untyped public `display` argument
with typed `DisplayParams`. The five delegated variants GroupedBars, StackedBars,
StackedAreas, StepLines and SmoothLines also expose it explicitly. Supported grouped
families reuse their existing partitioning; unsupported families refuse. The 12
additional native-domain constructors do not partition observations and do not add an
ineffective argument. Standalone Display and layout Update retain their operation
signatures and existing row-diagram/data-record contracts.

The public native configuration surface already requires matching named `*Params`
constructors for object configuration; ordinary scalar fields refuse typed objects
and executable JS has its own explicit argument and trust boundary. Supplied data,
GeoJSON resources, arrays of coordinates, category values, native identity-keyed
records and row-diagram strings are data values, not new anonymous configuration
interfaces. This change does not rename those or redesign their meaning.

[API reference](../API.md) ? [README](../README.md)
