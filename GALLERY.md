# PlotEngine visual atlas

Every chart below is an actual installed-package render. Inputs are explicitly illustrative. No estimate, forecast, aggregation or scientific confidence is inferred.

[Opening gallery](README.md) / [Themes](THEMES.md) / [API workflows](docs/PUBLIC-API-WORKFLOWS.md)

<a id="areas"></a>

## Areas

An area is a line with a fill. The y values stay the values you supplied.

[Constructor & defaults](#areas-constructor) / [Inspect & customize](#areas-customize) / [R source](inst/examples/plotengine/atlas/areas.R) / [Python source](inst/examples/plotengine/atlas/areas.py)

<a id="areas-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/areas-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/areas-minimal-python.png" alt="Areas, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/areas-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/areas-minimal-r.png" alt="Areas, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="areas-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/areas-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/areas-customized-python.png" alt="Areas, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/areas-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/areas-customized-r.png" alt="Areas, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = pe.Areas(
    data=sales,
    x='month',
    y='amount',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Areas))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Counter takings',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
sales <- data.table(
  month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"),
  amount=c(42,39,48,55,61,68,74,71,63,58,52,70),
  plan=c(44,44,50,54,60,66,70,70,64,58,54,66)
)
print(sales)
chart <- Areas(
  data = sales,
  x = "month",
  y = "amount",
  theme = "nocturne"
)

print(formals(Areas))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Counter takings",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="bar3d"></a>

## Bar3D

Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned.

