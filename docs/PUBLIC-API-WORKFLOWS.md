# PlotEngine public API workflows

[Visual atlas](../README.md) / [Families](../GALLERY.md) / [Themes](../THEMES.md)

## 1. Create an ordinary chart

Constructors create new charts from supplied observations. No update session is needed.

<details>
<summary>R / data.table - complete independent program</summary>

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

[Executable source](../inst/examples/plotengine/01.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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

[Executable source](../inst/examples/plotengine/01.py)

</details>

## 2. Plot multiple Y columns

Each supplied Y column becomes an independently identifiable series.

<details>
<summary>R / data.table - complete independent program</summary>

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

[Executable source](../inst/examples/plotengine/02.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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

[Executable source](../inst/examples/plotengine/02.py)

</details>

## 3. Assign series to different axes

Native axis indexes are zero-based in both languages. Supplied frame positions remain one-based.

<details>
<summary>R / data.table - complete independent program</summary>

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
  AxisParams = AxisParams(
    axis = "y",
    index = 1L,
    name = "Volume",
  )
)
chart
```

[Executable source](../inst/examples/plotengine/03.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
    AxisParams=pe.AxisParams(
        axis='y',
        index=1,
        name="Volume",
    ),
)
chart
```

[Executable source](../inst/examples/plotengine/03.py)

</details>

## 4. Style all applicable series

Canonical ECharts names remain exact. Only genuine Python keywords receive a trailing underscore: `global_` maps to native `global`. Omission inherits; `NULL`/`None` explicitly clears.

<details>
<summary>R / data.table - complete independent program</summary>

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
  TitleParams = TitleParams(text = "Supplied observations", TextStyleParams = TextStyleParams(fontSize = 22)),
  LineStyleParams = LineStyleParams(
    width = 3,
    type = "solid",
    shadowBlur = 6
  ),
  LegendParams = LegendParams(
    orient = "horizontal",
    itemGap = 28
  ),
  TooltipParams = TooltipParams(
    trigger = "axis",
    confine = TRUE
  )
)
chart
```

[Executable source](../inst/examples/plotengine/04.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
    TitleParams=pe.TitleParams(text='Supplied observations', TextStyleParams=pe.TextStyleParams(fontSize=22)),
    LineStyleParams=pe.LineStyleParams(
        width=3,
        type="solid",
        shadowBlur=6,
    ),
    LegendParams=pe.LegendParams(
        orient="horizontal",
        itemGap=28,
    ),
    TooltipParams=pe.TooltipParams(
        trigger="axis",
        confine=True,
    ),
)
chart
```

[Executable source](../inst/examples/plotengine/04.py)

</details>

## 5. Style one specific series

Use an exact authored id or unambiguous literal series name. Invalid targets refuse before live admission.

<details>
<summary>R / data.table - complete independent program</summary>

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
  LineStyleParams = LineStyleParams(width = 3),
  SeriesParams = SeriesParams(target= "Forecast",
    LineStyleParams = LineStyleParams(
      width = 5,
      type = "dashed"
    )
  )
)
chart
```

[Executable source](../inst/examples/plotengine/05.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
    LineStyleParams=pe.LineStyleParams(width=3),
    SeriesParams=pe.SeriesParams(target="Forecast",
        LineStyleParams=pe.LineStyleParams(
            width=5,
            type="dashed",
        ),
    ),
)
chart
```

[Executable source](../inst/examples/plotengine/05.py)

</details>

## 6. Add layers of different types

Typed layers retain explicit supplied columns, native axes and authored identities. They do not estimate new values.

<details>
<summary>R / data.table - complete independent program</summary>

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
      ItemStyleParams = ItemStyleParams(opacity = 0.65)
    )
  )
)
chart
```

[Executable source](../inst/examples/plotengine/06.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
            ItemStyleParams=pe.ItemStyleParams(opacity=0.65),
        ),
    ],
)
chart
```

