# Visual gallery

Actual installed output. Each complete program uses named public arguments and supplied prepared fixtures. [Themes and first-chart defaults](THEMES.md) · [Executable cookbook](inst/examples/product-gallery/README.md). Historical screenshots and prior compact calls remain in Git history; current cards are rerendered for these defaults.

## Bars, ready to present

![Bars, ready to present](man/figures/product-gallery/python-bars.png)

Every bar is a supplied value; no implicit aggregation.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

orders = pl.DataFrame({'month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'], 'revenue': [42, 48, 45, 61, 58, 72], 'plan': [40, 50, 50, 60, 65, 70], 'visits': [320, 340, 300, 410, 390, 460]})

chart = vi.Bars(
    dt=orders,
    XVar='month',
    YVar='revenue',
    title='Revenue by month',
    y_label='Revenue'
)
chart.export("bars.html")
chart.save("bars.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
orders <- as.data.table(lapply(raw[["orders"]], unlist))

chart <- Bars(
  dt=orders,
  XVar="month",
  YVar="revenue",
  title="Revenue by month",
  y_label="Revenue"
)
vi_save(chart, "bars.html")
vi_save(chart, "bars.rds")
```

## Lines with supplied gaps

![Lines with supplied gaps](man/figures/product-gallery/python-lines.png)

Connects supplied points; does not fit a model.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

xy = pl.DataFrame({'x': [-2.0, -1.0, 0.0, 1.0, 2.0], 'y': [-1.1, -0.3, 0.5, 1.8, 2.1], 'density': [0.05, 0.2, 0.4, 0.2, 0.05], 'cdf': [0.01, 0.12, 0.5, 0.88, 0.99], 'residual': [0.2, -0.1, 0.0, 0.3, -0.2]})

chart = vi.Lines(
    dt=xy,
    XVar='x',
    YVar='y',
    title='A supplied relationship',
    show_symbol=True
)
chart.export("lines.html")
chart.save("lines.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
xy <- as.data.table(lapply(raw[["xy"]], unlist))

chart <- Lines(
  dt=xy,
  XVar="x",
  YVar="y",
  show_symbol=TRUE,
  title="A supplied relationship"
)
vi_save(chart, "lines.html")
vi_save(chart, "lines.rds")
```

## Area and accumulation

![Area and accumulation](man/figures/product-gallery/python-areas.png)

Area fill is presentation; cumulative mathematics remains upstream.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

orders = pl.DataFrame({'month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'], 'revenue': [42, 48, 45, 61, 58, 72], 'plan': [40, 50, 50, 60, 65, 70], 'visits': [320, 340, 300, 410, 390, 460]})

chart = vi.Areas(
    dt=orders,
    XVar='month',
    YVar='revenue',
    title='Prepared totals'
)
chart.export("areas.html")
chart.save("areas.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
orders <- as.data.table(lapply(raw[["orders"]], unlist))

chart <- Areas(
  dt=orders,
  XVar="month",
  YVar="revenue",
  title="Prepared totals"
)
vi_save(chart, "areas.html")
vi_save(chart, "areas.rds")
```

## Scatter and identities

![Scatter and identities](man/figures/product-gallery/python-points.png)

Shows supplied coordinates; no fitted trend is added.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

xy = pl.DataFrame({'x': [-2.0, -1.0, 0.0, 1.0, 2.0], 'y': [-1.1, -0.3, 0.5, 1.8, 2.1], 'density': [0.05, 0.2, 0.4, 0.2, 0.05], 'cdf': [0.01, 0.12, 0.5, 0.88, 0.99], 'residual': [0.2, -0.1, 0.0, 0.3, -0.2]})

chart = vi.Points(
    dt=xy,
    XVar='x',
    YVar='y',
    title='Supplied coordinates',
    symbol_size=16
)
chart.export("points.html")
chart.save("points.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
xy <- as.data.table(lapply(raw[["xy"]], unlist))

chart <- Points(
  dt=xy,
  XVar="x",
  YVar="y",
  symbol_size=16,
  title="Supplied coordinates"
)
vi_save(chart, "points.html")
vi_save(chart, "points.rds")
```

## Bars + line + two axes

![Bars + line + two axes](man/figures/product-gallery/python-mixed.png)

Revenue and visits have separate explicit axes. Their scales are not comparable.

API route: **composition**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

orders = pl.DataFrame({'month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'], 'revenue': [42, 48, 45, 61, 58, 72], 'plan': [40, 50, 50, 60, 65, 70], 'visits': [320, 340, 300, 410, 390, 460]})