[Constructor & defaults](#bar3d-constructor) / [Inspect & customize](#bar3d-customize) / [R source](inst/examples/plotengine/atlas/bar3d.R) / [Python source](inst/examples/plotengine/atlas/bar3d.py)

<a id="bar3d-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/bar3d-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/bar3d-minimal-python.png" alt="Bar3D, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/bar3d-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/bar3d-minimal-r.png" alt="Bar3D, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="bar3d-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/bar3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/bar3d-customized-python.png" alt="Bar3D, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/bar3d-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/bar3d-customized-r.png" alt="Bar3D, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
bars3d = pl.DataFrame({"x": [0.0, 1.0, 2.0, 0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0, 1.0, 1.0, 1.0], "z": [2.0, 5.0, 3.0, 4.0, 1.0, 6.0], "name": ["a", "b", "c", "d", "e", "f"]})
print(bars3d)
chart = pe.Bar3D(
    data=bars3d,
    x='x',
    y='y',
    z='z',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Bar3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Heights',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    grid3D=pe.grid3D(
        viewControl=pe.viewControl(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
bars3d <- data.table(x=c(0,1,2,0,1,2), y=c(0,0,0,1,1,1), z=c(2,5,3,4,1,6), name=c("a","b","c","d","e","f"))
print(bars3d)
chart <- Bar3D(
  data = bars3d,
  x = "x",
  y = "y",
  z = "z",
  theme = "studio"
)

print(formals(Bar3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Heights",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  grid3D = grid3D(
    viewControl = viewControl(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
```

</details>

<a id="bars"></a>

## Bars

Bars keep the supplied category order. Nothing is ranked unless you order the rows.

[Constructor & defaults](#bars-constructor) / [Inspect & customize](#bars-customize) / [R source](inst/examples/plotengine/atlas/bars.R) / [Python source](inst/examples/plotengine/atlas/bars.py)

<a id="bars-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/bars-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/bars-minimal-python.png" alt="Bars, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/bars-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/bars-minimal-r.png" alt="Bars, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="bars-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/bars-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/bars-customized-python.png" alt="Bars, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/bars-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/bars-customized-r.png" alt="Bars, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = pe.Bars(
    data=sales,
    x='month',
    y='amount',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.Bars))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Counter takings',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
sales <- data.table(
  month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"),
  amount=c(42,39,48,55,61,68,74,71,63,58,52,70),
  plan=c(44,44,50,54,60,66,70,70,64,58,54,66)
)
print(sales)
chart <- Bars(
  data = sales,
  x = "month",
  y = "amount",
  theme = "editorial"
)

print(formals(Bars))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Counter takings",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="boxes"></a>

## Boxes

Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers.

[Constructor & defaults](#boxes-constructor) / [Inspect & customize](#boxes-customize) / [R source](inst/examples/plotengine/atlas/boxes.R) / [Python source](inst/examples/plotengine/atlas/boxes.py)

<a id="boxes-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/boxes-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/boxes-minimal-python.png" alt="Boxes, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/boxes-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/boxes-minimal-r.png" alt="Boxes, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="boxes-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/boxes-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/boxes-customized-python.png" alt="Boxes, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/boxes-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/boxes-customized-r.png" alt="Boxes, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
boxes = pl.DataFrame({
    "label": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
    "lower": [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
    "q1": [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
    "median": [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
    "q3": [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
    "upper": [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
})
print(boxes)
chart = pe.Boxes(
    data=boxes,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Boxes))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Summaries',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
boxes <- data.table(
  label=c("Espresso","Tea","Pastry","Lunch","Retail","Other"),
  lower=c(2,2,3,8,4,1),
  q1=c(3.5,3,4,11,9,2),
  median=c(4.5,3.5,5.5,13,14,3),
  q3=c(6,4.5,7,16,21,5),
  upper=c(9,7,11,22,36,8)
)
print(boxes)
chart <- Boxes(
  data = boxes,
  label = "label",
  lower = "lower",
  q1 = "q1",
  median = "median",
  q3 = "q3",
  upper = "upper",
  theme = "aurora"
)

print(formals(Boxes))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Summaries",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="calendar"></a>

## Calendar

Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day.

[Constructor & defaults](#calendar-constructor) / [Inspect & customize](#calendar-customize) / [R source](inst/examples/plotengine/atlas/calendar.R) / [Python source](inst/examples/plotengine/atlas/calendar.py)

<a id="calendar-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/calendar-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/calendar-minimal-python.png" alt="Calendar, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/calendar-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/calendar-minimal-r.png" alt="Calendar, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="calendar-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/calendar-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/calendar-customized-python.png" alt="Calendar, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/calendar-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/calendar-customized-r.png" alt="Calendar, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
print(calendar_days)
chart = pe.Calendar(
    data=calendar_days,
    date='day',
    value='n',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Calendar))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='January',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
calendar_days <- data.table(
  day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"),
  n=c(12,18,9,22,15,11)
)
print(calendar_days)
chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  theme = "copper"
)

print(formals(Calendar))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "January",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="candles"></a>

## Candles

Each category has one open, close, low, and high. The chart does not repair an incomplete session.

[Constructor & defaults](#candles-constructor) / [Inspect & customize](#candles-customize) / [R source](inst/examples/plotengine/atlas/candles.R) / [Python source](inst/examples/plotengine/atlas/candles.py)

<a id="candles-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/candles-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/candles-minimal-python.png" alt="Candles, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/candles-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/candles-minimal-r.png" alt="Candles, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="candles-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/candles-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/candles-customized-python.png" alt="Candles, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/candles-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/candles-customized-r.png" alt="Candles, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
candles = pl.DataFrame({
    "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12"],
    "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0],
    "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4],
    "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0],
    "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6],
})
print(candles)
chart = pe.Candles(
    data=candles,
    x='day',
    theme='ink',
)

import inspect
print(inspect.signature(pe.Candles))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Sessions',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
candles <- data.table(
  day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12"),
  open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15),
  close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4),
  low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14),
  high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6)
)
print(candles)
chart <- Candles(
  data = candles,
  x = "day",
  theme = "ink"
)

print(formals(Candles))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Sessions",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="chord"></a>

## Chord

Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total.

[Constructor & defaults](#chord-constructor) / [Inspect & customize](#chord-customize) / [R source](inst/examples/plotengine/atlas/chord.R) / [Python source](inst/examples/plotengine/atlas/chord.py)

<a id="chord-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/chord-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/chord-minimal-python.png" alt="Chord, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/chord-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/chord-minimal-r.png" alt="Chord, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="chord-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/chord-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/chord-customized-python.png" alt="Chord, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/chord-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/chord-customized-r.png" alt="Chord, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = pe.Chord(
    data=nodes,
    relationships=links,
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Chord))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Route mass',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
nodes <- data.table(
  id=c("dock","storage","roaster","kitchen","bar","counter","retail"),
  label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail")
)
links <- data.table(
  source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
  target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
  value=c(12,8,6,3,7,5,9)
)
print(nodes)
print(links)
chart <- Chord(
  data = nodes,
  relationships = links,
  theme = "nocturne"
)

print(formals(Chord))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Route mass",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="diagnostics"></a>

## Diagnostics

Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model.

[Constructor & defaults](#diagnostics-constructor) / [Inspect & customize](#diagnostics-customize) / [R source](inst/examples/plotengine/atlas/diagnostics.R) / [Python source](inst/examples/plotengine/atlas/diagnostics.py)

<a id="diagnostics-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/diagnostics-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/diagnostics-minimal-python.png" alt="Diagnostics, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/diagnostics-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/diagnostics-minimal-r.png" alt="Diagnostics, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="diagnostics-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/diagnostics-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/diagnostics-customized-python.png" alt="Diagnostics, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/diagnostics-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/diagnostics-customized-r.png" alt="Diagnostics, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
diag = pl.DataFrame({
    "fitted": [8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0, 54.0, 58.0, 63.0, 68.0, 72.0, 78.0],
    "residual": [1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3, -2.5, 1.5, -0.7, 2.0, -1.6],
})
print(diag)
chart = pe.Diagnostics(
    data=diag,
    x='fitted',
    y='residual',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Diagnostics))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Residuals',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
diag <- data.table(
  fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78),
  residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6)
)
print(diag)
chart <- Diagnostics(
  data = diag,
  x = "fitted",
  y = "residual",
  theme = "studio"
)

print(formals(Diagnostics))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Residuals",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="distribution"></a>

## Distribution

A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. display="grid" builds one chart per series.

[Constructor & defaults](#distribution-constructor) / [Inspect & customize](#distribution-customize) / [R source](inst/examples/plotengine/atlas/distribution.R) / [Python source](inst/examples/plotengine/atlas/distribution.py)

<a id="distribution-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/distribution-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/distribution-minimal-python.png" alt="Distribution, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/distribution-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/distribution-minimal-r.png" alt="Distribution, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="distribution-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/distribution-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/distribution-customized-python.png" alt="Distribution, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/distribution-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/distribution-customized-r.png" alt="Distribution, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
dens = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0], "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04]})
print(dens)
chart = pe.Distribution(
    data=dens,
    x='x',
    y='y',
    kind='density',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.Distribution))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Curve',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
dens <- data.table(
  x=c(0,1,2,3,4,5,6,7,8,9,10,11,12),
  y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04)
)
print(dens)
chart <- Distribution(
  data = dens,
  x = "x",
  y = "y",
  kind = "density",
  theme = "editorial"
)

print(formals(Distribution))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Curve",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="forest"></a>

## Forest

Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated.

[Constructor & defaults](#forest-constructor) / [Inspect & customize](#forest-customize) / [R source](inst/examples/plotengine/atlas/forest.R) / [Python source](inst/examples/plotengine/atlas/forest.py)

<a id="forest-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/forest-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/forest-minimal-python.png" alt="Forest, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/forest-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/forest-minimal-r.png" alt="Forest, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="forest-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/forest-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/forest-customized-python.png" alt="Forest, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/forest-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/forest-customized-r.png" alt="Forest, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
forest = pl.DataFrame({
    "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022", "Ford 2023"],
    "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
    "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
    "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
})
print(forest)
chart = pe.Forest(
    data=forest,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Forest))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Supplied effects',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    axis=pe.axis(
        axis='x',
        index=0,
        min=-1,
        max=2.5,
        scale=True,
    ),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
forest <- data.table(
  label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Ellis 2022","Ford 2023"),
  estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5),
  lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1),
  upper=c(2.2,1.5,1.0,0.5,1.8,1.1)
)
print(forest)
chart <- Forest(
  data = forest,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  theme = "aurora"
)

print(formals(Forest))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Supplied effects",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  axis = axis(
    axis = 'x',
    index = 0,
    min = -1,
    max = 2.5,
    scale = TRUE
  )
)
```

</details>

<a id="funnel"></a>

## Funnel

Stage names are unique inside one funnel and the order stays as supplied unless you set sort. group and display build one funnel per group when the stages in that group are unique. Two separate stage lists still compose with Display.

[Constructor & defaults](#funnel-constructor) / [Inspect & customize](#funnel-customize) / [R source](inst/examples/plotengine/atlas/funnel.R) / [Python source](inst/examples/plotengine/atlas/funnel.py)

<a id="funnel-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/funnel-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/funnel-minimal-python.png" alt="Funnel, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/funnel-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/funnel-minimal-r.png" alt="Funnel, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="funnel-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/funnel-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/funnel-customized-python.png" alt="Funnel, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/funnel-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/funnel-customized-r.png" alt="Funnel, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
print(funnel_a)
chart = pe.Funnel(
    data=funnel_a,
    label='stage',
    value='n',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Funnel))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Visits to commits',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    top=118,
    bottom=28,
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
funnel_a <- data.table(
  stage=c("Visit","Inquire","Propose","Revise","Commit"),
  n=c(120,74,41,28,16)
)
print(funnel_a)
chart <- Funnel(
  data = funnel_a,
  label = "stage",
  value = "n",
  theme = "copper"
)

print(formals(Funnel))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Visits to commits",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  top = 118,
  bottom = 28
)
```

</details>

<a id="gauge"></a>

## Gauge

One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent.

[Constructor & defaults](#gauge-constructor) / [Inspect & customize](#gauge-customize) / [R source](inst/examples/plotengine/atlas/gauge.R) / [Python source](inst/examples/plotengine/atlas/gauge.py)

<a id="gauge-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/gauge-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/gauge-minimal-python.png" alt="Gauge, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/gauge-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/gauge-minimal-r.png" alt="Gauge, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="gauge-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/gauge-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/gauge-customized-python.png" alt="Gauge, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/gauge-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/gauge-customized-r.png" alt="Gauge, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
gauge = pl.DataFrame({"name": ["Roaster"], "reading": [72.0]})
print(gauge)
chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    theme='ink',
)

import inspect
print(inspect.signature(pe.Gauge))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Roaster',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
gauge <- data.table(
  name="Roaster",
  reading=72
)
print(gauge)
chart <- Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  theme = "ink"
)

print(formals(Gauge))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Roaster",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="heatmap"></a>

## Heatmap

Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers.

[Constructor & defaults](#heatmap-constructor) / [Inspect & customize](#heatmap-customize) / [R source](inst/examples/plotengine/atlas/heatmap.R) / [Python source](inst/examples/plotengine/atlas/heatmap.py)

<a id="heatmap-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/heatmap-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/heatmap-minimal-python.png" alt="Heatmap, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/heatmap-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/heatmap-minimal-r.png" alt="Heatmap, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="heatmap-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/heatmap-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/heatmap-customized-python.png" alt="Heatmap, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/heatmap-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/heatmap-customized-r.png" alt="Heatmap, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
heat = pl.DataFrame({
    "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
    "y": ["Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close", "Close", "Close"],
    "value": [22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0, 46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0, 36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0],
})
print(heat)
chart = pe.Heatmap(
    data=heat,
    x='x',
    y='y',
    value='value',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Heatmap))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Grid',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
heat <- data.table(
  x=c("Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun"),
  y=c("Open","Open","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Midday","Midday","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Close","Close","Close","Close","Close","Close","Close"),
  value=c(22,24,26,25,28,18,12,41,44,48,46,52,49,33,36,38,40,42,55,58,36,18,19,21,23,34,40,22)
)
print(heat)
chart <- Heatmap(
  data = heat,
  x = "x",
  y = "y",
  value = "value",
  theme = "nocturne"
)

print(formals(Heatmap))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Grid",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="histogram"></a>

## Histogram

Bins are the lower, upper, and count you supply. The chart does not bin raw observations.

[Constructor & defaults](#histogram-constructor) / [Inspect & customize](#histogram-customize) / [R source](inst/examples/plotengine/atlas/histogram.R) / [Python source](inst/examples/plotengine/atlas/histogram.py)

<a id="histogram-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/histogram-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/histogram-minimal-python.png" alt="Histogram, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/histogram-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/histogram-minimal-r.png" alt="Histogram, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="histogram-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/histogram-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/histogram-customized-python.png" alt="Histogram, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/histogram-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/histogram-customized-r.png" alt="Histogram, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
hist = pl.DataFrame({"lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0], "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], "count": [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0]})
print(hist)
chart = pe.Histogram(
    data=hist,
    lower='lower',
    upper='upper',
    count='count',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Histogram))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Counts',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
hist <- data.table(
  lower=c(0,10,20,30,40,50,60,70),
  upper=c(10,20,30,40,50,60,70,80),
  count=c(6,14,28,36,31,18,9,4)
)
print(hist)
chart <- Histogram(
  data = hist,
  lower = "lower",
  upper = "upper",
  count = "count",
  theme = "studio"
)

print(formals(Histogram))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Counts",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="lines"></a>

## Lines

A line keeps every supplied point. A missing y stays missing.

[Constructor & defaults](#lines-constructor) / [Inspect & customize](#lines-customize) / [R source](inst/examples/plotengine/atlas/lines.R) / [Python source](inst/examples/plotengine/atlas/lines.py)

<a id="lines-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/lines-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/lines-minimal-python.png" alt="Lines, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/lines-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/lines-minimal-r.png" alt="Lines, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="lines-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/lines-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/lines-customized-python.png" alt="Lines, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/lines-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/lines-customized-r.png" alt="Lines, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
    "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
})
print(sales)
chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.Lines))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Counter takings',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
sales <- data.table(
  month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"),
  amount=c(42,39,48,55,61,68,74,71,63,58,52,70),
  plan=c(44,44,50,54,60,66,70,70,64,58,54,66)
)
print(sales)
chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  theme = "editorial"
)

print(formals(Lines))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Counter takings",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="network"></a>

## Network

Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.

[Constructor & defaults](#network-constructor) / [Inspect & customize](#network-customize) / [R source](inst/examples/plotengine/atlas/network.R) / [Python source](inst/examples/plotengine/atlas/network.py)

<a id="network-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/network-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/network-minimal-python.png" alt="Network, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/network-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/network-minimal-r.png" alt="Network, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="network-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/network-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/network-customized-python.png" alt="Network, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/network-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/network-customized-r.png" alt="Network, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = pe.Network(
    data=nodes,
    relationships=links,
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Network))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Cafe routes',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
nodes <- data.table(
  id=c("dock","storage","roaster","kitchen","bar","counter","retail"),
  label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail")
)
links <- data.table(
  source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
  target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
  value=c(12,8,6,3,7,5,9)
)
print(nodes)
print(links)
chart <- Network(
  data = nodes,
  relationships = links,
  theme = "aurora"
)

print(formals(Network))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Cafe routes",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="parallel"></a>

## Parallel

Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page.

[Constructor & defaults](#parallel-constructor) / [Inspect & customize](#parallel-customize) / [R source](inst/examples/plotengine/atlas/parallel.R) / [Python source](inst/examples/plotengine/atlas/parallel.py)

<a id="parallel-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/parallel-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/parallel-minimal-python.png" alt="Parallel, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/parallel-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/parallel-minimal-r.png" alt="Parallel, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="parallel-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/parallel-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/parallel-customized-python.png" alt="Parallel, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/parallel-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/parallel-customized-r.png" alt="Parallel, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
par = pl.DataFrame({
    "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
    "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
    "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
    "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
    "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
})
print(par)
chart = pe.Parallel(
    data=par,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Parallel))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Service measures',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
par <- data.table(
  id=c("r1","r2","r3","r4","r5","r6","r7","r8"),
  ticket=c(12,28,18,36,22,40,16,30),
  wait=c(48,22,36,18,44,26,40,20),
  remake=c(8,16,24,14,30,12,22,28),
  score=c(30,42,18,36,14,38,26,16)
)
print(par)
chart <- Parallel(
  data = par,
  variables = c("ticket", "wait", "remake", "score"),
  id = "id",
  theme = "copper"
)

print(formals(Parallel))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Service measures",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="path3d"></a>

## Path3D

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

[Constructor & defaults](#path3d-constructor) / [Inspect & customize](#path3d-customize) / [R source](inst/examples/plotengine/atlas/path3d.R) / [Python source](inst/examples/plotengine/atlas/path3d.py)

<a id="path3d-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/path3d-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/path3d-minimal-python.png" alt="Path3D, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/path3d-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/path3d-minimal-r.png" alt="Path3D, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="path3d-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/path3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/path3d-customized-python.png" alt="Path3D, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/path3d-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/path3d-customized-r.png" alt="Path3D, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
path_course = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0], "y": [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0], "z": [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5], "path": ["east", "east", "east", "east", "west", "west", "west"], "step": [3, 1, 2, 4, 2, 1, 3]})
print(path_course)
chart = pe.Path3D(
    data=path_course,
    x='x',
    y='y',
    z='z',
    path='path',
    order='step',
    theme='ink',
)

import inspect
print(inspect.signature(pe.Path3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Paths',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    grid3D=pe.grid3D(
        viewControl=pe.viewControl(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
path_course <- data.table(
  x=c(0,1,2,3,0,1,2),
  y=c(0,1,1,0,2,2,3),
  z=c(0,2,1,0.5,1,2.5,1.5),
  path=c("east","east","east","east","west","west","west"),
  step=c(3,1,2,4,2,1,3)
)
print(path_course)
chart <- Path3D(
  data = path_course,
  x = "x",
  y = "y",
  z = "z",
  path = "path",
  order = "step",
  theme = "ink"
)

print(formals(Path3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Paths",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  grid3D = grid3D(
    viewControl = viewControl(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
```

</details>

<a id="pie"></a>

## Pie

Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you.

[Constructor & defaults](#pie-constructor) / [Inspect & customize](#pie-customize) / [R source](inst/examples/plotengine/atlas/pie.R) / [Python source](inst/examples/plotengine/atlas/pie.py)

<a id="pie-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/pie-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/pie-minimal-python.png" alt="Pie, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/pie-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/pie-minimal-r.png" alt="Pie, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="pie-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/pie-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/pie-customized-python.png" alt="Pie, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/pie-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/pie-customized-r.png" alt="Pie, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
pie = pl.DataFrame({"name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"], "n": [86.0, 54.0, 41.0, 63.0, 22.0, 14.0]})
print(pie)
chart = pe.Pie(
    data=pie,
    label='name',
    value='n',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Pie))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Counter mix',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
pie <- data.table(
  name=c("Espresso","Tea","Pastry","Lunch","Retail","Other"),
  n=c(86,54,41,63,22,14)
)
print(pie)
chart <- Pie(
  data = pie,
  label = "name",
  value = "n",
  theme = "nocturne"
)

print(formals(Pie))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Counter mix",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="points"></a>

## Points

Points plot supplied coordinates. Color and size are columns, not computed scores.

[Constructor & defaults](#points-constructor) / [Inspect & customize](#points-customize) / [R source](inst/examples/plotengine/atlas/points.R) / [Python source](inst/examples/plotengine/atlas/points.py)

<a id="points-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/points-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/points-minimal-python.png" alt="Points, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/points-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/points-minimal-r.png" alt="Points, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="points-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/points-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/points-customized-python.png" alt="Points, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/points-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/points-customized-r.png" alt="Points, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
orders = pl.DataFrame({
    "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
    "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
    "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
})
print(orders)
chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Points))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Tickets and plan',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
orders <- data.table(
  region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"),
  amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27),
  plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24)
)
print(orders)
chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  theme = "studio"
)

