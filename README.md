# PlotEngine

**Supplied data. Canonical typed ECharts configuration. One Update API.**

Create a chart, discover its styling in your IDE, and keep the same vocabulary when it becomes an application. R uses data.table; Python uses Polars. PlotEngine owns representation and interaction. Your analytical package owns the calculations.

![PlotEngine supplied-series example, rendered by the installed Python package](man/figures/plotengine/areas-python.png)

*Actual installed PlotEngine output. Nocturne is the first-call default; observations are explicitly illustrative. [R and Python programs](#visual-gallery) reproduce the image through the public API.*

This development branch implements the replacement public API. It is not a release: the synchronous full-replacement update workload remains a material performance limitation. See [migration status](PLOTENGINE-MIGRATION.md). The predecessor repository remains unchanged.

Every example below constructs and prints its own illustrative observations. No example claims a forecast, optimization result or scientific finding. Configuration uses actual explicit formals, not an arbitrary style dictionary.

## 1. Create an ordinary chart

Constructors create new charts from supplied observations. No update session is needed.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = "Revenue"
)
chart
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y="Revenue",

)
chart
```

</details>

## 2. Plot multiple Y columns

Each supplied Y column becomes an independently identifiable series.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast")
)
chart
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],

)
chart
```

</details>

## 3. Assign series to different axes

Native axis indexes are zero-based in both languages. Supplied frame positions remain one-based.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Volume"),
  y_axis = c(0L, 1L),
  AxisStyle = AxisStyle(
    axis = "y",
    index = 1L,
    name = "Volume"
  )
)
chart
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Volume"],
    y_axis=[0, 1],
    AxisStyle=pe.AxisStyle(
        axis="y",
        index=1,
        name="Volume",
    ),
)
chart
```

</details>

## 4. Style all applicable series

Canonical ECharts names remain exact. Only genuine Python keywords receive a trailing underscore: `global_` maps to native `global`. Omission inherits; `NULL`/`None` explicitly clears.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast"),
  TitleStyle = TitleStyle(
    text = "Supplied observations",
    fontSize = 22
  ),
  LineStyle = LineStyle(
    width = 3,
    type = "solid",
    shadowBlur = 6
  ),
  LegendStyle = LegendStyle(
    orient = "horizontal",
    itemGap = 28
  ),
  TooltipStyle = TooltipStyle(
    trigger = "axis",
    confine = TRUE
  )
)
chart
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],
    TitleStyle=pe.TitleStyle(
        text="Supplied observations",
        fontSize=22,
    ),
    LineStyle=pe.LineStyle(
        width=3,
        type="solid",
        shadowBlur=6,
    ),
    LegendStyle=pe.LegendStyle(
        orient="horizontal",
        itemGap=28,
    ),
    TooltipStyle=pe.TooltipStyle(
        trigger="axis",
        confine=True,
    ),
)
chart
```

</details>

## 5. Style one specific series

Use an exact authored id or unambiguous literal series name. Invalid targets refuse before live admission.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast"),
  LineStyle = LineStyle(width = 3),
  SeriesStyle = SeriesStyle(
    series = "Forecast",
    LineStyle = LineStyle(
      width = 5,
      type = "dashed"
    )
  )
)
chart
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],
    LineStyle=pe.LineStyle(width=3),
    SeriesStyle=pe.SeriesStyle(
        series="Forecast",
        LineStyle=pe.LineStyle(
            width=5,
            type="dashed",
        ),
    ),
)
chart
```

</details>

## 6. Add layers of different types

Typed layers retain explicit supplied columns, native axes and authored identities. They do not estimate new values.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast"),
  layers = list(
    BarLayer(
      y = "Volume",
      axis = 1L,
      id = "volume",
      ItemStyle = ItemStyle(opacity = 0.65)
    )
  )
)
chart
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],
    layers=[
        pe.BarLayer(
            y="Volume",
            axis=1,
            id="volume",
            ItemStyle=pe.ItemStyle(opacity=0.65),
        ),
    ],
)
chart
```