chart = vi.Bars(
    dt=orders,
    XVar='month',
    YVar='revenue',
    layers=[vi.layer('visits', 'line', axis=1)],
    y_label='Revenue',
    secondary_label='Visits',
    title='Two supplied measures'
)
chart.export("mixed.html")
chart.save("mixed.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
orders <- as.data.table(lapply(raw[["orders"]], unlist))

chart <- Bars(
  dt=orders,
  XVar="month",
  YVar="revenue",
  title="Two supplied measures",
  y_label="Revenue",
  layers=list(vi_series("visits", "line", axis = 1L)),
  secondary_label="Visits"
)
vi_save(chart, "mixed.html")
vi_save(chart, "mixed.rds")
```

## Grouped comparisons

![Grouped comparisons](man/figures/product-gallery/python-grouped.png)

Both prepared series retain their supplied values.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

orders = pl.DataFrame({'month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'], 'revenue': [42, 48, 45, 61, 58, 72], 'plan': [40, 50, 50, 60, 65, 70], 'visits': [320, 340, 300, 410, 390, 460]})

chart = vi.Bars(
    dt=orders,
    XVar='month',
    YVar=['revenue', 'plan'],
    title='Actual and plan',
    legend='bottom'
)
chart.export("grouped.html")
chart.save("grouped.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
orders <- as.data.table(lapply(raw[["orders"]], unlist))

chart <- Bars(
  dt=orders,
  XVar="month",
  YVar=c("revenue", "plan"),
  title="Actual and plan",
  legend="bottom"
)
vi_save(chart, "grouped.html")
vi_save(chart, "grouped.rds")
```

## Explicitly stacked series

![Explicitly stacked series](man/figures/product-gallery/python-stacked.png)

Illustrative additive components only; stacking is not an analytical claim.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

orders = pl.DataFrame({'month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'], 'revenue': [42, 48, 45, 61, 58, 72], 'plan': [40, 50, 50, 60, 65, 70], 'visits': [320, 340, 300, 410, 390, 460]})

