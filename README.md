# VisualizationIntelligence

VisualizationIntelligence draws a chart from a table you have already prepared. It is for R and Python analysts who want the scientific numbers to stay the numbers they supplied, and who still want a chart they can title, zoom, group, save, and reopen.

Ordinary chart wrappers often choose the statistic, the aggregation, or the theme for you. This library does not estimate, bin, smooth, or roll a hierarchy up. A forest interval, a histogram count, a survival curve, and a node annotation are columns in the table. The chart preserves them. The work of computing those values stays with you, or with the analytical package that produced the table.

The same idea is available from R with data.table and from Python with Polars. A short constructor names the table and the columns. `customize` / `vi_customize` edits the chart you already hold. `native` merges a real ECharts field when the short argument does not cover it, and `Chart` / `vi_chart` accepts an option you already built. `group` and `display` build series or one chart per group. `Display`, tabs, and sections place charts you already built. `save` / `vi_save` writes an editable archive, and opening that archive returns the chart.

Thirty-two installed themes change the paper, the type, and the palette. They do not change the data. A name that is not in that registry is refused in Python. R still accepts the older presets `report`, `midnight`, `paper`, and `presentation` when you pass them.

This README is the interface for learning the library. Every example in the family sections was executed against the installed package, in its own session, with the data constructed in that example. The picture beside a rendered block is the render of that block. Copy one example. You do not need another example, a hidden table, or a file from this repository. One later snippet opens a live browser session. It contains its own table and chart, and the README build does not start that session.

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

Regenerate this file with `python tools/build_readme_m6.py` after an API change. The example source is that script. The machine-readable record is [inst/examples/readme/MANIFEST.json](inst/examples/readme/MANIFEST.json).

## Chart gallery

<a id="chart-gallery"></a>

Each picture is the lead installed render for that family, at the width of this page. Lines, Bars, Areas, Points, and Pie lead with the minimal constructor. The matching R and Python source is in the family section.

### Lines

![Lines](man/figures/readme-m6/lines-single-minimal-py.png)

A line keeps every supplied point. A missing y stays missing.

