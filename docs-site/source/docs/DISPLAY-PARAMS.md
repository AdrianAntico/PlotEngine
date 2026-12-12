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
`breakpoints` accepts one such value or ComponentsParams(...). `aspects` likewise accepts
`DisplayAspectParams(id="a", ratio=1.5)` or ComponentsParams(...) of those values. These are panel
space constraints, never a rescaling of scientific observations.

Spatial fields require `type="grid"`; `label` is the accessible tab-strip name and
requires `type="tabs"`. Single mode has no independent panel height. A grouped
grid draws each level in a panel header above its chart. Standalone `Display(titles=...)`
uses that same header on a board. `TitleParams` stays the chart title inside the
plot. The two are additive: a missing `titles` argument draws no panel header, and
a missing `TitleParams` leaves the chart title on its existing rule. Tabs and
sections keep `titles` as their tab or section label. Omit width and height and each
chart fills its panel. Column and row dividers resize the existing grid: a column
drag keeps the two tracks and stores their weights, and a row drag changes that
row. Nested boards resize independently. Tabs and sections resize the open panel.
An external host that sets the box, including an iframe or `data-vi-sizing="host"`,
is filled without a second handle. `data-vi-resize="off"` hides the handles. The
standalone box stays at least 160 by 120, and a board track stays at least 100.
At 560 pixels or narrower a board stacks and its vertical dividers hide. Save does
not read the browser. Python `chart.capture_size(record)` and R `CaptureSize(chart, record)`
store the resized box for Save and Open. Invalid,
misspelled, or incompatible fields refuse. Native caller configuration retains its
existing precedence. A family that cannot partition refuses non-single display
configuration; compose its independently constructed charts using `Display`.

## Cross-family audit

All 33 established chart constructors replace the untyped public `display` argument
with typed `DisplayParams`. Grouped, stacked, stepped and smoothed charts use
`Bars`, `Areas` and `Lines`; they are not separate constructors. Supported grouped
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

[API reference](../API.md) ? [README](../../../README.md)

## Automatic group identification

Partitioned grids display each actual group value in a theme-aware header strip
outside the native chart. The header labels its panel semantically and wraps long
or Unicode text. Tabs use the existing tab labels; sections use existing section
headings. No extra headers appear on standalone Display or single-chart grouping.

Authored TitleParams.text and TitleParams.subtext are passed unchanged to each
child chart. Group names are never appended to either. Existing family-owned
scientific/source captions retain the same behavior as an independent chart.
Panel order and supplied observations are unchanged. Labels persist with the
existing composition through targeted updates, layout changes, Save/Open and HTML
export. Missing keys retain their existing explicit admission refusals;
literal strings such as "NA" remain real group labels, never missing sentinels.

Repeated configuration uses [ComponentsParams and named records](CONFIGURATION-COLLECTIONS.md); anonymous configuration lists/dictionaries refuse.