chart = vi.Bars(
    dt=orders,
    XVar='month',
    YVar=['revenue', 'plan'],
    stacked=True,
    title='Two additive supplied components'
)
chart.export("stacked.html")
chart.save("stacked.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
orders <- as.data.table(lapply(raw[["orders"]], unlist))

chart <- Bars(
  dt=orders,
  XVar="month",
  YVar=c("revenue", "plan"),
  stack=TRUE,
  title="Two additive supplied components"
)
vi_save(chart, "stacked.html")
vi_save(chart, "stacked.rds")
```

## Heatmaps

![Heatmaps](man/figures/product-gallery/python-heatmap.png)

Cell values and categorical axes are supplied.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

heat = pl.DataFrame({'row': ['A', 'A', 'A', 'B', 'B', 'B', 'C', 'C', 'C'], 'column': ['I', 'II', 'III', 'I', 'II', 'III', 'I', 'II', 'III'], 'value': [1.0, 4.0, 2.0, 3.0, 5.0, 1.0, 2.0, 3.0, 6.0]})

chart = vi.Heatmap(
    dt=heat,
    XVar='column',
    YVar='row',
    ZVar='value',
    title='Supplied matrix'
)
chart.export("heatmap.html")
chart.save("heatmap.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
heat <- as.data.table(lapply(raw[["heat"]], unlist))

chart <- Heatmap(
  dt=heat,
  XVar="column",
  YVar="row",
  ZVar="value",
  title="Supplied matrix"
)
vi_save(chart, "heatmap.html")
vi_save(chart, "heatmap.rds")
```

## Candlesticks

![Candlesticks](man/figures/product-gallery/python-candles.png)

Open, close, low and high are supplied; no trading or return model.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

ohlc = pl.DataFrame({'day': ['Mon', 'Tue', 'Wed', 'Thu'], 'open': [10.0, 11.0, 10.5, 12.0], 'close': [11.0, 10.5, 12.0, 12.5], 'low': [9.5, 10.0, 10.0, 11.5], 'high': [11.5, 12.0, 12.5, 13.0]})

chart = vi.Candles(
    dt=ohlc,
    XVar='day',
    title='Supplied OHLC'
)
chart.export("candles.html")
chart.save("candles.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
ohlc <- as.data.table(lapply(raw[["ohlc"]], unlist))

chart <- Candles(
  dt=ohlc,
  XVar="day",
  title="Supplied OHLC"
)
vi_save(chart, "candles.html")
vi_save(chart, "candles.rds")
```

## Parts of a whole

![Parts of a whole](man/figures/product-gallery/python-pie.png)

Values are supplied; the visual share does not estimate uncertainty.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

orders = pl.DataFrame({'month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'], 'revenue': [42, 48, 45, 61, 58, 72], 'plan': [40, 50, 50, 60, 65, 70], 'visits': [320, 340, 300, 410, 390, 460]})

chart = vi.Pie(
    dt=orders,
    LabelVar='month',
    ValueVar='revenue',
    title='Prepared composition'
)
chart.export("pie.html")
chart.save("pie.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
orders <- as.data.table(lapply(raw[["orders"]], unlist))

chart <- Pie(
  dt=orders,
  LabelVar="month",
  ValueVar="revenue",
  title="Prepared composition"
)
vi_save(chart, "pie.html")
vi_save(chart, "pie.rds")
```

## Sankey flows

![Sankey flows](man/figures/product-gallery/python-sankey.png)

Flows are supplied; no conservation/balance inference is performed.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

flows = pl.DataFrame({'source': ['Prepare', 'Prepare', 'Explore'], 'target': ['Explore', 'Report', 'Report'], 'value': [8.0, 2.0, 6.0]})

chart = vi.Sankey(
    dt=flows,
    source='source',
    target='target',
    value='value',
    title='Prepared flow'
)
chart.export("sankey.html")
chart.save("sankey.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
flows <- as.data.table(lapply(raw[["flows"]], unlist))

chart <- Sankey(
  dt=flows,
  source="source",
  target="target",
  value="value",
  title="Prepared flow"
)
vi_save(chart, "sankey.html")
vi_save(chart, "sankey.rds")
```

## Network relationships

![Network relationships](man/figures/product-gallery/python-network.png)

Nodes, relationships and positions are supplied.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

nodes = pl.DataFrame({'id': ['a', 'b', 'c'], 'label': ['Prepare', 'Explore', 'Report'], 'x': [0.0, 100.0, 200.0], 'y': [0.0, 60.0, 0.0]})
edges = pl.DataFrame({'id': ['ab', 'bc'], 'source': ['a', 'b'], 'target': ['b', 'c'], 'value': [1.0, 1.0]})

chart = vi.Network(
    nodes=nodes,
    relationships=edges,
    x='x',
    y='y',
    title='Supplied relationships'
)
chart.export("network.html")
chart.save("network.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
nodes <- as.data.table(lapply(raw[["nodes"]], unlist))
edges <- as.data.table(lapply(raw[["edges"]], unlist))

chart <- Network(
  nodes=nodes,
  relationships=edges,
  x="x",
  y="y",
  title="Supplied relationships"
)
vi_save(chart, "network.html")
vi_save(chart, "network.rds")
```

## Process scenes

![Process scenes](man/figures/product-gallery/python-scene.png)

Represents supplied entities and edges, not a process estimator.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

nodes = pl.DataFrame({'id': ['a', 'b', 'c'], 'label': ['Prepare', 'Explore', 'Report'], 'x': [0.0, 100.0, 200.0], 'y': [0.0, 60.0, 0.0]})
edges = pl.DataFrame({'id': ['ab', 'bc'], 'source': ['a', 'b'], 'target': ['b', 'c'], 'value': [1.0, 1.0]})

chart = vi.Scene(
    nodes=nodes,
    relationships=edges,
    x='x',
    y='y',
    title='Prepared process'
)
chart.export("scene.html")
chart.save("scene.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
nodes <- as.data.table(lapply(raw[["nodes"]], unlist))
edges <- as.data.table(lapply(raw[["edges"]], unlist))

chart <- Scene(
  nodes=nodes,
  relationships=edges,
  title="Prepared process"
)
vi_save(chart, "scene.html")
vi_save(chart, "scene.rds")
```

## Supplied intervals

![Supplied intervals](man/figures/product-gallery/python-forest.png)

Bounds and estimates are supplied. No confidence or coverage level is inferred.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

intervals = pl.DataFrame({'label': ['Alpha', 'Beta', 'Gamma'], 'estimate': [-0.2, 0.4, 0.9], 'lower': [-0.5, 0.1, 0.6], 'upper': [0.1, 0.7, 1.2]})

chart = vi.Forest(
    dt=intervals,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    reference=0,
    title='Supplied estimates and bounds'
)
chart.export("forest.html")
chart.save("forest.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
intervals <- as.data.table(lapply(raw[["intervals"]], unlist))

chart <- Forest(
  dt=intervals,
  label="label",
  estimate="estimate",
  lower="lower",
  upper="upper",
  reference=0,
  title="Supplied estimates and bounds"
)
vi_save(chart, "forest.html")
vi_save(chart, "forest.rds")
```

## Prepared distribution density

![Prepared distribution density](man/figures/product-gallery/python-density.png)

R uses an ordinary line here; Python has a supplied Distribution adapter. Neither estimates density.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

xy = pl.DataFrame({'x': [-2.0, -1.0, 0.0, 1.0, 2.0], 'y': [-1.1, -0.3, 0.5, 1.8, 2.1], 'density': [0.05, 0.2, 0.4, 0.2, 0.05], 'cdf': [0.01, 0.12, 0.5, 0.88, 0.99], 'residual': [0.2, -0.1, 0.0, 0.3, -0.2]})

chart = vi.Distribution(
    dt=xy,
    x='x',
    y='density',
    title='Supplied density'
)
chart.export("density.html")
chart.save("density.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
xy <- as.data.table(lapply(raw[["xy"]], unlist))

chart <- Lines(
  dt=xy,
  XVar="x",
  YVar="density",
  title="Supplied density"
)
vi_save(chart, "density.html")
vi_save(chart, "density.rds")
```

## Prepared cumulative distribution

![Prepared cumulative distribution](man/figures/product-gallery/python-cdf.png)

Cumulative mass is supplied, not a confidence interval.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

xy = pl.DataFrame({'x': [-2.0, -1.0, 0.0, 1.0, 2.0], 'y': [-1.1, -0.3, 0.5, 1.8, 2.1], 'density': [0.05, 0.2, 0.4, 0.2, 0.05], 'cdf': [0.01, 0.12, 0.5, 0.88, 0.99], 'residual': [0.2, -0.1, 0.0, 0.3, -0.2]})

chart = vi.Lines(
    dt=xy,
    XVar='x',
    YVar='cdf',
    title='Supplied cumulative mass'
)
chart.export("cdf.html")
chart.save("cdf.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
xy <- as.data.table(lapply(raw[["xy"]], unlist))

chart <- Lines(
  dt=xy,
  XVar="x",
  YVar="cdf",
  title="Supplied cumulative mass"
)
vi_save(chart, "cdf.html")
vi_save(chart, "cdf.rds")
```

## Prepared five-number geometry

![Prepared five-number geometry](man/figures/product-gallery/python-boxes.png)

No quartiles/outliers are estimated. The summaries are caller-supplied.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

boxes = pl.DataFrame({'label': ['A', 'B', 'C'], 'lower': [1.0, 2.0, 0.5], 'q1': [2.0, 3.0, 1.5], 'median': [3.0, 4.0, 2.5], 'q3': [4.0, 6.0, 4.5], 'upper': [6.0, 7.0, 6.0]})

chart = vi.Boxes(
    dt=boxes,
    LabelVar='label',
    Lower='lower',
    Q1='q1',
    Median='median',
    Q3='q3',
    Upper='upper',
    title='Supplied summaries'
)
chart.export("boxes.html")
chart.save("boxes.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
boxes <- as.data.table(lapply(raw[["boxes"]], unlist))

chart <- Boxes(
  dt=boxes,
  LabelVar="label",
  Lower="lower",
  Q1="q1",
  Median="median",
  Q3="q3",
  Upper="upper",
  title="Supplied summaries"
)
vi_save(chart, "boxes.html")
vi_save(chart, "boxes.rds")
```

## Model diagnostic results

![Model diagnostic results](man/figures/product-gallery/python-diagnostics.png)

Fitted values/residuals come from the analytical owner; no model is fitted.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

xy = pl.DataFrame({'x': [-2.0, -1.0, 0.0, 1.0, 2.0], 'y': [-1.1, -0.3, 0.5, 1.8, 2.1], 'density': [0.05, 0.2, 0.4, 0.2, 0.05], 'cdf': [0.01, 0.12, 0.5, 0.88, 0.99], 'residual': [0.2, -0.1, 0.0, 0.3, -0.2]})

chart = vi.Diagnostics(
    dt=xy,
    XVar='x',
    YVar='residual',
    title='Supplied residuals'
)
chart.export("diagnostics.html")
chart.save("diagnostics.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
xy <- as.data.table(lapply(raw[["xy"]], unlist))

chart <- Diagnostics(
  dt=xy,
  XVar="x",
  YVar="residual",
  title="Supplied residuals"
)
vi_save(chart, "diagnostics.html")
vi_save(chart, "diagnostics.rds")
```

## Supplied 3D surfaces

![Supplied 3D surfaces](man/figures/product-gallery/python-surface3d.png)

A supplied grid is rendered using ECharts-GL; no new mathematical surface is estimated.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

surface = pl.DataFrame({'x': [-1.0, 0.0, 1.0, -1.0, 0.0, 1.0, -1.0, 0.0, 1.0], 'y': [-1.0, -1.0, -1.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0], 'z': [0.0, 1.0, 0.0, 1.0, 2.0, 1.0, 0.0, 1.0, 0.0]})

chart = vi.Surface3D(
    dt=surface,
    x='x',
    y='y',
    z='z',
    title='Supplied surface'
)
chart.export("surface3d.html")
chart.save("surface3d.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
surface <- as.data.table(lapply(raw[["surface"]], unlist))

chart <- Surface3D(
  dt=surface,
  x="x",
  y="y",
  z="z",
  title="Supplied surface"
)
vi_save(chart, "surface3d.html")
vi_save(chart, "surface3d.rds")
```

## Supplied 3D points

![Supplied 3D points](man/figures/product-gallery/python-points3d.png)

All three coordinates are supplied.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

surface = pl.DataFrame({'x': [-1.0, 0.0, 1.0, -1.0, 0.0, 1.0, -1.0, 0.0, 1.0], 'y': [-1.0, -1.0, -1.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0], 'z': [0.0, 1.0, 0.0, 1.0, 2.0, 1.0, 0.0, 1.0, 0.0]})

chart = vi.Points3D(
    dt=surface,
    x='x',
    y='y',
    z='z',
    symbol_size=14,
    title='Supplied spatial points'
)
chart.export("points3d.html")
chart.save("points3d.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
surface <- as.data.table(lapply(raw[["surface"]], unlist))

chart <- vi_points_3d(
  data=surface,
  x="x",
  y="y",
  z="z",
  title="Supplied spatial points",
  point_size=14
)
vi_save(chart, "points3d.html")
vi_save(chart, "points3d.rds")
```

## Supplied 3D paths

![Supplied 3D paths](man/figures/product-gallery/python-path3d.png)

Connects supplied vertices; visual segments are not extra scientific states.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

path = pl.DataFrame({'x': [0.0, 1.0, 1.0, 0.0, 0.0], 'y': [0.0, 0.0, 1.0, 1.0, 0.0], 'z': [0.0, 0.5, 1.0, 1.5, 2.0], 'path_id': ['path', 'path', 'path', 'path', 'path']})

chart = vi.Path3D(
    dt=path,
    x='x',
    y='y',
    z='z',
    title='Supplied spatial path'
)
chart.export("path3d.html")
chart.save("path3d.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
path <- as.data.table(lapply(raw[["path"]], unlist))

chart <- vi_path_3d(
  data=path,
  x="x",
  y="y",
  z="z",
  path="path_id",
  title="Supplied spatial path"
)
vi_save(chart, "path3d.html")
vi_save(chart, "path3d.rds")
```

## Supplied 3D vectors

![Supplied 3D vectors](man/figures/product-gallery/python-vectors3d.png)

Both endpoints are supplied; no vector field is calculated.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

vectors = pl.DataFrame({'id': ['u', 'v'], 'x': [0.0, 0.0], 'y': [0.0, 0.0], 'z': [0.0, 0.0], 'xend': [1.0, -0.5], 'yend': [0.5, 1.0], 'zend': [1.0, 0.5]})

chart = vi.Vectors3D(
    dt=vectors,
    x='x',
    y='y',
    z='z',
    xend='xend',
    yend='yend',
    zend='zend',
    id='id',
    title='Supplied vector endpoints'
)
chart.export("vectors3d.html")
chart.save("vectors3d.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
vectors <- as.data.table(lapply(raw[["vectors"]], unlist))

chart <- vi_vectors_3d(
  data=vectors,
  x="x",
  y="y",
  z="z",
  xend="xend",
  yend="yend",
  zend="zend",
  id="id",
  title="Supplied vector endpoints"
)
vi_save(chart, "vectors3d.html")
vi_save(chart, "vectors3d.rds")
```

## Hierarchical treemaps

![Hierarchical treemaps](man/figures/product-gallery/python-treemap.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['treemap']
)
chart.export("treemap.html")
chart.save("treemap.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$treemap
)
vi_save(chart, "treemap.html")
vi_save(chart, "treemap.rds")
```

## Sunburst hierarchy

![Sunburst hierarchy](man/figures/product-gallery/python-sunburst.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['sunburst']
)
chart.export("sunburst.html")
chart.save("sunburst.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$sunburst
)
vi_save(chart, "sunburst.html")
vi_save(chart, "sunburst.rds")
```

## Funnel stages

![Funnel stages](man/figures/product-gallery/python-funnel.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['funnel']
)
chart.export("funnel.html")
chart.save("funnel.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$funnel
)
vi_save(chart, "funnel.html")
vi_save(chart, "funnel.rds")
```

## Native gauges

![Native gauges](man/figures/product-gallery/python-gauge.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['gauge']
)
chart.export("gauge.html")
chart.save("gauge.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$gauge
)
vi_save(chart, "gauge.html")
vi_save(chart, "gauge.rds")
```

## Radar profiles

![Radar profiles](man/figures/product-gallery/python-radar.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['radar']
)
chart.export("radar.html")
chart.save("radar.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$radar
)
vi_save(chart, "radar.html")
vi_save(chart, "radar.rds")
```

## Native trees

![Native trees](man/figures/product-gallery/python-tree.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['tree']
)
chart.export("tree.html")
chart.save("tree.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$tree
)
vi_save(chart, "tree.html")
vi_save(chart, "tree.rds")
```

## Calendar heatmaps

![Calendar heatmaps](man/figures/product-gallery/python-calendar.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['calendar']
)
chart.export("calendar.html")
chart.save("calendar.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$calendar
)
vi_save(chart, "calendar.html")
vi_save(chart, "calendar.rds")
```

## Parallel-coordinate ensembles

![Parallel-coordinate ensembles](man/figures/product-gallery/python-parallel.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**Python**

```python
import polars as pl
import visualization_intelligence as vi

native = {'treemap': {'series': [{'type': 'treemap', 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'sunburst': {'series': [{'type': 'sunburst', 'radius': [0, '85%'], 'data': [{'name': 'Research', 'value': 6, 'children': [{'name': 'Methods', 'value': 4}, {'name': 'Data', 'value': 2}]}, {'name': 'Delivery', 'value': 4}]}]}, 'funnel': {'series': [{'type': 'funnel', 'left': '20%', 'width': '60%', 'data': [{'name': 'Inputs', 'value': 100}, {'name': 'Prepared', 'value': 80}, {'name': 'Published', 'value': 55}]}]}, 'gauge': {'series': [{'type': 'gauge', 'min': 0, 'max': 100, 'detail': {'formatter': '{value}%'}, 'data': [{'value': 72, 'name': 'Supplied progress'}]}]}, 'radar': {'radar': {'indicator': [{'name': 'Clarity', 'max': 10}, {'name': 'Fidelity', 'max': 10}, {'name': 'Reach', 'max': 10}, {'name': 'Speed', 'max': 10}, {'name': 'Control', 'max': 10}]}, 'series': [{'type': 'radar', 'data': [{'name': 'Supplied profile', 'value': [8, 9, 7, 6, 9]}], 'areaStyle': {'opacity': 0.18}}]}, 'tree': {'series': [{'type': 'tree', 'data': [{'name': 'Question', 'children': [{'name': 'Evidence', 'children': [{'name': 'Supplied data'}]}, {'name': 'Delivery'}]}], 'left': '12%', 'right': '15%', 'label': {'position': 'left'}, 'leaves': {'label': {'position': 'right'}}}]}, 'calendar': {'visualMap': {'min': 0, 'max': 8, 'orient': 'horizontal', 'left': 'center', 'bottom': 5}, 'calendar': {'range': '2026-01', 'top': 65, 'cellSize': ['auto', 24]}, 'series': [{'type': 'heatmap', 'coordinateSystem': 'calendar', 'data': [['2026-01-02', 2], ['2026-01-05', 7], ['2026-01-10', 4], ['2026-01-19', 8]]}]}, 'parallel': {'parallelAxis': [{'dim': 0, 'name': 'Cost'}, {'dim': 1, 'name': 'Benefit'}, {'dim': 2, 'name': 'Risk'}], 'series': [{'type': 'parallel', 'lineStyle': {'width': 3}, 'data': [[2, 8, 3], [4, 9, 2], [1, 5, 6]]}]}}

chart = vi.Chart(
    option=native['parallel']
)
chart.export("parallel.html")
chart.save("parallel.vi")
```

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
native <- jsonlite::fromJSON(file.path(here, "native.json"), simplifyVector=FALSE)

chart <- vi_chart(
  option=native$parallel
)
vi_save(chart, "parallel.html")
vi_save(chart, "parallel.rds")
```

## Prepared histogram bins

![Prepared histogram bins](man/figures/product-gallery/r-histogram.png)

R-only named constructor. Boundaries, counts and closure are supplied; VI does not bin observations.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
bins <- as.data.table(lapply(raw[["bins"]], unlist))

chart <- Histogram(
  dt=bins,
  Lower="lower",
  Upper="upper",
  Count="count",
  title="Supplied bins and counts"
)
vi_save(chart, "histogram.html")
vi_save(chart, "histogram.rds")
```

## Supplied ternary coordinates

![Supplied ternary coordinates](man/figures/product-gallery/r-ternary.png)

R-only high-level constructor in this gallery; no Python parity claimed. Supplied fractions are not inferred.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
ternary <- as.data.table(lapply(raw[["ternary"]], unlist))

chart <- Ternary(
  dt=ternary,
  a="a",
  b="b",
  c="c",
  id="id",
  title="Supplied composition"
)
vi_save(chart, "ternary.html")
vi_save(chart, "ternary.rds")
```

## Supplied vector geometry

![Supplied vector geometry](man/figures/product-gallery/r-vectors2d.png)

R-only named vector adapter here; no field estimation.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
vectors <- as.data.table(lapply(raw[["vectors"]], unlist))

chart <- Vectors(
  dt=vectors,
  XVar="x",
  YVar="y",
  XEnd="xend",
  YEnd="yend",
  id="id",
  title="Supplied planar endpoints"
)
vi_save(chart, "vectors2d.html")
vi_save(chart, "vectors2d.rds")
```

## Surface and cross-sections

![Surface and cross-sections](man/figures/product-gallery/r-surfaceviews.png)

R-only high-level composition. Cross-sections use supplied grid coordinates.

API route: **constructor**. Change the title, labels, palette and design through named arguments; use native options for deliberate advanced extensions.

**R**

```r
library(data.table)
library(VisualizationIntelligence)

# Run from the repository root; prepared fixtures are shipped with VI.
here <- "inst/examples/product-gallery"
raw <- jsonlite::fromJSON(file.path(here, "fixtures.json"), simplifyVector=FALSE)
surface <- as.data.table(lapply(raw[["surface"]], unlist))

chart <- SurfaceViews(
  dt=surface,
  XVar="x",
  YVar="y",
  ZVar="z",
  at_x=0,
  at_y=0
)
vi_save(chart, "surfaceviews.html")
vi_save(chart, "surfaceviews.rds")
```