[Executable source](../inst/examples/plotengine/06.py)

</details>

## 7. Inspect available Params arguments

Both levels expose actual callable signatures. Nested constructors provide their own named parameters, type hints and native-value documentation.

<details>
<summary>R / data.table - complete independent program</summary>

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
print(names(formals(LineStyleParams)))
print(names(formals(AxisParams)))
print(names(formals(SeriesParams)))
# Interactive help: ?LegendParams
```

[Executable source](../inst/examples/plotengine/07.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
print(inspect.signature(pe.LineStyleParams))
print(inspect.signature(pe.AxisParams))
print(inspect.signature(pe.SeriesParams))
# Interactive help: help(pe.LegendParams)
```

[Executable source](../inst/examples/plotengine/07.py)

</details>

## 8. Change configuration in an application with Update

R sends are asynchronous: `State()` reports the actual browser acknowledgement. Python can wait for native paint. Style updates send presentation changes, not replacement observations. The same `Update()` edits a retained chart before saving.

<details>
<summary>R / data.table - complete independent program</summary>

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
      SeriesParams = SeriesParams(target= "Forecast",
        LineStyleParams = LineStyleParams(width = 5)
      )
    )
  })
  output$status <- renderPrint(State(live))
}
shinyApp(ui, server)
```

[Executable source](../inst/examples/plotengine/08.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
        SeriesParams=pe.SeriesParams(target="Forecast",
            LineStyleParams=pe.LineStyleParams(width=5),
        ),
    )
    live.wait_painted(receipt)
    input("Press Enter to close this live example")
```

[Executable source](../inst/examples/plotengine/08.py)

</details>

## 9. Compose multiple charts

For four equal panels use `Display(list(a, b, c, d), columns=2)` in R or `Display([a, b, c, d], columns=2)` in Python. Stable names and nested paths target one leaf. `group` with `DisplayParams=DisplayParams(type="grid")` partitions a supplied group column.

<details>
<summary>R / data.table - complete independent program</summary>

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
  list(
    main = chart,
    support = support
  ),
  columns = 3L,
  layout = c("main main support"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      700L,
      c("main", "support")
    )
  )
)

board <- Update(
  board,
  view = "support",
  TitleParams = TitleParams(
    text = "Supplied volume"
  )
)

board
```

[Executable source](../inst/examples/plotengine/09.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

```python
import plotengine as pe

import polars as pl

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar'],
        'Revenue': [100.0, 125.0, 140.0],
        'Forecast': [110.0, 130.0, 150.0],
        'Volume': [10.0, 12.0, 14.0],
    },
)

print(data)

chart = pe.Lines(
    data,
    x='Month',
    y=['Revenue', 'Forecast'],
)

chart

support = pe.Bars(
    data,
    x='Month',
    y='Volume',
)

board = pe.Display(
    {'main': chart, 'support': support},
    columns=3,
    layout=['main main support'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            700,
            ['main', 'support'],
        ),
    ),
)

board = pe.Update(
    board,
    view='support',
    TitleParams=pe.TitleParams(
        text='Supplied volume',
    ),
)

board
```

[Executable source](../inst/examples/plotengine/09.py)

</details>

## 10. Save and export results

Editable R archives use `.rds`. Python retains its portable archive. Interactive HTML is distinct from an editable archive or callback-free `DataOnlyOption()` output.

<details>
<summary>R / data.table - complete independent program</summary>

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
  LineStyleParams = LineStyleParams(width = 5)
)
export_directory <- tempfile("plotengine-export-")
Export(reopened, export_directory)
print(export_directory)
```

[Executable source](../inst/examples/plotengine/10.R)

</details>

<details>
<summary>Python / Polars - complete independent program</summary>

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
        LineStyleParams=pe.LineStyleParams(width=5),
    )
    html = pe.Export(reopened, directory / "html")
    print(html)
```

[Executable source](../inst/examples/plotengine/10.py)

</details>
