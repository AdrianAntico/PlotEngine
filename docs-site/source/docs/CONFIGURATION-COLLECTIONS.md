# Discoverable configuration composition

Every native configuration position accepts its matching named Params constructor.
Anonymous configuration lists and dictionaries refuse. `DataZoomParams` combines
its distinct modes with explicit, autocomplete-discoverable children:

```r
DataZoomParams(
  InsideZoomParams = InsideZoomParams(filterMode = "none"),
  SliderZoomParams = SliderZoomParams(filterMode = "none", bottom = 38)
)
```

```python
pe.DataZoomParams(
    InsideZoomParams=pe.InsideZoomParams(filterMode="none"),
    SliderZoomParams=pe.SliderZoomParams(filterMode="none", bottom=38),
)
```

Inside and slider constructors expose only their own pinned native properties.
Their `type` is fixed by the constructor. Toolbox zoom is a different native
component: `FeatureParams(ToolboxZoomParams=ToolboxZoomParams(...))`.

## Place several labels at once

On GitHub main, pass one position and text value per label. A scalar such as
the shared height applies to every label. Columns must have equal lengths.
These calls add two labels to an existing chart.

```r
chart <- Update(
  chart,
  GraphicParams = GraphicParams(
    type = "text",
    x = c(25, 150),
    y = 20,
    StyleParams = StyleParams(text = c("West", "East"))
  )
)
```

```python
chart = pe.Update(
    chart,
    GraphicParams=pe.GraphicParams(
        type="text",
        x=[25, 150],
        y=20,
        StyleParams=pe.StyleParams(text=["West", "East"]),
    ),
)
```

## Arbitrary repeated components

`ComponentsParams(first, second, ...)` contains typed values in argument order.
Use it for repeated titles, legends, visual maps, color stops, mark objects, media queries,
responsive breakpoint/aspect records and other declared arrays. Several axes are one
`AxisParams(axis=..., ...)` call. One axis can also use `XAxisParams(...)` or `YAxisParams(...)`.
Zoom modes stay named: `DataZoomParams(InsideZoomParams=..., SliderZoomParams=...)`.
The enclosing named parameter checks the exact child type and native context.
It does not accept anonymous lists, mixed types or duplicate authored native ids.
A singleton matching constructor remains the simple default. No recycling occurs.
Omitted ids use native positional semantics; author `id` on each component when
stable native identity is required. Reordering is explicit, never inferred.

```r
AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Amount"))
```

```python
AxisParams=pe.AxisParams(axis=['x', 'y'], name=["Month", "Amount"])
```

For three lines, supply the three sets of observations together. Each series has
its own id and width. Use `perTarget` when a value is itself an array, such as
one line’s observations. Plain data arrays remain a single series. A scalar
applies to all series. Unequal column lengths are an error.

```r
chart <- NativeChart(
  SeriesParams = SeriesParams(
    type = "line",
    id = paste0("line", 1:3),
    data = perTarget(values = list(c(1, 2), c(3, 4), c(5, 6))),
    LineStyleParams = LineStyleParams(width = c(1, 2, 3))
  ),
  XAxisParams = XAxisParams(type = "category", data = c("Jan", "Feb")),
  YAxisParams = YAxisParams(type = "value")
)
```

```python
chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type="line",
        id=["line1", "line2", "line3"],
        data=pe.perTarget(values=[[1, 2], [3, 4], [5, 6]]),
        LineStyleParams=pe.LineStyleParams(width=[1, 2, 3]),
    ),
    XAxisParams=pe.XAxisParams(type="category", data=["Jan", "Feb"]),
    YAxisParams=pe.YAxisParams(type="value"),
)
```

Additional zoom modes use `DataZoomParams(ComponentsParams=ComponentsParams(
InsideZoomParams(id="touch", ...), SliderZoomParams(id="overview", ...)))`.
InsideZoomParams and SliderZoomParams come first, in that order; additional modes follow.
There is no two-component limit. Duplicate ids across named/additional modes refuse.

## Named configuration records

`NamedComponentsParams(names=..., ComponentsParams=ComponentsParams(...))`
represents exact native record keys, such as rich-text style names. Keys are
unique nonempty strings; counts must match and no values recycle. Keys do not
become ECharts component ids. For example:

```python
pe.LabelParams(
    RichParams=pe.RichParams(NamedComponentsParams=pe.NamedComponentsParams(
        names=["important", "quiet"],
        ComponentsParams=pe.ComponentsParams(
            pe.RichParams(fontSize=18),
            pe.RichParams(fontSize=12),
        ),
    )),
)
```

R uses the same constructors and argument names, with `c("important", "quiet")`.

## Host layouts and supplied-state guides

Within `DisplayParams`, and on standalone `Display` or retained `Update`, use
`DisplayBreakpointParams(max_width, layout)` and `DisplayAspectParams(id, ratio)`;
wrap multiple records in `ComponentsParams`. Row diagrams, panel ids and width
weights remain ordinary arrays, since their explicit entries are data values.

`GuideParams(heading, text, xlim, ylim, point)` names supplied presentation columns
for `Evolution` and `World`. Limits are two column names; point is three names
(x, y, literal annotation text). The existing compiler reads the first supplied
row per state. It does not calculate scientific values or add a state authority.

## Omission, clearing and persistence

Omission inherits retained/default values. `None` / `NULL` clears where the native
and scientific contracts permit. Empty `ComponentsParams()` retires an array;
empty `DataZoomParams()` authors an empty zoom array. Explicit `replaceMerge`
controls replacement of existing native components; ordinary targeted edits
retain existing identities. Save/Open, callbacks and native paint keep their
existing contracts. Lightweight live retirement remains subject to the existing
renderer contract; this authoring change does not invent a completion ACK.

## Enforcement and coverage

Run `dev/tools/check_configuration_consistency.py` with the installed package,
`dev/tools/check_configuration_examples.R`, and focused `test-config-consistency`
tests in both languages. The machine-readable
[complete surface inventory](../../../inst/config/public-configuration-audit.json)
lists every exported operation, configuration field and discovery route.
Signature/admission checks are separate from representative native/browser tests.
No declaration-count claim substitutes for actual native runtime verification.