</details>

## 7. Discover available Style parameters

Both levels expose actual callable signatures. Nested constructors provide their own named parameters, type hints and native-value documentation.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

print(names(formals(Lines)))
print(names(formals(LineStyle)))
print(names(formals(AxisStyle)))
print(names(formals(SeriesStyle)))
# Interactive help: ?LegendStyle
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

import inspect

print(inspect.signature(pe.Lines))
print(inspect.signature(pe.LineStyle))
print(inspect.signature(pe.AxisStyle))
print(inspect.signature(pe.SeriesStyle))
# Interactive help: help(pe.LegendStyle)
```

</details>

## 8. Change configuration in an application with Update

R sends are asynchronous: `State()` reports the actual browser acknowledgement. Python can wait for native paint. Style updates send presentation changes, not replacement observations. The same `Update()` edits a retained chart before saving.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast")
)
chart
library(shiny)

ui <- fluidPage(
  Output("plot", height = "460px"),
  actionButton("change", "Thicker Forecast"),
  verbatimTextOutput("status")
)
server <- function(input, output, session) {
  output$plot <- Render(chart)
  live <- Live("plot", session, chart = chart)
  observeEvent(input$change, {
    Update(
      live,
      SeriesStyle = SeriesStyle(
        series = "Forecast",
        LineStyle = LineStyle(width = 5)
      )
    )
  })
  output$status <- renderPrint(State(live))
}
shinyApp(ui, server)
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],

)
chart
import webbrowser

with pe.Live(chart) as live:
    webbrowser.open(live.url)
    live.wait_ready(timeout=120)
    receipt = pe.Update(
        live,
        SeriesStyle=pe.SeriesStyle(
            series="Forecast",
            LineStyle=pe.LineStyle(width=5),
        ),
    )
    live.wait_painted(receipt)
    input("Press Enter to close this live example")
```

</details>

## 9. Compose multiple charts

For four equal panels use `Display(list(a, b, c, d), columns=2)` in R or `Display([a, b, c, d], columns=2)` in Python. Stable names and nested paths target one leaf. `group` with `display="grid"` partitions a supplied group column.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast")
)
chart
support <- Bars(
  data,
  x = "Month",
  y = "Volume"
)
board <- Display(
  list(main = chart, support = support),
  columns = 3L,
  layout = c("main main support"),
  breakpoints = list("700" = c("main", "support"))
)
board <- Update(
  board,
  view = "support",
  TitleStyle = TitleStyle(text = "Supplied volume")
)
board
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y=["Revenue", "Forecast"],

)
chart
support = pe.Bars(
    data,
    x="Month",
    y="Volume",
)
board = pe.Display(
    {"main": chart, "support": support},
    columns=3,
    layout=["main main support"],
    breakpoints={700: ["main", "support"]},
)
board = pe.Update(
    board,
    view="support",
    TitleStyle=pe.TitleStyle(text="Supplied volume"),
)
board
```

</details>

## 10. Save and export results

Editable R archives use `.rds`. Python retains its portable archive. Interactive HTML is distinct from an editable archive or callback-free `DataOnlyOption()` output.

<details open><summary>R</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = "Revenue"
)
chart
archive <- tempfile(fileext = ".rds")
Save(chart, archive)
reopened <- Open(archive)
reopened <- Update(
  reopened,
  LineStyle = LineStyle(width = 5)
)
export_directory <- tempfile("plotengine-export-")
Export(reopened, export_directory)
print(export_directory)
```

</details>

<details><summary>Python</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

chart = pe.Lines(
    data,
    x="Month",
    y="Revenue",

)
chart
from pathlib import Path
from tempfile import TemporaryDirectory

with TemporaryDirectory() as directory:
    directory = Path(directory)
    pe.Save(chart, directory / "chart.json")
    reopened = pe.Open(directory / "chart.json")
    reopened = pe.Update(
        reopened,
        LineStyle=pe.LineStyle(width=5),
    )
    html = pe.Export(reopened, directory / "html")
    print(html)