[Open Lines](#lines)

### Bars

![Bars](man/figures/readme-m6/bars-single-minimal-py.png)

Bars keep the supplied category order. Nothing is ranked unless you order the rows.

[Open Bars](#bars)

### Areas

![Areas](man/figures/readme-m6/areas-single-minimal-py.png)

An area is a line with a fill. The y values stay the values you supplied.

[Open Areas](#areas)

### Points

![Points](man/figures/readme-m6/points-single-minimal-py.png)

Points plot supplied coordinates. Color and size are columns, not computed scores.

[Open Points](#points)

### Pie

![Pie](man/figures/readme-m6/pie-minimal-py.png)

Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you.

[Open Pie](#pie)

### Funnel

![Funnel](man/figures/readme-m6/funnel-minimal-py.png)

Stage names are unique inside one funnel and the order stays as supplied unless you set sort. group and display build one funnel per group when the stages in that group are unique. Two separate stage lists still compose with Display.

[Open Funnel](#funnel)

### Gauge

![Gauge](man/figures/readme-m6/gauge-minimal-py.png)

One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent.

[Open Gauge](#gauge)

### Histogram

![Histogram](man/figures/readme-m6/histogram-minimal-py.png)

Bins are the lower, upper, and count you supply. The chart does not bin raw observations.

[Open Histogram](#histogram)

### Boxes

![Boxes](man/figures/readme-m6/boxes-minimal-py.png)

Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers.

[Open Boxes](#boxes)

### Distribution

![Distribution](man/figures/readme-m6/distribution-minimal-py.png)

A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. display="grid" builds one chart per series.

[Open Distribution](#distribution)

### Heatmap

![Heatmap](man/figures/readme-m6/heatmap-minimal-py.png)

Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers.

[Open Heatmap](#heatmap)

### Candles

![Candles](man/figures/readme-m6/candles-minimal-py.png)

Each category has one open, close, low, and high. The chart does not repair an incomplete session.

[Open Candles](#candles)

### Forest

![Forest](man/figures/readme-m6/forest-minimal-py.png)

Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated.

[Open Forest](#forest)

### Treemap and sunburst

![Treemap and sunburst](man/figures/readme-m6/treemap-minimal-py.png)

id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents.

[Open Treemap and sunburst](#hierarchy)

### Parallel coordinates

![Parallel coordinates](man/figures/readme-m6/parallel-minimal-py.png)

Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page.

[Open Parallel coordinates](#parallel)

### Diagnostics

![Diagnostics](man/figures/readme-m6/diagnostics-minimal-py.png)

Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model.

[Open Diagnostics](#diagnostics)

### Surface, points, and paths

![Surface, points, and paths](man/figures/readme-m6/surface-minimal-py.png)

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

[Open Surface, points, and paths](#surface)

### Planar vectors

![Planar vectors](man/figures/readme-m6/vectors-planar-py.png)

Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated.

[Open Planar vectors](#vectors)

### Ternary

![Ternary](man/figures/readme-m6/ternary-py.png)

a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them.

[Open Ternary](#ternary)

### Radar

![Radar](man/figures/readme-m6/radar-minimal-py.png)

One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized.

[Open Radar](#radar)

### Bar3D

![Bar3D](man/figures/readme-m6/bar3d-minimal-py.png)

Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned.

[Open Bar3D](#bar3d)

### Network and Sankey

![Network and Sankey](man/figures/readme-m6/network-minimal-py.png)

Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.

[Open Network and Sankey](#network)

### Chord

![Chord](man/figures/readme-m6/chord-minimal-py.png)

Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total.

[Open Chord](#chord)

### Calendar

![Calendar](man/figures/readme-m6/calendar-minimal-py.png)

Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day.

[Open Calendar](#calendar)

### Tree

![Tree](man/figures/readme-m6/tree-minimal-py.png)

id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial.

[Open Tree](#tree)

### Scene

![Scene](man/figures/readme-m6/scene-minimal-py.png)

A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.

[Open Scene](#scene)

### Transitions

![Transitions](man/figures/readme-m6/transitions-minimal-py.png)

The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart.

[Open Transitions](#transitions)

### Evolution

![Evolution](man/figures/readme-m6/evolution-minimal-py.png)

Playback walks supplied states. time and keys are required. The player does not interpolate a new observation.

[Open Evolution](#evolution)

### World

![World](man/figures/readme-m6/world-minimal-py.png)

A world binds one supplied table to ordinary chart templates and returns a display. Templates must be retained charts, not displays.

[Open World](#world)

### Display, tabs, and sections

![Display, tabs, and sections](man/figures/readme-m6/display-minimal-py.png)

Display places charts you already built. Tabs and sections keep those same charts. relayout and vi_relayout change placement on the retained object. A running session can apply that placement without rebuilding the charts.

[Open Display, tabs, and sections](#composition)

### Lifecycle, discovery, parameters, and themes

![Lifecycle, discovery, parameters, and themes](man/figures/readme-m6/lifecycle-py.png)

The same chart object is what you customize, save, and reopen.

[Open Lifecycle, discovery, parameters, and themes](#lifecycle)

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Start here

<a id="start-here"></a>

A line needs a table, an x column, and a y column. The block below builds one year of counter takings, prints that table, and draws it. The title is yours. Omit theme and the installed design is nocturne.

**Python / Polars**

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings")
```

![Lines, one series, Python](man/figures/readme-m6/lines-single-minimal-py.png)

**R / data.table**

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings")
```

![Lines, one series, R](man/figures/readme-m6/lines-single-minimal-r.png)

## Three levels of control

<a id="three-levels"></a>
<a id="levels"></a>

The first call above is the whole of level one: name the table and the columns. Omit `theme` and both languages apply the installed design `nocturne`. Pass `theme="studio"`, `theme="editorial"`, or another registry name when you want that design instead. The legacy presets `report`, `midnight`, `paper`, and `presentation` apply in R only when you pass them. Python raises `VI_DESIGN` for those names.

Level two is a retained edit. `customize` / `vi_customize` changes the title, axis names, legend, zoom, labels, font, or theme on the chart you already hold. `spec` / `vi_spec` records the same construction. `from_spec` / `vi_spec_render` builds it again from that record, and the chart can still be customized.

Level three is the native ECharts option. `native` merges real fields such as `legend.itemGap` and `tooltip.confine`. A later `customize` still edits the retained chart. A name that is not an ECharts field is documented under [Parameter discovery](#parameter-discovery). It is not the way to set a legend or a tooltip. `Chart` / `vi_chart` is the escape hatch when you already hold an option.

`group` and `display` belong to level one. They choose series in one chart, or one independent chart per group, when the chart is built. `customize` does not repartition it. `Display`, `Tabs`, and `Sections` place charts you already built. `chart.update` / `vi_update` replaces the retained table. A browser session can push that chart. Those calls are in [Composition and display](#composition) and [Customization and advanced APIs](#advanced).

<details>
<summary>Retained labels, legend, zoom, and theme</summary>

customize and vi_customize edit the retained chart. The series are not rebuilt from the table.

Capability `customize`. API: `Lines`, `customize`, `vi_customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings")
chart = chart.customize(x_label="Month", y_label="Takings", legend="bottom", zoom=True, theme="editorial")
```

![Retained labels, legend, zoom, and theme, Python / Polars](man/figures/readme-m6/api-level-customize-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings")
chart <- vi_customize(chart, x_label="Month", y_label="Takings", legend="bottom", zoom=TRUE, theme="editorial")
```

![Retained labels, legend, zoom, and theme, R / data.table](man/figures/readme-m6/api-level-customize-r.png)

</details>

[Chart gallery](#chart-gallery) · [Three levels of control](#levels) · [API index](#public-api-index)

</details>

<details>
<summary>The same chart as a specification</summary>

spec and vi_spec record the construction. from_spec and vi_spec_render build the chart. Python uses the installed registry when designs is omitted. R passes designs=vi_designs() when the specification names a registry theme. The following customize is the same retained edit as the previous example.

Capability `spec`. API: `spec`, `from_spec`, `vi_spec`, `vi_spec_render`, `customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
recipe = vi.spec("Lines", data="sales", mapping={"x": "month", "y": "amount"}, args={"title": "Counter takings"}, design="nocturne")
chart = vi.from_spec(recipe, {"sales": sales})
chart = chart.customize(y_label="Takings")
```

![The same chart as a specification, Python / Polars](man/figures/readme-m6/api-level-spec-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
recipe <- vi_spec("Lines", data="sales", mapping=list(x="month", y="amount"), args=list(title="Counter takings"), design="nocturne")
chart <- vi_spec_render(recipe, data=list(sales=sales), designs=vi_designs(), render=FALSE)
chart <- vi_customize(chart, y_label="Takings")
```

![The same chart as a specification, R / data.table](man/figures/readme-m6/api-level-spec-r.png)

</details>

[Chart gallery](#chart-gallery) · [Three levels of control](#levels) · [API index](#public-api-index)

</details>

<details>
<summary>Native legend gap, then a retained legend move</summary>

legend.itemGap and tooltip.confine are ECharts fields. The legend move afterwards does not rebuild the line.

Capability `native`. API: `Lines`, `customize`, `vi_customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})
chart = chart.customize(y_label="Takings", legend="bottom")
```

![Native legend gap, then a retained legend move, Python / Polars](man/figures/readme-m6/api-level-native-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings", native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))
chart <- vi_customize(chart, y_label="Takings", legend="bottom")
```

![Native legend gap, then a retained legend move, R / data.table](man/figures/readme-m6/api-level-native-r.png)

</details>

[Chart gallery](#chart-gallery) · [Three levels of control](#levels) · [API index](#public-api-index)

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Foundational visualizations

<a id="foundational"></a>

Lines, bars, areas, points, pies, funnels, and gauges. These are the ordinary first calls: a table, the columns, and a title.

[Lines](#lines) [Bars](#bars) [Areas](#areas) [Points](#points) [Pie](#pie) [Funnel](#funnel) [Gauge](#gauge)

<a id="lines"></a>

<details>
<summary>Lines</summary>

A line keeps every supplied point. A missing y stays missing.

<details>
<summary>Single series, minimal</summary>

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings")
```

![Single series, minimal, Python / Polars](man/figures/readme-m6/lines-single-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings")
```

![Single series, minimal, R / data.table](man/figures/readme-m6/lines-single-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Single series, labeled</summary>

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", x_label="Month", y_label="Takings", labels=True)
```

![Single series, labeled, Python / Polars](man/figures/readme-m6/lines-single-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings", x_label="Month", y_label="Takings", labels=TRUE)
```

![Single series, labeled, R / data.table](man/figures/readme-m6/lines-single-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. customize then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

Capability `lines`. API: `Lines`, `customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", theme="editorial", x_label="Month", y_label="Takings", zoom=True,
    native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})
chart = chart.customize(legend="bottom")
```

![Theme, zoom, and a native legend gap, Python / Polars](man/figures/readme-m6/lines-single-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings", theme="editorial", x_label="Month", y_label="Takings", zoom=TRUE,
  native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))
chart <- vi_customize(chart, legend="bottom")
```

![Theme, zoom, and a native legend gap, R / data.table](man/figures/readme-m6/lines-single-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, minimal</summary>

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", title="By counter")
```

![Grouped series, minimal, Python / Polars](man/figures/readme-m6/lines-grouped-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", title="By counter")
```

![Grouped series, minimal, R / data.table](man/figures/readme-m6/lines-grouped-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y=["amount", "plan"], title="Takings and plan", legend="bottom")
```

![Several measures, or a grouped legend, Python / Polars](man/figures/readme-m6/lines-grouped-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y=c("amount", "plan"), title="Takings and plan", legend="bottom")
```

![Several measures, or a grouped legend, R / data.table](man/figures/readme-m6/lines-grouped-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, stacked or layered</summary>

Capability `lines`. API: `Lines`, `layer`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", smooth=True, line_width=4, theme="editorial", title="By counter")
```

![Grouped series, stacked or layered, Python / Polars](man/figures/readme-m6/lines-grouped-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", smooth=TRUE, line_width=4, theme="editorial", title="By counter")
```

![Grouped series, stacked or layered, R / data.table](man/figures/readme-m6/lines-grouped-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>One chart per counter</summary>

group names the column. display="grid" builds one independent chart per observed level. It does not aggregate.

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", display="grid", title="Counter takings")
```

![One chart per counter, Python / Polars](man/figures/readme-m6/lines-facet-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", display="grid", title="Counter takings")
```

![One chart per counter, R / data.table](man/figures/readme-m6/lines-facet-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Three columns of independent charts</summary>

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", display={"type": "grid", "columns": 3}, title="Counter takings", y_label="Takings")
```

![Three columns of independent charts, Python / Polars](man/figures/readme-m6/lines-facet-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", display=list(type="grid", columns=3), title="Counter takings", y_label="Takings")
```

![Three columns of independent charts, R / data.table](man/figures/readme-m6/lines-facet-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Independent charts, one column</summary>

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", display={"type": "grid", "columns": 1, "gap": 12}, title="Counter takings", theme="aurora", zoom=True)
```

![Independent charts, one column, Python / Polars](man/figures/readme-m6/lines-facet-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", display=list(type="grid", columns=1, gap=12), title="Counter takings", theme="aurora", zoom=TRUE)
```

![Independent charts, one column, R / data.table](man/figures/readme-m6/lines-facet-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Independent charts in tabs</summary>

Each tab is its own chart, with its own zoom, legend, and toolbox.

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", display="tabs", title="Counter takings")
```

![Independent charts in tabs, Python / Polars](man/figures/readme-m6/lines-display-tabs-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", display="tabs", title="Counter takings")
```

![Independent charts in tabs, R / data.table](man/figures/readme-m6/lines-display-tabs-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Independent charts in sections</summary>

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", display="sections", title="Counter takings")
```

![Independent charts in sections, Python / Polars](man/figures/readme-m6/lines-display-sections-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", display="sections", title="Counter takings")
```

![Independent charts in sections, R / data.table](man/figures/readme-m6/lines-display-sections-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>Asymmetric responsive layout</summary>

The layout names are the group levels. At 700px the span clears and the three charts stack.

Capability `lines`. API: `Lines`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Lines(data=sales_region, x="month", y="amount", group="region", title="Counter takings",
    display={"type": "grid", "layout": ["Harbor Harbor", "Market Garden"], "widths": [2, 1], "breakpoints": {700: ["Harbor", "Market", "Garden"]}})
```

![Asymmetric responsive layout, Python / Polars](man/figures/readme-m6/lines-display-layout-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Lines(sales_region, x="month", y="amount", group="region", title="Counter takings",
  display=list(type="grid", layout=c("Harbor Harbor", "Market Garden"), widths=c(2, 1), breakpoints=list("700"=c("Harbor", "Market", "Garden"))))
```

![Asymmetric responsive layout, R / data.table](man/figures/readme-m6/lines-display-layout-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

<details>
<summary>A second measure as a layer</summary>

A layer adds a measure. R refuses layers on a long grouped chart. Group the counters in the grouped example, or add the layer on one series as shown here.

Capability `lines`. API: `Lines`, `layer`, `vi_layer`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", layers=[vi.layer("plan", type="line", line_type="dashed", name="Plan")], title="Takings and plan")
```

![A second measure as a layer, Python / Polars](man/figures/readme-m6/lines-layer-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", layers=list(vi_layer("plan", type="line", line_type="dashed", name="Plan")), title="Takings and plan")
```

![A second measure as a layer, R / data.table](man/figures/readme-m6/lines-layer-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lines](#lines) · [API index](#public-api-index)

</details>

</details>

<a id="bars"></a>

<details>
<summary>Bars</summary>

Bars keep the supplied category order. Nothing is ranked unless you order the rows.

<details>
<summary>Single series, minimal</summary>

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Bars(data=sales, x="month", y="amount", title="Counter takings")
```

![Single series, minimal, Python / Polars](man/figures/readme-m6/bars-single-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Bars(sales, x="month", y="amount", title="Counter takings")
```

![Single series, minimal, R / data.table](man/figures/readme-m6/bars-single-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Single series, labeled</summary>

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Bars(data=sales, x="month", y="amount", title="Counter takings", x_label="Month", y_label="Takings", labels=True)
```

![Single series, labeled, Python / Polars](man/figures/readme-m6/bars-single-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Bars(sales, x="month", y="amount", title="Counter takings", x_label="Month", y_label="Takings", labels=TRUE)
```

![Single series, labeled, R / data.table](man/figures/readme-m6/bars-single-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. customize then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

Capability `bars`. API: `Bars`, `customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Bars(data=sales, x="month", y="amount", title="Counter takings", theme="editorial", x_label="Month", y_label="Takings", zoom=True,
    native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})
chart = chart.customize(legend="bottom")
```

![Theme, zoom, and a native legend gap, Python / Polars](man/figures/readme-m6/bars-single-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Bars(sales, x="month", y="amount", title="Counter takings", theme="editorial", x_label="Month", y_label="Takings", zoom=TRUE,
  native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))
chart <- vi_customize(chart, legend="bottom")
```

![Theme, zoom, and a native legend gap, R / data.table](man/figures/readme-m6/bars-single-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, minimal</summary>

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Bars(data=sales_region, x="month", y="amount", group="region", title="By counter")
```

![Grouped series, minimal, Python / Polars](man/figures/readme-m6/bars-grouped-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Bars(sales_region, x="month", y="amount", group="region", title="By counter")
```

![Grouped series, minimal, R / data.table](man/figures/readme-m6/bars-grouped-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Bars(data=sales, x="month", y=["amount", "plan"], title="Takings and plan", legend="bottom")
```

![Several measures, or a grouped legend, Python / Polars](man/figures/readme-m6/bars-grouped-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Bars(sales, x="month", y=c("amount", "plan"), title="Takings and plan", legend="bottom")
```

![Several measures, or a grouped legend, R / data.table](man/figures/readme-m6/bars-grouped-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, stacked or layered</summary>

Capability `bars`. API: `Bars`, `layer`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Bars(data=sales_region, x="month", y="amount", group="region", stacked=True, title="Stacked counters", theme="ink")
```

![Grouped series, stacked or layered, Python / Polars](man/figures/readme-m6/bars-grouped-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Bars(sales_region, x="month", y="amount", group="region", stack="total", title="Stacked counters", theme="ink")
```

![Grouped series, stacked or layered, R / data.table](man/figures/readme-m6/bars-grouped-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>One chart per counter</summary>

group names the column. display="grid" builds one independent chart per observed level. It does not aggregate.

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Bars(data=sales_region, x="month", y="amount", group="region", display="grid", title="Counter takings")
```

![One chart per counter, Python / Polars](man/figures/readme-m6/bars-facet-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Bars(sales_region, x="month", y="amount", group="region", display="grid", title="Counter takings")
```

![One chart per counter, R / data.table](man/figures/readme-m6/bars-facet-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Two columns of independent charts</summary>

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Bars(data=sales_region, x="month", y="amount", group="region", display={"type": "grid", "columns": 2}, title="Counter takings", y_label="Takings")
```

![Two columns of independent charts, Python / Polars](man/figures/readme-m6/bars-facet-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Bars(sales_region, x="month", y="amount", group="region", display=list(type="grid", columns=2), title="Counter takings", y_label="Takings")
```

![Two columns of independent charts, R / data.table](man/figures/readme-m6/bars-facet-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

<details>
<summary>Independent charts, one column</summary>

Capability `bars`. API: `Bars`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Bars(data=sales_region, x="month", y="amount", group="region", display={"type": "grid", "columns": 1, "gap": 12}, title="Counter takings", theme="aurora", zoom=True)
```

![Independent charts, one column, Python / Polars](man/figures/readme-m6/bars-facet-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Bars(sales_region, x="month", y="amount", group="region", display=list(type="grid", columns=1, gap=12), title="Counter takings", theme="aurora", zoom=TRUE)
```

![Independent charts, one column, R / data.table](man/figures/readme-m6/bars-facet-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bars](#bars) · [API index](#public-api-index)

</details>

</details>

<a id="areas"></a>

<details>
<summary>Areas</summary>

An area is a line with a fill. The y values stay the values you supplied.

<details>
<summary>Single series, minimal</summary>

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Areas(data=sales, x="month", y="amount", title="Counter takings")
```

![Single series, minimal, Python / Polars](man/figures/readme-m6/areas-single-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Areas(sales, x="month", y="amount", title="Counter takings")
```

![Single series, minimal, R / data.table](man/figures/readme-m6/areas-single-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Single series, labeled</summary>

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Areas(data=sales, x="month", y="amount", title="Counter takings", x_label="Month", y_label="Takings", labels=True)
```

![Single series, labeled, Python / Polars](man/figures/readme-m6/areas-single-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Areas(sales, x="month", y="amount", title="Counter takings", x_label="Month", y_label="Takings", labels=TRUE)
```

![Single series, labeled, R / data.table](man/figures/readme-m6/areas-single-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. customize then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

Capability `areas`. API: `Areas`, `customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Areas(data=sales, x="month", y="amount", title="Counter takings", theme="editorial", x_label="Month", y_label="Takings", zoom=True,
    native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})
chart = chart.customize(legend="bottom")
```

![Theme, zoom, and a native legend gap, Python / Polars](man/figures/readme-m6/areas-single-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Areas(sales, x="month", y="amount", title="Counter takings", theme="editorial", x_label="Month", y_label="Takings", zoom=TRUE,
  native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))
chart <- vi_customize(chart, legend="bottom")
```

![Theme, zoom, and a native legend gap, R / data.table](man/figures/readme-m6/areas-single-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, minimal</summary>

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Areas(data=sales_region, x="month", y="amount", group="region", title="By counter")
```

![Grouped series, minimal, Python / Polars](man/figures/readme-m6/areas-grouped-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Areas(sales_region, x="month", y="amount", group="region", title="By counter")
```

![Grouped series, minimal, R / data.table](man/figures/readme-m6/areas-grouped-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Areas(data=sales, x="month", y=["amount", "plan"], title="Takings and plan", legend="bottom")
```

![Several measures, or a grouped legend, Python / Polars](man/figures/readme-m6/areas-grouped-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Areas(sales, x="month", y=c("amount", "plan"), title="Takings and plan", legend="bottom")
```

![Several measures, or a grouped legend, R / data.table](man/figures/readme-m6/areas-grouped-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, stacked or layered</summary>

Capability `areas`. API: `Areas`, `layer`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Areas(data=sales_region, x="month", y="amount", group="region", stacked=True, fill_opacity=0.45, title="Stacked counters", theme="ink")
```

![Grouped series, stacked or layered, Python / Polars](man/figures/readme-m6/areas-grouped-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Areas(sales_region, x="month", y="amount", group="region", stack="total", fill_opacity=0.45, title="Stacked counters", theme="ink")
```

![Grouped series, stacked or layered, R / data.table](man/figures/readme-m6/areas-grouped-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>One chart per counter</summary>

group names the column. display="grid" builds one independent chart per observed level. It does not aggregate.

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Areas(data=sales_region, x="month", y="amount", group="region", display="grid", title="Counter takings")
```

![One chart per counter, Python / Polars](man/figures/readme-m6/areas-facet-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Areas(sales_region, x="month", y="amount", group="region", display="grid", title="Counter takings")
```

![One chart per counter, R / data.table](man/figures/readme-m6/areas-facet-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Two columns of independent charts</summary>

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Areas(data=sales_region, x="month", y="amount", group="region", display={"type": "grid", "columns": 2}, title="Counter takings", y_label="Takings")
```

![Two columns of independent charts, Python / Polars](man/figures/readme-m6/areas-facet-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Areas(sales_region, x="month", y="amount", group="region", display=list(type="grid", columns=2), title="Counter takings", y_label="Takings")
```

![Two columns of independent charts, R / data.table](man/figures/readme-m6/areas-facet-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

<details>
<summary>Independent charts, one column</summary>

Capability `areas`. API: `Areas`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales_region = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul", "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct", "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0, 30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0, 30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0, 24.0, 28.0, 15.0, 38.0, 35.0, 26.0],
})
print(sales_region)
chart = vi.Areas(data=sales_region, x="month", y="amount", group="region", display={"type": "grid", "columns": 1, "gap": 12}, title="Counter takings", theme="aurora", zoom=True)
```

![Independent charts, one column, Python / Polars](man/figures/readme-m6/areas-facet-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales_region <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jul","Jul","Jul","Aug","Aug","Aug","Sep","Sep","Sep","Oct","Oct","Oct","Nov","Nov","Nov","Dec","Dec","Dec"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,16,22,14,22,26,18,28,30,21,34,33,24,40,36,27,46,39,30,44,38,28,36,34,22,30,31,18,24,28,15,38,35,26))
print(sales_region)
chart <- Areas(sales_region, x="month", y="amount", group="region", display=list(type="grid", columns=1, gap=12), title="Counter takings", theme="aurora", zoom=TRUE)
```

![Independent charts, one column, R / data.table](man/figures/readme-m6/areas-facet-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Areas](#areas) · [API index](#public-api-index)

</details>

</details>

<a id="points"></a>

<details>
<summary>Points</summary>

Points plot supplied coordinates. Color and size are columns, not computed scores.

<details>
<summary>Single series, minimal</summary>

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", title="Tickets and plan")
```

![Single series, minimal, Python / Polars](man/figures/readme-m6/points-single-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", title="Tickets and plan")
```

![Single series, minimal, R / data.table](man/figures/readme-m6/points-single-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Single series, labeled</summary>

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", color_by="region", size_by="amount", title="Tickets and plan", x_label="Ticket", y_label="Plan")
```

![Single series, labeled, Python / Polars](man/figures/readme-m6/points-single-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", color_by="region", size_by="amount", title="Tickets and plan", x_label="Ticket", y_label="Plan")
```

![Single series, labeled, R / data.table](man/figures/readme-m6/points-single-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Theme, zoom, and a native legend gap</summary>

legend.itemGap and tooltip.confine are ECharts fields. customize then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

Capability `points`. API: `Points`, `customize`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", title="Tickets and plan", theme="editorial", x_label="Ticket", y_label="Plan", zoom=True,
    native={"legend": {"itemGap": 28}, "tooltip": {"confine": True}})
chart = chart.customize(legend="bottom")
```

![Theme, zoom, and a native legend gap, Python / Polars](man/figures/readme-m6/points-single-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", title="Tickets and plan", theme="editorial", x_label="Ticket", y_label="Plan", zoom=TRUE,
  native=list(legend=list(itemGap=28), tooltip=list(confine=TRUE)))
chart <- vi_customize(chart, legend="bottom")
```

![Theme, zoom, and a native legend gap, R / data.table](man/figures/readme-m6/points-single-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, minimal</summary>

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", group="region", title="By counter")
```

![Grouped series, minimal, Python / Polars](man/figures/readme-m6/points-grouped-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", group="region", title="By counter")
```

![Grouped series, minimal, R / data.table](man/figures/readme-m6/points-grouped-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Several measures, or a grouped legend</summary>

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", group="region", title="By counter", legend="right", symbol_size=16)
```

![Several measures, or a grouped legend, Python / Polars](man/figures/readme-m6/points-grouped-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", group="region", title="By counter", legend="right", symbol_size=16)
```

![Several measures, or a grouped legend, R / data.table](man/figures/readme-m6/points-grouped-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Grouped series, stacked or layered</summary>

Capability `points`. API: `Points`, `layer`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", group="region", title="By counter", theme="editorial", zoom=True)
```

![Grouped series, stacked or layered, Python / Polars](man/figures/readme-m6/points-grouped-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", group="region", title="By counter", theme="editorial", zoom=TRUE)
```

![Grouped series, stacked or layered, R / data.table](man/figures/readme-m6/points-grouped-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>One chart per counter</summary>

group names the column. display="grid" builds one independent chart per observed level. It does not aggregate.

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", group="region", display="grid", title="Tickets and plan")
```

![One chart per counter, Python / Polars](man/figures/readme-m6/points-facet-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", group="region", display="grid", title="Tickets and plan")
```

![One chart per counter, R / data.table](man/figures/readme-m6/points-facet-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Two columns of independent charts</summary>

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", group="region", display={"type": "grid", "columns": 2}, title="Tickets and plan", y_label="Plan")
```

![Two columns of independent charts, Python / Polars](man/figures/readme-m6/points-facet-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", group="region", display=list(type="grid", columns=2), title="Tickets and plan", y_label="Plan")
```

![Two columns of independent charts, R / data.table](man/figures/readme-m6/points-facet-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

<details>
<summary>Independent charts, one column</summary>

Capability `points`. API: `Points`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = vi.Points(data=orders, x="amount", y="plan", group="region", display={"type": "grid", "columns": 1, "gap": 12}, title="Tickets and plan", theme="aurora", zoom=True)
```

![Independent charts, one column, Python / Polars](man/figures/readme-m6/points-facet-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
orders <- data.table(region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"), amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27), plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24))
print(orders)
chart <- Points(orders, x="amount", y="plan", group="region", display=list(type="grid", columns=1, gap=12), title="Tickets and plan", theme="aurora", zoom=TRUE)
```

![Independent charts, one column, R / data.table](man/figures/readme-m6/points-facet-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Points](#points) · [API index](#public-api-index)

</details>

</details>

<a id="pie"></a>

<details>
<summary>Pie</summary>

Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you.

<details>
<summary>Slices</summary>

Capability `pie`. API: `Pie`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
pie = pl.DataFrame({"name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"], "n": [86.0, 54.0, 41.0, 63.0, 22.0, 14.0]})
print(pie)
chart = vi.Pie(data=pie, label="name", value="n", title="Counter mix")
```

![Slices, Python / Polars](man/figures/readme-m6/pie-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
pie <- data.table(name=c("Espresso","Tea","Pastry","Lunch","Retail","Other"), n=c(86,54,41,63,22,14))
print(pie)
chart <- Pie(pie, label="name", value="n", title="Counter mix")
```

![Slices, R / data.table](man/figures/readme-m6/pie-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Pie](#pie) · [API index](#public-api-index)

</details>

<details>
<summary>Donut</summary>

Capability `pie`. API: `Pie`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
pie = pl.DataFrame({"name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"], "n": [86.0, 54.0, 41.0, 63.0, 22.0, 14.0]})
print(pie)
chart = vi.Pie(data=pie, label="name", value="n", hole=0.55, title="Counter mix")
```

![Donut, Python / Polars](man/figures/readme-m6/pie-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
pie <- data.table(name=c("Espresso","Tea","Pastry","Lunch","Retail","Other"), n=c(86,54,41,63,22,14))
print(pie)
chart <- Pie(pie, label="name", value="n", hole=0.55, title="Counter mix")
```

![Donut, R / data.table](man/figures/readme-m6/pie-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Pie](#pie) · [API index](#public-api-index)

</details>

<details>
<summary>Rose, one chart per desk</summary>

A pie keeps each group in its own chart. rose is area or radius. Slice names stay unique inside a desk.

Capability `pie`. API: `Pie`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
pie_desk = pl.DataFrame({
    "name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other", "Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "n": [40.0, 28.0, 18.0, 32.0, 10.0, 6.0, 46.0, 26.0, 23.0, 31.0, 12.0, 8.0],
    "desk": ["Front", "Front", "Front", "Front", "Front", "Front", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio"],
})
print(pie_desk)
chart = vi.Pie(data=pie_desk, label="name", value="n", rose="area", title="Counter mix", group="desk", display="grid")
```

![Rose, one chart per desk, Python / Polars](man/figures/readme-m6/pie-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
pie_desk <- data.table(name=c("Espresso","Tea","Pastry","Lunch","Retail","Other","Espresso","Tea","Pastry","Lunch","Retail","Other"), n=c(40,28,18,32,10,6,46,26,23,31,12,8), desk=c("Front","Front","Front","Front","Front","Front","Patio","Patio","Patio","Patio","Patio","Patio"))
print(pie_desk)
chart <- Pie(pie_desk, label="name", value="n", rose="area", title="Counter mix", group="desk", display="grid")
```

![Rose, one chart per desk, R / data.table](man/figures/readme-m6/pie-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Pie](#pie) · [API index](#public-api-index)

</details>

</details>

<a id="funnel"></a>

<details>
<summary>Funnel</summary>

Stage names are unique inside one funnel and the order stays as supplied unless you set sort. group and display build one funnel per group when the stages in that group are unique. Two separate stage lists still compose with Display.

<details>
<summary>Supplied stage order</summary>

Capability `funnel`. API: `Funnel`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
print(funnel_a)
chart = vi.Funnel(data=funnel_a, label="stage", value="n", title="Visits to commits")
```

![Supplied stage order, Python / Polars](man/figures/readme-m6/funnel-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
funnel_a <- data.table(stage=c("Visit","Inquire","Propose","Revise","Commit"), n=c(120,74,41,28,16))
print(funnel_a)
chart <- Funnel(funnel_a, label="stage", value="n", title="Visits to commits")
```

![Supplied stage order, R / data.table](man/figures/readme-m6/funnel-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Funnel](#funnel) · [API index](#public-api-index)

</details>

<details>
<summary>Sort descending</summary>

Capability `funnel`. API: `Funnel`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
print(funnel_a)
chart = vi.Funnel(data=funnel_a, label="stage", value="n", sort="descending", title="Visits to commits")
```

![Sort descending, Python / Polars](man/figures/readme-m6/funnel-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
funnel_a <- data.table(stage=c("Visit","Inquire","Propose","Revise","Commit"), n=c(120,74,41,28,16))
print(funnel_a)
chart <- Funnel(funnel_a, label="stage", value="n", sort="descending", title="Visits to commits")
```

![Sort descending, R / data.table](man/figures/readme-m6/funnel-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Funnel](#funnel) · [API index](#public-api-index)

</details>

<details>
<summary>Two funnels in one display</summary>

Capability `funnel`. API: `Funnel`, `Display`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
funnel_b = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [90.0, 60.0, 33.0, 20.0, 11.0]})
print(funnel_a)
print(funnel_b)
chart = vi.Display(vi.Funnel(data=funnel_a, label="stage", value="n", title="Front"), vi.Funnel(data=funnel_b, label="stage", value="n", title="Patio"), columns=2, titles=["Front", "Patio"])
```

![Two funnels in one display, Python / Polars](man/figures/readme-m6/funnel-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
funnel_a <- data.table(stage=c("Visit","Inquire","Propose","Revise","Commit"), n=c(120,74,41,28,16))
funnel_b <- data.table(stage=c("Visit","Inquire","Propose","Revise","Commit"), n=c(90,60,33,20,11))
print(funnel_a)
print(funnel_b)
chart <- Display(Funnel(funnel_a, label="stage", value="n", title="Front"), Funnel(funnel_b, label="stage", value="n", title="Patio"), columns=2)
```

![Two funnels in one display, R / data.table](man/figures/readme-m6/funnel-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Funnel](#funnel) · [API index](#public-api-index)

</details>

</details>

<a id="gauge"></a>

<details>
<summary>Gauge</summary>

One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent.

<details>
<summary>One reading</summary>

Capability `gauge`. API: `Gauge`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
gauge = pl.DataFrame({"name": ["Roaster"], "reading": [72.0]})
print(gauge)
chart = vi.Gauge(data=gauge, value="reading", label="name", min=0, max=100, title="Roaster")
```

![One reading, Python / Polars](man/figures/readme-m6/gauge-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
gauge <- data.table(name="Roaster", reading=72)
print(gauge)
chart <- Gauge(gauge, value="reading", label="name", min=0, max=100, title="Roaster")
```

![One reading, R / data.table](man/figures/readme-m6/gauge-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Gauge](#gauge) · [API index](#public-api-index)

</details>

<details>
<summary>Two readings become two gauges</summary>

Several rows return a display of one gauge each.

Capability `gauge`. API: `Gauge`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
gauges = pl.DataFrame({"name": ["Roaster", "Bar"], "reading": [72.0, 64.0]})
print(gauges)
chart = vi.Gauge(data=gauges, value="reading", label="name", min=0, max=100, title="Stations")
```

![Two readings become two gauges, Python / Polars](man/figures/readme-m6/gauge-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
gauges <- data.table(name=c("Roaster","Bar"), reading=c(72,64))
print(gauges)
chart <- Gauge(gauges, value="reading", label="name", min=0, max=100, title="Stations")
```

![Two readings become two gauges, R / data.table](man/figures/readme-m6/gauge-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Gauge](#gauge) · [API index](#public-api-index)

</details>

<details>
<summary>Native axis detail on one gauge</summary>

Capability `gauge`. API: `Gauge`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
gauge = pl.DataFrame({"name": ["Roaster"], "reading": [72.0]})
print(gauge)
chart = vi.Gauge(data=gauge, value="reading", label="name", min=0, max=100, title="Roaster", native={"series": [{"axisLine": {"lineStyle": {"width": 14}}}]})
```

![Native axis detail on one gauge, Python / Polars](man/figures/readme-m6/gauge-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
gauge <- data.table(name="Roaster", reading=72)
print(gauge)
chart <- Gauge(gauge, value="reading", label="name", min=0, max=100, title="Roaster", native=list(series=list(list(axisLine=list(lineStyle=list(width=14))))))
```

![Native axis detail on one gauge, R / data.table](man/figures/readme-m6/gauge-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Gauge](#gauge) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Statistical and distribution visualizations

<a id="statistical"></a>

Histograms, supplied curves, boxes, forests, and diagnostics. The numbers are the ones you supply. The chart does not bin, estimate, or recalculate an interval.

[Histogram](#histogram) [Distribution](#distribution) [Boxes](#boxes) [Forest](#forest) [Diagnostics](#diagnostics)

<a id="histogram"></a>

<details>
<summary>Histogram</summary>

Bins are the lower, upper, and count you supply. The chart does not bin raw observations.

<details>
<summary>Supplied bins</summary>

Capability `histogram`. API: `Histogram`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
hist = pl.DataFrame({"lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0], "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], "count": [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0]})
print(hist)
chart = vi.Histogram(data=hist, lower="lower", upper="upper", count="count", title="Counts")
```

![Supplied bins, Python / Polars](man/figures/readme-m6/histogram-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
hist <- data.table(lower=c(0,10,20,30,40,50,60,70), upper=c(10,20,30,40,50,60,70,80), count=c(6,14,28,36,31,18,9,4))
print(hist)
chart <- Histogram(hist, lower="lower", upper="upper", count="count", title="Counts")
```

![Supplied bins, R / data.table](man/figures/readme-m6/histogram-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Histogram](#histogram) · [API index](#public-api-index)

</details>

<details>
<summary>Title and axis names</summary>

Capability `histogram`. API: `Histogram`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
hist = pl.DataFrame({"lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0], "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], "count": [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0]})
print(hist)
chart = vi.Histogram(data=hist, lower="lower", upper="upper", count="count", title="Counts").customize(x_label="Bin", y_label="Count")
```

![Title and axis names, Python / Polars](man/figures/readme-m6/histogram-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
hist <- data.table(lower=c(0,10,20,30,40,50,60,70), upper=c(10,20,30,40,50,60,70,80), count=c(6,14,28,36,31,18,9,4))
print(hist)
chart <- vi_customize(Histogram(hist, lower="lower", upper="upper", count="count", title="Counts"), x_label="Bin", y_label="Count")
```

![Title and axis names, R / data.table](man/figures/readme-m6/histogram-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Histogram](#histogram) · [API index](#public-api-index)

</details>

<details>
<summary>One histogram per site</summary>

Bins stay the supplied edges and counts. Each site is its own chart.

Capability `histogram`. API: `Histogram`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
hist_site = pl.DataFrame({
    "lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
    "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
    "count": [4.0, 11.0, 22.0, 30.0, 24.0, 14.0, 7.0, 3.0, 8.0, 16.0, 26.0, 28.0, 22.0, 12.0, 6.0, 2.0],
    "site": ["North", "North", "North", "North", "North", "North", "North", "North", "South", "South", "South", "South", "South", "South", "South", "South"],
})
print(hist_site)
chart = vi.Histogram(data=hist_site, lower="lower", upper="upper", count="count", title="Counts", group="site", display="grid")
```

![One histogram per site, Python / Polars](man/figures/readme-m6/histogram-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
hist_site <- data.table(lower=c(0,10,20,30,40,50,60,70,0,10,20,30,40,50,60,70), upper=c(10,20,30,40,50,60,70,80,10,20,30,40,50,60,70,80), count=c(4,11,22,30,24,14,7,3,8,16,26,28,22,12,6,2), site=c("North","North","North","North","North","North","North","North","South","South","South","South","South","South","South","South"))
print(hist_site)
chart <- Histogram(hist_site, lower="lower", upper="upper", count="count", title="Counts", group="site", display="grid")
```

![One histogram per site, R / data.table](man/figures/readme-m6/histogram-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Histogram](#histogram) · [API index](#public-api-index)

</details>

</details>

<a id="distribution"></a>

<details>
<summary>Distribution</summary>

A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. display="grid" builds one chart per series.

<details>
<summary>One supplied curve</summary>

Capability `distribution`. API: `Distribution`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
dens = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0], "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04]})
print(dens)
chart = vi.Distribution(data=dens, x="x", y="y", kind="density", title="Curve")
```

![One supplied curve, Python / Polars](man/figures/readme-m6/distribution-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
dens <- data.table(x=c(0,1,2,3,4,5,6,7,8,9,10,11,12), y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04))
print(dens)
chart <- Distribution(dens, x="x", y="y", kind="density", title="Curve")
```

![One supplied curve, R / data.table](man/figures/readme-m6/distribution-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Distribution](#distribution) · [API index](#public-api-index)

</details>

<details>
<summary>Overlaid curves</summary>

Both languages overlay the supplied series. Nothing is smoothed or estimated.

Capability `distribution`. API: `Distribution`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
dens_series = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0],
    "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06, 0.04, 0.03],
    "series": ["Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening"],
})
print(dens_series)
chart = vi.Distribution(data=dens_series, x="x", y="y", group="series", kind="density", title="Curves")
```

![Overlaid curves, Python / Polars](man/figures/readme-m6/distribution-group-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
dens_series <- data.table(x=c(0,1,2,3,4,5,6,7,8,9,10,11,12,0,1,2,3,4,5,6,7,8,9,10,11,12), y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04,0.08,0.18,0.32,0.48,0.58,0.52,0.36,0.22,0.12,0.08,0.06,0.04,0.03), series=c("Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening"))
print(dens_series)
chart <- Distribution(dens_series, x="x", y="y", group="series", kind="density", title="Curves")
```

![Overlaid curves, R / data.table](man/figures/readme-m6/distribution-group-r.png)

</details>

[Chart gallery](#chart-gallery) · [Distribution](#distribution) · [API index](#public-api-index)

</details>

<details>
<summary>One curve per series</summary>

display="grid" builds one independent chart per series. A second measure on one curve uses layers on Lines, shown in the Lines section.

Capability `distribution`. API: `Distribution`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
dens_series = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0],
    "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06, 0.04, 0.03],
    "series": ["Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Morning", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening", "Evening"],
})
print(dens_series)
chart = vi.Distribution(data=dens_series, x="x", y="y", kind="density", title="Curve", group="series", display="grid")
```

![One curve per series, Python / Polars](man/figures/readme-m6/distribution-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
dens_series <- data.table(x=c(0,1,2,3,4,5,6,7,8,9,10,11,12,0,1,2,3,4,5,6,7,8,9,10,11,12), y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04,0.08,0.18,0.32,0.48,0.58,0.52,0.36,0.22,0.12,0.08,0.06,0.04,0.03), series=c("Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Morning","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening","Evening"))
print(dens_series)
chart <- Distribution(dens_series, x="x", y="y", kind="density", title="Curve", group="series", display="grid")
```

![One curve per series, R / data.table](man/figures/readme-m6/distribution-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Distribution](#distribution) · [API index](#public-api-index)

</details>

</details>

<a id="boxes"></a>

<details>
<summary>Boxes</summary>

Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers.

<details>
<summary>Five supplied numbers</summary>

Capability `boxes`. API: `Boxes`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
boxes = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "lower": [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
    "q1": [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
    "median": [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
    "q3": [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
    "upper": [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
})
print(boxes)
chart = vi.Boxes(data=boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries")
```

![Five supplied numbers, Python / Polars](man/figures/readme-m6/boxes-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
boxes <- data.table(label=c("Espresso","Tea","Pastry","Lunch","Retail","Other"), lower=c(2,2,3,8,4,1), q1=c(3.5,3,4,11,9,2), median=c(4.5,3.5,5.5,13,14,3), q3=c(6,4.5,7,16,21,5), upper=c(9,7,11,22,36,8))
print(boxes)
chart <- Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries")
```

![Five supplied numbers, R / data.table](man/figures/readme-m6/boxes-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Boxes](#boxes) · [API index](#public-api-index)

</details>

<details>
<summary>Supplied outliers</summary>

Each outlier row names a box label and a supplied value. Unmatched labels are refused.

Capability `boxes`. API: `Boxes`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
boxes = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "lower": [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
    "q1": [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
    "median": [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
    "q3": [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
    "upper": [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
})
outliers = pl.DataFrame({"label": ["Espresso", "Retail"], "value": [12.0, 40.0]})
print(boxes)
print(outliers)
chart = vi.Boxes(data=boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", outliers=outliers, title="Summaries")
```

![Supplied outliers, Python / Polars](man/figures/readme-m6/boxes-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
boxes <- data.table(label=c("Espresso","Tea","Pastry","Lunch","Retail","Other"), lower=c(2,2,3,8,4,1), q1=c(3.5,3,4,11,9,2), median=c(4.5,3.5,5.5,13,14,3), q3=c(6,4.5,7,16,21,5), upper=c(9,7,11,22,36,8))
outliers <- data.table(label=c("Espresso","Retail"), value=c(12,40))
print(boxes)
print(outliers)
chart <- Boxes(boxes, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", outliers=outliers, title="Summaries")
```

![Supplied outliers, R / data.table](man/figures/readme-m6/boxes-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Boxes](#boxes) · [API index](#public-api-index)

</details>

<details>
<summary>One panel per lab</summary>

Each lab keeps the five numbers supplied for that lab. group and an outlier table together are refused.

Capability `boxes`. API: `Boxes`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
boxes_lab = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Espresso", "Tea", "Pastry", "Lunch"],
    "lower": [2.0, 2.0, 3.0, 8.0, 2.2, 1.8, 3.4, 7.5],
    "q1": [3.5, 3.0, 4.0, 11.0, 3.8, 2.8, 4.4, 10.5],
    "median": [4.5, 3.5, 5.5, 13.0, 4.8, 3.6, 5.8, 12.4],
    "q3": [6.0, 4.5, 7.0, 16.0, 6.4, 4.6, 7.4, 15.2],
    "upper": [9.0, 7.0, 11.0, 22.0, 9.2, 6.8, 11.5, 21.0],
    "lab": ["Morning", "Morning", "Morning", "Morning", "Evening", "Evening", "Evening", "Evening"],
})
print(boxes_lab)
chart = vi.Boxes(data=boxes_lab, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries", group="lab", display="grid")
```

![One panel per lab, Python / Polars](man/figures/readme-m6/boxes-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
boxes_lab <- data.table(label=c("Espresso","Tea","Pastry","Lunch","Espresso","Tea","Pastry","Lunch"), lower=c(2,2,3,8,2.2,1.8,3.4,7.5), q1=c(3.5,3,4,11,3.8,2.8,4.4,10.5), median=c(4.5,3.5,5.5,13,4.8,3.6,5.8,12.4), q3=c(6,4.5,7,16,6.4,4.6,7.4,15.2), upper=c(9,7,11,22,9.2,6.8,11.5,21), lab=c("Morning","Morning","Morning","Morning","Evening","Evening","Evening","Evening"))
print(boxes_lab)
chart <- Boxes(boxes_lab, label="label", lower="lower", q1="q1", median="median", q3="q3", upper="upper", title="Summaries", group="lab", display="grid")
```

![One panel per lab, R / data.table](man/figures/readme-m6/boxes-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Boxes](#boxes) · [API index](#public-api-index)

</details>

</details>

<a id="forest"></a>

<details>
<summary>Forest</summary>

Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated.

<details>
<summary>Supplied intervals</summary>

label names the study. estimate, lower, and upper are the supplied interval. Nothing is pooled.

Capability `forest`. API: `Forest`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022", "Ford 2023"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
})
print(forest)
chart = vi.Forest(data=forest, label="label", estimate="estimate", lower="lower", upper="upper", title="Supplied effects")
```

![Supplied intervals, Python / Polars](man/figures/readme-m6/forest-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
forest <- data.table(label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Ellis 2022","Ford 2023"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5), lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1), upper=c(2.2,1.5,1.0,0.5,1.8,1.1))
print(forest)
chart <- Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", title="Supplied effects")
```

![Supplied intervals, R / data.table](man/figures/readme-m6/forest-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Forest](#forest) · [API index](#public-api-index)

</details>

<details>
<summary>A supplied reference</summary>

Capability `forest`. API: `Forest`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022", "Ford 2023"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
})
print(forest)
chart = vi.Forest(data=forest, label="label", estimate="estimate", lower="lower", upper="upper", reference=0, title="Intervals")
```

![A supplied reference, Python / Polars](man/figures/readme-m6/forest-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
forest <- data.table(label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Ellis 2022","Ford 2023"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5), lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1), upper=c(2.2,1.5,1.0,0.5,1.8,1.1))
print(forest)
chart <- Forest(forest, label="label", estimate="estimate", lower="lower", upper="upper", reference=0, title="Intervals")
```

![A supplied reference, R / data.table](man/figures/readme-m6/forest-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Forest](#forest) · [API index](#public-api-index)

</details>

<details>
<summary>One forest per set</summary>

Each set keeps the estimates and intervals supplied for that set.

Capability `forest`. API: `Forest`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
forest_study = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.9, 1.1, 0.9, 0.3],
    "set": ["One", "One", "One", "One", "Two", "Two", "Two", "Two"],
})
print(forest_study)
chart = vi.Forest(data=forest_study, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals", group="set", display="grid")
```

![One forest per set, Python / Polars](man/figures/readme-m6/forest-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
forest_study <- data.table(label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Adams 2019","Berg 2020","Chen 2021","Diaz 2021"), estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5,0.2,-0.4), lower=c(0.6,0.1,-0.4,-0.9,0.3,-0.1,-0.5,-1.1), upper=c(2.2,1.5,1.0,0.5,1.9,1.1,0.9,0.3), set=c("One","One","One","One","Two","Two","Two","Two"))
print(forest_study)
chart <- Forest(forest_study, label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals", group="set", display="grid")
```

![One forest per set, R / data.table](man/figures/readme-m6/forest-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Forest](#forest) · [API index](#public-api-index)

</details>

</details>

<a id="diagnostics"></a>

<details>
<summary>Diagnostics</summary>

Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model.

<details>
<summary>Residuals</summary>

Capability `diagnostics`. API: `Diagnostics`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
diag = pl.DataFrame({
    "fitted": [8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0, 54.0, 58.0, 63.0, 68.0, 72.0, 78.0],
    "residual": [1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3, -2.5, 1.5, -0.7, 2.0, -1.6],
})
print(diag)
chart = vi.Diagnostics(data=diag, x="fitted", y="residual", title="Residuals")
```

![Residuals, Python / Polars](man/figures/readme-m6/diagnostics-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
diag <- data.table(fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78), residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6))
print(diag)
chart <- Diagnostics(diag, x="fitted", y="residual", title="Residuals")
```

![Residuals, R / data.table](man/figures/readme-m6/diagnostics-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Diagnostics](#diagnostics) · [API index](#public-api-index)

</details>

<details>
<summary>Named residual axis</summary>

Capability `diagnostics`. API: `Diagnostics`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
diag = pl.DataFrame({
    "fitted": [8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0, 54.0, 58.0, 63.0, 68.0, 72.0, 78.0],
    "residual": [1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3, -2.5, 1.5, -0.7, 2.0, -1.6],
})
print(diag)
chart = vi.Diagnostics(data=diag, x="fitted", y="residual", kind="residuals", title="Residuals").customize(x_label="Fitted", y_label="Residual")
```

![Named residual axis, Python / Polars](man/figures/readme-m6/diagnostics-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
diag <- data.table(fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78), residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6))
print(diag)
chart <- vi_customize(Diagnostics(diag, x="fitted", y="residual", kind="residuals", title="Residuals"), x_label="Fitted", y_label="Residual")
```

![Named residual axis, R / data.table](man/figures/readme-m6/diagnostics-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Diagnostics](#diagnostics) · [API index](#public-api-index)

</details>

<details>
<summary>Native point size</summary>

Capability `diagnostics`. API: `Diagnostics`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
diag = pl.DataFrame({
    "fitted": [8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0, 54.0, 58.0, 63.0, 68.0, 72.0, 78.0],
    "residual": [1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3, -2.5, 1.5, -0.7, 2.0, -1.6],
})
print(diag)
chart = vi.Diagnostics(data=diag, x="fitted", y="residual", title="Residuals", native={"series": [{"symbolSize": 16}]})
```

![Native point size, Python / Polars](man/figures/readme-m6/diagnostics-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
diag <- data.table(fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78), residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6))
print(diag)
chart <- Diagnostics(diag, x="fitted", y="residual", title="Residuals", native=list(series=list(list(symbolSize=16))))
```

![Native point size, R / data.table](man/figures/readme-m6/diagnostics-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Diagnostics](#diagnostics) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Multivariate and scientific visualizations

<a id="scientific"></a>

Heatmaps, parallel axes, candles, radar profiles, ternary components, planar and spatial vectors, surfaces, and 3D bars. Geometry stays on the supplied coordinates.

[Heatmap](#heatmap) [Parallel coordinates](#parallel) [Candles](#candles) [Radar](#radar) [Ternary](#ternary) [Planar vectors](#vectors) [Surface, points, and paths](#surface) [Bar3D](#bar3d)

<a id="heatmap"></a>

<details>
<summary>Heatmap</summary>

Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers.

<details>
<summary>Supplied cells</summary>

Capability `heatmap`. API: `Heatmap`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
heat = pl.DataFrame({
    "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
    "y": ["Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close", "Close", "Close"],
    "value": [22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0, 46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0, 36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0],
})
print(heat)
chart = vi.Heatmap(data=heat, x="x", y="y", value="value", title="Grid")
```

![Supplied cells, Python / Polars](man/figures/readme-m6/heatmap-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
heat <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun"), y=c("Open","Open","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Midday","Midday","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Close","Close","Close","Close","Close","Close","Close"), value=c(22,24,26,25,28,18,12,41,44,48,46,52,49,33,36,38,40,42,55,58,36,18,19,21,23,34,40,22))
print(heat)
chart <- Heatmap(heat, x="x", y="y", value="value", title="Grid")
```

![Supplied cells, R / data.table](man/figures/readme-m6/heatmap-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Heatmap](#heatmap) · [API index](#public-api-index)

</details>

<details>
<summary>Axis names</summary>

Capability `heatmap`. API: `Heatmap`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
heat = pl.DataFrame({
    "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
    "y": ["Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close", "Close", "Close"],
    "value": [22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0, 46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0, 36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0],
})
print(heat)
chart = vi.Heatmap(data=heat, x="x", y="y", value="value", title="Grid").customize(x_label="Column", y_label="Row")
```

![Axis names, Python / Polars](man/figures/readme-m6/heatmap-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
heat <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun"), y=c("Open","Open","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Midday","Midday","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Close","Close","Close","Close","Close","Close","Close"), value=c(22,24,26,25,28,18,12,41,44,48,46,52,49,33,36,38,40,42,55,58,36,18,19,21,23,34,40,22))
print(heat)
chart <- vi_customize(Heatmap(heat, x="x", y="y", value="value", title="Grid"), x_label="Column", y_label="Row")
```

![Axis names, R / data.table](man/figures/readme-m6/heatmap-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Heatmap](#heatmap) · [API index](#public-api-index)

</details>

<details>
<summary>One grid per block</summary>

Each block is its own heatmap. Cell values are not rescaled across blocks.

Capability `heatmap`. API: `Heatmap`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
heat_block = pl.DataFrame({
    "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri"],
    "y": ["Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday"],
    "value": [22.0, 24.0, 26.0, 25.0, 28.0, 41.0, 44.0, 48.0, 46.0, 52.0, 14.0, 16.0, 18.0, 17.0, 30.0, 28.0, 31.0, 33.0, 36.0, 44.0],
    "block": ["Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio"],
})
print(heat_block)
chart = vi.Heatmap(data=heat_block, x="x", y="y", value="value", title="Grid", group="block", display="grid")
```

![One grid per block, Python / Polars](man/figures/readme-m6/heatmap-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
heat_block <- data.table(x=c("Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri","Mon","Tue","Wed","Thu","Fri"), y=c("Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday"), value=c(22,24,26,25,28,41,44,48,46,52,14,16,18,17,30,28,31,33,36,44), block=c("Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Floor","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio","Patio"))
print(heat_block)
chart <- Heatmap(heat_block, x="x", y="y", value="value", title="Grid", group="block", display="grid")
```

![One grid per block, R / data.table](man/figures/readme-m6/heatmap-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Heatmap](#heatmap) · [API index](#public-api-index)

</details>

</details>

<a id="parallel"></a>

<details>
<summary>Parallel coordinates</summary>

Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page.

<details>
<summary>Four axes</summary>

id names the observation. ticket, wait, remake, and score are supplied. A wait of 48 and a score of 30 stay on different scales.

Capability `parallel`. API: `Parallel`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
par = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
})
print(par)
chart = vi.Parallel(data=par, variables=["ticket", "wait", "remake", "score"], id="id", title="Service measures")
```

![Four axes, Python / Polars](man/figures/readme-m6/parallel-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
par <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), ticket=c(12,28,18,36,22,40,16,30), wait=c(48,22,36,18,44,26,40,20), remake=c(8,16,24,14,30,12,22,28), score=c(30,42,18,36,14,38,26,16))
print(par)
chart <- Parallel(par, variables=c("ticket", "wait", "remake", "score"), id="id", title="Service measures")
```

![Four axes, R / data.table](man/figures/readme-m6/parallel-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Parallel coordinates](#parallel) · [API index](#public-api-index)

</details>

<details>
<summary>One series per cohort</summary>

Capability `parallel`. API: `Parallel`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
par_group = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    "cohort": ["Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend", "Weekend", "Weekend"],
})
print(par_group)
chart = vi.Parallel(data=par_group, variables=["ticket", "wait", "remake", "score"], id="id", group="cohort", title="Service measures")
```

![One series per cohort, Python / Polars](man/figures/readme-m6/parallel-group-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
par_group <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), ticket=c(12,28,18,36,22,40,16,30), wait=c(48,22,36,18,44,26,40,20), remake=c(8,16,24,14,30,12,22,28), score=c(30,42,18,36,14,38,26,16), cohort=c("Weekday","Weekday","Weekday","Weekday","Weekend","Weekend","Weekend","Weekend"))
print(par_group)
chart <- Parallel(par_group, variables=c("ticket", "wait", "remake", "score"), id="id", group="cohort", title="Service measures")
```

![One series per cohort, R / data.table](man/figures/readme-m6/parallel-group-r.png)

</details>

[Chart gallery](#chart-gallery) · [Parallel coordinates](#parallel) · [API index](#public-api-index)

</details>

<details>
<summary>Five axes, two cohorts</summary>

Twelve observations in each cohort stay two series. Each axis keeps its own range, including the 0.004 and 14000 soluble values. On a narrower page, five or more axes alternate the axis titles, wrap long names, scroll the legend, and print an extreme value in scientific notation. Dragging an axis selects the observations in that range.

Capability `parallel`. API: `Parallel`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
par_dense = pl.DataFrame({
    "id": ["r01", "r02", "r03", "r04", "r05", "r06", "r07", "r08", "r09", "r10", "r11", "r12", "r13", "r14", "r15", "r16", "r17", "r18", "r19", "r20", "r21", "r22", "r23", "r24"],
    "density": [14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23, 18, 33, 29, 16, 25, 22, 30, 19],
    "roast": [11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15, 9, 16, 13, 8, 11, 12, 15, 10],
    "crema": [4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6, 4, 7, 3],
    "acidity": [6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4, 5, 3, 6],
    "soluble": [19.0, 21.0, 18.0, 22.0, 20.0, 23.0, 17.0, 21.0, 19.0, 24.0, 16.0, 22.0, 20.0, 18.0, 23.0, 21.0, 19.0, 22.0, 0.004, 24.0, 18.0, 21.0, 14000.0, 20.0],
    "cohort": ["Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend", "Weekend"],
})
print(par_dense)
chart = vi.Parallel(data=par_dense, variables=["density", "roast", "crema", "acidity", "soluble"], id="id", group="cohort", title="Cup profiles", labels=["Bean density", "Roast minutes", "Crema depth", "Cup acidity", "Soluble yield percent"])
```

![Five axes, two cohorts, Python / Polars](man/figures/readme-m6/parallel-dense-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
par_dense <- data.table(id=c("r01","r02","r03","r04","r05","r06","r07","r08","r09","r10","r11","r12","r13","r14","r15","r16","r17","r18","r19","r20","r21","r22","r23","r24"), density=c(14,18,22,28,16,24,31,19,26,21,35,17,15,20,27,23,18,33,29,16,25,22,30,19), roast=c(11,9,13,16,10,12,15,8,14,11,17,10,12,10,14,15,9,16,13,8,11,12,15,10), crema=c(4,6,3,7,5,8,2,6,4,5,9,3,5,4,7,6,3,8,5,2,6,4,7,3), acidity=c(6,4,7,3,5,8,2,6,4,5,3,7,5,6,3,4,8,2,6,7,4,5,3,6), soluble=c(19,21,18,22,20,23,17,21,19,24,16,22,20,18,23,21,19,22,0.004,24,18,21,14000,20), cohort=c(rep("Weekday",12), rep("Weekend",12)))
print(par_dense)
chart <- Parallel(par_dense, variables=c("density", "roast", "crema", "acidity", "soluble"), id="id", group="cohort", title="Cup profiles", labels=c("Bean density", "Roast minutes", "Crema depth", "Cup acidity", "Soluble yield percent"))
```

![Five axes, two cohorts, R / data.table](man/figures/readme-m6/parallel-dense-r.png)

</details>

[Chart gallery](#chart-gallery) · [Parallel coordinates](#parallel) · [API index](#public-api-index)

</details>

<details>
<summary>One panel per cohort</summary>

display="grid" builds one chart per cohort. group without display keeps those cohorts as series on one chart.

Capability `parallel`. API: `Parallel`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
par_group = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    "cohort": ["Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend", "Weekend", "Weekend"],
})
print(par_group)
chart = vi.Parallel(data=par_group, variables=["ticket", "wait", "remake", "score"], id="id", title="Service measures", group="cohort", display="grid")
```

![One panel per cohort, Python / Polars](man/figures/readme-m6/parallel-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
par_group <- data.table(id=c("r1","r2","r3","r4","r5","r6","r7","r8"), ticket=c(12,28,18,36,22,40,16,30), wait=c(48,22,36,18,44,26,40,20), remake=c(8,16,24,14,30,12,22,28), score=c(30,42,18,36,14,38,26,16), cohort=c("Weekday","Weekday","Weekday","Weekday","Weekend","Weekend","Weekend","Weekend"))
print(par_group)
chart <- Parallel(par_group, variables=c("ticket", "wait", "remake", "score"), id="id", title="Service measures", group="cohort", display="grid")
```

![One panel per cohort, R / data.table](man/figures/readme-m6/parallel-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Parallel coordinates](#parallel) · [API index](#public-api-index)

</details>

</details>

<a id="candles"></a>

<details>
<summary>Candles</summary>

Each category has one open, close, low, and high. The chart does not repair an incomplete session.

<details>
<summary>Supplied sessions</summary>

Capability `candles`. API: `Candles`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
candles = pl.DataFrame({
    "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12"],
    "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0],
    "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4],
    "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0],
    "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6],
})
print(candles)
chart = vi.Candles(data=candles, x="day", title="Sessions")
```

![Supplied sessions, Python / Polars](man/figures/readme-m6/candles-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
candles <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6))
print(candles)
chart <- Candles(candles, x="day", title="Sessions")
```

![Supplied sessions, R / data.table](man/figures/readme-m6/candles-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Candles](#candles) · [API index](#public-api-index)

</details>

<details>
<summary>Named axis</summary>

Capability `candles`. API: `Candles`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
candles = pl.DataFrame({
    "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12"],
    "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0],
    "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4],
    "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0],
    "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6],
})
print(candles)
chart = vi.Candles(data=candles, x="day", title="Sessions").customize(y_label="Price")
```

![Named axis, Python / Polars](man/figures/readme-m6/candles-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
candles <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6))
print(candles)
chart <- vi_customize(Candles(candles, x="day", title="Sessions"), y_label="Price")
```

![Named axis, R / data.table](man/figures/readme-m6/candles-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Candles](#candles) · [API index](#public-api-index)

</details>

<details>
<summary>One panel per book</summary>

Each book keeps its own open, close, low, and high. A repeated day inside one book is still refused.

Capability `candles`. API: `Candles`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
candles_book = pl.DataFrame({
    "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12", "d13", "d14", "d15", "d16"],
    "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4, 14.8, 15.2, 14.6],
    "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4, 14.8, 15.2, 14.6, 15.4],
    "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0, 14.1, 14.4, 14.2, 14.3],
    "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6, 15.2, 15.8, 15.6, 16.0],
    "book": ["House", "House", "House", "House", "House", "House", "House", "House", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest"],
})
print(candles_book)
chart = vi.Candles(data=candles_book, x="day", title="Sessions", group="book", display="grid")
```

![One panel per book, Python / Polars](man/figures/readme-m6/candles-facet-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
candles_book <- data.table(day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12","d13","d14","d15","d16"), open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4,14.8,15.2,14.6), close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4,14.8,15.2,14.6,15.4), low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14,14.1,14.4,14.2,14.3), high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6,15.2,15.8,15.6,16), book=c("House","House","House","House","House","House","House","House","Guest","Guest","Guest","Guest","Guest","Guest","Guest","Guest"))
print(candles_book)
chart <- Candles(candles_book, x="day", title="Sessions", group="book", display="grid")
```

![One panel per book, R / data.table](man/figures/readme-m6/candles-facet-r.png)

</details>

[Chart gallery](#chart-gallery) · [Candles](#candles) · [API index](#public-api-index)

</details>

</details>

<a id="radar"></a>

<details>
<summary>Radar</summary>

One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized.

<details>
<summary>Two profiles</summary>

Capability `radar`. API: `Radar`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
radar = pl.DataFrame({"profile": ["Harbor", "Market"], "clarity": [8.0, 6.0], "coverage": [7.0, 9.0], "stability": [6.0, 7.0], "speed": [9.0, 5.0]})
print(radar)
chart = vi.Radar(data=radar, variables=["clarity", "coverage", "stability", "speed"], bounds={"clarity": [0, 10], "coverage": [0, 10], "stability": [0, 10], "speed": [0, 10]}, label="profile", title="Profiles")
```

![Two profiles, Python / Polars](man/figures/readme-m6/radar-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
radar <- data.table(profile=c("Harbor","Market"), clarity=c(8,6), coverage=c(7,9), stability=c(6,7), speed=c(9,5))
print(radar)
chart <- Radar(radar, variables=c("clarity", "coverage", "stability", "speed"), bounds=list(clarity=c(0, 10), coverage=c(0, 10), stability=c(0, 10), speed=c(0, 10)), label="profile", title="Profiles")
```

![Two profiles, R / data.table](man/figures/readme-m6/radar-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Radar](#radar) · [API index](#public-api-index)

</details>

<details>
<summary>A named theme</summary>

Capability `radar`. API: `Radar`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
radar = pl.DataFrame({"profile": ["Harbor", "Market"], "clarity": [8.0, 6.0], "coverage": [7.0, 9.0], "stability": [6.0, 7.0], "speed": [9.0, 5.0]})
print(radar)
chart = vi.Radar(data=radar, variables=["clarity", "coverage", "stability", "speed"], bounds={"clarity": [0, 10], "coverage": [0, 10], "stability": [0, 10], "speed": [0, 10]}, label="profile", title="Profiles", theme="editorial")
```

![A named theme, Python / Polars](man/figures/readme-m6/radar-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
radar <- data.table(profile=c("Harbor","Market"), clarity=c(8,6), coverage=c(7,9), stability=c(6,7), speed=c(9,5))
print(radar)
chart <- Radar(radar, variables=c("clarity", "coverage", "stability", "speed"), bounds=list(clarity=c(0, 10), coverage=c(0, 10), stability=c(0, 10), speed=c(0, 10)), label="profile", title="Profiles", theme="editorial")
```

![A named theme, R / data.table](man/figures/readme-m6/radar-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Radar](#radar) · [API index](#public-api-index)

</details>

<details>
<summary>A wider native radius</summary>

At least three distinct variables are required. group without display is refused, because a radar is not a series split. Use display="grid" when each group should be its own chart.

Capability `radar`. API: `Radar`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
radar = pl.DataFrame({"profile": ["Harbor", "Market"], "clarity": [8.0, 6.0], "coverage": [7.0, 9.0], "stability": [6.0, 7.0], "speed": [9.0, 5.0]})
print(radar)
chart = vi.Radar(data=radar, variables=["clarity", "coverage", "stability", "speed"], bounds={"clarity": [0, 10], "coverage": [0, 10], "stability": [0, 10], "speed": [0, 10]}, label="profile", title="Profiles", native={"radar": {"radius": "68%"}})
```

![A wider native radius, Python / Polars](man/figures/readme-m6/radar-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
radar <- data.table(profile=c("Harbor","Market"), clarity=c(8,6), coverage=c(7,9), stability=c(6,7), speed=c(9,5))
print(radar)
chart <- Radar(radar, variables=c("clarity", "coverage", "stability", "speed"), bounds=list(clarity=c(0, 10), coverage=c(0, 10), stability=c(0, 10), speed=c(0, 10)), label="profile", title="Profiles", native=list(radar=list(radius="68%")))
```

![A wider native radius, R / data.table](man/figures/readme-m6/radar-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Radar](#radar) · [API index](#public-api-index)

</details>

</details>

<a id="ternary"></a>

<details>
<summary>Ternary</summary>

a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them.

<details>
<summary>Supplied components</summary>

a, b, and c are roast, water, and milk as supplied fractions. Each of these six rows sums to 1. The chart does not check or normalize that sum.

Capability `ternary`. API: `Ternary`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino"]})
print(tern)
chart = vi.Ternary(data=tern, a="a", b="b", c="c", title="Cup compositions")
```

![Supplied components, Python / Polars](man/figures/readme-m6/ternary-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
tern <- data.table(a=c(0.2,0.5,0.1,0.4,0.3,0.15), b=c(0.3,0.2,0.6,0.4,0.1,0.25), c=c(0.5,0.3,0.3,0.2,0.6,0.6), name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino"))
print(tern)
chart <- Ternary(tern, a="a", b="b", c="c", title="Cup compositions")
```

![Supplied components, R / data.table](man/figures/readme-m6/ternary-r.png)

</details>

[Chart gallery](#chart-gallery) · [Ternary](#ternary) · [API index](#public-api-index)

</details>

<details>
<summary>Named compositions</summary>

Capability `ternary`. API: `Ternary`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino"]})
print(tern)
chart = vi.Ternary(data=tern, a="a", b="b", c="c", id="name", title="Compositions")
```

![Named compositions, Python / Polars](man/figures/readme-m6/ternary-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
tern <- data.table(a=c(0.2,0.5,0.1,0.4,0.3,0.15), b=c(0.3,0.2,0.6,0.4,0.1,0.25), c=c(0.5,0.3,0.3,0.2,0.6,0.6), name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino"))
print(tern)
chart <- Ternary(tern, a="a", b="b", c="c", id="name", title="Compositions")
```

![Named compositions, R / data.table](man/figures/readme-m6/ternary-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Ternary](#ternary) · [API index](#public-api-index)

</details>

<details>
<summary>Corner labels you choose</summary>

labels names the three corners. Python theme= and R design= select the same installed design.

Capability `ternary`. API: `Ternary`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino"]})
print(tern)
chart = vi.Ternary(data=tern, a="a", b="b", c="c", labels=["Roast", "Water", "Milk"], title="Compositions", theme="editorial")
```

![Corner labels you choose, Python / Polars](man/figures/readme-m6/ternary-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
tern <- data.table(a=c(0.2,0.5,0.1,0.4,0.3,0.15), b=c(0.3,0.2,0.6,0.4,0.1,0.25), c=c(0.5,0.3,0.3,0.2,0.6,0.6), name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino"))
print(tern)
chart <- Ternary(tern, a="a", b="b", c="c", labels=c("Roast", "Water", "Milk"), title="Compositions", design="editorial")
```

![Corner labels you choose, R / data.table](man/figures/readme-m6/ternary-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Ternary](#ternary) · [API index](#public-api-index)

</details>

</details>

<a id="vectors"></a>

<details>
<summary>Planar vectors</summary>

Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated.

<details>
<summary>Supplied endpoints</summary>

Capability `vectors`. API: `Vectors`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
print(plane)
chart = vi.Vectors(data=plane, x="x", y="y", xend="xend", yend="yend", title="Vectors")
```

![Supplied endpoints, Python / Polars](man/figures/readme-m6/vectors-planar-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
plane <- data.table(x=c(0,0,1,1), y=c(0,1,0,1), xend=c(1.4,0.8,2.2,1.6), yend=c(0.6,2,0.4,1.8))
print(plane)
chart <- Vectors(plane, x="x", y="y", xend="xend", yend="yend", title="Vectors")
```

![Supplied endpoints, R / data.table](man/figures/readme-m6/vectors-planar-r.png)

</details>

[Chart gallery](#chart-gallery) · [Planar vectors](#vectors) · [API index](#public-api-index)

</details>

<details>
<summary>Named vectors</summary>

id is a supplied name. It is not computed from the endpoints.

Capability `vectors`. API: `Vectors`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
print(plane)
chart = vi.Vectors(data=plane.with_columns(id=pl.Series(["a", "b", "c", "d"])), x="x", y="y", xend="xend", yend="yend", id="id", title="Vectors")
```

![Named vectors, Python / Polars](man/figures/readme-m6/vectors-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
plane <- data.table(x=c(0,0,1,1), y=c(0,1,0,1), xend=c(1.4,0.8,2.2,1.6), yend=c(0.6,2,0.4,1.8))
print(plane)
chart <- Vectors(copy(plane)[, id := c("a", "b", "c", "d")], x="x", y="y", xend="xend", yend="yend", id="id", title="Vectors")
```

![Named vectors, R / data.table](man/figures/readme-m6/vectors-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Planar vectors](#vectors) · [API index](#public-api-index)

</details>

<details>
<summary>An explicit theme</summary>

Python names the installed design with theme=. R Vectors takes design= for that same name. Omitting either one applies nocturne.

Capability `vectors`. API: `Vectors`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
print(plane)
chart = vi.Vectors(data=plane, x="x", y="y", xend="xend", yend="yend", title="Vectors", theme="editorial")
```

![An explicit theme, Python / Polars](man/figures/readme-m6/vectors-theme-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
plane <- data.table(x=c(0,0,1,1), y=c(0,1,0,1), xend=c(1.4,0.8,2.2,1.6), yend=c(0.6,2,0.4,1.8))
print(plane)
chart <- Vectors(plane, x="x", y="y", xend="xend", yend="yend", title="Vectors", design="editorial")
```

![An explicit theme, R / data.table](man/figures/readme-m6/vectors-theme-r.png)

</details>

[Chart gallery](#chart-gallery) · [Planar vectors](#vectors) · [API index](#public-api-index)

</details>

</details>

<a id="surface"></a>

<details>
<summary>Surface, points, and paths</summary>

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

<details>
<summary>Surface</summary>

x is the minute, y is the station, and z is the supplied temperature. The ridge in the middle is in the table. A missing cell would stay a gap.

Capability `surface3d`. API: `Surface3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = vi.Surface3D(data=surf, x="x", y="y", z="z", title="Brew temperature")
```

![Surface, Python / Polars](man/figures/readme-m6/surface-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
surf <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0))
print(surf)
chart <- Surface3D(surf, x="x", y="y", z="z", title="Brew temperature")
```

![Surface, R / data.table](man/figures/readme-m6/surface-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Surface, points, and paths](#surface) · [API index](#public-api-index)

</details>

<details>
<summary>Points in three dimensions</summary>

Python Points3D applies nocturne when theme is omitted. R vi_points_3d applies studio when design is omitted. Pass design="nocturne" on the R call for the same paper.

Capability `points3d`. API: `Points3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = vi.Points3D(data=surf, x="x", y="y", z="z", title="Points")
```

![Points in three dimensions, Python / Polars](man/figures/readme-m6/points3d-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
surf <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0))
print(surf)
chart <- vi_points_3d(surf, x="x", y="y", z="z", title="Points")
```

![Points in three dimensions, R / data.table](man/figures/readme-m6/points3d-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Surface, points, and paths](#surface) · [API index](#public-api-index)

</details>

<details>
<summary>Named paths in a supplied order</summary>

path names each trajectory. order sorts vertices inside that trajectory. The row order of the table is not the path order. Each path needs at least two vertices. Python Path3D applies nocturne when theme is omitted. R vi_path_3d applies studio when design is omitted.

Capability `path3d`. API: `Path3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
path_course = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0], "y": [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0], "z": [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5], "path": ["east", "east", "east", "east", "west", "west", "west"], "step": [3, 1, 2, 4, 2, 1, 3]})
print(path_course)
chart = vi.Path3D(data=path_course, x="x", y="y", z="z", path="path", order="step", title="Paths")
```

![Named paths in a supplied order, Python / Polars](man/figures/readme-m6/path3d-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
path_course <- data.table(x=c(0,1,2,3,0,1,2), y=c(0,1,1,0,2,2,3), z=c(0,2,1,0.5,1,2.5,1.5), path=c("east","east","east","east","west","west","west"), step=c(3,1,2,4,2,1,3))
print(path_course)
chart <- vi_path_3d(path_course, x="x", y="y", z="z", path="path", order="step", title="Paths")
```

![Named paths in a supplied order, R / data.table](man/figures/readme-m6/path3d-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Surface, points, and paths](#surface) · [API index](#public-api-index)

</details>

<details>
<summary>3D vectors</summary>

Python Vectors3D applies nocturne when theme is omitted. R vi_vectors_3d applies studio when design is omitted. Pass design="nocturne" on the R call for the same paper.

Capability `vectors3d`. API: `Vectors3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
vecs = pl.DataFrame({"x": [0.0, 0.0, 0.0], "y": [0.0, 0.0, 0.0], "z": [0.0, 0.0, 0.0], "xend": [2.0, 1.0, 1.2], "yend": [1.0, 2.0, 0.4], "zend": [0.4, 0.2, 1.5]})
print(vecs)
chart = vi.Vectors3D(data=vecs, x="x", y="y", z="z", xend="xend", yend="yend", zend="zend", title="Vectors")
```

![3D vectors, Python / Polars](man/figures/readme-m6/vectors3d-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
vecs <- data.table(x=c(0,0,0), y=c(0,0,0), z=c(0,0,0), xend=c(2,1,1.2), yend=c(1,2,0.4), zend=c(0.4,0.2,1.5))
print(vecs)
chart <- vi_vectors_3d(vecs, x="x", y="y", z="z", xend="xend", yend="yend", zend="zend", title="Vectors")
```

![3D vectors, R / data.table](man/figures/readme-m6/vectors3d-r.png)

</details>

[Chart gallery](#chart-gallery) · [Surface, points, and paths](#surface) · [API index](#public-api-index)

</details>

<details>
<summary>Surface and two sections</summary>

The board is the supplied grid plus the cuts at the first x and the first y. Absent cells stay gaps.

Capability `surface-views`. API: `SurfaceViews`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = vi.SurfaceViews(data=surf, x="x", y="y", z="z")
```

![Surface and two sections, Python / Polars](man/figures/readme-m6/surface-views-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
surf <- data.table(x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3), y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3), z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0))
print(surf)
chart <- SurfaceViews(surf, x="x", y="y", z="z")
```

![Surface and two sections, R / data.table](man/figures/readme-m6/surface-views-r.png)

</details>

[Chart gallery](#chart-gallery) · [Surface, points, and paths](#surface) · [API index](#public-api-index)

</details>

</details>

<a id="bar3d"></a>

<details>
<summary>Bar3D</summary>

Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned.

<details>
<summary>Supplied heights</summary>

Capability `bar3d`. API: `Bar3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
bars3d = pl.DataFrame({"x": [0.0, 1.0, 2.0, 0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0, 1.0, 1.0, 1.0], "z": [2.0, 5.0, 3.0, 4.0, 1.0, 6.0], "name": ["a", "b", "c", "d", "e", "f"]})
print(bars3d)
chart = vi.Bar3D(data=bars3d, x="x", y="y", z="z", title="Heights")
```

![Supplied heights, Python / Polars](man/figures/readme-m6/bar3d-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
bars3d <- data.table(x=c(0,1,2,0,1,2), y=c(0,0,0,1,1,1), z=c(2,5,3,4,1,6), name=c("a","b","c","d","e","f"))
print(bars3d)
chart <- Bar3D(bars3d, x="x", y="y", z="z", title="Heights")
```

![Supplied heights, R / data.table](man/figures/readme-m6/bar3d-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bar3D](#bar3d) · [API index](#public-api-index)

</details>

<details>
<summary>Named bars</summary>

Capability `bar3d`. API: `Bar3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
bars3d = pl.DataFrame({"x": [0.0, 1.0, 2.0, 0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0, 1.0, 1.0, 1.0], "z": [2.0, 5.0, 3.0, 4.0, 1.0, 6.0], "name": ["a", "b", "c", "d", "e", "f"]})
print(bars3d)
chart = vi.Bar3D(data=bars3d, x="x", y="y", z="z", id="name", title="Heights")
```

![Named bars, Python / Polars](man/figures/readme-m6/bar3d-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
bars3d <- data.table(x=c(0,1,2,0,1,2), y=c(0,0,0,1,1,1), z=c(2,5,3,4,1,6), name=c("a","b","c","d","e","f"))
print(bars3d)
chart <- Bar3D(bars3d, x="x", y="y", z="z", id="name", title="Heights")
```

![Named bars, R / data.table](man/figures/readme-m6/bar3d-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bar3D](#bar3d) · [API index](#public-api-index)

</details>

<details>
<summary>An explicit theme</summary>

The picture is a WebGL view. A static image export of the GL layer can be blank in some browsers; the page itself is the chart.

Capability `bar3d`. API: `Bar3D`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
bars3d = pl.DataFrame({"x": [0.0, 1.0, 2.0, 0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0, 1.0, 1.0, 1.0], "z": [2.0, 5.0, 3.0, 4.0, 1.0, 6.0], "name": ["a", "b", "c", "d", "e", "f"]})
print(bars3d)
chart = vi.Bar3D(data=bars3d, x="x", y="y", z="z", title="Heights", theme="editorial")
```

![An explicit theme, Python / Polars](man/figures/readme-m6/bar3d-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
bars3d <- data.table(x=c(0,1,2,0,1,2), y=c(0,0,0,1,1,1), z=c(2,5,3,4,1,6), name=c("a","b","c","d","e","f"))
print(bars3d)
chart <- Bar3D(bars3d, x="x", y="y", z="z", title="Heights", theme="editorial")
```

![An explicit theme, R / data.table](man/figures/readme-m6/bar3d-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Bar3D](#bar3d) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Relationships and hierarchies

<a id="relationships"></a>

Networks, chords, Sankey flows, trees, treemaps, sunbursts, and process scenes. Parents, endpoints, and values come from the tables.

[Network and Sankey](#network) [Chord](#chord) [Treemap and sunburst](#hierarchy) [Tree](#tree) [Scene](#scene)

<a id="network"></a>

<details>
<summary>Network and Sankey</summary>

Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.

<details>
<summary>Supplied routes</summary>

The node id is the structural identity. source and target on a link must be those ids. value is the supplied crate count on that route.

Capability `network`. API: `Network`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Network(nodes, links, title="Cafe routes")
```

![Supplied routes, Python / Polars](man/figures/readme-m6/network-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Network(nodes, links, title="Cafe routes")
```

![Supplied routes, R / data.table](man/figures/readme-m6/network-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Network and Sankey](#network) · [API index](#public-api-index)

</details>

<details>
<summary>Weights on a circle</summary>

Capability `network`. API: `Network`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Network(nodes, links, value="value", layout="circular", title="Links")
```

![Weights on a circle, Python / Polars](man/figures/readme-m6/network-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Network(nodes, links, weight="value", layout="circular", title="Links")
```

![Weights on a circle, R / data.table](man/figures/readme-m6/network-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Network and Sankey](#network) · [API index](#public-api-index)

</details>

<details>
<summary>Sankey</summary>

source, target, and value are the supplied flow. Dock sends 12 to Storage. Storage sends 8, 6, and 3 onward, which is 17. The chart draws each link and does not balance the node.

Capability `sankey`. API: `Sankey`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(links)
chart = vi.Sankey(data=links, source="source", target="target", value="value", title="Crate flow")
```

![Sankey, Python / Polars](man/figures/readme-m6/sankey-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(links)
chart <- Sankey(links, source="source", target="target", value="value", title="Crate flow")
```

![Sankey, R / data.table](man/figures/readme-m6/sankey-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Network and Sankey](#network) · [API index](#public-api-index)

</details>

</details>

<a id="chord"></a>

<details>
<summary>Chord</summary>

Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total.

<details>
<summary>Supplied exchanges</summary>

Each ribbon is one supplied link value. The chart does not add those values into a node total. Every endpoint has to be a node id. A negative mass is refused.

Capability `chord`. API: `Chord`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Chord(nodes, links, title="Route mass")
```

![Supplied exchanges, Python / Polars](man/figures/readme-m6/chord-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Chord(nodes, links, title="Route mass")
```

![Supplied exchanges, R / data.table](man/figures/readme-m6/chord-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Chord](#chord) · [API index](#public-api-index)

</details>

<details>
<summary>Two masses between the same desks</summary>

hm-a and hm-b are both Harbor to Market. Distinct edge ids keep them as two ribbons. The chart does not add 12 and 4.

Capability `chord`. API: `Chord`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
chord_nodes = pl.DataFrame({"id": ["Harbor", "Market", "Garden"], "label": ["Harbor", "Market", "Garden"]})
chord_edges = pl.DataFrame({"edge": ["hm-a", "hm-b", "mg", "gh"], "source": ["Harbor", "Harbor", "Market", "Garden"], "target": ["Market", "Market", "Garden", "Harbor"], "value": [12.0, 4.0, 9.0, 7.0]})
print(chord_nodes)
print(chord_edges)
chart = vi.Chord(chord_nodes, chord_edges, relationship_id="edge", title="Exchanges")
```

![Two masses between the same desks, Python / Polars](man/figures/readme-m6/chord-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
chord_nodes <- data.table(id=c("Harbor","Market","Garden"), label=c("Harbor","Market","Garden"))
chord_edges <- data.table(edge=c("hm-a","hm-b","mg","gh"), source=c("Harbor","Harbor","Market","Garden"), target=c("Market","Market","Garden","Harbor"), value=c(12,4,9,7))
print(chord_nodes)
print(chord_edges)
chart <- Chord(chord_nodes, chord_edges, relationship_id="edge", title="Exchanges")
```

![Two masses between the same desks, R / data.table](man/figures/readme-m6/chord-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Chord](#chord) · [API index](#public-api-index)

</details>

<details>
<summary>An explicit theme</summary>

Python names the installed design with theme=. R Chord takes design= for that same name. group and display are refused. Build each chord, then compose with Display.

Capability `chord`. API: `Chord`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Chord(nodes, links, title="Exchanges", theme="editorial")
```

![An explicit theme, Python / Polars](man/figures/readme-m6/chord-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Chord(nodes, links, title="Exchanges", design="editorial")
```

![An explicit theme, R / data.table](man/figures/readme-m6/chord-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Chord](#chord) · [API index](#public-api-index)

</details>

</details>

<a id="hierarchy"></a>

<details>
<summary>Treemap and sunburst</summary>

id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents.

<details>
<summary>Treemap</summary>

Menu is 240. Drinks and Food are 90 and 80. Those children sum to 170, which is below the parent, and the chart still draws 240. Espresso and Tea are 40 and 28 under Drinks. Pastry and Lunch are 32 and 36 under Food.

Capability `treemap`. API: `Treemap`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
print(tree)
chart = vi.Treemap(data=tree, roots=["root"], label="label", title="Shelf area")
```

![Treemap, Python / Polars](man/figures/readme-m6/treemap-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
tree <- data.table(id=c("root","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"root","root","drinks","drinks","food","food"), value=c(240,90,80,40,28,32,36), label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch"))
print(tree)
chart <- Treemap(tree, roots="root", label="label", title="Shelf area")
```

![Treemap, R / data.table](man/figures/readme-m6/treemap-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Treemap and sunburst](#hierarchy) · [API index](#public-api-index)

</details>

<details>
<summary>Sunburst</summary>

Capability `sunburst`. API: `Sunburst`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
print(tree)
chart = vi.Sunburst(data=tree, roots=["root"], label="label", title="Rings")
```

![Sunburst, Python / Polars](man/figures/readme-m6/sunburst-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
tree <- data.table(id=c("root","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"root","root","drinks","drinks","food","food"), value=c(240,90,80,40,28,32,36), label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch"))
print(tree)
chart <- Sunburst(tree, roots="root", label="label", title="Rings")
```

![Sunburst, R / data.table](man/figures/readme-m6/sunburst-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Treemap and sunburst](#hierarchy) · [API index](#public-api-index)

</details>

<details>
<summary>Treemap with a native tooltip</summary>

Capability `treemap`. API: `Treemap`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
print(tree)
chart = vi.Treemap(data=tree, roots=["root"], label="label", title="Tree", native={"tooltip": {"formatter": "{b}: {c}"}})
```

![Treemap with a native tooltip, Python / Polars](man/figures/readme-m6/treemap-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
tree <- data.table(id=c("root","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"root","root","drinks","drinks","food","food"), value=c(240,90,80,40,28,32,36), label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch"))
print(tree)
chart <- Treemap(tree, roots="root", label="label", title="Tree", native=list(tooltip=list(formatter="{b}: {c}")))
```

![Treemap with a native tooltip, R / data.table](man/figures/readme-m6/treemap-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Treemap and sunburst](#hierarchy) · [API index](#public-api-index)

</details>

</details>

<a id="tree"></a>

<details>
<summary>Tree</summary>

id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial.

<details>
<summary>Parent links</summary>

Owner is 1. The espresso bar is 4 and the lunch line is 5. Those annotations are not added into the owner. A cycle or a parent that is not in the table is refused.

Capability `tree`. API: `Tree`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
org = pl.DataFrame({
    "id": ["owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "owner", "owner", "drinks", "drinks", "food", "food"],
    "label": ["Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station", "Pastry bench", "Lunch line"],
    "value": [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
})
print(org)
chart = vi.Tree(data=org, id="id", parent="parent", label="label", value="value", title="Cafe roles")
```

![Parent links, Python / Polars](man/figures/readme-m6/tree-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
org <- data.table(id=c("owner","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"owner","owner","drinks","drinks","food","food"), label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"), value=c(1,1,1,4,2,3,5))
print(org)
chart <- Tree(org, id="id", parent="parent", label="label", value="value", title="Cafe roles")
```

![Parent links, R / data.table](man/figures/readme-m6/tree-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Tree](#tree) · [API index](#public-api-index)

</details>

<details>
<summary>Top to bottom</summary>

Capability `tree`. API: `Tree`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
org = pl.DataFrame({
    "id": ["owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "owner", "owner", "drinks", "drinks", "food", "food"],
    "label": ["Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station", "Pastry bench", "Lunch line"],
    "value": [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
})
print(org)
chart = vi.Tree(data=org, id="id", parent="parent", label="label", value="value", orient="TB", title="Cafe roles")
```

![Top to bottom, Python / Polars](man/figures/readme-m6/tree-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
org <- data.table(id=c("owner","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"owner","owner","drinks","drinks","food","food"), label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"), value=c(1,1,1,4,2,3,5))
print(org)
chart <- Tree(org, id="id", parent="parent", label="label", value="value", orient="TB", title="Cafe roles")
```

![Top to bottom, R / data.table](man/figures/readme-m6/tree-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Tree](#tree) · [API index](#public-api-index)

</details>

<details>
<summary>Radial layout</summary>

orient is LR, RL, TB, or BT. layout is orthogonal or radial.

Capability `tree`. API: `Tree`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
org = pl.DataFrame({
    "id": ["owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "owner", "owner", "drinks", "drinks", "food", "food"],
    "label": ["Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station", "Pastry bench", "Lunch line"],
    "value": [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
})
print(org)
chart = vi.Tree(data=org, id="id", parent="parent", label="label", value="value", layout="radial", title="Cafe roles", theme="editorial")
```

![Radial layout, Python / Polars](man/figures/readme-m6/tree-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
org <- data.table(id=c("owner","drinks","food","espresso","tea","pastry","lunch"), parent=c(NA,"owner","owner","drinks","drinks","food","food"), label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"), value=c(1,1,1,4,2,3,5))
print(org)
chart <- Tree(org, id="id", parent="parent", label="label", value="value", layout="radial", title="Cafe roles", theme="editorial")
```

![Radial layout, R / data.table](man/figures/readme-m6/tree-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Tree](#tree) · [API index](#public-api-index)

</details>

</details>

<a id="scene"></a>

<details>
<summary>Scene</summary>

A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.

<details>
<summary>Layered ranks</summary>

Layered placement is display geometry from the links. It is not a supplied coordinate.

Capability `scene`. API: `Scene`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Scene(nodes, links, layout="layered", title="Scene")
```

![Layered ranks, Python / Polars](man/figures/readme-m6/scene-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Scene(nodes, links, layout="layered", title="Scene")
```

![Layered ranks, R / data.table](man/figures/readme-m6/scene-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Scene](#scene) · [API index](#public-api-index)

</details>

<details>
<summary>Circular layout</summary>

Capability `scene`. API: `Scene`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Scene(nodes, links, value="value", layout="circular", title="Scene")
```

![Circular layout, Python / Polars](man/figures/readme-m6/scene-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Scene(nodes, links, layout="circular", title="Scene")
```

![Circular layout, R / data.table](man/figures/readme-m6/scene-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Scene](#scene) · [API index](#public-api-index)

</details>

<details>
<summary>Force layout</summary>

Python's omitted layout is force when x and y are omitted. R's omitted layout uses supplied centers when every node has them, and layers otherwise.

Capability `scene`. API: `Scene`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = vi.Scene(nodes, links, value="value", layout="force", title="Scene")
```

![Force layout, Python / Polars](man/figures/readme-m6/scene-force-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(nodes)
print(links)
chart <- Scene(nodes, links, layout="force", title="Scene")
```

![Force layout, R / data.table](man/figures/readme-m6/scene-force-r.png)

</details>

[Chart gallery](#chart-gallery) · [Scene](#scene) · [API index](#public-api-index)

</details>

<details>
<summary>Supplied coordinates</summary>

Supplied layout keeps the x and y on the node table. R reads those columns. Python names them with x and y.

Capability `scene`. API: `Scene`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
scene_nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"], "x": [0.0, 1.0, 2.0, 2.0, 3.0, 4.0, 4.0], "y": [0.0, 0.0, 1.0, -1.0, 1.0, -1.0, 0.0]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(scene_nodes)
print(links)
chart = vi.Scene(scene_nodes, links, x="x", y="y", layout="supplied", title="Scene")
```

![Supplied coordinates, Python / Polars](man/figures/readme-m6/scene-supplied-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
scene_nodes <- data.table(id=c("dock","storage","roaster","kitchen","bar","counter","retail"), label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail"), x=c(0,1,2,2,3,4,4), y=c(0,0,1,-1,1,-1,0))
links <- data.table(source=c("dock","storage","storage","storage","roaster","kitchen","bar"), target=c("storage","roaster","kitchen","retail","bar","bar","counter"), value=c(12,8,6,3,7,5,9))
print(scene_nodes)
print(links)
chart <- Scene(scene_nodes, links, layout="supplied", title="Scene")
```

![Supplied coordinates, R / data.table](man/figures/readme-m6/scene-supplied-r.png)

</details>

[Chart gallery](#chart-gallery) · [Scene](#scene) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Temporal and dynamic visualization

<a id="temporal"></a>

Calendars, transition graphs and boards, evolution players, and worlds. Playback walks supplied states. It does not invent a new observation.

[Calendar](#calendar) [Transitions](#transitions) [Evolution](#evolution) [World](#world)

<a id="calendar"></a>

<details>
<summary>Calendar</summary>

Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day.

<details>
<summary>Supplied days</summary>

Capability `calendar`. API: `Calendar`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
print(calendar_days)
chart = vi.Calendar(data=calendar_days, date="day", value="n", title="January")
```

![Supplied days, Python / Polars](man/figures/readme-m6/calendar-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
calendar_days <- data.table(day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"), n=c(12,18,9,22,15,11))
print(calendar_days)
chart <- Calendar(calendar_days, date="day", value="n", title="January")
```

![Supplied days, R / data.table](man/figures/readme-m6/calendar-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Calendar](#calendar) · [API index](#public-api-index)

</details>

<details>
<summary>An explicit month</summary>

date_range is the display window. Days outside it are refused. Days inside it that have no row stay empty.

Capability `calendar`. API: `Calendar`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
print(calendar_days)
chart = vi.Calendar(data=calendar_days, date="day", value="n", date_range=["2026-01-01", "2026-01-31"], title="January", theme="editorial")
```

![An explicit month, Python / Polars](man/figures/readme-m6/calendar-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
calendar_days <- data.table(day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"), n=c(12,18,9,22,15,11))
print(calendar_days)
chart <- Calendar(calendar_days, date="day", value="n", date_range=c("2026-01-01", "2026-01-31"), title="January", theme="editorial")
```

![An explicit month, R / data.table](man/figures/readme-m6/calendar-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Calendar](#calendar) · [API index](#public-api-index)

</details>

<details>
<summary>A native cell size</summary>

Capability `calendar`. API: `Calendar`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
print(calendar_days)
chart = vi.Calendar(data=calendar_days, date="day", value="n", title="January", native={"calendar": {"cellSize": [18, 18]}})
```

![A native cell size, Python / Polars](man/figures/readme-m6/calendar-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
calendar_days <- data.table(day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"), n=c(12,18,9,22,15,11))
print(calendar_days)
chart <- Calendar(calendar_days, date="day", value="n", title="January", native=list(calendar=list(cellSize=list(18, 18))))
```

![A native cell size, R / data.table](man/figures/readme-m6/calendar-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Calendar](#calendar) · [API index](#public-api-index)

</details>

</details>

<a id="transitions"></a>

<details>
<summary>Transitions</summary>

The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart.

<details>
<summary>One directed graph</summary>

Python column names are source and target. R's single graph reads from and to. The R default display is the board, so this call passes display="single".

Capability `transitions`. API: `Transitions`, `TransitionGraph`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
print(states)
print(trans)
chart = vi.Transitions(states, trans, value="value", title="States")
```

![One directed graph, Python / Polars](man/figures/readme-m6/transitions-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
states <- data.table(id=c("a","b","c","d"), label=c("Arrive","Queue","Serve","Leave"))
trans_r <- data.table(from=c("a","b","c","b","c"), to=c("b","c","d","b","b"), value=c(8,6,5,2,1))
print(states)
print(trans_r)
chart <- Transitions(states, trans_r, display="single")
```

![One directed graph, R / data.table](man/figures/readme-m6/transitions-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Transitions](#transitions) · [API index](#public-api-index)

</details>

<details>
<summary>Board</summary>

display is single, board, grid, tabs, or sections. board and grid are the matrix-and-graph board. tabs and sections place those same views.

Capability `transitions`. API: `TransitionBoard`, `Transitions`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
print(states)
print(trans)
chart = vi.Transitions(states, trans, value="value", display="board", title="States")
```

![Board, Python / Polars](man/figures/readme-m6/transitions-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
states <- data.table(id=c("a","b","c","d"), label=c("Arrive","Queue","Serve","Leave"))
trans_r <- data.table(from=c("a","b","c","b","c"), to=c("b","c","d","b","b"), value=c(8,6,5,2,1))
print(states)
print(trans_r)
chart <- Transitions(states, trans_r, display="board")
```

![Board, R / data.table](man/figures/readme-m6/transitions-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Transitions](#transitions) · [API index](#public-api-index)

</details>

<details>
<summary>Focus one state</summary>

focus must be a supplied state id. On a board, the same argument highlights that state in the views.

Capability `transitions`. API: `Transitions`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
print(states)
print(trans)
chart = vi.Transitions(states, trans, value="value", focus="a", title="States")
```

![Focus one state, Python / Polars](man/figures/readme-m6/transitions-focus-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
states <- data.table(id=c("a","b","c","d"), label=c("Arrive","Queue","Serve","Leave"))
trans_r <- data.table(from=c("a","b","c","b","c"), to=c("b","c","d","b","b"), value=c(8,6,5,2,1))
print(states)
print(trans_r)
chart <- Transitions(states, trans_r, display="single", focus="a")
```

![Focus one state, R / data.table](man/figures/readme-m6/transitions-focus-r.png)

</details>

[Chart gallery](#chart-gallery) · [Transitions](#transitions) · [API index](#public-api-index)

</details>

<details>
<summary>Save the graph and reopen it</summary>

The reopened object is the same directed graph. The archive is editable. HTML remains a snapshot.

Capability `transitions`. API: `Transitions`, `open_chart`, `vi_open`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
print(states)
print(trans)
import tempfile
from pathlib import Path
chart = vi.Transitions(states, trans, value="value", title="States")
folder = Path(tempfile.mkdtemp())
chart.save(folder / "states.vi")
chart = vi.open_chart(folder / "states.vi")
```

![Save the graph and reopen it, Python / Polars](man/figures/readme-m6/transitions-reopen-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
states <- data.table(id=c("a","b","c","d"), label=c("Arrive","Queue","Serve","Leave"))
trans_r <- data.table(from=c("a","b","c","b","c"), to=c("b","c","d","b","b"), value=c(8,6,5,2,1))
print(states)
print(trans_r)
chart <- Transitions(states, trans_r, display="single")
folder <- tempfile()
dir.create(folder)
archive <- file.path(folder, "states.rds")
vi_save(chart, archive)
chart <- vi_open(archive)
```

![Save the graph and reopen it, R / data.table](man/figures/readme-m6/transitions-reopen-r.png)

</details>

[Chart gallery](#chart-gallery) · [Transitions](#transitions) · [API index](#public-api-index)

</details>

</details>

<a id="evolution"></a>

<details>
<summary>Evolution</summary>

Playback walks supplied states. time and keys are required. The player does not interpolate a new observation.

<details>
<summary>Supplied states</summary>

t is the supplied state, 0 through 3. id is Harbor, Market, or Garden. x and y are the supplied position in that state. The player does not insert a state between them.

Capability `evolution`. API: `Evolution`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
evo = pl.DataFrame({
    "t": [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    "id": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "x": [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
    "y": [12.0, 18.0, 9.0, 20.0, 16.0, 14.0, 28.0, 22.0, 18.0, 24.0, 30.0, 21.0],
})
print(evo)
chart = vi.Evolution(data=evo, x="x", y="y", time="t", keys="id", title="Counter positions")
```

![Supplied states, Python / Polars](man/figures/readme-m6/evolution-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
evo <- data.table(t=c(0,0,0,1,1,1,2,2,2,3,3,3), id=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), x=c(1,2,3,1.4,2.2,3.1,1.8,2.5,3.4,2.2,2.8,3.6), y=c(12,18,9,20,16,14,28,22,18,24,30,21))
print(evo)
chart <- Evolution(evo, x="x", y="y", time="t", keys="id", title="Counter positions")
```

![Supplied states, R / data.table](man/figures/readme-m6/evolution-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Evolution](#evolution) · [API index](#public-api-index)

</details>

<details>
<summary>A bar player with a slower interval</summary>

Capability `evolution`. API: `Evolution`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
evo = pl.DataFrame({
    "t": [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    "id": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "x": [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
    "y": [12.0, 18.0, 9.0, 20.0, 16.0, 14.0, 28.0, 22.0, 18.0, 24.0, 30.0, 21.0],
})
print(evo)
chart = vi.Evolution(data=evo, x="x", y="y", time="t", keys="id", type="bar", interval=1500, title="States")
```

![A bar player with a slower interval, Python / Polars](man/figures/readme-m6/evolution-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
evo <- data.table(t=c(0,0,0,1,1,1,2,2,2,3,3,3), id=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), x=c(1,2,3,1.4,2.2,3.1,1.8,2.5,3.4,2.2,2.8,3.6), y=c(12,18,9,20,16,14,28,22,18,24,30,21))
print(evo)
chart <- Evolution(evo, x="x", y="y", time="t", keys="id", type="bar", interval=1500, title="States")
```

![A bar player with a slower interval, R / data.table](man/figures/readme-m6/evolution-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Evolution](#evolution) · [API index](#public-api-index)

</details>

<details>
<summary>Emphasize values that differ from the previous state</summary>

emphasize='change' rings a point whose supplied value differs from the previous state in that scenario. The ring is display-only.

Capability `evolution`. API: `Evolution`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
panel = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0, 15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0, 46.0, 40.0, 31.0, 41.0, 38.0, 26.0],
    "plan": [20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0, 32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0, 16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0, 42.0, 38.0, 29.0, 40.0, 37.0, 27.0],
    "scenario": ["base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"],
})
print(panel)
chart = vi.Evolution(data=panel, x="region", y="amount", time="month", keys="region", scenario="scenario", emphasize="change", title="Takings")
```

![Emphasize values that differ from the previous state, Python / Polars](man/figures/readme-m6/evolution-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
panel <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,22,26,16,28,30,20,34,33,24,40,36,27,36,34,22,21,27,15,26,29,19,33,34,23,39,37,28,46,40,31,41,38,26), plan=c(20,25,14,23,27,17,27,29,19,32,32,23,38,35,26,37,35,24,22,26,16,25,28,18,31,33,22,36,35,26,42,38,29,40,37,27), scenario=c("base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt"))
print(panel)
chart <- Evolution(panel, x="region", y="amount", time="month", keys="region", scenario="scenario", emphasize="change", title="Takings")
```

![Emphasize values that differ from the previous state, R / data.table](man/figures/readme-m6/evolution-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Evolution](#evolution) · [API index](#public-api-index)

</details>

</details>

<a id="world"></a>

<details>
<summary>World</summary>

A world binds one supplied table to ordinary chart templates and returns a display. Templates must be retained charts, not displays.

<details>
<summary>Two views, one table</summary>

This call keeps one scenario, so each counter is a single row in a month. The next example keeps both scenarios.

Capability `world`. API: `World`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
panel = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0, 15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0, 46.0, 40.0, 31.0, 41.0, 38.0, 26.0],
    "plan": [20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0, 32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0, 16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0, 42.0, 38.0, 29.0, 40.0, 37.0, 27.0],
    "scenario": ["base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"],
})
print(panel)
base = panel.filter(pl.col("scenario") == "base")
chart = vi.World(base, vi.Lines(data=base, x="region", y="amount", title="Takings"), vi.Bars(data=base, x="region", y="plan", title="Plan"), time="month", keys="region")
```

![Two views, one table, Python / Polars](man/figures/readme-m6/world-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
panel <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,22,26,16,28,30,20,34,33,24,40,36,27,36,34,22,21,27,15,26,29,19,33,34,23,39,37,28,46,40,31,41,38,26), plan=c(20,25,14,23,27,17,27,29,19,32,32,23,38,35,26,37,35,24,22,26,16,25,28,18,31,33,22,36,35,26,42,38,29,40,37,27), scenario=c("base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt"))
print(panel)
base <- panel[scenario == "base"]
chart <- vi_world(base, Lines(base, x="region", y="amount", title="Takings"), Bars(base, x="region", y="plan", title="Plan"), time="month", keys="region")
```

![Two views, one table, R / data.table](man/figures/readme-m6/world-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [World](#world) · [API index](#public-api-index)

</details>

<details>
<summary>Two scenarios</summary>

Capability `world`. API: `World`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
panel = pl.DataFrame({
    "month": ["Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun"],
    "region": ["Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden"],
    "amount": [18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0, 15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0, 46.0, 40.0, 31.0, 41.0, 38.0, 26.0],
    "plan": [20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0, 32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0, 16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0, 42.0, 38.0, 29.0, 40.0, 37.0, 27.0],
    "scenario": ["base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "base", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"],
})
print(panel)
chart = vi.World(panel, vi.Lines(data=panel, x="region", y="amount", title="Takings"), vi.Bars(data=panel, x="region", y="plan", title="Plan"), time="month", keys="region", scenario="scenario", columns=2)
```

![Two scenarios, Python / Polars](man/figures/readme-m6/world-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
panel <- data.table(month=c("Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun","Jan","Jan","Jan","Feb","Feb","Feb","Mar","Mar","Mar","Apr","Apr","Apr","May","May","May","Jun","Jun","Jun"), region=c("Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden","Harbor","Market","Garden"), amount=c(18,24,12,22,26,16,28,30,20,34,33,24,40,36,27,36,34,22,21,27,15,26,29,19,33,34,23,39,37,28,46,40,31,41,38,26), plan=c(20,25,14,23,27,17,27,29,19,32,32,23,38,35,26,37,35,24,22,26,16,25,28,18,31,33,22,36,35,26,42,38,29,40,37,27), scenario=c("base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","base","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt","alt"))
print(panel)
chart <- vi_world(panel, Lines(panel, x="region", y="amount", title="Takings"), Bars(panel, x="region", y="plan", title="Plan"), time="month", keys="region", scenario="scenario", columns=2)
```

![Two scenarios, R / data.table](man/figures/readme-m6/world-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [World](#world) · [API index](#public-api-index)

</details>

<details>
<summary>A guide on a numeric view</summary>

The guide reads the first supplied observation of each state. It does not add a state.

Capability `world`. API: `World`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
guide_frame = pl.DataFrame({
    "t": [1, 2, 3],
    "id": ["a", "a", "a"],
    "x": [0.0, 1.0, 2.0],
    "y": [3.0, 5.0, 4.0],
    "heading": ["Open", "Next", "Later"],
    "note": ["Start", "Middle", "Close"],
    "xmin": [0.0, 0.0, 0.0],
    "xmax": [3.0, 3.0, 3.0],
    "ymin": [0.0, 0.0, 0.0],
    "ymax": [8.0, 8.0, 8.0],
    "px": [0.0, 1.0, 2.0],
    "py": [3.0, 5.0, 4.0],
    "plabel": ["A", "A", "A"],
})
print(guide_frame)
chart = vi.World(guide_frame, vi.Points(data=guide_frame, x="x", y="y", title="Position"), time="t", keys="id", guide={"heading": "heading", "text": "note", "xlim": ["xmin", "xmax"], "ylim": ["ymin", "ymax"], "point": ["px", "py", "plabel"]})
```

![A guide on a numeric view, Python / Polars](man/figures/readme-m6/world-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
guide_frame <- data.table(t=c(1,2,3), id=c("a","a","a"), x=c(0,1,2), y=c(3,5,4), heading=c("Open","Next","Later"), note=c("Start","Middle","Close"), xmin=c(0,0,0), xmax=c(3,3,3), ymin=c(0,0,0), ymax=c(8,8,8), px=c(0,1,2), py=c(3,5,4), plabel=c("A","A","A"))
print(guide_frame)
chart <- vi_world(guide_frame, Points(guide_frame, x="x", y="y", title="Position"), time="t", keys="id", guide=list(heading="heading", text="note", xlim=c("xmin", "xmax"), ylim=c("ymin", "ymax"), point=c("px", "py", "plabel")))
```

![A guide on a numeric view, R / data.table](man/figures/readme-m6/world-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [World](#world) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Composition and display

<a id="composition"></a>

group and display on a constructor build series or one chart per group. Display, tabs, and sections place charts you already built, including different families.

[Display, tabs, and sections](#composition)

<details>
<summary>Display, tabs, and sections</summary>

Display places charts you already built. Tabs and sections keep those same charts. relayout and vi_relayout change placement on the retained object. A running session can apply that placement without rebuilding the charts.

<details>
<summary>Two charts</summary>

Capability `display`. API: `Display`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Display(vi.Lines(data=sales, x="month", y="amount", title="Takings"), vi.Bars(data=sales, x="month", y="plan", title="Plan"), columns=2, titles=["Takings", "Plan"])
```

![Two charts, Python / Polars](man/figures/readme-m6/display-minimal-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Display(Lines(sales, x="month", y="amount", title="Takings"), Bars(sales, x="month", y="plan", title="Plan"), columns=2)
```

![Two charts, R / data.table](man/figures/readme-m6/display-minimal-r.png)

</details>

[Chart gallery](#chart-gallery) · [Display, tabs, and sections](#composition) · [API index](#public-api-index)

</details>

<details>
<summary>A named layout</summary>

Capability `display`. API: `Display`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Display(main=vi.Lines(data=sales, x="month", y="amount", title="Takings"), side=vi.Bars(data=sales, x="month", y="plan", title="Plan"), layout=["main main side"], widths=[1, 1, 1])
```

![A named layout, Python / Polars](man/figures/readme-m6/display-common-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Display(main=Lines(sales, x="month", y="amount", title="Takings"), side=Bars(sales, x="month", y="plan", title="Plan"), layout=c("main main side"), widths=c(1, 1, 1))
```

![A named layout, R / data.table](man/figures/readme-m6/display-common-r.png)

</details>

[Chart gallery](#chart-gallery) · [Display, tabs, and sections](#composition) · [API index](#public-api-index)

</details>

<details>
<summary>Stack the same two charts</summary>

This edits placement on the retained display. The charts stay the same objects. A page that is already open changes through live.relayout or vi_relayout(..., session=), which needs that session.

Capability `display`. API: `Display`, `relayout`, `vi_relayout`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
board = vi.Display(main=vi.Lines(data=sales, x="month", y="amount", title="Takings"), side=vi.Bars(data=sales, x="month", y="plan", title="Plan"), layout=["main main side"], widths=[1, 1, 1])
chart = board.relayout(layout=["main", "side"], widths=None)
```

![Stack the same two charts, Python / Polars](man/figures/readme-m6/display-relayout-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
board <- Display(main=Lines(sales, x="month", y="amount", title="Takings"), side=Bars(sales, x="month", y="plan", title="Plan"), layout=c("main main side"), widths=c(1, 1, 1))
chart <- vi_relayout(board, layout=c("main", "side"), widths=NULL)
```

![Stack the same two charts, R / data.table](man/figures/readme-m6/display-relayout-r.png)

</details>

[Chart gallery](#chart-gallery) · [Display, tabs, and sections](#composition) · [API index](#public-api-index)

</details>

<details>
<summary>Tabs, then edit one view</summary>

Python edit_view also accepts a zero-based index. R vi_edit_view accepts a one-based index or a title path.

Capability `display`. API: `Tabs`, `Sections`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Tabs(vi.Lines(data=sales, x="month", y="amount", title="Takings"), vi.Bars(data=sales, x="month", y="plan", title="Plan"), titles=["Takings", "Plan"])
chart = chart.edit_view("Takings", y_label="Takings")
```

![Tabs, then edit one view, Python / Polars](man/figures/readme-m6/tabs-advanced-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- vi_tabs(list(Lines(sales, x="month", y="amount", title="Takings"), Bars(sales, x="month", y="plan", title="Plan")), titles=c("Takings", "Plan"))
chart <- vi_edit_view(chart, list("Takings"), y_label="Takings")
```

![Tabs, then edit one view, R / data.table](man/figures/readme-m6/tabs-advanced-r.png)

</details>

[Chart gallery](#chart-gallery) · [Display, tabs, and sections](#composition) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Customization and advanced APIs

<a id="advanced"></a>

Themes, parameter discovery, the editable archive, and replacing the table on a chart you already hold.

[Lifecycle, discovery, parameters, and themes](#lifecycle)

<a id="lifecycle"></a>

<details>
<summary>Lifecycle, discovery, parameters, and themes</summary>

The same chart object is what you customize, save, and reopen.

<details>
<summary>Create, customize, navigate, select, save, reopen, export</summary>

Python LiveSession.select uses the tokens from selection_keys. R vi_select sends the supplied key, such as a month name, through a live proxy. The archive is the editable file. The HTML file is a snapshot.

Capability `lifecycle`. API: `Lines`, `customize`, `navigate`, `selection_keys`, `save`, `open_chart`, `export`, `vi_save`, `vi_open`, `vi_navigate`, `vi_selection`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
import tempfile
from pathlib import Path
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", keys="month")
chart = chart.customize(title="Revised takings", x_label="Month", y_label="Takings", zoom=True)
chart = chart.navigate(x=(0, 60))
window = chart.viewport()
tokens = chart.selection_keys()
folder = Path(tempfile.mkdtemp())
chart.save(folder / "amounts.vi")
chart = vi.open_chart(folder / "amounts.vi")
chart = chart.customize(title="After reopen")
chart.export(folder / "amounts.html")
```

![Create, customize, navigate, select, save, reopen, export, Python / Polars](man/figures/readme-m6/lifecycle-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
chart <- Lines(sales, x="month", y="amount", title="Counter takings")
chart <- vi_customize(chart, title="Revised takings", x_label="Month", y_label="Takings", zoom=TRUE)
chart <- vi_navigate(chart, x=c(0, 60))
chart <- vi_selection(chart, keys="month")
folder <- tempfile()
dir.create(folder)
archive <- file.path(folder, "amounts.rds")
vi_save(chart, archive)
chart <- vi_open(archive)
chart <- vi_customize(chart, title="After reopen")
vi_save(chart, file.path(folder, "amounts.html"))
```

![Create, customize, navigate, select, save, reopen, export, R / data.table](man/figures/readme-m6/lifecycle-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lifecycle, discovery, parameters, and themes](#lifecycle) · [API index](#public-api-index)

</details>

<details>
<summary>Ask what the library can draw</summary>

Capability `discovery`. API: `discover`, `capabilities`, `vi_discover`, `vi_capabilities`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
guide = vi.discover()
cards = vi.discover("compare amounts across regions", limit=3)
print(cards)
catalog = vi.capabilities("line")
```

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
guide <- vi_discover()
cards <- vi_discover("compare amounts across regions", limit=3, executable=TRUE, compact=TRUE)
print(cards)
catalog <- vi_capabilities(search="line")
```

</details>

[Chart gallery](#chart-gallery) · [Lifecycle, discovery, parameters, and themes](#lifecycle) · [API index](#public-api-index)

</details>

<details>
<summary>Read a parameter, then keep an unknown native property</summary>

This is the pass-through for a name the basis tables do not list. Ordinary titles, labels, legends, and zoom use customize. Known ECharts fields use native with their real names, as in the chart examples.

Capability `config`. API: `config_parameters`, `config_parameter`, `config_diagnose`, `vi_config_parameters`, `vi_config_parameter`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
lines = vi.config_parameters("lines")
title = vi.config_parameter("vi:title")
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", native={"viReadmeProbe": True})
kept = chart.option["viReadmeProbe"]
diagnosis = vi.config_diagnose(chart.option)
```

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
lines <- vi_config_parameters("lines")
title <- vi_config_parameter("vi:title")
chart <- Lines(sales, x="month", y="amount", title="Counter takings", native=list(viReadmeProbe=TRUE))
diagnosis <- vi_config_diagnose(vi_plot_option(chart))
```

</details>

[Chart gallery](#chart-gallery) · [Lifecycle, discovery, parameters, and themes](#lifecycle) · [API index](#public-api-index)

</details>

<details>
<summary>Use an installed theme by name</summary>

Omitting theme and design applies nocturne. Naming theme="nocturne" is the same installed design. R also accepts the older presets report, midnight, paper, and presentation when you pass them. Python raises VI_DESIGN for those four names. studio is one registry theme, not the default.

Capability `theme`. API: `theme`, `designs`, `Lines`, `vi_theme`, `vi_designs`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
installed = list(vi.designs().inspect())
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", theme="nocturne")
```

![Use an installed theme by name, Python / Polars](man/figures/readme-m6/theme-installed-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
installed <- names(vi_designs()$entries)
chart <- Lines(sales, x="month", y="amount", title="Counter takings", theme="nocturne")
```

![Use an installed theme by name, R / data.table](man/figures/readme-m6/theme-installed-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lifecycle, discovery, parameters, and themes](#lifecycle) · [API index](#public-api-index)

</details>

<details>
<summary>Replace the table and keep editing</summary>

Python chart.update replaces the retained table and keeps the recipe. R vi_update does that through a live proxy. Without a session, build the chart again from the revised table. Adding 1 is part of this example. The chart does not add it.

Capability `update`. API: `update`, `vi_update`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings")
revised = sales.with_columns(pl.col("amount") + 1)
chart = chart.update(revised, title="Revised takings")
```

![Replace the table and keep editing, Python / Polars](man/figures/readme-m6/update-continue-py.png)

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
sales <- data.table(month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"), amount=c(42,39,48,55,61,68,74,71,63,58,52,70), plan=c(44,44,50,54,60,66,70,70,64,58,54,66))
print(sales)
revised <- copy(sales)[, amount := amount + 1]
chart <- Lines(revised, x="month", y="amount", title="Revised takings")
```

![Replace the table and keep editing, R / data.table](man/figures/readme-m6/update-continue-r.png)

</details>

[Chart gallery](#chart-gallery) · [Lifecycle, discovery, parameters, and themes](#lifecycle) · [API index](#public-api-index)

</details>

<details>
<summary>Data-only interval option</summary>

The option keeps the supplied estimates and endpoints. It does not add a tooltip formatter or a renderItem. R data_only_option requires a data.frame. The interactive Forest chart is a different object.

Capability `data_only`. API: `data_only_option`.

<details>
<summary>Python / Polars</summary>

```python
import polars as pl
import visualization_intelligence as vi
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020"],
    "estimate": [1.4, 0.8],
    "lower": [0.6, 0.1],
    "upper": [2.2, 1.5],
})
print(forest)
option = vi.data_only_option(forest, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")
```

</details>

<details>
<summary>R / data.table</summary>

```r
library(VisualizationIntelligence)
library(data.table)
invisible(vi_config(trust=TRUE))
forest <- data.table(label=c("Adams 2019","Berg 2020"), estimate=c(1.4,0.8), lower=c(0.6,0.1), upper=c(2.2,1.5))
print(forest)
option <- data_only_option(forest, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")
```

</details>

[Chart gallery](#chart-gallery) · [Lifecycle, discovery, parameters, and themes](#lifecycle) · [API index](#public-api-index)

</details>

</details>

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Parameter discovery

<a id="parameter-discovery"></a>

Shared basis tables list the parameter, the accepted type, the constraints, the default source, and where it applies. They are the same files in R and Python.

- [Basis overview](inst/config/basis/1.0.0/README.md)
- [High-level arguments](inst/config/basis/1.0.0/vi/parameters.csv) such as title, labels, legend, and zoom
- [Common ECharts surface](inst/config/basis/1.0.0/common/parameters.csv)
- Family tables: [lines](inst/config/basis/1.0.0/lines/parameters.csv), [bars](inst/config/basis/1.0.0/bars/parameters.csv), [areas](inst/config/basis/1.0.0/areas/parameters.csv), [points](inst/config/basis/1.0.0/points/parameters.csv), [heatmap](inst/config/basis/1.0.0/heatmap/parameters.csv), [candles](inst/config/basis/1.0.0/candles/parameters.csv), [forest](inst/config/basis/1.0.0/forest/parameters.csv)

Ordinary customization is `customize` / `vi_customize`: title, axis names, legend, zoom, labels, font, background, and theme. You do not need a native ECharts object for those.

Native customization is the `native` argument. Use a real ECharts field, such as `legend.itemGap` or `tooltip.confine`. Known properties are checked when you ask for a diagnosis. A property the tables do not list stays on the option. The parameter example keeps `viReadmeProbe` for that case only.

The shared basis lists the legacy presets `report`, `midnight`, `paper`, and `presentation`. R accepts those names on `theme=`. Python resolves a theme string through the design registry, which does not include those four names, and raises `VI_DESIGN`. Omitting `theme` on a short constructor applies `nocturne` in both languages. A design-registry name is an argument of that constructor. The installed names are listed in [Themes](#themes).

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Themes

<a id="themes"></a>

Installed design-registry themes: `studio`, `nocturne`, `editorial`, `aurora`, `copper`, `ink`, `laboratory`, `fieldnotes`, `blueprint`, `observatory`, `clinical`, `journal`, `gazette`, `folio`, `atlas`, `letterpress`, `contrast-light`, `contrast-dark`, `signal`, `vellum`, `swiss`, `graphite`, `silence`, `porcelain`, `linen`, `arctic`, `slate`, `velvet`, `ember`, `circuit`, `bauhaus`, `orchid`.

Omit `theme` and both languages apply `nocturne`. Pass `theme="nocturne"`, `theme="studio"`, or any other name from the catalog to select it. The same call in R is `theme="studio"` on a short constructor that has that argument. `Ternary`, `Vectors`, and `Chord` take `design=` in R and `theme=` in Python for that same name.

Derive a theme with `vi.theme("research", extends="nocturne", colors=["#FFB454", "#67D4BF"], font_size=15)` or `vi_theme("research", extends="nocturne", colors=c("#FFB454", "#67D4BF"), font_size=15)`, then pass that object as `theme=`. `chart.customize(theme="editorial")` and `vi_customize(chart, theme="editorial")` change the theme on a retained chart that accepts it. Explicit `native` fields are merged after that paint, so a field you set stays.

R `vi_theme()` without `extends` or `colors` still builds one of `report`, `midnight`, `paper`, or `presentation`. Those four names are not registry entries. Lower-level R builders such as `vi_treemap()`, `vi_heatmap()`, `vi_sankey()`, `vi_funnel()`, and `vi_gauge()` default to that `vi_theme()` preset. The short constructors apply nocturne when you omit the design. Public `Surface3D()` applies nocturne in both languages. R `vi_points_3d()`, `vi_path_3d()`, and `vi_vectors_3d()` apply studio when `design` is omitted. Python `Points3D`, `Path3D`, and `Vectors3D` apply nocturne.

The pictures below are one `Bars` chart of the same counter takings and plan, exported from the installed Python package with `theme=` set to each registry name. Mode, style, fill, type, palette, and background are the values on that installed design. R applies the same registry entry. An R short constructor also adds the source subtitle described under language differences, so the toolbox sits lower on that page.

### Light professional

#### `studio`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#FAFCFF`.

Palette: `#147D92`, `#AD5426`, `#6A66B5`, `#358068`, `#B95276`, `#707A37`.

Python `theme="studio"`. R `theme="studio"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="studio"`.

![studio](man/figures/readme-m6/theme-studio.png)

#### `journal`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#FFFDF7`.

Palette: `#8D3038`, `#376978`, `#726431`, `#725E90`.

Python `theme="journal"`. R `theme="journal"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="journal"`.

![journal](man/figures/readme-m6/theme-journal.png)

#### `gazette`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#F0EFE9`.

Palette: `#283B45`, `#A14729`, `#5A6835`, `#7A4E68`.

Python `theme="gazette"`. R `theme="gazette"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="gazette"`.

![gazette](man/figures/readme-m6/theme-gazette.png)

#### `folio`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#FAF4EF`.

Palette: `#8D426A`, `#276D67`, `#A45B29`, `#5D5695`.

Python `theme="folio"`. R `theme="folio"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="folio"`.

![folio](man/figures/readme-m6/theme-folio.png)

#### `atlas`

light professional. Fill `flat`. Type `Georgia, serif` at 14. Background `#EEF3EC`.

Palette: `#2B6B58`, `#AF542A`, `#3C6A99`, `#8B5678`.

Python `theme="atlas"`. R `theme="atlas"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="atlas"`.

![atlas](man/figures/readme-m6/theme-atlas.png)

#### `letterpress`

light professional. Fill `flat`. Type `Consolas, monospace` at 14. Background `#F7F1DE`.

Palette: `#5E4630`, `#9B342C`, `#346D66`, `#7A5A8C`.

Python `theme="letterpress"`. R `theme="letterpress"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="letterpress"`.

![letterpress](man/figures/readme-m6/theme-letterpress.png)

#### `contrast-light`

light professional. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#003F77`, `#9C3100`, `#006338`, `#702B91`.

Python `theme="contrast-light"`. R `theme="contrast-light"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="contrast-light"`.

![contrast-light](man/figures/readme-m6/theme-contrast-light.png)

#### `porcelain`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#F3F6FF`.

Palette: `#385EA0`, `#AE573D`, `#4B7A69`, `#87549E`.

Python `theme="porcelain"`. R `theme="porcelain"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="porcelain"`.

![porcelain](man/figures/readme-m6/theme-porcelain.png)

#### `linen`

light professional. Fill `gradient`. Type `Georgia, serif` at 14. Background `#F7F5ED`.

Palette: `#677738`, `#A75D39`, `#407784`, `#885D83`.

Python `theme="linen"`. R `theme="linen"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="linen"`.

![linen](man/figures/readme-m6/theme-linen.png)

#### `arctic`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#EFF9FC`.

Palette: `#146A96`, `#A84C55`, `#397D66`, `#6B5AB1`.

Python `theme="arctic"`. R `theme="arctic"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="arctic"`.

![arctic](man/figures/readme-m6/theme-arctic.png)

#### `bauhaus`

light professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#FFF6E5`.

Palette: `#B32D35`, `#265AA8`, `#8D6C00`, `#286C51`.

Python `theme="bauhaus"`. R `theme="bauhaus"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="bauhaus"`.

![bauhaus](man/figures/readme-m6/theme-bauhaus.png)

#### `orchid`

light professional. Fill `gradient`. Type `Georgia, serif` at 14. Background `#F8EFFC`.

Palette: `#8539A1`, `#227A7B`, `#B04D5C`, `#727229`.

Python `theme="orchid"`. R `theme="orchid"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="orchid"`.

![orchid](man/figures/readme-m6/theme-orchid.png)

### Dark professional

#### `nocturne`

dark professional. Fill `gradient`. Type `Segoe UI, system-ui, sans-serif` at 14. Background `#100C2A`.

Palette: `#4992FF`, `#7CFFB2`, `#FDDD60`, `#FF6E76`, `#58D9F9`, `#DD79FF`.

Python `theme="nocturne"`. R `theme="nocturne"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="nocturne"`.

![nocturne](man/figures/readme-m6/theme-nocturne.png)

#### `contrast-dark`

dark professional. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#000000`.

Palette: `#6FDFFF`, `#FFD468`, `#AAEF90`, `#F4A6DF`.

Python `theme="contrast-dark"`. R `theme="contrast-dark"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="contrast-dark"`.

![contrast-dark](man/figures/readme-m6/theme-contrast-dark.png)

#### `signal`

dark professional. Fill `flat`. Type `Consolas, monospace` at 14. Background `#171C22`.

Palette: `#FFD35C`, `#88D8FF`, `#F5A5BD`, `#B3E5A0`.

Python `theme="signal"`. R `theme="signal"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="signal"`.

![signal](man/figures/readme-m6/theme-signal.png)

#### `slate`

dark professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#222B36`.

Palette: `#8DC8FF`, `#F5BC80`, `#9AD4BD`, `#D2B7F3`.

Python `theme="slate"`. R `theme="slate"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="slate"`.

![slate](man/figures/readme-m6/theme-slate.png)

#### `velvet`

dark professional. Fill `gradient`. Type `Georgia, serif` at 14. Background `#2B1B30`.

Palette: `#E6AFE5`, `#FFCA94`, `#95DCC9`, `#A7CAFF`.

Python `theme="velvet"`. R `theme="velvet"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="velvet"`.

![velvet](man/figures/readme-m6/theme-velvet.png)

#### `ember`

dark professional. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#281D21`.

Palette: `#FFAD84`, `#D2BDFF`, `#8ED8C9`, `#F2D77D`.

Python `theme="ember"`. R `theme="ember"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="ember"`.

![ember](man/figures/readme-m6/theme-ember.png)

#### `circuit`

dark professional. Fill `gradient`. Type `Consolas, monospace` at 14. Background `#0E2723`.

Palette: `#81E5B0`, `#EBD28A`, `#96C8FF`, `#ECA6C6`.

Python `theme="circuit"`. R `theme="circuit"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="circuit"`.

![circuit](man/figures/readme-m6/theme-circuit.png)

### Light scientific

#### `editorial`

light scientific. Fill `flat`. Type `Georgia, serif` at 14. Background `#FCF8F0`.

Palette: `#773F66`, `#277A78`, `#9C6634`, `#4B5E87`.

Python `theme="editorial"`. R `theme="editorial"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="editorial"`.

![editorial](man/figures/readme-m6/theme-editorial.png)

#### `laboratory`

light scientific. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#006783`, `#AE4D18`, `#5A6D16`, `#765491`.

Python `theme="laboratory"`. R `theme="laboratory"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="laboratory"`.

![laboratory](man/figures/readme-m6/theme-laboratory.png)

#### `fieldnotes`

light scientific. Fill `flat`. Type `Georgia, serif` at 14. Background `#F4F2E7`.

Palette: `#3E663D`, `#96552A`, `#426F83`, `#815878`.

Python `theme="fieldnotes"`. R `theme="fieldnotes"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="fieldnotes"`.

![fieldnotes](man/figures/readme-m6/theme-fieldnotes.png)

#### `clinical`

light scientific. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#F3FAFA`.

Palette: `#006D77`, `#934F36`, `#695CA6`, `#467833`.

Python `theme="clinical"`. R `theme="clinical"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="clinical"`.

![clinical](man/figures/readme-m6/theme-clinical.png)

### Dark presentation

#### `aurora`

dark presentation. Fill `gradient`. Type `system-ui, sans-serif` at 14. Background `#08242C`.

Palette: `#57F2CF`, `#9AA8FF`, `#FFC77A`, `#F98DB8`.

Python `theme="aurora"`. R `theme="aurora"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="aurora"`.

![aurora](man/figures/readme-m6/theme-aurora.png)

### Dark scientific

#### `copper`

dark scientific. Fill `gradient`. Type `Georgia, serif` at 14. Background `#251E1A`.

Palette: `#EAA76C`, `#8FD3CD`, `#E9D4A4`, `#A4AEF0`.

Python `theme="copper"`. R `theme="copper"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="copper"`.

![copper](man/figures/readme-m6/theme-copper.png)

#### `blueprint`

dark scientific. Fill `flat`. Type `Consolas, monospace` at 14. Background `#102F50`.

Palette: `#85DFFF`, `#FFCF85`, `#ADE0B0`, `#D1B6FF`.

Python `theme="blueprint"`. R `theme="blueprint"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="blueprint"`.

![blueprint](man/figures/readme-m6/theme-blueprint.png)

#### `observatory`

dark scientific. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#141422`.

Palette: `#B3B4FF`, `#FFBC98`, `#85DDD3`, `#E3A9D5`.

Python `theme="observatory"`. R `theme="observatory"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="observatory"`.

![observatory](man/figures/readme-m6/theme-observatory.png)

### Light minimal

#### `ink`

light minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#223047`, `#64748B`, `#6C7786`, `#475569`.

Python `theme="ink"`. R `theme="ink"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="ink"`.

![ink](man/figures/readme-m6/theme-ink.png)

#### `vellum`

light minimal. Fill `flat`. Type `Georgia, serif` at 14. Background `#FFFEFA`.

Palette: `#4A625E`, `#9A6341`, `#655E8C`, `#3F7085`.

Python `theme="vellum"`. R `theme="vellum"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="vellum"`.

![vellum](man/figures/readme-m6/theme-vellum.png)

#### `swiss`

light minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#FFFFFF`.

Palette: `#C52E32`, `#205C8C`, `#45814D`, `#7754A1`.

Python `theme="swiss"`. R `theme="swiss"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="swiss"`.

![swiss](man/figures/readme-m6/theme-swiss.png)

#### `graphite`

light minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#EFF0F2`.

Palette: `#414C60`, `#6D5A45`, `#456A67`, `#785F7E`.

Python `theme="graphite"`. R `theme="graphite"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="graphite"`.

![graphite](man/figures/readme-m6/theme-graphite.png)

### Dark minimal

#### `silence`

dark minimal. Fill `flat`. Type `system-ui, sans-serif` at 14. Background `#15181B`.

Palette: `#CBD5DF`, `#DCC2A5`, `#AED2C7`, `#C9B9D8`.

Python `theme="silence"`. R `theme="silence"` on a short constructor that takes `theme=`. R `Ternary`, `Vectors`, and `Chord` use `design="silence"`.

![silence](man/figures/readme-m6/theme-silence.png)

Derivation, registration, save, and reopen are written out in [THEMES.md](THEMES.md). The pictures there are these same renders.

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Save, reopen, and live updates

<a id="save-reopen"></a>

The lifecycle example above is the whole loop: create, customize, navigate, record selection identity, save the editable archive, reopen it, export HTML, and keep editing.

Python selection tokens come from `chart.selection_keys()` after you pass `keys=` to Lines, Bars, Areas, or Points. A running session applies them with `live.select`:

```python
import polars as pl
import visualization_intelligence as vi
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar"],
    "amount": [42.0, 39.0, 48.0],
})
chart = vi.Lines(data=sales, x="month", y="amount", title="Counter takings", keys="month")
tokens = chart.selection_keys()
live = chart.serve()
live.wait_ready()
live.select([tokens[0]], replace=True)
live.close()
```


That live call needs a browser session, so it is not part of the batch that renders this README. The tokens themselves are produced by the lifecycle example.

R records the identity columns with `vi_selection(chart, keys="month")`. `vi_select` on a live proxy takes the supplied value, such as `"Jan"`, rather than the internal token.

`chart.update` / `vi_update` replaces the retained table. `group` and `display` on a constructor build one chart, or one independent chart per group. `Display`, `Tabs`, `Sections`, and `World` / `vi_world` compose charts you already built, including different families. Retained `relayout` / `vi_relayout` returns new placement; export or mount that object. On a board that is already open, `live.relayout(layout=[...])` and `vi_relayout(display, layout=, session=session)` update placement without replacing the charts. Those session calls are not in the rendered batch.

[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Language differences

<a id="language-differences"></a>

### Equivalent capabilities, different syntax

- `Ternary`, `Vectors`, and `Chord` select an installed design with `design=` in R and `theme=` in Python. Omitting either argument applies nocturne. `SurfaceViews` is the same composition in both languages.
- Python `Points3D`, `Path3D`, and `Vectors3D` are R `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d`.
- Python `Path3D` may omit `path` and follow row order as one trajectory. Naming `path` and `order` matches R `vi_path_3d`. R requires the path column.
- Python transition columns are `source` and `target`. R's single graph reads `from` and `to`. Pass `display="single"` in R when you want the graph rather than the board.
- Python `edit_view` indexes from zero. R `vi_edit_view` indexes from one. Both also accept the view title.
- Python `World` is R `vi_world`. Discovery lists `vi_world` for R and `World` for Python.
- A column list in Python is a vector in R. The parallel and radar examples show `variables=[...]` and `variables=c(...)`.
- The editable archive is `.vi` in Python and RDS in R. HTML is a snapshot either way. R writes a `lib/` directory beside the HTML.
- `group` names one column. `display` is `single`, `grid`, `tabs`, or `sections`, or a grid layout list. Lines, bars, areas, points, parallel coordinates, and `Distribution` keep `single` as several series in one chart. Pies, histograms, boxes, heatmaps, candles, forests, funnels, radar, calendars, trees, 3D bars, ternary charts, and planar vectors keep each group in its own chart, so use `grid`, `tabs`, or `sections`.

### Intentional host behavior

- R short constructors attach the subtitle `Source: unspecified; currentness: unknown` when the table has no source metadata. That line moves the toolbox from the nocturne position 74 to 81. Python does not attach that subtitle, so the toolbox stays at 74. An explicit `native` toolbox `top` replaces either number.
- R `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d` apply studio when `design` is omitted. The Python constructors apply nocturne. Public `Surface3D` applies nocturne in both languages.
- Scene layout is `supplied`, `layered`, `circular`, or `force` in both languages. Python's omitted layout is force when `x` and `y` are omitted. R's omitted layout uses supplied centers when every node has them, and layers otherwise. R `force` and `circular` accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.
- Python's default transition display is the single graph. R's default display is the board. Both accept `focus`. Holding and population tables require a board.
- R refuses extra layers on a long grouped line. Add the layer to one series, or pass several y columns.
- R `vi_theme()` without `extends` or `colors` builds `report`, `midnight`, `paper`, or `presentation`, and `.vi_public_theme` accepts those four names. Python's registry `get` raises `VI_DESIGN` for a name that is not one of the 32 installed designs. `vi-dark` is the native ECharts token for a dark canvas, not a registry name. Passing it leaves the nocturne background `#100C2A`.
- `vi_controls(theme=)` stores a widget theme token. A short constructor that applies a design replaces that token.
- Retained relayout returns a new display. Python `live.relayout` and R `vi_relayout(..., session=)` apply that placement on a mounted board.

### Genuine remaining differences

- R `Forest` selects a design with `design=`. Its formals do not include `theme=`. Python `Forest` accepts `theme=` and `chart.customize`.
- R `data_only_option` requires a data.frame. Python also accepts a retained `Bars`, `Lines`, `Areas`, `Points`, `Surface3D`, `Sankey`, or `Forest`, drops library tooltip formatters and a Forest library `renderItem`, and refuses a caller callback.
- R `Display` `link` is one non-empty group id, or it is omitted. `link=TRUE` is refused. `link_mode` is `all` or `selection`. Python `Display` has no `link` parameter. `Display(..., link=True)` raises `VI_LINK` and does not infer which observations match. Charts that accept `selection_group` share that group id.
- `vi_event_time_views` is the R constructor for a supplied event-time curve. Python has no event-time constructor. `Lines` can draw a supplied curve. Neither call estimates a Kaplan-Meier curve.
- Chord refuses a repeated endpoint pair unless `relationship_id` makes the relationship ids distinct. Network draws those endpoint pairs when the relationship table has no id column, because Scene checks relationship ids only when that column is present.
- R `Heatmap` refuses numeric x and y with `CATEGORY_IDENTITY`. Python `Heatmap` accepts numeric coordinates.

### The same rule in both languages

- A flat native array is valid when every member is a kind that property accepts. `magicType.type`, brush `type`, and dataZoom `type` accept strings. A number inside one of those arrays is refused, and so is a scalar number or an object. `title.padding` accepts numbers. `brush.yAxisName` accepts strings and numbers. An empty array stays valid. The rendered line, bar, and stack icons use `line`, `bar`, and `stack`. An explicit native `magicType.type` replaces the default list.
- R `Bars` legend values are `auto`, `top`, `bottom`, `left`, `right`, and `none`. `legend=FALSE` is position `none`, and the legend `show` flag is false. Python `Bars(..., legend=False)` also hides the legend.
- `y_formatter="currency"` is refused with `VI_FORMATTER`. An explicit template such as `{value} USD` is stored. The tokens `usd`, `eur`, `gbp`, `jpy`, `cny`, `dollar`, `dollars`, `euro`, and `euros` are stored as that text. They are not currency formats.
- A forest with one endpoint and a missing endpoint is refused. Both endpoints missing, a missing estimate, or endpoints supplied out of numeric order stay as supplied. The interval is not estimated or reordered.
- Timezone-aware Python datetimes and R `POSIXct` values on `Lines` set `useUTC` to true unless native `useUTC` is false. The prepared instants stay the supplied values. A naive Python datetime stays on a category axis.
- Both languages accept a supplied box-outlier table. That table cannot be combined with `group`. Build the chart, then compose it.
- A funnel refuses repeated stage names inside one chart. Use `group` and `display` when each group has unique stages, or compose separate funnels with `Display`. Hierarchies, gauges, networks, chords, and transitions are not partitioned by `group`, because a split would drop parents or misread the table. Build those charts, then compose them with `Display`.
- A chord keeps each supplied mass. It does not publish a node total.

## What is exported, and what is not a chart

The public index below is every export. Lower-level `vi_*` builders remain public. The short constructors above are the ordinary way in.

Radar, Tree, Calendar, Bar3D, and Chord are public constructors in both languages. These catalog rows still have no chart constructor: map, pictorialBar, themeRiver, matrix, globe, graphGL, map3D, scatterGL, linesGL, flowGL. `data_only_option` on a table returns a native option and does not add a formatter or a renderItem. Python also accepts a retained `Bars`, `Lines`, `Areas`, `Points`, `Surface3D`, `Sankey`, or `Forest`. That export drops library tooltip formatters and a Forest library `renderItem`, and it refuses a caller callback. The interactive chart is unchanged. R `data_only_option` still requires a data.frame. Rendering a chart does not establish that a data-only consumer accepts it. The acceptance ledger records the ReportIntelligence result for the interactive option and for this Python export. `Forest` is the retained interval chart.

```python
import polars as pl
import visualization_intelligence as vi
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020"],
    "estimate": [1.4, 0.8],
    "lower": [0.6, 0.1],
    "upper": [2.2, 1.5],
})
print(forest)
option = vi.data_only_option(forest, kind="interval", label="label", estimate="estimate", lower="lower", upper="upper", title="Intervals")
```


## Public API index

<a id="public-api-index"></a>

The matrix is the map between the two languages. The signature lists under it are the exact formals of this installed package. Ordinary constructors are separated from lower-level builders.

| Capability | R API | Python API | Notes |
|---|---|---|---|
| **Chart family** | | | |
| Line | `Lines` | `Lines` | Supplied x and y. |
| Bars | `Bars` | `Bars` | Supplied x and y. |
| Areas | `Areas` | `Areas` | Supplied x and y. |
| Points | `Points` | `Points` | Supplied pairs. |
| Pie and donut | `Pie` | `Pie` | hole= is the donut. Slice size is supplied. |
| Funnel | `Funnel` | `Funnel` | Stage order stays as supplied unless sort is set. |
| Gauge | `Gauge` | `Gauge` | One row is one gauge. |
| Histogram | `Histogram` | `Histogram` | Bins are supplied. |
| Boxes | `Boxes` | `Boxes` | Five supplied numbers. |
| Distribution | `Distribution` | `Distribution` | The curve is supplied. |
| Heatmap | `Heatmap` | `Heatmap` | Each cell is supplied. |
| Candles | `Candles` | `Candles` | Open, close, low, and high are supplied. |
| Forest | `Forest` | `Forest` | R uses design=. Python uses theme= and customize. |
| Treemap | `Treemap` | `Treemap` | Child values may not exceed the supplied parent. |
| Sunburst | `Sunburst` | `Sunburst` | The same supplied hierarchy as treemap. |
| Parallel | `Parallel` | `Parallel` | Each variable keeps its own range. |
| Radar | `Radar` | `Radar` | Bounds are supplied. |
| Calendar | `Calendar` | `Calendar` | Missing days stay missing. |
| Tree | `Tree` | `Tree` | Values are annotations, not subtree totals. |
| Bar3D | `Bar3D` | `Bar3D` | Signed heights are supplied. |
| Network | `Network` | `Network` | Nodes and links are supplied. |
| Sankey | `Sankey` | `Sankey` | Flows are supplied and are not balanced. |
| Chord | `Chord` | `Chord` | R uses design=. Python uses theme=. |
| **Scientific geometry** | | | |
| Surface | `Surface3D` | `Surface3D` | Coordinates and height are supplied. |
| Points in 3D | `vi_points_3d` | `Points3D` | Omitted design: R studio, Python nocturne. |
| Path in 3D | `vi_path_3d` | `Path3D` | R requires the path column. |
| Vectors in 3D | `vi_vectors_3d` | `Vectors3D` | Omitted design: R studio, Python nocturne. |
| Planar vectors | `Vectors` | `Vectors` | R uses design=. Python uses theme=. |
| Ternary | `Ternary` | `Ternary` | Components are not normalized. |
| Diagnostics | `Diagnostics` | `Diagnostics` | Coordinates are supplied. |
| Scene | `Scene` | `Scene` | Layout is supplied, layered, circular, or force. |
| Transitions | `Transitions` | `Transitions` | R reads from and to. Python reads source and target. |
| Evolution | `Evolution` | `Evolution` | States are supplied. Nothing is interpolated. |
| Event-time curve | `vi_event_time_views` | `Lines` | Python has no event-time constructor. Neither estimates a curve. |
| **Composition** | | | |
| World | `vi_world` | `World` | One supplied table bound to chart templates. |
| Display | `Display` | `Display` | Python has no link argument. |
| Tabs | `vi_tabs` | `Tabs` |  |
| Sections | `vi_sections` | `Sections` |  |
| Relayout | `vi_relayout` | `Composition.relayout` | Python method on the display object. |
| **Customization** | | | |
| Customize | `vi_customize` | `Chart.customize` | Edits the retained chart. |
| Derive a theme | `vi_theme` | `theme` | extends= copies a registry parent. |
| List themes | `vi_designs` | `designs` | The 32 installed names. |
| **Lifecycle** | | | |
| Save | `vi_save` | `Chart.save` | RDS in R, .vi in Python. |
| Reopen | `vi_open` | `open_chart` |  |
| Replace the table | `vi_update` | `Chart.update` | R vi_update goes through a live proxy. Without a session, build the chart again. |
| Navigate | `vi_navigate` | `Chart.navigate` |  |
| Discover | `vi_discover` | `discover` | Ranks catalog cards. It does not choose a statistical method. |
| **Native control** | | | |
| Option you already hold | `vi_chart` | `Chart` |  |
| Native path helper | `vi_options` | `options` | Zero-based component indexes. |
| Parameter tables | `vi_config_parameters` | `config_parameters` | Shared basis files. |
| Data-only option | `data_only_option` | `data_only_option` | R requires a data.frame. Python also accepts the retained charts named in the language section. |

### Python

<details>
<summary>Ordinary public constructors</summary>

`Radar(dt=None, variables=None, bounds=None, label=None, *, data=None, title=None, group=None, display=None, **settings)`

One supplied row per profile; each variable requires explicit (min,max).

`Tree(dt=None, id='id', parent='parent', label=None, value=None, *, data=None, orient='LR', layout='orthogonal', title=None, group=None, display=None, **settings)`

Explicit parent links; node values are annotations, never inferred subtree totals.

`Calendar(dt=None, date=None, value=None, *, data=None, date_range=None, domain=None, title=None, group=None, display=None, **settings)`

Supplied daily cells. Missing days are absent, not zero or aggregated.

`Bar3D(dt=None, x=None, y=None, z=None, *, data=None, id=None, title=None, group=None, display=None, **settings)`

Exact numeric bar locations and signed heights, with native zero baseline.

`Ternary(dt: 'Any' = None, a: 'str' = None, b: 'str' = None, c: 'str' = None, *, data=None, id=None, labels=None, title='Supplied compositions', point_size=11, grid=True, color=None, metadata=None, group=None, display=None, **settings)`

Draw caller-supplied fractional barycentric components without changing them.

`Vectors(dt: 'Any' = None, x: 'str' = None, y: 'str' = None, xend: 'str' = None, yend: 'str' = None, *, data=None, id=None, title='Supplied vectors', group=None, display=None, metadata=None, **settings)`

Draw exact supplied Cartesian origins and endpoints; never integrate a field.

`SurfaceViews(dt: 'Any' = None, x=None, y=None, z=None, *, data=None, x_values=None, y_values=None, at_x=None, at_y=None, domain=None, columns=2, group=None, display=None, **settings)`

Compose a supplied regular grid and exact cuts; absent cells remain gaps.

`VIError(...)`

Unsupported structure or transport; supplied estimates are not assessed.

`Chart(option: 'dict', *, controls: 'dict | None' = None, metadata: 'dict | None' = None, recipe: 'dict | None' = None, datasets: 'dict[str, pl.DataFrame] | None' = None, frames: 'dict | None' = None, width: 'str | int' = '100%', height: 'str | int' = 460, designs: 'DesignRegistry | None' = None)`

Immutable edits produce retained charts; they do not update a live browser.

`JS(javascript: 'str') -> None`

Explicit JavaScript expression. Ordinary strings are never executed.

`Bars(dt: 'Any' = None, XVar: 'str' = None, YVar: 'str | Sequence[str]' = None, *, data: 'Any' = None, x: 'str | None' = None, y: 'str | Sequence[str] | None' = None, theme: 'Any' = None, title: 'str | None' = None, x_label: 'str | None' = None, y_label: 'str | None' = None, secondary_label: 'str | None' = None, layers: 'list[dict] | None' = None, group: 'str | None' = None, display: 'Any' = None, stacked: 'bool' = False, horizontal: 'bool' = False, keys: 'str | list[str] | None' = None, selection_group: 'str | None' = None, selection: 'str' = 'multiple', selection_scope: 'str' = 'row', legend: 'bool | str | None' = None, tooltip: 'bool | None' = None, tooltip_fields: 'list[str] | None' = None, labels: 'bool | None' = None, zoom: 'bool | str | Sequence[str] | None' = None, palette: 'list[str] | None' = None, font_size: 'int | None' = None, font_family: 'str | None' = None, padding: 'int | dict | None' = None, xlim: 'tuple | None' = None, ylim: 'tuple | None' = None, x_formatter: 'str | JS | None' = None, y_formatter: 'str | JS | None' = None, secondary_formatter: 'str | JS | None' = None, tooltip_formatter: 'str | JS | None' = None, tooltip_digits: 'int | None' = None, background: 'str | None' = None, foreground: 'str | None' = None, design: 'dict | str | None' = None, registry: 'DesignRegistry | None' = None, on_click: 'JS | None' = None, on_hover: 'JS | None' = None, description: 'str | None' = None, native: 'dict | None' = None, viewport: 'dict | None' = None, width: 'str | int' = '100%', height: 'str | int' = 460) -> 'Chart'`

Plot supplied columns directly; native ECharts options override presentation.

`Lines(dt: 'Any' = None, XVar: 'str' = None, YVar: 'str | Sequence[str]' = None, *, data: 'Any' = None, x: 'str | None' = None, y: 'str | Sequence[str] | None' = None, theme: 'Any' = None, title: 'str | None' = None, x_label: 'str | None' = None, y_label: 'str | None' = None, secondary_label: 'str | None' = None, layers: 'list[dict] | None' = None, group: 'str | None' = None, display: 'Any' = None, stacked: 'bool' = False, fill_opacity: 'float | None' = None, area_gradient: 'bool | None' = None, show_symbol: 'bool | None' = None, symbol_size: 'float | None' = None, smooth: 'bool | None' = None, line_width: 'float | None' = None, horizontal: 'bool' = False, keys: 'str | list[str] | None' = None, selection_group: 'str | None' = None, selection: 'str' = 'multiple', selection_scope: 'str' = 'row', legend: 'bool | str | None' = None, tooltip: 'bool | None' = None, tooltip_fields: 'list[str] | None' = None, labels: 'bool | None' = None, zoom: 'bool | str | Sequence[str] | None' = None, palette: 'list[str] | None' = None, font_size: 'int | None' = None, font_family: 'str | None' = None, padding: 'int | dict | None' = None, xlim: 'tuple | None' = None, ylim: 'tuple | None' = None, x_formatter: 'str | JS | None' = None, y_formatter: 'str | JS | None' = None, secondary_formatter: 'str | JS | None' = None, tooltip_formatter: 'str | JS | None' = None, tooltip_digits: 'int | None' = None, background: 'str | None' = None, foreground: 'str | None' = None, design: 'dict | str | None' = None, registry: 'DesignRegistry | None' = None, on_click: 'JS | None' = None, on_hover: 'JS | None' = None, description: 'str | None' = None, native: 'dict | None' = None, viewport: 'dict | None' = None, width: 'str | int' = '100%', height: 'str | int' = 460) -> 'Chart'`

Plot supplied columns directly; native ECharts options override presentation.

`Areas(dt: 'Any' = None, XVar: 'str' = None, YVar: 'str | Sequence[str]' = None, *, data: 'Any' = None, x: 'str | None' = None, y: 'str | Sequence[str] | None' = None, theme: 'Any' = None, title: 'str | None' = None, x_label: 'str | None' = None, y_label: 'str | None' = None, secondary_label: 'str | None' = None, layers: 'list[dict] | None' = None, group: 'str | None' = None, display: 'Any' = None, stacked: 'bool' = False, fill_opacity: 'float | None' = None, area_gradient: 'bool | None' = None, show_symbol: 'bool | None' = None, symbol_size: 'float | None' = None, smooth: 'bool | None' = None, line_width: 'float | None' = None, horizontal: 'bool' = False, keys: 'str | list[str] | None' = None, selection_group: 'str | None' = None, selection: 'str' = 'multiple', selection_scope: 'str' = 'row', legend: 'bool | str | None' = None, tooltip: 'bool | None' = None, tooltip_fields: 'list[str] | None' = None, labels: 'bool | None' = None, zoom: 'bool | str | Sequence[str] | None' = None, palette: 'list[str] | None' = None, font_size: 'int | None' = None, font_family: 'str | None' = None, padding: 'int | dict | None' = None, xlim: 'tuple | None' = None, ylim: 'tuple | None' = None, x_formatter: 'str | JS | None' = None, y_formatter: 'str | JS | None' = None, secondary_formatter: 'str | JS | None' = None, tooltip_formatter: 'str | JS | None' = None, tooltip_digits: 'int | None' = None, background: 'str | None' = None, foreground: 'str | None' = None, design: 'dict | str | None' = None, registry: 'DesignRegistry | None' = None, on_click: 'JS | None' = None, on_hover: 'JS | None' = None, description: 'str | None' = None, native: 'dict | None' = None, viewport: 'dict | None' = None, width: 'str | int' = '100%', height: 'str | int' = 460) -> 'Chart'`

Plot supplied columns directly; native ECharts options override presentation.

`Points(dt: 'Any' = None, XVar: 'str' = None, YVar: 'str | Sequence[str]' = None, *, data: 'Any' = None, x: 'str | None' = None, y: 'str | Sequence[str] | None' = None, theme: 'Any' = None, title: 'str | None' = None, x_label: 'str | None' = None, y_label: 'str | None' = None, secondary_label: 'str | None' = None, layers: 'list[dict] | None' = None, group: 'str | None' = None, display: 'Any' = None, stacked: 'bool' = False, symbol_size: 'float | None' = None, symbol: 'str | None' = None, color_by: 'str | None' = None, size_by: 'str | None' = None, label_by: 'str | None' = None, color_limits: 'tuple | None' = None, size_limits: 'tuple | None' = None, size_range: 'tuple | None' = None, color_scale: 'list[str] | None' = None, horizontal: 'bool' = False, keys: 'str | list[str] | None' = None, selection_group: 'str | None' = None, selection: 'str' = 'multiple', selection_scope: 'str' = 'row', legend: 'bool | str | None' = None, tooltip: 'bool | None' = None, tooltip_fields: 'list[str] | None' = None, labels: 'bool | None' = None, zoom: 'bool | str | Sequence[str] | None' = None, palette: 'list[str] | None' = None, font_size: 'int | None' = None, font_family: 'str | None' = None, padding: 'int | dict | None' = None, xlim: 'tuple | None' = None, ylim: 'tuple | None' = None, x_formatter: 'str | JS | None' = None, y_formatter: 'str | JS | None' = None, secondary_formatter: 'str | JS | None' = None, tooltip_formatter: 'str | JS | None' = None, tooltip_digits: 'int | None' = None, background: 'str | None' = None, foreground: 'str | None' = None, design: 'dict | str | None' = None, registry: 'DesignRegistry | None' = None, on_click: 'JS | None' = None, on_hover: 'JS | None' = None, description: 'str | None' = None, native: 'dict | None' = None, viewport: 'dict | None' = None, width: 'str | int' = '100%', height: 'str | int' = 460) -> 'Chart'`

Plot supplied columns directly; native ECharts options override presentation.

`layer(y: 'str', type: 'str' = 'line', *, axis: 'int' = 0, name: 'str | None' = None, stack: 'str | None' = None, color: 'str | None' = None, native: 'dict | None' = None, line_width: 'float | None' = None, line_type: 'str | None' = None, symbol_size: 'float | None' = None, show_symbol: 'bool | None' = None, opacity: 'float | None' = None) -> 'dict'`

`Surface3D(dt: 'Any' = None, x: 'str | None' = None, y: 'str | None' = None, z: 'str | None' = None, *, data=None, title: 'str | None' = None, design: 'dict | str | None' = None, registry: 'DesignRegistry | None' = None, native: 'dict | None' = None, **settings) -> 'Chart'`

Supplied surface coordinates. ``Surface3D(data, x, y, z)`` names the table either way.

`Points3D(dt: 'Any' = None, x: 'str | None' = None, y: 'str | None' = None, z: 'str | None' = None, *, data=None, symbol_size: 'float' = 18, title: 'str | None' = None, native: 'dict | None' = None, **settings) -> 'Chart'`

`Path3D(dt: 'Any' = None, x: 'str | None' = None, y: 'str | None' = None, z: 'str | None' = None, *, data=None, path: 'str | list[str] | None' = None, order: 'str | None' = None, title: 'str | None' = None, native: 'dict | None' = None, **settings) -> 'Chart'`

Explicit supplied trajectories; rows within each path stay supplied unless order is named.

`Vectors3D(dt: 'Any' = None, x: 'str | None' = None, y: 'str | None' = None, z: 'str | None' = None, xend: 'str | None' = None, yend: 'str | None' = None, zend: 'str | None' = None, *, data=None, id: 'str | None' = None, title=None, **settings) -> 'Chart'`

Supplied Cartesian segments plus endpoint marks, as in the R foundation.

`Forest(dt: 'Any' = None, label: 'str | None' = None, estimate: 'str | None' = None, lower: 'str | None' = None, upper: 'str | None' = None, *, data=None, title=None, reference: 'float | None' = None, keys: 'str | list[str] | None' = None, selection_group: 'str | None' = None, selection: 'str' = 'multiple', selection_scope: 'str' = 'row', tooltip_fields: 'list[str] | None' = None, width: 'str | int' = '100%', height: 'str | int | None' = None, group: 'str | None' = None, display: 'Any' = None, **settings) -> 'Chart'`

Represent supplied intervals with the common identity/tooltip lifecycle.

`Distribution(dt: 'Any | None' = None, x: 'str | None' = None, y: 'str | list | None' = None, *, XVar: 'str | None' = None, YVar: 'str | list | None' = None, data: 'Any' = None, kind: 'str' = 'density', title=None, group: 'str | None' = None, display: 'Any' = None, **settings) -> 'Chart'`

Draw supplied density, histogram, or quantile coordinates.

`Boxes(dt: 'Any' = None, LabelVar: 'str | None' = None, Lower: 'str | None' = None, Q1: 'str | None' = None, Median: 'str | None' = None, Q3: 'str | None' = None, Upper: 'str | None' = None, *, data=None, label: 'str | None' = None, lower: 'str | None' = None, q1: 'str | None' = None, median: 'str | None' = None, q3: 'str | None' = None, upper: 'str | None' = None, title=None, id: 'str | list[str] | None' = None, outliers: 'Any' = None, outlier_id: 'str | list[str] | None' = None, outlier_value: 'str' = 'value', group: 'str | None' = None, display: 'Any' = None, **settings) -> 'Chart'`

Plot five supplied summaries. No quantiles or outliers are estimated.

`Diagnostics(dt: 'Any' = None, XVar: 'str | None' = None, YVar: 'str | None' = None, *, data=None, x: 'str | None' = None, y: 'str | None' = None, kind: 'str' = 'residuals', title=None, **settings) -> 'Chart'`

Show supplied residual, calibration or ROC coordinates without fitting.

`Heatmap(dt: 'Any' = None, XVar: 'str' = None, YVar: 'str' = None, ZVar: 'str' = None, *, data=None, x=None, y=None, value=None, title=None, domain=None, cell_border_width: 'float' = 0.5, cell_border_color: 'str | None' = None, group: 'str | None' = None, display: 'Any' = None, **settings) -> 'Chart'`

Supplied matrix cells, native color scale and explicit ordering; no clustering/imputation.

`Candles(dt: 'Any' = None, XVar: 'str | None' = None, Open: 'str' = 'open', Close: 'str' = 'close', Low: 'str' = 'low', High: 'str' = 'high', *, data=None, x: 'str | None' = None, title=None, group: 'str | None' = None, display: 'Any' = None, **settings) -> 'Chart'`

Supplied OHLC. Missing rows stay gaps. Periods are not filled and no indicator is added.

`Pie(dt: 'Any' = None, LabelVar: 'str | None' = None, ValueVar: 'str | None' = None, *, data=None, label: 'str | None' = None, value: 'str | None' = None, hole=0, rose=False, title=None, group: 'str | None' = None, display: 'Any' = None, **settings) -> 'Chart'`

Supplied slice names and values. A hole is the inner radius. No share or total is computed.

`Scene(nodes: 'Any', relationships: 'Any' = None, *, id: 'str' = 'id', label: 'str' = 'label', source: 'str' = 'source', target: 'str' = 'target', x: 'str | None' = None, y: 'str | None' = None, value: 'str | None' = None, layout: 'str | None' = None, title=None, selection_group: 'str | None' = None, relationship_id: 'str | None' = None, **settings) -> 'Chart'`

`Network(nodes: 'Any', relationships: 'Any', **settings) -> 'Chart'`

`Transitions(states: 'Any', transitions: 'Any', *, id: 'str' = 'id', label: 'str' = 'label', source: 'str' = 'source', target: 'str' = 'target', value: 'str | None' = None, x: 'str | None' = None, y: 'str | None' = None, layout: 'str | None' = None, title=None, selection_group: 'str | None' = None, display='single', focus=None, holding=None, populations=None, columns=2, relationship_id: 'str | None' = None, **settings) -> 'Chart'`

Directed state changes. Self-loops stay. Weights stay the supplied column.

`Sankey(dt: 'Any' = None, source: 'str | None' = None, target: 'str | None' = None, value: 'str | None' = None, *, data=None, title=None, **settings) -> 'Chart'`

Supplied source, target, and value. ``Sankey(data, source, target, value)`` names the table either way.

`Funnel(dt: 'Any' = None, LabelVar: 'str | None' = None, ValueVar: 'str | None' = None, *, data=None, label: 'str | None' = None, value: 'str | None' = None, sort: 'str' = 'none', title=None, group: 'str | None' = None, display: 'Any' = None, **settings)`

Supplied stage names and values. Order stays supplied unless sort says otherwise.

`Gauge(dt: 'Any' = None, ValueVar: 'str | None' = None, min=None, max=None, LabelVar: 'str | None' = None, *, data=None, value: 'str | None' = None, label: 'str | None' = None, title=None, columns: 'int' = 3, **settings)`

One supplied indicator and the bounds that contain it.

`Histogram(dt: 'Any' = None, Lower: 'str | None' = None, Upper: 'str | None' = None, Count: 'str | None' = None, closure: 'str' = 'unspecified', ClosureVar: 'str | None' = None, *, data=None, lower: 'str | None' = None, upper: 'str | None' = None, count: 'str | None' = None, title='Supplied histogram', group: 'str | None' = None, display: 'Any' = None, **settings)`

Draw supplied bin edges and counts. Width is the supplied numeric width.

`Parallel(dt: 'Any' = None, variables: 'list[str] | None' = None, id: 'str | None' = None, group: 'str | None' = None, *, data=None, title=None, labels: 'list[str] | None' = None, line_width: 'float' = 1.5, opacity: 'float' = 0.45, display: 'Any' = None, **settings)`

Supplied observations on one axis per variable. Axes are not normalized.

`Treemap(dt: 'Any' = None, roots: 'list[str] | None' = None, label: 'str | None' = None, *, data=None, title=None, additive: 'bool' = True, **settings)`

Area is the supplied value. `roots` names every parentless id.

`Sunburst(dt: 'Any' = None, roots: 'list[str] | None' = None, label: 'str | None' = None, *, data=None, title=None, additive: 'bool' = True, **settings)`

Rings are the supplied hierarchy. Radius is depth, not a second measurement.

`TransitionBoard(states: 'Any', transitions: 'Any', *, id: 'str' = 'id', label: 'str' = 'label', source: 'str' = 'source', target: 'str' = 'target', value: 'str' = 'value', holding: 'Any' = None, populations: 'Any' = None, focus: 'str | None' = None, columns: 'int' = 2, title=None, **settings)`

Matrix and directed view of supplied state changes.

`Display(*charts: 'Chart', columns: 'int | None' = 2, titles: 'list[str] | None' = None, height='auto', width='100%', layout=None, widths=None, breakpoints=None, ids=None, gap=18, min_column=280, row_height=220, aspects=None, design=None, theme=None, registry=None, **panels) -> 'Composition'`

Compose charts. Named panels enable rectangular diagrams and stable selectors.

`Tabs(*charts: 'Chart', titles: 'list[str] | None' = None, height=460, label='Analytical views') -> 'Composition'`

`Sections(*charts: 'Chart', titles: 'list[str] | None' = None, height=460, label='Analytical sections') -> 'Composition'`

`Evolution(dt: 'Any' = None, XVar: 'str | None' = None, YVar: 'str | list[str] | None' = None, *, data=None, x: 'str | None' = None, y: 'str | list[str] | None' = None, time: 'str', keys: 'str | list[str]', scenario: 'str | list[str] | None' = None, type: 'str' = 'line', interval: 'int' = 1000, loop: 'bool' = False, autoplay: 'bool' = False, playback_group: 'str | None' = None, navigation: 'str' = 'auto', frame_order: 'str' = 'time', index: 'int' = 1, show_controls: 'bool' = True, guide: 'dict | None' = None, holding: 'str | None' = None, emphasize: 'str' = 'none', title=None, **settings) -> 'Chart'`

Play supplied states. `holding` names one dwell column. It is not elapsed time.

`World(data: 'Any', *views: 'Chart', time: 'str', keys: 'str | list[str]', scenario: 'str | list[str] | None' = None, columns: 'int' = 2, titles: 'list[str] | None' = None, interval: 'int' = 1000, loop: 'bool' = False, autoplay: 'bool' = False, show_controls: 'bool' = True, index: 'int' = 1, frame_order: 'str' = 'time', playback_group: 'str | None' = None, selection_group: 'str | None' = None, linked_selection: 'bool' = True, guide: 'dict | None' = None, holding: 'str | None' = None, emphasize: 'str' = 'none', description: 'str | None' = None, caption: 'str | None' = None, height: 'int' = 460, width: 'str | int' = '100%') -> 'Composition'`

Bind supplied states to ordinary chart templates in one linked display.

`Chord(nodes, relationships, *, id='id', label='label', source='source', target='target', value='value', relationship_id=None, title=None, **settings)`

Draw supplied edge masses; native angles are display layout, not node estimates.

`TransitionGraph(states, transitions, **settings)`

One directed chart; self-loops and supplied weights remain intact.

`Theme(name, registry)`

A reusable immutable value backed by VI's existing portable design contract.

`DesignRegistry(entries: 'dict | None' = None)`

The existing visualizationintelligence.designs 1.0 portable contract.

`LiveSession(chart: 'Chart', *, port: 'int' = 0, host: 'str' = '127.0.0.1')`


</details>


<details>
<summary>Themes and designs</summary>

`theme(name='studio', *, extends=None, colors=None, font_family=None, font_size=None, mode=None, style=None, fill=None, contrast=None, spacing=None, labels=None, interaction=None, native=None, background=None, foreground=None, grid_color=None, grid_type=None, title_size=None, line_width=None, corner_radius=None, selection_color=None)`

Inspect, derive or reopen one theme. Pass the returned value as theme=.

`Theme(name, registry)`

A reusable immutable value backed by VI's existing portable design contract.

`design(*, mode: 'str' = 'light', style: 'str' = 'professional', colors: 'list[str] | str | None' = None, harmony: 'str' = 'preferred', font_family: 'str | None' = None, font_size: 'int | None' = None, fill: 'str' = 'flat', contrast: 'str' = 'standard', spacing: 'str' = 'normal', labels: 'str' = 'auto', interaction: 'str' = 'interactive', presentation: 'str | None' = None, native: 'dict | None' = None) -> 'dict'`

`DesignRegistry(entries: 'dict | None' = None)`

The existing visualizationintelligence.designs 1.0 portable contract.

`designs() -> 'DesignRegistry'`

Curated native ECharts themes in the existing portable design registry.

`options(**fields: 'Any') -> 'dict'`

Build literal native paths; conflicting object/index paths refuse as VI_OPTIONS.

`option_keys(component: 'str | None' = None, *, series_type: 'str | None' = None) -> 'list[str]'`

Compact keys from the same pinned ECharts schema used by R vi_config_keys.


</details>


<details>
<summary>Specifications</summary>

`spec(family: 'str', data: 'str | None' = None, *, mapping: 'dict | None' = None, args: 'dict | None' = None, layers: 'list | None' = None, style: 'dict | None' = None, native: 'dict | None' = None, children: 'list | None' = None, interactions: 'dict | None' = None, frames: 'dict | None' = None, design: 'str | None' = None) -> 'dict'`

`from_spec(s: 'dict', data: 'dict[str, Any] | None' = None, *, designs: 'DesignRegistry | None' = None, trust_javascript: 'bool' = False) -> 'Chart'`

`validate_spec(s: 'dict') -> 'None'`

`modify_spec(s: 'dict', **patch: 'Any') -> 'dict'`

`write_spec(value: 'dict', path: 'str | Path') -> 'Path'`

`read_spec(path: 'str | Path') -> 'dict'`

`config_inspect(chart: 'Any', path: 'str | None' = None) -> 'pl.DataFrame'`

Resolved fields of an existing chart. Arrays are reported by length.


</details>


<details>
<summary>Discovery and parameters</summary>

`capabilities(query: str | None = None) -> list[dict]`

`shared_assets() -> dict`

`discover(intent: str | None = None, *, limit: int = 3, roles: list[str] | None = None, interactions: list[str] | None = None, data_refs: list[str] | None = None, executable: bool = True, compact: bool = True) -> list[dict]`

Rank catalog guidance by analytical intent, without reading observations.

`data_only_option(data: 'Any', *, kind: 'str' = 'interval', label: 'str | None' = None, estimate: 'str | None' = None, lower: 'str | None' = None, upper: 'str | None' = None, x: 'str | None' = None, y: 'str | None' = None, reference: 'int | float | None' = None, title: 'str | None' = None) -> 'dict'`

Return one native option. No formatter and no renderItem are added.

`config_parameters(family: 'str | None' = None) -> 'pl.DataFrame'`

Read-only parameter catalog. Cells are atomic strings.

`config_parameter(parameter_id: 'str') -> 'dict[str, Any]'`

One parameter, its types, allowed values, and constraints.

`config_diagnose(option: 'dict | None' = None, *, allow_unknown: 'bool' = True) -> 'pl.DataFrame'`

Join one supplied option to the basis.

`config_inspect(chart: 'Any', path: 'str | None' = None) -> 'pl.DataFrame'`

Resolved fields of an existing chart. Arrays are reported by length.

`representation_policy() -> 'pl.DataFrame'`

Shared scientific representation limits. Cells are text, not observations.

`data_checks() -> 'pl.DataFrame'`

Ownership of the data checks. Removed rows stay visible.


</details>


<details>
<summary>Sessions and values</summary>

`VIError(...)`

Unsupported structure or transport; supplied estimates are not assessed.

`materialize(data: 'pl.LazyFrame') -> 'pl.DataFrame'`

Explicitly execute a lazy plan, once, using Polars' normal collect semantics.

`Chart(option: 'dict', *, controls: 'dict | None' = None, metadata: 'dict | None' = None, recipe: 'dict | None' = None, datasets: 'dict[str, pl.DataFrame] | None' = None, frames: 'dict | None' = None, width: 'str | int' = '100%', height: 'str | int' = 460, designs: 'DesignRegistry | None' = None)`

Immutable edits produce retained charts; they do not update a live browser.

`JS(javascript: 'str') -> None`

Explicit JavaScript expression. Ordinary strings are never executed.

`open_chart(path: 'str | Path', *, trust_javascript: 'bool' = False) -> 'Chart'`

`configure(*, trust: 'bool') -> '_TrustScope'`

Authorize executable JavaScript for this context. The default is False.

`LiveSession(chart: 'Chart', *, port: 'int' = 0, host: 'str' = '127.0.0.1')`


</details>


<details>
<summary>Chart methods</summary>

`option`, `metadata`, and `data_refs` are properties. `option` is the native dictionary. It is not a method call.

`Chart.customize(self, *, title: 'Any' = unset, x_label: 'Any' = unset, y_label: 'Any' = unset, secondary_label: 'Any' = unset, z_label: 'Any' = unset, legend: 'Any' = unset, tooltip: 'Any' = unset, palette: 'Any' = unset, font_size: 'Any' = unset, font_family: 'Any' = unset, background: 'Any' = unset, foreground: 'Any' = unset, padding: 'Any' = unset, labels: 'Any' = unset, fill_opacity: 'Any' = unset, area_gradient: 'Any' = unset, symbol_size: 'Any' = unset, show_symbol: 'Any' = unset, line_width: 'Any' = unset, zoom: 'Any' = unset, xlim: 'Any' = unset, ylim: 'Any' = unset, zlim: 'Any' = unset, x_formatter: 'Any' = unset, y_formatter: 'Any' = unset, z_formatter: 'Any' = unset, secondary_formatter: 'Any' = unset, tooltip_formatter: 'Any' = unset, tooltip_digits: 'Any' = unset, description: 'Any' = unset, design: 'Any' = unset, theme: 'Any' = unset, series: 'Any' = unset, line_type: 'Any' = unset, on_click: 'Any' = unset, on_hover: 'Any' = unset, native: 'dict | None' = None) -> "'Chart'"`

`Chart.data(self, data_ref: 'str | None' = None) -> 'pl.DataFrame'`

Read a retained table through native Polars without archive inspection.

`Chart.evolve(self, data: 'Any' = None, *, time: 'str | None' = None, keys: 'str | list[str] | None' = None, scenario: 'Any' = unset, data_ref: 'str | None' = None, interval: 'Any' = unset, loop: 'Any' = unset, autoplay: 'Any' = unset, playback_group: 'Any' = unset, frame_order: 'Any' = unset, show_controls: 'Any' = unset, index: 'Any' = unset, guide: 'Any' = unset, holding: 'Any' = unset, emphasize: 'Any' = unset, navigation: 'Any' = unset) -> "'Chart'"`

Create or revise a retained supplied-frame experience.

`Chart.export(self, path: 'str | Path', *, overwrite: 'bool' = False) -> 'Path'`

`Chart.iframe(self, *, width: 'str' = '100%', height: 'int | str | None' = None) -> 'str'`

`Chart.inspect(self) -> 'dict'`

Describe the retained recipe; this never reads a live browser.

`Chart.navigate(self, *, x=None, y=None) -> "'Chart'"`

Commit an authored percent window. Supplied rows and axis limits stay put.

`Chart.save(self, path: 'str | Path', *, overwrite: 'bool' = False) -> 'Path'`

`Chart.selection_keys(self) -> 'list[str]'`

Identity tokens for LiveSession.select, in retained dataset order.

`Chart.serve(self, *, port: 'int' = 0, host: 'str' = '127.0.0.1')`

`Chart.show(self) -> 'None'`

`Chart.to_html(self, *, inline: 'bool' = True) -> 'str'`

`Chart.to_spec(self) -> 'dict'`

`Chart.update(self, data: 'Any' = None, *, data_refs: 'dict[str, Any] | None' = None, layers: 'Any' = unset, **settings: 'Any') -> "'Chart'"`

Replace supplied data and/or reusable layers through the existing spec.

`Chart.viewport(self) -> 'dict'`

Read the authored window. A live slider drag is not part of the result.


</details>


<details>
<summary>Display, tabs, sections, and world methods</summary>

These methods are on the object those constructors return.

`Composition.customize(self, **settings)`

`Composition.update(self, data: 'Any' = None, *, data_refs: 'dict[str, Any] | None' = None, **settings) -> "'Composition'"`

Return an edited retained display; no browser update is implied.

`Composition.evolve(self, data: 'Any' = None, *, interval: 'Any' = unset, loop: 'Any' = unset, autoplay: 'Any' = unset, playback_group: 'Any' = unset, frame_order: 'Any' = unset, show_controls: 'Any' = unset, index: 'Any' = unset) -> "'Composition'"`

Revise existing players; static panels remain unchanged.

`Composition.edit_view(self, view: 'int | str | tuple', *, data: 'Any' = None, layers: 'Any' = unset, **settings) -> "'Composition'"`

Edit an immediate view, or follow an explicit tuple/list of view selectors.

`Composition.relayout(self, *, columns=unset, **placement)`

Edit only retained placement; leaves/tables/frames keep their objects.

`Composition.inspect(self)`

Describe the retained recipe; this never reads a live browser.


</details>


<details>
<summary>LiveSession methods</summary>

`LiveSession.on(self, event: 'str', callback: 'Callable') -> "'LiveSession'"`

`LiveSession.off(self, event: 'str', callback: 'Callable | None' = None) -> "'LiveSession'"`

Detach matching handlers from future admissions, preserving accepted work.

`LiveSession.wait_ready(self, timeout: 'float' = 10, index: 'int' = 0) -> 'dict'`

`LiveSession.receipt(self, sequence: 'int') -> 'dict | None'`

`LiveSession.relayout(self, *, view: 'Any' = unset, timeout: 'float' = 10, **placement) -> 'dict'`

Change one mounted board's placement without replacing any chart.

`LiveSession.update(self, chart: 'Chart', *, index: 'int' = 0, view: 'Any' = unset, timeout: 'float' = 10) -> 'dict'`

Update one chart, or all leaves of the same mounted display layout.

`LiveSession.snapshot(self, *, capture_position: 'bool' = False, timeout: 'float' = 10) -> 'Chart'`

Return retained recipes; optionally capture a proved paused position.

`LiveSession.update_many(self, charts: 'dict[int, Chart]', *, timeout: 'float' = 10) -> 'dict'`

`LiveSession.customize(self, *, index: 'int' = 0, view: 'Any' = unset, timeout: 'float' = 10, title: 'Any' = unset, font_size: 'Any' = unset, font_family: 'Any' = unset, palette: 'Any' = unset, background: 'Any' = unset, foreground: 'Any' = unset, **settings) -> 'dict'`

Apply Chart.customize settings without retransmitting mapped data.

`LiveSession.state(self, *, index: 'int' = 0, include_option: 'bool' = False, timeout: 'float' = 10) -> 'dict'`

`LiveSession.wait_painted(self, receipt: 'dict', *, index: 'int | None' = None, timeout: 'float' = 10) -> 'dict'`

Wait for the receipt's output(s), or one explicitly selected output.

`LiveSession.patch(self, option: 'dict', *, index: 'int' = 0, settings: 'dict | None' = None, timeout: 'float' = 10) -> 'dict'`

`LiveSession.append_data(self, params: 'dict', *, index: 'int' = 0, timeout: 'float' = 10) -> 'dict'`

`LiveSession.dispatch_action(self, action: 'dict', *, index: 'int' = 0, timeout: 'float' = 10) -> 'dict'`

`LiveSession.seek(self, frame: 'int | None' = None, *, time: 'Any' = unset, scenario: 'Any' = unset, index: 'int' = 0, timeout: 'float' = 10) -> 'dict'`

Seek a one-based frame or exact supplied time/scenario coordinates.

`LiveSession.step(self, delta: 'int' = 1, *, index: 'int' = 0, timeout: 'float' = 10) -> 'dict'`

Pause, then move within the current supplied scenario; never wrap.

`LiveSession.rewind(self, *, index: 'int' = 0, timeout: 'float' = 10) -> 'dict'`

Pause and return to the first supplied frame of the current scenario.

`LiveSession.play(self, *, index: 'int' = 0, interval: 'float | None' = None, loop: 'bool | None' = None, timeout: 'float' = 10) -> 'dict'`

Play supplied states; omitted cadence/loop retain registered settings.

`LiveSession.pause(self, *, index: 'int' = 0, timeout: 'float' = 10) -> 'dict'`

`LiveSession.select(self, keys: 'list[str]', *, index: 'int' = 0, replace: 'bool' = True, timeout: 'float' = 10) -> 'dict'`

`LiveSession.iframe(self, *, height: 'int' = 600) -> 'str'`

`LiveSession.show(self)`

`LiveSession.close(self)`


</details>

### R

<details>
<summary>Ordinary public constructors</summary>

`Bars` function (dt = NULL, XVar = NULL, YVar = NULL, bar_width = NULL, stack = NULL, group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL, design = NULL, padding = NULL, font_family = NULL, registry = NULL, width = NULL, height = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, orientation = c("vertical", "horizontal"), description = NULL, data = NULL, x = NULL, y = NULL, viewport = NULL, display = NULL) NULL

`Lines` function (dt = NULL, XVar = NULL, YVar = NULL, smooth = TRUE, show_symbol = NULL, line_width = 2, group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL, design = NULL, padding = NULL, font_family = NULL, registry = NULL, width = NULL, height = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, description = NULL, data = NULL, x = NULL, y = NULL, viewport = NULL, display = NULL) NULL

`Areas` function (dt = NULL, XVar = NULL, YVar = NULL, smooth = TRUE, show_symbol = FALSE, line_width = 2, opacity = 0.55, stack = NULL, group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL, design = NULL, padding = NULL, font_family = NULL, registry = NULL, width = NULL, height = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, description = NULL, data = NULL, x = NULL, y = NULL, fill_opacity = NULL, area_gradient = NULL, viewport = NULL, display = NULL) NULL

`Points` function (dt = NULL, XVar = NULL, YVar = NULL, symbol_size = 12, symbol = "circle", group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL, color_by = NULL, size_by = NULL, color_limits = NULL, size_limits = NULL, size_range = c(6, 24), color_scale = NULL, design = NULL, padding = NULL, font_family = NULL, registry = NULL, width = NULL, height = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, description = NULL, data = NULL, x = NULL, y = NULL, viewport = NULL, display = NULL) NULL

`Forest` function (dt = NULL, label, estimate, lower, upper, id = NULL, kind = "supplied interval", level = NULL, reference = NULL, title = "Supplied effect intervals", x_label = estimate, color = "#2563eb", point_size = 9, line_width = 2, xlim = NULL, metadata = list(), native = list(), controls = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, data = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Ternary` function (dt = NULL, a, b, c, id = NULL, labels = c(a, b, c), title = "Supplied compositions", color = "#2563eb", point_size = 11, grid = TRUE, metadata = list(), native = list(), controls = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, data = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Surface3D` function (dt = NULL, x, y, z, color = NULL, title = NULL, x_label = x, y_label = y, z_label = z, xlim = NULL, ylim = NULL, zlim = NULL, native = list(), controls = NULL, metadata = list(), design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, z_formatter = NULL, camera_distance = 180, data = NULL, theme = NULL) NULL

`Heatmap` function (dt = NULL, XVar = NULL, YVar = NULL, ZVar = NULL, title = NULL, domain = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, x = NULL, y = NULL, value = NULL, theme = NULL, cell_border_width = 0.5, cell_border_color = NULL, group = NULL, display = NULL) NULL

`Candles` function (dt = NULL, XVar = NULL, Open = "open", Close = "close", Low = "low", High = "high", title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), viewport = NULL, data = NULL, x = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Funnel` function (dt = NULL, LabelVar = NULL, ValueVar = NULL, title = NULL, sort = "none", design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, label = NULL, value = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Gauge` function (dt = NULL, ValueVar = NULL, min = NULL, max = NULL, LabelVar = NULL, title = NULL, columns = 3, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, value = NULL, label = NULL, theme = NULL) NULL

`Diagnostics` function (dt = NULL, XVar = NULL, YVar = NULL, kind = "residuals", title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, x = NULL, y = NULL, theme = NULL) NULL

`Boxes` function (dt = NULL, LabelVar = NULL, Lower = NULL, Q1 = NULL, Median = NULL, Q3 = NULL, Upper = NULL, title = "Supplied box summaries", id = NULL, outliers = NULL, outlier_id = NULL, outlier_value = "value", design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, label = NULL, lower = NULL, q1 = NULL, median = NULL, q3 = NULL, upper = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Scene` function (nodes, relationships = NULL, groups = NULL, annotations = NULL, title = NULL, layout = NULL, route = "orthogonal", selection = "multiple", node_width = 48, node_height = 6, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), relationship_id = NULL, theme = NULL) NULL

`Transitions` function (states, transitions, holding = NULL, populations = NULL, focus = NULL, display = c("board", "tabs", "single", "grid", "sections"), columns = 2, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), theme = NULL) NULL

`Parallel` function (data = NULL, variables = NULL, id = NULL, group = NULL, title = NULL, labels = NULL, line_width = 1.5, opacity = 0.45, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), dt = NULL, display = NULL, theme = NULL) NULL

`Evolution` function (dt = NULL, XVar = NULL, YVar = NULL, time = NULL, keys = NULL, scenario = NULL, type = c("line", "bar", "area", "scatter"), layers = list(), interval = 1000, loop = FALSE, autoplay = FALSE, playback_group = NULL, frame_registry = NULL, index = 1L, navigation = "auto", frame_order = "time", selection = TRUE, title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), holding = NULL, emphasize = c("none", "change"), data = NULL, x = NULL, y = NULL, theme = NULL) NULL

`Display` function (..., columns = NULL, height = "auto", design = NULL, registry = NULL, link = NULL, link_mode = c("selection", "all"), gap = "18px", layout = NULL, widths = NULL, breakpoints = list(), ids = NULL, min_column = 280, row_height = 220, aspects = list(), theme = NULL) NULL

`Pie` function (dt = NULL, LabelVar = NULL, ValueVar = NULL, hole = 0, rose = FALSE, title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, label = NULL, value = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Histogram` function (dt = NULL, Lower = NULL, Upper = NULL, Count = NULL, closure = "unspecified", ClosureVar = NULL, title = "Supplied histogram", design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, lower = NULL, upper = NULL, count = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Treemap` function (nodes = NULL, roots = NULL, label = NULL, title = NULL, additive = TRUE, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, theme = NULL) NULL

`Sunburst` function (nodes = NULL, roots = NULL, label = NULL, title = NULL, additive = TRUE, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, theme = NULL) NULL

`SurfaceViews` function (dt = NULL, XVar = NULL, YVar = NULL, ZVar = NULL, at_x = NULL, at_y = NULL, columns = 2, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, x = NULL, y = NULL, z = NULL, group = NULL, display = NULL, title = NULL, theme = NULL) NULL

`Vectors` function (dt = NULL, XVar = NULL, YVar = NULL, XEnd = NULL, YEnd = NULL, id = NULL, title = "Supplied vectors", design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), data = NULL, x = NULL, y = NULL, xend = NULL, yend = NULL, group = NULL, display = NULL, theme = NULL) NULL

`Sankey` function (dt = NULL, source = "source", target = "target", value = "value", title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, width = NULL, height = NULL, native = list(), data = NULL, theme = NULL, from = NULL, to = NULL) NULL

`Network` function (nodes, relationships, label = "label", x = NULL, y = NULL, weight = NULL, layout = if (is.null(x) && is.null(y)) "force" else "none", title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, width = NULL, height = NULL, native = list(), relationship_id = NULL, theme = NULL) NULL

`Radar` function (dt = NULL, variables = NULL, bounds = NULL, label = NULL, data = NULL, title = NULL, group = NULL, display = NULL, design = NULL, registry = NULL, width = NULL, height = NULL, native = list(), theme = NULL) NULL

`Tree` function (dt = NULL, id = "id", parent = "parent", label = NULL, value = NULL, data = NULL, orient = "LR", layout = "orthogonal", title = NULL, group = NULL, display = NULL, design = NULL, registry = NULL, width = NULL, height = NULL, native = list(), theme = NULL) NULL

`Calendar` function (dt = NULL, date = NULL, value = NULL, data = NULL, date_range = NULL, domain = NULL, title = NULL, group = NULL, display = NULL, design = NULL, registry = NULL, width = NULL, height = NULL, native = list(), theme = NULL) NULL

`Bar3D` function (dt = NULL, x = NULL, y = NULL, z = NULL, id = NULL, data = NULL, title = NULL, group = NULL, display = NULL, design = NULL, registry = NULL, width = NULL, height = NULL, native = list(), theme = NULL) NULL

`Distribution` function (dt = NULL, x = NULL, y = NULL, kind = c("density", "histogram", "qq"), data = NULL, title = NULL, group = NULL, display = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), theme = NULL) NULL

`TransitionGraph` function (states, transitions, id = "id", label = "label", source = "from", target = "to", value = "value", focus = NULL, layout = "circular", x = NULL, y = NULL, title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), relationship_id = NULL) NULL

`TransitionBoard` function (states, transitions, ..., display = "board") NULL

`Chord` function (nodes, relationships, id = "id", label = "label", source = "source", target = "target", value = "value", relationship_id = NULL, title = NULL, design = NULL, registry = NULL, palette = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, font_family = NULL, padding = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, description = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, label_overlap = NULL, label_width = NULL, width = NULL, height = NULL, native = list(), group = NULL, display = NULL) NULL


</details>


<details>
<summary>Composition and experience</summary>

`vi_panel` function (chart, row = NULL, col = NULL, rowspan = 1L, colspan = 1L, height = "400px") NULL

`vi_board` function (panels, columns = NULL, link = NULL, min_column = "280px", gap = "16px", link_mode = c("all", "selection"), frame = NULL, layout = NULL, widths = NULL, breakpoints = list(), ids = NULL, row_height = 220, adaptive = FALSE, aspects = list()) NULL

`vi_tabs` function (charts, titles = NULL, selected = 1L, height = "400px", link = NULL, link_mode = c("all", "selection"), label = "Visualization views") NULL

`vi_sections` function (sections, titles = NULL, columns = NULL, height = "400px", collapsible = TRUE, open = TRUE, link = NULL, gap = "16px", section_gap = "16px", link_mode = c("all", "selection")) NULL

`vi_layout` function (plots, ncol = 2L, height = 420) NULL

`vi_layout_widget` function (x) NULL

`vi_evolution` function (chart, frames = NULL, index = 1L, labels = NULL, interval = 1000, loop = FALSE, autoplay = FALSE, show_controls = TRUE, playback_group = NULL, transport = "auto", width = NULL, height = NULL, elementId = NULL, navigation = "auto", frame_order = "time", time = NULL, keys = NULL, scenario = NULL, frame_registry = NULL, metadata = list(), guide = NULL, holding = NULL, emphasize = c("none", "change")) NULL

`vi_bind_frames` function (proxy, frames, chart = NULL, index = 1L, labels = NULL, interval = 1000, loop = FALSE, autoplay = FALSE, show_controls = TRUE, playback_group = NULL, transport = "auto", navigation = "auto", frame_order = "time", time = NULL, keys = NULL, scenario = NULL, frame_registry = NULL, metadata = list(), guide = NULL, holding = NULL, emphasize = c("none", "change")) NULL

`vi_seek` function (proxy, index = NULL, frame_key = NULL, time = NULL, scenario = NULL) NULL

`vi_play` function (proxy, interval = NULL, loop = NULL) NULL

`vi_pause` function (proxy) NULL

`vi_world` function (data, ..., time, keys, scenario = NULL, columns = 2L, interval = 1000, loop = FALSE, autoplay = FALSE, show_controls = TRUE, index = 1L, frame_order = "time", playback_group = NULL, selection_group = NULL, linked_selection = TRUE, height = 640, metadata = list(), caption = NULL, guide = NULL) NULL

`vi_edit_view` function (display, view, ..., frames = NULL) NULL

`vi_step` function (proxy, delta = 1L) NULL

`vi_rewind` function (proxy) NULL

`vi_layout_inspect` function (display, session = NULL) NULL

`vi_relayout` function (display, layout = NULL, widths = NULL, breakpoints = NULL, columns = NULL, aspects = NULL, session = NULL, view = NULL, gap = NULL, min_column = NULL, row_height = NULL) NULL


</details>


<details>
<summary>Save, selection, and live update</summary>

`vi_viewport` function (chart) NULL

`vi_navigate` function (chart, x = NULL, y = NULL) NULL

`vi_save` function (x, file, format = c("auto", "html", "rds"), overwrite = FALSE) NULL

`vi_customize` function (chart, title = NULL, theme = NULL, palette = NULL, x_label = NULL, y_label = NULL, secondary_label = NULL, x_rotate = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = NULL, zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, native = NULL, color_by = NULL, size_by = NULL, label_by = NULL, tooltip_fields = NULL, color_limits = NULL, size_limits = NULL, size_range = NULL, color_scale = NULL, description = NULL, padding = NULL, font_family = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, z_formatter = NULL, z_label = NULL, z_min = NULL, z_max = NULL, label_overlap = NULL, label_width = NULL, symbol_size = NULL, show_symbol = NULL, line_width = NULL, series = NULL, line_type = NULL, fill_opacity = NULL, area_gradient = NULL) NULL

`vi_proxy` function (output_id, session = NULL, chart = NULL, frames = NULL, time = NULL, keys = NULL, scenario = NULL, frame_registry = NULL, metadata = list()) NULL

`vi_state` function (proxy) NULL

`vi_live` function (widget, metadata = NULL) NULL

`vi_update` function (proxy, chart = NULL, data = NULL, metadata = NULL, reset = FALSE, preserve = TRUE, transport = "auto", title = NULL, theme = NULL, palette = NULL, labels = NULL, legend = NULL, zoom = NULL, x_label = NULL, y_label = NULL, secondary_label = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, x_rotate = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, font_size = NULL, background = NULL, foreground = NULL, color_by = NULL, size_by = NULL, label_by = NULL, tooltip_fields = NULL, color_limits = NULL, size_limits = NULL, size_range = NULL, color_scale = NULL, native = NULL, description = NULL, padding = NULL, font_family = NULL, on_click = NULL, on_hover = NULL, x_formatter = NULL, y_formatter = NULL, secondary_formatter = NULL, z_formatter = NULL, z_label = NULL, z_min = NULL, z_max = NULL, label_overlap = NULL, label_width = NULL, symbol_size = NULL, show_symbol = NULL, line_width = NULL, series = NULL, line_type = NULL) NULL

`vi_patch` function (proxy, option, replace_merge = NULL, metadata = NULL) NULL

`vi_selection` function (chart, keys = NULL, kind = c("node", "relationship"), mode = c("multiple", "single", "none"), scope = c("row", "entity")) NULL

`vi_select` function (proxy, entities = character(), kind = c("node", "relationship", "group"), selected = TRUE, replace = FALSE) NULL

`vi_export` function (x, path, title = "VisualizationIntelligence display") NULL

`vi_open` function (file) NULL

`vi_snapshot` function (x, columns = 2L, linked_selection = TRUE) NULL


</details>


<details>
<summary>Discovery, spec, and themes</summary>

`vi_capability_catalog` function (version = c("0.3.0", "0.2.0", "0.1.1", "0.1.0")) NULL

`vi_capabilities` function (kind = NULL, family = NULL, status = NULL, priority = NULL, search = NULL) NULL

`vi_palette` function (name = c("default", "okabe_ito", "sequential"), n = NULL) NULL

`vi_theme` function (preset = c("report", "midnight", "paper", "presentation"), palette = NULL, font_family = NULL, font_size = NULL, background = NULL, foreground = NULL, grid = TRUE, axis = list(), legend = list(), tooltip = list(), label = list(), text = list(), title = list(), extends = NULL, colors = NULL, mode = NULL, style = NULL, fill = NULL, contrast = NULL, spacing = NULL, labels = NULL, interaction = NULL, native = NULL, grid_color = NULL, grid_type = NULL, title_size = NULL, line_width = NULL, corner_radius = NULL, selection_color = NULL) NULL

`vi_style` function (chart, theme = vi_theme(), series = list(), options = list()) NULL

`vi_config_theme` function (option = list(), extends = NULL, name = NULL, axis = NULL, series = NULL) NULL

`vi_config_family` function (name = NULL, option = NULL, extends = NULL) NULL

`vi_config_reuse` function (id, option) NULL

`vi_config_validate` function (option, allow_unknown = FALSE, on_invalid = c("refuse", "report")) NULL

`vi_config_keys` function (component = NULL, series_type = NULL) NULL

`vi_config_schema` function () NULL

`vi_representation_policy` function () NULL

`vi_data_checks` function () NULL

`vi_config_parameters` function (family = NULL) NULL

`vi_config_parameter` function (id) NULL

`vi_config_inspect` function (chart, path = NULL) NULL

`vi_config_diagnose` function (option = list(), allow_unknown = TRUE) NULL

`vi_config` function (title = TRUE, theme = "report", palette = NULL, font_size = NULL, background = NULL, foreground = NULL, x_axis = vi_axis(), y_axis = vi_axis(), secondary_axis = vi_axis(), legend = vi_legend(), tooltip = vi_tooltip(), labels = vi_labels(), zoom = NULL, series = list(), native = list(), native_series = list(), trust, session = NULL) NULL

`vi_config_update` function (config, ...) NULL

`vi_configure` function (chart, config = NULL, title = TRUE, theme = NULL, palette = NULL, labels = NULL) NULL

`vi_configuration_report` function (chart) NULL

`vi_design` function (mode = c("light", "dark"), colors = NULL, harmony = c("preferred", "monochromatic", "analogous", "complementary", "contrasting"), fill = c("flat", "gradient"), style = c("professional", "minimal", "presentation", "scientific"), font_family = NULL, font_size = NULL, contrast = c("standard", "high"), spacing = c("normal", "compact", "roomy"), labels = c("auto", "none", "all"), interaction = c("interactive", "quiet"), native = list()) NULL

`vi_design_apply` function (chart, design = vi_design(), registry = NULL, native = list()) NULL

`vi_design_registry` function () NULL

`vi_design_register` function (registry, name, settings = list(), native = list(), kind = c("preset", "theme", "style", "project", "user"), version = "1.0", replace = FALSE, extends = NULL) NULL

`vi_design_inspect` function (registry, name = NULL) NULL

`vi_design_import` function (text = NULL, path = NULL) NULL

`vi_design_export` function (registry, path = NULL) NULL

`vi_spec` function (family, data = NULL, mapping = list(), args = list(), layers = list(), style = list(), native = list(), children = list(), interactions = list(), frames = NULL, design = NULL) NULL

`vi_spec_validate` function (spec, data = NULL, designs = NULL) NULL

`vi_spec_render` function (spec, data = list(), designs = NULL, render = TRUE) NULL

`vi_spec_inspect` function (spec, data = NULL, designs = NULL) NULL

`vi_spec_modify` function (spec, ...) NULL

`vi_spec_update` function (proxy, spec, data = list(), designs = NULL, ...) NULL

`vi_discover` function (intent = NULL, limit = 5L, include_unavailable = FALSE, compact = FALSE, roles = NULL, interactions = NULL, executable = FALSE, input_kind = NULL, data_refs = NULL) NULL

`vi_design_modify` function (design, ..., registry = NULL) NULL

`vi_design_update` function (registry, name, settings = list(), native = list(), version = NULL) NULL

`vi_design_combine` function (registry, names) NULL

`vi_spec_patch` function (spec, mapping = list(), args = list(), style = list(), native = list(), interactions = list()) NULL

`vi_spec_export` function (spec, file = NULL) NULL

`vi_spec_import` function (text = NULL, file = NULL) NULL

`data_only_option` function (data, kind = "interval", label = NULL, estimate = NULL, lower = NULL, upper = NULL, x = NULL, y = NULL, reference = NULL, title = NULL) NULL

`vi_designs` function () NULL


</details>


<details>
<summary>Lower-level compatibility builders</summary>

`vi_array` function (x) NULL

`vi_payload` function (dataset = NULL, id = NULL, roles = NULL) NULL

`vi_on` function (event, handler, query = NULL) NULL

`vi_controls` function (renderer = c("canvas", "svg"), theme = NULL, on = NULL, register_theme = NULL, init = NULL, group = NULL, connect = NULL, update = NULL, replace_merge = NULL, register_series = NULL) NULL

`vi_chart` function (option, controls = NULL, metadata = NULL) NULL

`vi_render` function (chart, payload = NULL, width = NULL, height = NULL, elementId = NULL) NULL

`visualizationintelligenceOutput` function (outputId, width = "100%", height = "400px") NULL

`renderVisualizationintelligence` function (expr, env = parent.frame(), quoted = FALSE) NULL

`vi_board_html` function (x) NULL

`vi_tabs_html` function (x) NULL

`vi_sections_html` function (x) NULL

`vi_scene` function (nodes, edges = NULL, groups = NULL, annotations = NULL, x_range = NULL, y_range = NULL, style = NULL, title = NULL, transition = TRUE, layout = NULL, selection = c("multiple", "single", "none")) NULL

`vi_series_spec` function (type, data = NULL, name = NULL, encode = NULL, x_axis = 0L, y_axis = 0L, options = list()) NULL

`vi_axis_spec` function (type = c("value", "category", "time", "log"), name = NULL, data = NULL, position = NULL, options = list()) NULL

`vi_cartesian_option` function (series, x_axis = vi_axis_spec("category"), y_axis = vi_axis_spec("value"), title = NULL, legend = TRUE, tooltip = c("axis", "item", "none"), options = list()) NULL

`vi_theme_options` function (theme = c("light", "dark"), palette = NULL) NULL

`vi_zoom_options` function (axes = 0L, axis = c("x", "y"), start = 0, end = 100, inside = TRUE, slider = TRUE) NULL

`vi_toolbox_options` function (save_image = TRUE, restore = TRUE, data_zoom = TRUE) NULL

`vi_mark_line_options` function (values, axis = c("y", "x"), labels = NULL, options = list()) NULL

`vi_ref` function (column, table = "data") NULL

`vi_prepare_data` function (data, metadata = list(), tables = NULL) NULL

`vi_prepare_interval` function (data, target, lower, upper, kind, level = NULL, id = "interval", unit = NULL, source = NULL, by = character()) NULL

`vi_prepare_box_geometry` function (data, keys, lower = "lower_whisker", q1 = "q1", median = "median", q3 = "q3", upper = "upper_whisker", outliers = NULL, outlier_keys = keys, outlier_value = "value", metadata = list()) NULL

`vi_prepare_frames` function (data, frame, keys, metadata = list(), scenario = character(), state_kind = NULL, entities = NULL, frame_registry = NULL) NULL

`vi_frame_index` function (x, frame_key) NULL

`vi_prepare_relationship_frames` function (nodes, links, source, target) NULL

`vi_relationship_frame` function (x, index) NULL

`vi_process_structure` function (x, node_type = NULL, node_label = NULL, relationship_type = NULL, group = NULL, groups = NULL, group_id = "id", parent = "parent", metadata = list()) NULL

`vi_frame_data` function (x, index) NULL

`vi_data_snapshot` function (data, metadata = list(), tables = NULL) NULL

`vi_validate_data_structure` function (x) NULL

`vi_partition_series` function (data, by, retain_groups = FALSE) NULL

`vi_validate_data` function (x) NULL

`vi_data_payload` function (x, id = NULL, table = "data", na = c("gap", "reject")) NULL

`vi_select_columns` function (x, columns) NULL

`vi_order_rows` function (x, columns, decreasing = FALSE, na.last = TRUE) NULL

`vi_pivot_longer` function (data, id, measure, names_to = "measure", values_to = "value", units = NULL) NULL

`vi_pivot_wider` function (data, id, names_from = "measure", values_from = "value") NULL

`vi_group_summary` function (data, by, measure = NULL, method, missing) NULL

`vi_prepare_distribution` function (data, kind, metadata = list(), tables = NULL) NULL

`vi_prepare_network` function (nodes, links, metadata = list()) NULL

`vi_prepare_hierarchy` function (nodes, roots, additive, metadata = list()) NULL

`vi_prepare_pareto` function (data, score, top_n, denominator, metadata = list()) NULL

`vi_plot` function (data, x, y, type = "line", y_axis = NULL, x_type = c("category", "value", "time"), title = NULL, options = list(), controls = NULL) NULL

`vi_plot_option` function (x) NULL

`vi_widget` function (x, width = NULL, height = NULL, transport = c("auto", "columns", "rows"), elementId = NULL) NULL

`vi_bars` function (data, x, y, stack = FALSE, title = NULL, options = list(), controls = NULL) NULL

`vi_distribution` function (data, kind = c("histogram", "density", "qq"), group = NULL, title = NULL, options = list(), controls = NULL) NULL

`vi_uncertainty` function (data, x, y, interval, x_type = c("value", "time"), connect = FALSE, group = NULL, title = NULL, options = list(), controls = NULL) NULL

`vi_diagnostic` function (data, x, y, kind = c("residuals", "calibration", "roc"), title = NULL, options = list(), controls = NULL) NULL

`vi_series` function (y, type = c("line", "bar", "area", "scatter"), axis = 0L, name = NULL, stack = NULL, options = list()) NULL

`vi_interval` function (y, interval, connect = FALSE) NULL

`vi_compose` function (data, x, series, intervals = list(), x_type = c("category", "value", "time"), title = NULL, theme = vi_theme(), options = list(), controls = NULL) NULL

`vi_reference` function (chart, values, axis = c("y", "x"), series = NULL, labels = NULL, options = list()) NULL

`vi_annotation` function (chart, x, y, label, series = NULL, options = list()) NULL

`vi_network` function (data, label = NULL, weight = NULL, layout = c("force", "circular", "none"), x = NULL, y = NULL, node_size = 32, title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL, focus = NULL, relationship_id = NULL) NULL

`vi_sankey` function (data, weight = "value", label = NULL, title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_treemap` function (data, label = NULL, title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_sunburst` function (data, label = NULL, title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_candlestick` function (data, x, open = "open", close = "close", low = "low", high = "high", title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_funnel` function (data, label, value, sort = c("none", "descending", "ascending"), title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_gauge` function (data, value, min, max, label = NULL, title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_heatmap` function (data, x, y, value, domain = NULL, colors = c("#e7eef8", "#1d4e89"), labels = TRUE, title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_grouped` function (data, x, y, group = NULL, type = c("line", "bar", "area", "scatter"), stack = FALSE, x_type = c("category", "value", "time"), title = NULL, theme = vi_theme(), series_options = list(), options = list(), controls = NULL) NULL

`vi_null` function () NULL

`vi_clear` function () NULL

`vi_replace` function (value) NULL

`vi_series_override` function (target, option, by = c("auto", "index", "name", "id")) NULL

`vi_presentation_defaults` function () NULL

`vi_resolve_config` function (user = list(), series = NULL, family = NULL, reusable = NULL, theme = NULL, defaults = NULL, clear = NULL, on_conflict = c("refuse", "report"), on_invalid = c("refuse", "report"), allow_unknown = FALSE) NULL

`vi_group_statistics` function (data, by, statistics, missing, units = NULL, source = NULL) NULL

`vi_order_categories` function (x, column, levels = NULL, unknown = "reject") NULL

`vi_calendar_groups` function (x, column, unit, name, tz = NULL, week_start = 1L) NULL

`vi_missing_indicators` function (x, columns, suffix = "_missing") NULL

`vi_column_info` function (data) NULL

`vi_prepare_series` function (data, id, measure, names_to = "series", values_to = "value", units = NULL, metadata = list()) NULL

`vi_axis` function (label = NULL, rotate = NULL, grid = NULL, min = NULL, max = NULL, name_gap = NULL) NULL

`vi_legend` function (position = "auto") NULL

`vi_tooltip` function (show = TRUE, digits = NULL, trigger = "auto") NULL

`vi_labels` function (show = NULL, position = NULL, color = NULL, size = NULL) NULL

`vi_series_style` function (color = NULL, width = NULL, dash = NULL, symbol = NULL, symbol_size = NULL, opacity = NULL, labels = NULL) NULL

`vi_data_settings` function (mode = "retain", by = NULL, statistics = NULL, missing = NULL, category_order = NULL) NULL

`vi_prepare_plot_data` function (data, x, y, series = NULL, mode = "retain", by = NULL, statistics = NULL, missing = NULL, category_order = NULL, metadata = list(), settings = NULL) NULL

`vi_create` function (data, x, y = NULL, type = "bar", group = NULL, y_axis = NULL, components = NULL, intervals = list(), mode = "retain", method = NULL, missing = NULL, data_settings = NULL, metadata = list(), x_type = NULL, title = TRUE, theme = NULL, palette = NULL, labels = NULL, config = vi_config(), controls = NULL, layers = NULL, color_by = NULL, size_by = NULL, label_by = NULL, tooltip_fields = NULL, color_limits = NULL, size_limits = NULL, size_range = c(6, 24), color_scale = NULL, stack = NULL) NULL

`vi_bar` function (data, x, y, bar_width = NULL, stack = NULL, group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL) NULL

`vi_line` function (data, x, y, smooth = FALSE, show_symbol = NULL, line_width = 2, group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL) NULL

`vi_area` function (data, x, y, smooth = FALSE, show_symbol = FALSE, line_width = 2, opacity = 0.22, stack = NULL, group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL) NULL

`vi_scatter` function (data, x, y, symbol_size = 12, symbol = "circle", group = NULL, y_axis = NULL, title = TRUE, theme = "report", palette = NULL, x_label = NULL, y_label = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, legend = "auto", zoom = NULL, labels = NULL, font_size = NULL, background = NULL, foreground = NULL, native = list(), series_options = list(), metadata = list(), controls = NULL, layers = list(), secondary_label = NULL, x_rotate = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL, color_by = NULL, size_by = NULL, color_limits = NULL, size_limits = NULL, size_range = c(6, 24), color_scale = NULL) NULL

`vi_layer` function (y, type = c("line", "bar", "area", "scatter"), axis = 0L, name = NULL, stack = NULL, smooth = NULL, show_symbol = NULL, line_width = NULL, opacity = NULL, symbol_size = NULL, options = list(), color = NULL, line_type = NULL, bar_width = NULL, symbol = NULL, labels = NULL, label_position = NULL) NULL

`vi_chart_layers` function (data, x, layers, title = TRUE, theme = "report", palette = NULL, labels = NULL, legend = "auto", zoom = NULL, x_label = NULL, y_label = NULL, secondary_label = NULL, native = list(), metadata = list(), controls = NULL, x_rotate = NULL, x_min = NULL, x_max = NULL, y_min = NULL, y_max = NULL, font_size = NULL, background = NULL, foreground = NULL, tooltip_digits = NULL, tooltip_formatter = NULL, label_by = NULL, tooltip_fields = NULL, intervals = list()) NULL

`vi_frame_chart` function (frames, index, x, y = NULL, type = "line", ...) NULL

`vi_readback` function (proxy) NULL

`vi_events` function (proxy, on = list(), click = NULL, mouseover = NULL, mouseout = NULL, zoom = NULL, legend = NULL, selection = NULL) NULL

`vi_action` function (proxy, type, ...) NULL

`vi_append` function (proxy, data, series = 0L, metadata = NULL) NULL

`vi_add_series` function (proxy, y, type = "line", axis = 0L, name = NULL, stack = NULL, options = list()) NULL

`vi_remove_series` function (proxy, series) NULL

`vi_update_frame` function (proxy, frames, index) NULL

`vi_process_scene` function (data, index = 1L, x = NULL, y = NULL, label = NULL, width = NULL, height = NULL, title = NULL, node_fill = NULL, edge_color = NULL, label_color = NULL, background = NULL, x_range = NULL, y_range = NULL, transition = TRUE, annotations = NULL, native = list(), controls = NULL, layout = NULL, route = "orthogonal", arrow = TRUE, edge_label = NULL, selection = c("multiple", "single", "none"), node_width = NULL, node_height = NULL) NULL

`vi_update_many` function (proxies, charts = NULL, frames = NULL, index = 1L, preserve = TRUE, reset = FALSE, transport = "auto") NULL

`vi_frame_transition` function (x, from, to) NULL

`vi_relationship_transition` function (x, from, to) NULL

`vi_vector_field` function (data, x, y, xend, yend, id = NULL, title = NULL, x_label = x, y_label = y, color = "#1d4e89", width = 1.5, arrow_size = 8, xlim = NULL, ylim = NULL, native = list(), controls = NULL, metadata = list()) NULL

`vi_contour_geometry` function (data, x, y, path, level, title = NULL, x_label = x, y_label = y, colors = c("#1d4e89", "#e07a2f", "#0e8f7a", "#6b46c1"), width = 2, xlim = NULL, ylim = NULL, native = list(), controls = NULL, metadata = list(), points = NULL, point_x = x, point_y = y, point_id = NULL, kind = NULL, point_size = 5, point_color = "#475569") NULL

`vi_points_3d` function (data, x, y, z, color = NULL, size = NULL, id = NULL, title = NULL, x_label = x, y_label = y, z_label = z, point_size = 10, size_range = c(6, 22), xlim = NULL, ylim = NULL, zlim = NULL, native = list(), controls = NULL, metadata = list(), design = NULL) NULL

`vi_surface_3d` function (data, x, y, z, color = NULL, title = NULL, x_label = x, y_label = y, z_label = z, xlim = NULL, ylim = NULL, zlim = NULL, native = list(), controls = NULL, metadata = list()) NULL

`vi_path_3d` function (data, x, y, z, path, color = NULL, title = NULL, x_label = x, y_label = y, z_label = z, colors = .vi_spatial_palette, width = 3, xlim = NULL, ylim = NULL, zlim = NULL, native = list(), controls = NULL, metadata = list(), design = NULL, order = NULL) NULL

`vi_vectors_3d` function (data, x, y, z, xend, yend, zend, id = NULL, title = NULL, x_label = x, y_label = y, z_label = z, color = "#1d4e89", width = 2, xlim = NULL, ylim = NULL, zlim = NULL, native = list(), controls = NULL, metadata = list(), design = NULL) NULL

`vi_transition_views` function (states, transitions, holding = NULL, populations = NULL, focus = NULL, value_label = "Supplied transition value", holding_label = "Supplied holding-time value", population_label = "Supplied population", time_label = "Supplied time", value_limits = NULL, metadata = list(), controls = NULL) NULL

`vi_parallel` function (data, variables, id = NULL, group = NULL, title = NULL, labels = variables, palette = NULL, line_width = 1.5, opacity = 0.45, native = list(), controls = NULL, metadata = list()) NULL

`vi_surface_views` function (data, x, y, value, x_values = NULL, y_values = NULL, at_x = NULL, at_y = NULL, x_label = x, y_label = y, value_label = value, domain = NULL, palette = c("#f1f5f9", "#2563eb", "#172554"), metadata = list(), controls = NULL) NULL

`vi_interval_fan` function (data, x, y, intervals, x_type = c("value", "time"), title = NULL, palette = c("#64748b", "#2563eb", "#0e7490"), line_color = "#172554", line_width = 2, connect = TRUE, native = list(), controls = NULL, metadata = list()) NULL

`vi_event_time_views` function (data, time, value, at_risk = NULL, interval = NULL, title = "Supplied event-time function", value_label = value, color = "#2563eb", native = list(), controls = NULL, metadata = list()) NULL

`vi_rectangle_regions` function (data, x_lower, x_upper, y_lower, y_upper, region, label = NULL, points = NULL, x = NULL, y = NULL, point_id = NULL, title = "Supplied rectangular regions", x_label = "x", y_label = "y", palette = c("#2563eb", "#d97706", "#0f766e"), opacity = 0.16, metadata = list(), native = list(), controls = NULL) NULL

`vi_forest` function (data, label, estimate, lower, upper, id = NULL, kind = "supplied interval", level = NULL, reference = NULL, title = "Supplied effect intervals", x_label = estimate, color = "#2563eb", point_size = 9, line_width = 2, xlim = NULL, metadata = list(), native = list(), controls = NULL) NULL

`vi_ternary` function (data, a, b, c, id = NULL, labels = c(a, b, c), title = "Supplied compositions", color = "#2563eb", point_size = 11, grid = TRUE, metadata = list(), native = list(), controls = NULL) NULL

`vi_experience_tables` function (experience, results) NULL

`vi_ready` function (proxy) NULL

`vi_options` function (...) NULL


</details>


[Chart gallery](#chart-gallery) · [Start here](#start-here) · [Three levels](#three-levels) · [Foundational](#foundational) · [Statistical](#statistical) · [Scientific](#scientific) · [Relationships](#relationships) · [Temporal](#temporal) · [Composition](#composition) · [Customization](#advanced) · [Parameters](#parameter-discovery) · [Themes](#themes) · [Lifecycle](#lifecycle) · [Save and reopen](#save-reopen) · [Languages](#language-differences) · [API index](#public-api-index)

## Limits worth knowing

- Default plain Cartesian headers fit the full title, scientific caption, and generated toolbar to the current panel. Explicit/rich/multiple-title/custom layouts remain caller-owned; this is not general collision avoidance.
- R full-chart delivery remains synchronous. The final source-specific original 200-update witness was 7.617 seconds median (7.5012–7.9168 across three runs), with genuine final native completion and exact supplied values. The under-five-second target remains unmet; this is not a general frame-rate guarantee.
- Windows R verification uses a consistently built and loaded UTF-8 package. Switching a C-built installed namespace to UTF-8 in-process is not qualified.

- A static HTML file does not receive a later relayout. Export the retained object again, or call `live.relayout` / `vi_relayout(..., session=)` on the mounted board.
- A display does not add a merged legend or a single playback control for every cell. Each Evolution or world cell keeps its own player. Cells that contain those controls leave the controls clickable.
- A browser selection made after a static save is not in the HTML file. The editable archive keeps the selection recorded on the object.
- Independent charts are one chart per observed group level. A later edit of the table can change which levels appear. Panel ids follow those levels.
- Map, pictorialBar, themeRiver, matrix, globe, and the WebGL-only series graphGL, map3D, scatterGL, linesGL, and flowGL have no constructor. Radar, Tree, Calendar, Bar3D, and Chord do. A static image of a WebGL chart can omit the GL layer; the HTML page is the chart.
- Additional installed atlases live under [GALLERY.md](GALLERY.md). Where an older sentence disagrees with a call on this page, this page is the one that was executed.
- A rendered example or a catalog row is not an exhaustive release qualification. Current witnesses, historical results, and open owners are in [the acceptance register](inst/ACCEPTANCE_LEDGER_6_0.md). The 4.0 and 5.0 witnesses stay at [inst/ACCEPTANCE_LEDGER_4_0.md](inst/ACCEPTANCE_LEDGER_4_0.md). The 3.0 record stays at [inst/ACCEPTANCE_LEDGER_3_0.md](inst/ACCEPTANCE_LEDGER_3_0.md).