print(formals(Points))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Tickets and plan",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="points3d"></a>

## Points3D

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

[Constructor & defaults](#points3d-constructor) / [Inspect & customize](#points3d-customize) / [R source](inst/examples/plotengine/atlas/points3d.R) / [Python source](inst/examples/plotengine/atlas/points3d.py)

<a id="points3d-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/points3d-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/points3d-minimal-python.png" alt="Points3D, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/points3d-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/points3d-minimal-r.png" alt="Points3D, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="points3d-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/points3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/points3d-customized-python.png" alt="Points3D, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/points3d-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/points3d-customized-r.png" alt="Points3D, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = pe.Points3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.Points3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Points',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    grid3D=pe.grid3D(
        viewControl=pe.viewControl(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
surf <- data.table(
  x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3),
  y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3),
  z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0)
)
print(surf)
chart <- Points3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  theme = "editorial"
)

print(formals(Points3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Points",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  grid3D = grid3D(
    viewControl = viewControl(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
```

</details>

<a id="radar"></a>

## Radar

One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized.

[Constructor & defaults](#radar-constructor) / [Inspect & customize](#radar-customize) / [R source](inst/examples/plotengine/atlas/radar.R) / [Python source](inst/examples/plotengine/atlas/radar.py)

<a id="radar-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/radar-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/radar-minimal-python.png" alt="Radar, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/radar-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/radar-minimal-r.png" alt="Radar, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="radar-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/radar-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/radar-customized-python.png" alt="Radar, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/radar-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/radar-customized-r.png" alt="Radar, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
radar = pl.DataFrame({"profile": ["Harbor", "Market"], "clarity": [8.0, 6.0], "coverage": [7.0, 9.0], "stability": [6.0, 7.0], "speed": [9.0, 5.0]})
print(radar)
chart = pe.Radar(
    data=radar,
    variables=['clarity', 'coverage', 'stability', 'speed'],
    bounds={'clarity': [0, 10], 'coverage': [0, 10], 'stability': [0, 10], 'speed': [0, 10]},
    label='profile',
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Radar))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Profiles',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
radar <- data.table(
  profile=c("Harbor","Market"),
  clarity=c(8,6),
  coverage=c(7,9),
  stability=c(6,7),
  speed=c(9,5)
)
print(radar)
chart <- Radar(
  data = radar,
  variables = c("clarity", "coverage", "stability", "speed"),
  bounds = list(clarity = c(0, 10), coverage = c(0, 10), stability = c(0, 10), speed = c(0, 10)),
  label = "profile",
  theme = "aurora"
)

print(formals(Radar))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Profiles",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="sankey"></a>

## Sankey

Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.

[Constructor & defaults](#sankey-constructor) / [Inspect & customize](#sankey-customize) / [R source](inst/examples/plotengine/atlas/sankey.R) / [Python source](inst/examples/plotengine/atlas/sankey.py)

<a id="sankey-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/sankey-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/sankey-minimal-python.png" alt="Sankey, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/sankey-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/sankey-minimal-r.png" alt="Sankey, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="sankey-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/sankey-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/sankey-customized-python.png" alt="Sankey, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/sankey-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/sankey-customized-r.png" alt="Sankey, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(links)
chart = pe.Sankey(
    data=links,
    source='source',
    target='target',
    value='value',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Sankey))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Crate flow',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
links <- data.table(
  source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
  target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
  value=c(12,8,6,3,7,5,9)
)
print(links)
chart <- Sankey(
  data = links,
  source = "source",
  target = "target",
  value = "value",
  theme = "copper"
)

print(formals(Sankey))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Crate flow",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="scene"></a>

## Scene

A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.

[Constructor & defaults](#scene-constructor) / [Inspect & customize](#scene-customize) / [R source](inst/examples/plotengine/atlas/scene.R) / [Python source](inst/examples/plotengine/atlas/scene.py)

<a id="scene-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/scene-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/scene-minimal-python.png" alt="Scene, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/scene-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/scene-minimal-r.png" alt="Scene, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="scene-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/scene-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/scene-customized-python.png" alt="Scene, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/scene-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/scene-customized-r.png" alt="Scene, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
print(nodes)
print(links)
chart = pe.Scene(
    data=nodes,
    relationships=links,
    layout='layered',
    theme='ink',
)

import inspect
print(inspect.signature(pe.Scene))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Scene',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
nodes <- data.table(
  id=c("dock","storage","roaster","kitchen","bar","counter","retail"),
  label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail")
)
links <- data.table(
  source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
  target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
  value=c(12,8,6,3,7,5,9)
)
print(nodes)
print(links)
chart <- Scene(
  data = nodes,
  relationships = links,
  layout = "layered",
  theme = "ink"
)

print(formals(Scene))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Scene",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="sunburst"></a>

## Sunburst

id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents.

[Constructor & defaults](#sunburst-constructor) / [Inspect & customize](#sunburst-customize) / [R source](inst/examples/plotengine/atlas/sunburst.R) / [Python source](inst/examples/plotengine/atlas/sunburst.py)

<a id="sunburst-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/sunburst-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/sunburst-minimal-python.png" alt="Sunburst, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/sunburst-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/sunburst-minimal-r.png" alt="Sunburst, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="sunburst-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/sunburst-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/sunburst-customized-python.png" alt="Sunburst, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/sunburst-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/sunburst-customized-r.png" alt="Sunburst, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
print(tree)
chart = pe.Sunburst(
    data=tree,
    roots=['root'],
    label='label',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Sunburst))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Rings',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    center=['50%', '60%'],
    radius=['12%', '64%'],
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
tree <- data.table(
  id=c("root","drinks","food","espresso","tea","pastry","lunch"),
  parent=c(NA,"root","root","drinks","drinks","food","food"),
  value=c(240,90,80,40,28,32,36),
  label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch")
)
print(tree)
chart <- Sunburst(
  data = tree,
  roots = c("root"),
  label = "label",
  theme = "nocturne"
)

print(formals(Sunburst))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Rings",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  center = c('50%', '60%'),
  radius = c('12%', '64%')
)
```

</details>

<a id="surface3d"></a>

## Surface3D

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

[Constructor & defaults](#surface3d-constructor) / [Inspect & customize](#surface3d-customize) / [R source](inst/examples/plotengine/atlas/surface3d.R) / [Python source](inst/examples/plotengine/atlas/surface3d.py)

<a id="surface3d-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/surface3d-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/surface3d-minimal-python.png" alt="Surface3D, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/surface3d-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/surface3d-minimal-r.png" alt="Surface3D, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="surface3d-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/surface3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/surface3d-customized-python.png" alt="Surface3D, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/surface3d-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/surface3d-customized-r.png" alt="Surface3D, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = pe.Surface3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Surface3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Brew temperature',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    grid3D=pe.grid3D(
        viewControl=pe.viewControl(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
surf <- data.table(
  x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3),
  y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3),
  z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0)
)
print(surf)
chart <- Surface3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  theme = "studio"
)

print(formals(Surface3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Brew temperature",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  grid3D = grid3D(
    viewControl = viewControl(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
```

</details>

<a id="surfaceviews"></a>

## SurfaceViews

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

[Constructor & defaults](#surfaceviews-constructor) / [Inspect & customize](#surfaceviews-customize) / [R source](inst/examples/plotengine/atlas/surfaceviews.R) / [Python source](inst/examples/plotengine/atlas/surfaceviews.py)

<a id="surfaceviews-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/surfaceviews-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/surfaceviews-minimal-python.png" alt="SurfaceViews, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/surfaceviews-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/surfaceviews-minimal-r.png" alt="SurfaceViews, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="surfaceviews-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/surfaceviews-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/surfaceviews-customized-python.png" alt="SurfaceViews, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/surfaceviews-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/surfaceviews-customized-r.png" alt="SurfaceViews, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
surf = pl.DataFrame({
    "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
    "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
    "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
})
print(surf)
chart = pe.SurfaceViews(
    data=surf,
    x='x',
    y='y',
    z='z',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.SurfaceViews))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(fontSize=24),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
surf <- data.table(
  x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3),
  y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3),
  z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0)
)
print(surf)
chart <- SurfaceViews(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  theme = "editorial"
)

print(formals(SurfaceViews))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(fontSize = 24),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="ternary"></a>

## Ternary

a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them.

[Constructor & defaults](#ternary-constructor) / [Inspect & customize](#ternary-customize) / [R source](inst/examples/plotengine/atlas/ternary.R) / [Python source](inst/examples/plotengine/atlas/ternary.py)

<a id="ternary-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/ternary-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/ternary-minimal-python.png" alt="Ternary, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/ternary-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/ternary-minimal-r.png" alt="Ternary, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="ternary-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/ternary-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/ternary-customized-python.png" alt="Ternary, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/ternary-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/ternary-customized-r.png" alt="Ternary, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino"]})
print(tern)
chart = pe.Ternary(
    data=tern,
    a='a',
    b='b',
    c='c',
    theme='aurora',
)

import inspect
print(inspect.signature(pe.Ternary))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Cup compositions',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
tern <- data.table(
  a=c(0.2,0.5,0.1,0.4,0.3,0.15),
  b=c(0.3,0.2,0.6,0.4,0.1,0.25),
  c=c(0.5,0.3,0.3,0.2,0.6,0.6),
  name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino")
)
print(tern)
chart <- Ternary(
  data = tern,
  a = "a",
  b = "b",
  c = "c",
  theme = "aurora"
)

print(formals(Ternary))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Cup compositions",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="transitions"></a>

## Transitions

The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart.

[Constructor & defaults](#transitions-constructor) / [Inspect & customize](#transitions-customize) / [R source](inst/examples/plotengine/atlas/transitions.R) / [Python source](inst/examples/plotengine/atlas/transitions.py)

<a id="transitions-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/transitions-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/transitions-minimal-python.png" alt="Transitions, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/transitions-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/transitions-minimal-r.png" alt="Transitions, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="transitions-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/transitions-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/transitions-customized-python.png" alt="Transitions, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/transitions-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/transitions-customized-r.png" alt="Transitions, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
print(states)
print(trans)
chart = pe.Transitions(
    data=states,
    transitions=trans,
    value='value',
    theme='copper',
)

import inspect
print(inspect.signature(pe.Transitions))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='States',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
states <- data.table(
  id=c("a","b","c","d"),
  label=c("Arrive","Queue","Serve","Leave")
)
trans_r <- data.table(
  from=c("a","b","c","b","c"),
  to=c("b","c","d","b","b"),
  value=c(8,6,5,2,1)
)
print(states)
print(trans_r)
chart <- Transitions(
  data = states,
  transitions = trans_r,
  source = "from",
  target = "to",
  value = "value",
  theme = "copper"
)

print(formals(Transitions))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "States",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="tree"></a>

## Tree

id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial.

[Constructor & defaults](#tree-constructor) / [Inspect & customize](#tree-customize) / [R source](inst/examples/plotengine/atlas/tree.R) / [Python source](inst/examples/plotengine/atlas/tree.py)

<a id="tree-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/tree-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/tree-minimal-python.png" alt="Tree, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/tree-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/tree-minimal-r.png" alt="Tree, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="tree-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/tree-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/tree-customized-python.png" alt="Tree, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/tree-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/tree-customized-r.png" alt="Tree, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
org = pl.DataFrame({
    "id": ["owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "owner", "owner", "drinks", "drinks", "food", "food"],
    "label": ["Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station", "Pastry bench", "Lunch line"],
    "value": [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
})
print(org)
chart = pe.Tree(
    data=org,
    id='id',
    parent='parent',
    label='label',
    value='value',
    theme='ink',
)

import inspect
print(inspect.signature(pe.Tree))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Cafe roles',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
org <- data.table(
  id=c("owner","drinks","food","espresso","tea","pastry","lunch"),
  parent=c(NA,"owner","owner","drinks","drinks","food","food"),
  label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"),
  value=c(1,1,1,4,2,3,5)
)
print(org)
chart <- Tree(
  data = org,
  id = "id",
  parent = "parent",
  label = "label",
  value = "value",
  theme = "ink"
)

print(formals(Tree))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Cafe roles",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="treemap"></a>

## Treemap

id and parent are the structure. value is supplied shelf area, and the chart keeps that number. roots must name every parentless id. A child total above its parent is refused. The parent is not replaced by the sum of its children. These charts are not partitioned by group: splitting the table would drop parents.

[Constructor & defaults](#treemap-constructor) / [Inspect & customize](#treemap-customize) / [R source](inst/examples/plotengine/atlas/treemap.R) / [Python source](inst/examples/plotengine/atlas/treemap.py)

<a id="treemap-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/treemap-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/treemap-minimal-python.png" alt="Treemap, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/treemap-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/treemap-minimal-r.png" alt="Treemap, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="treemap-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/treemap-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/treemap-customized-python.png" alt="Treemap, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/treemap-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/treemap-customized-r.png" alt="Treemap, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
tree = pl.DataFrame({
    "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
    "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
    "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
    "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
})
print(tree)
chart = pe.Treemap(
    data=tree,
    roots=['root'],
    label='label',
    theme='nocturne',
)

import inspect
print(inspect.signature(pe.Treemap))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Shelf area',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
tree <- data.table(
  id=c("root","drinks","food","espresso","tea","pastry","lunch"),
  parent=c(NA,"root","root","drinks","drinks","food","food"),
  value=c(240,90,80,40,28,32,36),
  label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch")
)
print(tree)
chart <- Treemap(
  data = tree,
  roots = c("root"),
  label = "label",
  theme = "nocturne"
)

print(formals(Treemap))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Shelf area",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="vectors"></a>

## Vectors

Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated.

[Constructor & defaults](#vectors-constructor) / [Inspect & customize](#vectors-customize) / [R source](inst/examples/plotengine/atlas/vectors.R) / [Python source](inst/examples/plotengine/atlas/vectors.py)

<a id="vectors-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/vectors-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/vectors-minimal-python.png" alt="Vectors, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/vectors-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/vectors-minimal-r.png" alt="Vectors, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="vectors-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/vectors-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/vectors-customized-python.png" alt="Vectors, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/vectors-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/vectors-customized-r.png" alt="Vectors, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
print(plane)
chart = pe.Vectors(
    data=plane,
    x='x',
    y='y',
    xend='xend',
    yend='yend',
    theme='studio',
)

import inspect
print(inspect.signature(pe.Vectors))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Vectors',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
plane <- data.table(
  x=c(0,0,1,1),
  y=c(0,1,0,1),
  xend=c(1.4,0.8,2.2,1.6),
  yend=c(0.6,2,0.4,1.8)
)
print(plane)
chart <- Vectors(
  data = plane,
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  theme = "studio"
)

print(formals(Vectors))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Vectors",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE)
)
```

</details>

<a id="vectors3d"></a>

## Vectors3D

Scientific geometry uses the coordinates you supply. Path identity and order are explicit. Omitting them in Python keeps one trajectory in row order. R vi_path_3d always names a path column. SurfaceViews composes the grid and two supplied sections in both languages.

[Constructor & defaults](#vectors3d-constructor) / [Inspect & customize](#vectors3d-customize) / [R source](inst/examples/plotengine/atlas/vectors3d.R) / [Python source](inst/examples/plotengine/atlas/vectors3d.py)

<a id="vectors3d-constructor"></a>

### Minimal constructor

| <a href="man/figures/plotengine-atlas/vectors3d-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/vectors3d-minimal-python.png" alt="Vectors3D, installed Python defaults" width="320"></a> | <a href="man/figures/plotengine-atlas/vectors3d-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/vectors3d-minimal-r.png" alt="Vectors3D, installed R defaults" width="320"></a> |
| :---: | :---: |

<a id="vectors3d-customize"></a>

### Typed configuration and retained customization

| <a href="man/figures/plotengine-atlas/vectors3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/vectors3d-customized-python.png" alt="Vectors3D, installed Python customization" width="320"></a> | <a href="man/figures/plotengine-atlas/vectors3d-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/vectors3d-customized-r.png" alt="Vectors3D, installed R customization" width="320"></a> |
| :---: | :---: |

<details><summary>Python: complete data, creation, configuration inspection and typed Update</summary>

```python
import polars as pl
import plotengine as pe
vecs = pl.DataFrame({"x": [0.0, 0.0, 0.0], "y": [0.0, 0.0, 0.0], "z": [0.0, 0.0, 0.0], "xend": [2.0, 1.0, 1.2], "yend": [1.0, 2.0, 0.4], "zend": [0.4, 0.2, 1.5]})
print(vecs)
chart = pe.Vectors3D(
    data=vecs,
    x='x',
    y='y',
    z='z',
    xend='xend',
    yend='yend',
    zend='zend',
    theme='editorial',
)

import inspect
print(inspect.signature(pe.Vectors3D))
print(pe.PlotOption(chart))

customized = pe.Update(
    chart,
    title=pe.title(
        text='Vectors',
        fontSize=24,
    ),
    tooltip=pe.tooltip(confine=True),
    grid3D=pe.grid3D(
        viewControl=pe.viewControl(
            alpha=32,
            beta=35,
            distance=260,
            autoRotate=False,
        ),
    ),
)
```

</details>

<details><summary>R: complete data, creation, configuration inspection and typed Update</summary>

```r
library(PlotEngine)
library(data.table)
vecs <- data.table(
  x=c(0,0,0),
  y=c(0,0,0),
  z=c(0,0,0),
  xend=c(2,1,1.2),
  yend=c(1,2,0.4),
  zend=c(0.4,0.2,1.5)
)
print(vecs)
chart <- Vectors3D(
  data = vecs,
  x = "x",
  y = "y",
  z = "z",
  xend = "xend",
  yend = "yend",
  zend = "zend",
  theme = "editorial"
)

print(formals(Vectors3D))
print(PlotOption(chart))

customized <- Update(
  chart,
  title = title(
    text = "Vectors",
    fontSize = 24
  ),
  tooltip = tooltip(confine = TRUE),
  grid3D = grid3D(
    viewControl = viewControl(
      alpha = 32,
      beta = 35,
      distance = 260,
      autoRotate = FALSE
    )
  )
)
```

</details>
