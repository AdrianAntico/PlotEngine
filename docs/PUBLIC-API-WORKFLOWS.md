# PlotEngine public API workflows


[Visual atlas](../README.md) ? [Families](../GALLERY.md) ? [Themes](../THEMES.md)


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
  axis = axis(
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
    axis=pe.axis(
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
  title = title(
    text = "Supplied observations",
    fontSize = 22
  ),
  lineStyle = lineStyle(
    width = 3,
    type = "solid",
    shadowBlur = 6
  ),
  legend = legend(
    orient = "horizontal",
    itemGap = 28
  ),
  tooltip = tooltip(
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
    title=pe.title(
        text="Supplied observations",
        fontSize=22,
    ),
    lineStyle=pe.lineStyle(
        width=3,
        type="solid",
        shadowBlur=6,
    ),
    legend=pe.legend(
        orient="horizontal",
        itemGap=28,
    ),
    tooltip=pe.tooltip(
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
  lineStyle = lineStyle(width = 3),
  series = series(target= "Forecast",
    lineStyle = lineStyle(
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
    lineStyle=pe.lineStyle(width=3),
    series=pe.series(target="Forecast",
        lineStyle=pe.lineStyle(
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
      itemStyle = itemStyle(opacity = 0.65)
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
            itemStyle=pe.itemStyle(opacity=0.65),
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
print(names(formals(lineStyle)))
print(names(formals(axis)))
print(names(formals(series)))
# Interactive help: ?legend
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
print(inspect.signature(pe.lineStyle))
print(inspect.signature(pe.axis))
print(inspect.signature(pe.series))
# Interactive help: help(pe.legend)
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
      series = series(target= "Forecast",
        lineStyle = lineStyle(width = 5)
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
        series=pe.series(target="Forecast",
            lineStyle=pe.lineStyle(width=5),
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
  title = title(text = "Supplied volume")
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
    title=pe.title(text="Supplied volume"),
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
  lineStyle = lineStyle(width = 5)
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
        lineStyle=pe.lineStyle(width=5),
    )
    html = pe.Export(reopened, directory / "html")
    print(html)
```

</details>