```

</details>

## Visual gallery

Inputs are supplied explicitly and printed. Appearance comes from PlotEngine and its existing ECharts engine. Static images do not establish interaction lifecycle acceptance.

### Supplied series

| Python | R |
|---|---|
| ![Python Supplied series](man/figures/plotengine/areas-python.png) | ![R Supplied series](man/figures/plotengine/areas-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
  Observed = c(24.0, 32.0, 29.0, 45.0, 48.0, 58.0, 54.0, 72.0, 68.0, 83.0, 91.0, 104.0),
  Comparison = c(27.0, 29.0, 36.0, 39.0, 47.0, 52.0, 61.0, 64.0, 76.0, 79.0, 94.0, 98.0)
)
print(data)

chart <- Areas(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = "nocturne",
  TitleStyle = TitleStyle(
    text = "Supplied series"
  )
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0, 54.0, 72.0, 68.0, 83.0, 91.0, 104.0],
    'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0, 61.0, 64.0, 76.0, 79.0, 94.0, 98.0]
})
print(data)

chart = pe.Areas(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme='nocturne',
    TitleStyle=pe.TitleStyle(
        text='Supplied series',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
chart
```

</details>

### Compare supplied categories

| Python | R |
|---|---|
| ![Python Compare supplied categories](man/figures/plotengine/bars-python.png) | ![R Compare supplied categories](man/figures/plotengine/bars-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Category = c("North", "East", "West", "South"),
  Value = c(34.0, 58.0, 47.0, 71.0)
)
print(data)

chart <- Bars(
  data,
  x = "Category",
  y = "Value",
  theme = "studio",
  TitleStyle = TitleStyle(
    text = "Compare supplied categories"
  )
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Category': ['North', 'East', 'West', 'South'],
    'Value': [34.0, 58.0, 47.0, 71.0]
})
print(data)

chart = pe.Bars(
    data,
    x='Category',
    y='Value',
    theme='studio',
    TitleStyle=pe.TitleStyle(
        text='Compare supplied categories',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
chart
```

</details>

### Read every supplied cell

| Python | R |
|---|---|
| ![Python Read every supplied cell](man/figures/plotengine/heatmap-python.png) | ![R Read every supplied cell](man/figures/plotengine/heatmap-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  x = c("A", "B", "C", "D", "A", "B", "C", "D", "A", "B", "C", "D"),
  y = c("P1", "P1", "P1", "P1", "P2", "P2", "P2", "P2", "P3", "P3", "P3", "P3"),
  value = c(-0.0, 1.0000000000000002, 4.0, 2.0, 3.0, 7.0, 5.0, 1.0, 6.0, 2.0, 8.0, 4.0)
)
print(data)

chart <- Heatmap(
  data,
  x = "x",
  y = "y",
  value = "value",
  domain = c(-1.0, 9.0),
  theme = "aurora",
  TitleStyle = TitleStyle(
    text = "Read every supplied cell"
  )
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'x': ['A', 'B', 'C', 'D', 'A', 'B', 'C', 'D', 'A', 'B', 'C', 'D'],
    'y': ['P1', 'P1', 'P1', 'P1', 'P2', 'P2', 'P2', 'P2', 'P3', 'P3', 'P3', 'P3'],
    'value': [-0.0, 1.0000000000000002, 4.0, 2.0, 3.0, 7.0, 5.0, 1.0, 6.0, 2.0, 8.0, 4.0]
})
print(data)

chart = pe.Heatmap(
    data,
    x='x',
    y='y',
    value='value',
    domain=[-1.0, 9.0],
    theme='aurora',
    TitleStyle=pe.TitleStyle(
        text='Read every supplied cell',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
chart
```

</details>

### Supplied bounds

| Python | R |
|---|---|
| ![Python Supplied bounds](man/figures/plotengine/forest-python.png) | ![R Supplied bounds](man/figures/plotengine/forest-r.png) |

The same supplied-row inspector remains visible at390px, below the plot.

| Python at390px | R at390px |
|---|---|
| ![Python mobile supplied rows](man/figures/plotengine/forest-mobile-python.png) | ![R mobile supplied rows](man/figures/plotengine/forest-mobile-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Term = c("Input A", "Input B", "Input C", "Input D"),
  Estimate = c(1.2, 0.75, 1.6, 0.95),
  Lower = c(0.8, 0.4, 1.1, 0.65),
  Upper = c(1.7, 1.2, 2.0, 1.3)
)
print(data)

chart <- Forest(
  data,
  label = "Term",
  estimate = "Estimate",
  lower = "Lower",
  upper = "Upper",
  reference = 1.0,
  theme = "editorial",
  TitleStyle = TitleStyle(
    text = "Supplied bounds"
  )
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Term': ['Input A', 'Input B', 'Input C', 'Input D'],
    'Estimate': [1.2, 0.75, 1.6, 0.95],
    'Lower': [0.8, 0.4, 1.1, 0.65],
    'Upper': [1.7, 1.2, 2.0, 1.3]
})
print(data)

chart = pe.Forest(
    data,
    label='Term',
    estimate='Estimate',
    lower='Lower',
    upper='Upper',
    reference=1.0,
    theme='editorial',
    TitleStyle=pe.TitleStyle(
        text='Supplied bounds',
        subtext='Illustrative supplied bounds; no confidence or coverage claim',
    ),
)
chart
```

</details>

### Supplied compositions

| Python | R |
|---|---|
| ![Python Supplied compositions](man/figures/plotengine/ternary-python.png) | ![R Supplied compositions](man/figures/plotengine/ternary-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  id = c("a", "b", "c", "d", "e"),
  a = c(0.2, 0.4, 0.6, 0.15, 0.25),
  b = c(0.3, 0.2, 0.1, 0.6, 0.5),
  c = c(0.5, 0.4, 0.3, 0.25, 0.25)
)
print(data)

chart <- Ternary(
  data,
  a = "a",
  b = "b",
  c = "c",
  id = "id",
  labels = c("Alpha", "Beta", "Gamma"),
  theme = "copper",
  TitleStyle = TitleStyle(
    text = "Supplied compositions"
  )
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'id': ['a', 'b', 'c', 'd', 'e'],
    'a': [0.2, 0.4, 0.6, 0.15, 0.25],
    'b': [0.3, 0.2, 0.1, 0.6, 0.5],
    'c': [0.5, 0.4, 0.3, 0.25, 0.25]
})
print(data)

chart = pe.Ternary(
    data,
    a='a',
    b='b',
    c='c',
    id='id',
    labels=['Alpha', 'Beta', 'Gamma'],
    theme='copper',
    TitleStyle=pe.TitleStyle(
        text='Supplied compositions',
        subtext='Supplied components; geometry is not stretched to fill the panel',
    ),
)
chart
```

</details>

### Explore a supplied surface

| Python | R |
|---|---|
| ![Python Explore a supplied surface](man/figures/plotengine/surface3d-python.png) | ![R Explore a supplied surface](man/figures/plotengine/surface3d-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  x = c(0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0),
  y = c(0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0),
  z = c(-0.0, 1.0000000000000002, 2.0, 1.0, 1.0, 3.0, 4.0, 2.0, 2.0, 4.0, 6.0, 3.0, 1.0, 2.0, 3.0, 2.0)
)
print(data)

chart <- Surface3D(
  data,
  x = "x",
  y = "y",
  z = "z",
  shading = "realistic",
  theme = "nocturne",
  TitleStyle = TitleStyle(
    text = "Explore a supplied surface"
  ),
  Grid3DStyle = Grid3DStyle(
    viewControl = ViewControlStyle(
      alpha = 30,
      beta = 35,
      distance = 180,
      autoRotate = FALSE
    )
  ),
  RealisticMaterialStyle = RealisticMaterialStyle(
    roughness = 0.45,
    metalness = 0.15
  )
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'x': [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    'y': [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    'z': [-0.0, 1.0000000000000002, 2.0, 1.0, 1.0, 3.0, 4.0, 2.0, 2.0, 4.0, 6.0, 3.0, 1.0, 2.0, 3.0, 2.0]
})
print(data)

chart = pe.Surface3D(
    data,
    x='x',
    y='y',
    z='z',
    shading='realistic',
    theme='nocturne',
    TitleStyle=pe.TitleStyle(
        text='Explore a supplied surface',
        subtext='Sixteen supplied grid values; no fitted model or estimator',
    ),
    Grid3DStyle=pe.Grid3DStyle(
        viewControl=pe.ViewControlStyle(
            alpha=30,
            beta=35,
            distance=180,
            autoRotate=False,
        ),
    ),
    RealisticMaterialStyle=pe.RealisticMaterialStyle(
        roughness=0.45,
        metalness=0.15,
    ),
)
chart
```

</details>

### Asymmetric, responsive composition

| Python | R |
|---|---|
| ![Python Asymmetric, responsive composition](man/figures/plotengine/composition-python.png) | ![R Asymmetric, responsive composition](man/figures/plotengine/composition-r.png) |

<details><summary>R — self-contained program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
  Observed = c(24.0, 32.0, 29.0, 45.0, 48.0, 58.0, 54.0, 72.0, 68.0, 83.0, 91.0, 104.0),
  Comparison = c(27.0, 29.0, 36.0, 39.0, 47.0, 52.0, 61.0, 64.0, 76.0, 79.0, 94.0, 98.0)
)
print(data)

chart <- Areas(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = "nocturne",
  TitleStyle = TitleStyle(
    text = "Supplied series"
  )
)
support <- Bars(
  data,
  x = "Month",
  y = "Observed"
)
chart <- Display(
  list(main = chart, support = support),
  layout = "main main support",
  breakpoints = list("700" = c("main", "support")),
  row_height = 340
)
chart
```

</details>

<details><summary>Python — self-contained program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame({
    'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0, 54.0, 72.0, 68.0, 83.0, 91.0, 104.0],
    'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0, 61.0, 64.0, 76.0, 79.0, 94.0, 98.0]
})
print(data)

chart = pe.Areas(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme='nocturne',
    TitleStyle=pe.TitleStyle(
        text='Supplied series',
        subtext='Illustrative supplied observations; no analytical result asserted',
    ),
)
support = pe.Bars(
    data,
    x="Month",
    y="Observed",
)
chart = pe.Display(
    {"main": chart, "support": support},
    layout=["main main support"],
    breakpoints={700: ["main", "support"]},
    row_height=340,
)
chart
```

</details>

## Themes, scientific worlds and native coverage

Nocturne is the first-call default. Thirty-two maintained themes remain available. [Theme examples](THEMES.md) teach typed inheritance and reuse. `Theme()` derives an immutable portable value using the same Style vocabulary; explicit chart configuration has higher priority.

`World(data, views, time=..., keys=...)` binds supplied states to retained views. `Play`, `Pause`, `Step`, `Rewind`, `Seek` and `Snapshot` reuse the player and archive lifecycle. A parameter or traversal coordinate is not automatically calendar time. Capture means the last observed acknowledged position, not an atomic camera/zoom/browser snapshot.

The existing statistical, scientific, relationship, geographic and 3D engines remain the implementation basis. [API reference](API.md) and installed help describe the new explicit constructors and native declarations. The single authority is `inst/schema/echarts-option-6.1.0.json`; [coverage inventory](inst/config/plotengine-coverage-1.0.0.json) records implementation, mapping, help and test status. Generated signatures alone do not establish native runtime coverage. Remaining GL semantic coverage and full-product qualification are not marked complete.

## Reproduce these examples

Run `python tools/build_plotengine_readme.py`. The ten bilingual workflows and fourteen visual programs are in `inst/examples/plotengine`; `MANIFEST.json` distinguishes interactive applications. The fixed ten workflows teach the API; visual programs exercise representative families.
