# PlotEngine chart gallery

Full-sized installed charts and their matching independent programs. [The comprehensive README](../../README.md) teaches the full progression; this page is a direct 33-family index.

<a id="areas"></a>
<a id="areas-constructor"></a>
<a id="areas-customize"></a>
## Areas

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Areas(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```
![Areas - python](../../man/figures/readme-14/areas-single-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/areas-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Areas(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```
![Areas - r](../../man/figures/readme-14/areas-single-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/areas-single-minimal.R)

</details>

<a id="bar3d"></a>
<a id="bar3d-constructor"></a>
<a id="bar3d-customize"></a>
## Bar3D

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

bars3d = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
        'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
        'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
        'name': ['a', 'b', 'c', 'd', 'e', 'f'],
    },
)

print(bars3d)

chart = pe.Bar3D(
    data=bars3d,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(text='Heights'),
)
```
![Bar3D - python](../../man/figures/readme-14/bar3d-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/bar3d-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

bars3d <- data.table(
  x = c(0, 1, 2, 0, 1, 2),
  y = c(0, 0, 0, 1, 1, 1),
  z = c(2, 5, 3, 4, 1, 6),
  name = c("a", "b", "c", "d", "e", "f")
)

print(bars3d)

chart <- Bar3D(
  data = bars3d,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(text = "Heights")
)
```
![Bar3D - r](../../man/figures/readme-14/bar3d-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/bar3d-minimal.R)

</details>

<a id="bars"></a>
<a id="bars-constructor"></a>
<a id="bars-customize"></a>
## Bars

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Bars(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```
![Bars - python](../../man/figures/readme-14/bars-single-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/bars-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Bars(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```
![Bars - r](../../man/figures/readme-14/bars-single-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/bars-single-minimal.R)

</details>

<a id="boxes"></a>
<a id="boxes-constructor"></a>
<a id="boxes-customize"></a>
## Boxes

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

boxes = pl.DataFrame(
    {
        'label': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
        'lower': [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
        'q1': [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
        'median': [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
        'q3': [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
        'upper': [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
    },
)

print(boxes)

chart = pe.Boxes(
    data=boxes,
    label='label',
    lower='lower',
    q1='q1',
    median='median',
    q3='q3',
    upper='upper',
    TitleParams=pe.TitleParams(text='Summaries'),
)
```
![Boxes - python](../../man/figures/readme-14/boxes-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/boxes-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

boxes <- data.table(
  label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  lower = c(2, 2, 3, 8, 4, 1),
  q1 = c(3.5, 3, 4, 11, 9, 2),
  median = c(4.5, 3.5, 5.5, 13, 14, 3),
  q3 = c(6, 4.5, 7, 16, 21, 5),
  upper = c(9, 7, 11, 22, 36, 8)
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
  TitleParams = TitleParams(text = "Summaries")
)
```
![Boxes - r](../../man/figures/readme-14/boxes-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/boxes-minimal.R)

</details>

<a id="calendar"></a>
<a id="calendar-constructor"></a>
<a id="calendar-customize"></a>
## Calendar

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

calendar_days = pl.DataFrame(
    {
        'day': [
            '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
            '2026-01-20', '2026-01-27',
        ],
        'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
    },
)

print(calendar_days)

chart = pe.Calendar(
    data=calendar_days,
    date='day',
    value='n',
    TitleParams=pe.TitleParams(text='January'),
)
```
![Calendar - python](../../man/figures/readme-14/calendar-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/calendar-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

calendar_days <- data.table(
  day = c(
    "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
    "2026-01-27"
  ),
  n = c(12, 18, 9, 22, 15, 11)
)

print(calendar_days)

chart <- Calendar(
  data = calendar_days,
  date = "day",
  value = "n",
  TitleParams = TitleParams(text = "January")
)
```
![Calendar - r](../../man/figures/readme-14/calendar-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/calendar-minimal.R)

</details>

<a id="candles"></a>
<a id="candles-constructor"></a>
<a id="candles-customize"></a>
## Candles

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

candles = pl.DataFrame(
    {
        'day': [
            'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
            'd10', 'd11', 'd12',
        ],
        'open': [
            10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
            13.6, 15.0,
        ],
        'close': [
            11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
            15.0, 14.4,
        ],
        'low': [
            9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
            13.4, 14.0,
        ],
        'high': [
            12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
            15.4, 15.6,
        ],
    },
)

print(candles)

chart = pe.Candles(
    data=candles,
    x='day',
    TitleParams=pe.TitleParams(text='Sessions'),
)
```
![Candles - python](../../man/figures/readme-14/candles-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/candles-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

candles <- data.table(
  day = c(
    "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
    "d11", "d12"
  ),
  open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
  close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
  low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
  high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
)

print(candles)

chart <- Candles(
  data = candles,
  x = "day",
  TitleParams = TitleParams(text = "Sessions")
)
```
![Candles - r](../../man/figures/readme-14/candles-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/candles-minimal.R)

</details>

<a id="chord"></a>
<a id="chord-constructor"></a>
<a id="chord-customize"></a>
## Chord

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Chord(
    nodes,
    links,
    TitleParams=pe.TitleParams(text='Route mass'),
)
```
![Chord - python](../../man/figures/readme-14/chord-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/chord-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Chord(
  nodes,
  links,
  TitleParams = TitleParams(text = "Route mass")
)
```
![Chord - r](../../man/figures/readme-14/chord-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/chord-minimal.R)

</details>

<a id="diagnostics"></a>
<a id="diagnostics-constructor"></a>
<a id="diagnostics-customize"></a>
## Diagnostics

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

diag = pl.DataFrame(
    {
        'fitted': [
            8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
            54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
        ],
        'residual': [
            1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
            -2.5, 1.5, -0.7, 2.0, -1.6,
        ],
    },
)

print(diag)

chart = pe.Diagnostics(
    data=diag,
    x='fitted',
    y='residual',
    TitleParams=pe.TitleParams(text='Residuals'),
)
```
![Diagnostics - python](../../man/figures/readme-14/diagnostics-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/diagnostics-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

diag <- data.table(
  fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
  residual = c(
    1.2,
    -0.8,
    2.1,
    -1.4,
    0.6,
    -2.2,
    1.8,
    -0.4,
    2.6,
    -1.1,
    0.3,
    -2.5,
    1.5,
    -0.7,
    2,
    -1.6
  )
)

print(diag)

chart <- Diagnostics(
  data = diag,
  x = "fitted",
  y = "residual",
  TitleParams = TitleParams(text = "Residuals")
)
```
![Diagnostics - r](../../man/figures/readme-14/diagnostics-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/diagnostics-minimal.R)

</details>

<a id="distribution"></a>
<a id="distribution-constructor"></a>
<a id="distribution-customize"></a>
## Distribution

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

dens = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
            12.0,
        ],
        'y': [
            0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
            0.16, 0.08, 0.04,
        ],
    },
)

print(dens)

chart = pe.Distribution(
    data=dens,
    x='x',
    y='y',
    kind='density',
    TitleParams=pe.TitleParams(text='Curve'),
)
```
![Distribution - python](../../man/figures/readme-14/distribution-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/distribution-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

dens <- data.table(
  x = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12),
  y = c(
    0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
    0.04
  )
)

print(dens)

chart <- Distribution(
  data = dens,
  x = "x",
  y = "y",
  kind = "density",
  TitleParams = TitleParams(text = "Curve")
)
```
![Distribution - r](../../man/figures/readme-14/distribution-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/distribution-minimal.R)

</details>

<a id="forest"></a>
<a id="forest-constructor"></a>
<a id="forest-customize"></a>
## Forest

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

forest = pl.DataFrame(
    {
        'label': [
            'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
            'Ellis 2022', 'Ford 2023',
        ],
        'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
        'lower': [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
        'upper': [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
    },
)

print(forest)

chart = pe.Forest(
    data=forest,
    label='label',
    estimate='estimate',
    lower='lower',
    upper='upper',
    TitleParams=pe.TitleParams(text='Supplied effects'),
)
```
![Forest - python](../../man/figures/readme-14/forest-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/forest-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

forest <- data.table(
  label = c(
    "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022",
    "Ford 2023"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.4, -0.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.8, 1.1)
)

print(forest)

chart <- Forest(
  data = forest,
  label = "label",
  estimate = "estimate",
  lower = "lower",
  upper = "upper",
  TitleParams = TitleParams(text = "Supplied effects")
)
```
![Forest - r](../../man/figures/readme-14/forest-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/forest-minimal.R)

</details>

<a id="funnel"></a>
<a id="funnel-constructor"></a>
<a id="funnel-customize"></a>
## Funnel

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

funnel_a = pl.DataFrame(
    {
        'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
        'n': [120.0, 74.0, 41.0, 28.0, 16.0],
    },
)

print(funnel_a)

chart = pe.Funnel(
    data=funnel_a,
    label='stage',
    value='n',
    TitleParams=pe.TitleParams(text='Visits to commits'),
)
```
![Funnel - python](../../man/figures/readme-14/funnel-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/funnel-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

print(funnel_a)

chart <- Funnel(
  data = funnel_a,
  label = "stage",
  value = "n",
  TitleParams = TitleParams(text = "Visits to commits")
)
```
![Funnel - r](../../man/figures/readme-14/funnel-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/funnel-minimal.R)

</details>

<a id="gauge"></a>
<a id="gauge-constructor"></a>
<a id="gauge-customize"></a>
## Gauge

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

gauge = pl.DataFrame(
    {'name': ['Roaster'], 'reading': [72.0]},
)

print(gauge)

chart = pe.Gauge(
    data=gauge,
    value='reading',
    label='name',
    min=0,
    max=100,
    TitleParams=pe.TitleParams(text='Roaster'),
)
```
![Gauge - python](../../man/figures/readme-14/gauge-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/gauge-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

gauge <- data.table(
  name = "Roaster",
  reading = 72
)

print(gauge)

chart <- Gauge(
  data = gauge,
  value = "reading",
  label = "name",
  min = 0,
  max = 100,
  TitleParams = TitleParams(text = "Roaster")
)
```
![Gauge - r](../../man/figures/readme-14/gauge-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/gauge-minimal.R)

</details>

<a id="heatmap"></a>
<a id="heatmap-constructor"></a>
<a id="heatmap-customize"></a>
## Heatmap

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

heat = pl.DataFrame(
    {
        'x': [
            'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue',
            'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu',
            'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
            'Sun',
        ],
        'y': [
            'Open', 'Open', 'Open', 'Open', 'Open', 'Open', 'Open',
            'Midday', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
            'Midday', 'Afternoon', 'Afternoon', 'Afternoon', 'Afternoon',
            'Afternoon', 'Afternoon', 'Afternoon', 'Close', 'Close',
            'Close', 'Close', 'Close', 'Close', 'Close',
        ],
        'value': [
            22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0,
            46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0,
            36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0,
        ],
    },
)

print(heat)

chart = pe.Heatmap(
    data=heat,
    x='x',
    y='y',
    value='value',
    TitleParams=pe.TitleParams(text='Grid'),
)
```
![Heatmap - python](../../man/figures/readme-14/heatmap-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/heatmap-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

heat <- data.table(
  x = c(
    "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed",
    "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
    "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
  ),
  y = c(
    "Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday",
    "Midday", "Midday", "Midday", "Midday", "Midday", "Midday",
    "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon",
    "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close",
    "Close", "Close"
  ),
  value = c(
    22, 24, 26, 25, 28, 18, 12, 41, 44, 48, 46, 52, 49, 33, 36, 38, 40, 42,
    55, 58, 36, 18, 19, 21, 23, 34, 40, 22
  )
)

print(heat)

chart <- Heatmap(
  data = heat,
  x = "x",
  y = "y",
  value = "value",
  TitleParams = TitleParams(text = "Grid")
)
```
![Heatmap - r](../../man/figures/readme-14/heatmap-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/heatmap-minimal.R)

</details>

<a id="histogram"></a>
<a id="histogram-constructor"></a>
<a id="histogram-customize"></a>
## Histogram

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

hist = pl.DataFrame(
    {
        'lower': [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
        'upper': [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
        'count': [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0],
    },
)

print(hist)

chart = pe.Histogram(
    data=hist,
    lower='lower',
    upper='upper',
    count='count',
    TitleParams=pe.TitleParams(text='Counts'),
)
```
![Histogram - python](../../man/figures/readme-14/histogram-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/histogram-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

hist <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80),
  count = c(6, 14, 28, 36, 31, 18, 9, 4)
)

print(hist)

chart <- Histogram(
  data = hist,
  lower = "lower",
  upper = "upper",
  count = "count",
  TitleParams = TitleParams(text = "Counts")
)
```
![Histogram - r](../../man/figures/readme-14/histogram-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/histogram-minimal.R)

</details>

<a id="lines"></a>
<a id="lines-constructor"></a>
<a id="lines-customize"></a>
## Lines

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

sales = pl.DataFrame(
    {
        'month': [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
            'Oct', 'Nov', 'Dec',
        ],
        'amount': [
            42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
            52.0, 70.0,
        ],
        'plan': [
            44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
            54.0, 66.0,
        ],
    },
)

print(sales)

chart = pe.Lines(
    data=sales,
    x='month',
    y='amount',
    TitleParams=pe.TitleParams(text='Counter takings'),
)
```
![Lines - python](../../man/figures/readme-14/lines-single-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/lines-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

sales <- data.table(
  month = c(
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
    "Nov", "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

print(sales)

chart <- Lines(
  data = sales,
  x = "month",
  y = "amount",
  TitleParams = TitleParams(text = "Counter takings")
)
```
![Lines - r](../../man/figures/readme-14/lines-single-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/lines-single-minimal.R)

</details>

<a id="network"></a>
<a id="network-constructor"></a>
<a id="network-customize"></a>
## Network

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Network(
    nodes,
    links,
    TitleParams=pe.TitleParams(text='Cafe routes'),
)
```
![Network - python](../../man/figures/readme-14/network-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/network-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Network(
  nodes,
  links,
  TitleParams = TitleParams(text = "Cafe routes")
)
```
![Network - r](../../man/figures/readme-14/network-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/network-minimal.R)

</details>

<a id="parallel"></a>
<a id="parallel-constructor"></a>
<a id="parallel-customize"></a>
## Parallel

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

par = pl.DataFrame(
    {
        'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
        'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
        'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
        'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
        'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    },
)

print(par)

chart = pe.Parallel(
    data=par,
    variables=['ticket', 'wait', 'remake', 'score'],
    id='id',
    TitleParams=pe.TitleParams(text='Service measures'),
)
```
![Parallel - python](../../man/figures/readme-14/parallel-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/parallel-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

par <- data.table(
  id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
  ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
  wait = c(48, 22, 36, 18, 44, 26, 40, 20),
  remake = c(8, 16, 24, 14, 30, 12, 22, 28),
  score = c(30, 42, 18, 36, 14, 38, 26, 16)
)

print(par)

chart <- Parallel(
  data = par,
  variables = c("ticket", "wait", "remake", "score"),
  id = "id",
  TitleParams = TitleParams(text = "Service measures")
)
```
![Parallel - r](../../man/figures/readme-14/parallel-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/parallel-minimal.R)

</details>

<a id="path3d"></a>
<a id="path3d-constructor"></a>
<a id="path3d-customize"></a>
## Path3D

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

path_course = pl.DataFrame(
    {
        'x': [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0],
        'y': [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0],
        'z': [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5],
        'path': ['east', 'east', 'east', 'east', 'west', 'west', 'west'],
        'step': [3, 1, 2, 4, 2, 1, 3],
    },
)

print(path_course)

chart = pe.Path3D(
    data=path_course,
    x='x',
    y='y',
    z='z',
    path='path',
    order='step',
    TitleParams=pe.TitleParams(
        text='Paths',
    ),
)
```
![Path3D - python](../../man/figures/readme-14/path3d-advanced-python.png)

[Executable source](../../inst/examples/plotengine/readme/path3d-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

path_course <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2),
  y = c(0, 1, 1, 0, 2, 2, 3),
  z = c(0, 2, 1, 0.5, 1, 2.5, 1.5),
  path = c("east", "east", "east", "east", "west", "west", "west"),
  step = c(3, 1, 2, 4, 2, 1, 3)
)

print(path_course)

chart <- Path3D(
  data = path_course,
  x = "x",
  y = "y",
  z = "z",
  path = "path",
  order = "step",
  TitleParams = TitleParams(
    text = "Paths"
  )
)
```
![Path3D - r](../../man/figures/readme-14/path3d-advanced-r.png)

[Executable source](../../inst/examples/plotengine/readme/path3d-advanced.R)

</details>

<a id="pie"></a>
<a id="pie-constructor"></a>
<a id="pie-customize"></a>
## Pie

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

pie = pl.DataFrame(
    {
        'name': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
        'n': [86.0, 54.0, 41.0, 63.0, 22.0, 14.0],
    },
)

print(pie)

chart = pe.Pie(
    data=pie,
    label='name',
    value='n',
    TitleParams=pe.TitleParams(text='Counter mix'),
)
```
![Pie - python](../../man/figures/readme-14/pie-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/pie-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

pie <- data.table(
  name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  n = c(86, 54, 41, 63, 22, 14)
)

print(pie)

chart <- Pie(
  data = pie,
  label = "name",
  value = "n",
  TitleParams = TitleParams(text = "Counter mix")
)
```
![Pie - r](../../man/figures/readme-14/pie-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/pie-minimal.R)

</details>

<a id="points"></a>
<a id="points-constructor"></a>
<a id="points-customize"></a>
## Points

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

orders = pl.DataFrame(
    {
        'region': [
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
            'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
            'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
            'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
            'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
        ],
        'amount': [
            22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
            30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
            14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
        ],
        'plan': [
            24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
            32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
            18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
        ],
    },
)

print(orders)

chart = pe.Points(
    data=orders,
    x='amount',
    y='plan',
    TitleParams=pe.TitleParams(text='Tickets and plan'),
)
```
![Points - python](../../man/figures/readme-14/points-single-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/points-single-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

orders <- data.table(
  region = c(
    "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
    "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
    "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
    "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
    "Garden", "Garden"
  ),
  amount = c(
    22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
    23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
  ),
  plan = c(
    24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
    26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
  )
)

print(orders)

chart <- Points(
  data = orders,
  x = "amount",
  y = "plan",
  TitleParams = TitleParams(text = "Tickets and plan")
)
```
![Points - r](../../man/figures/readme-14/points-single-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/points-single-minimal.R)

</details>

<a id="points3d"></a>
<a id="points3d-constructor"></a>
<a id="points3d-customize"></a>
## Points3D

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
            0.0, 1.0, 2.0, 3.0,
        ],
        'y': [
            0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
            3.0, 3.0, 3.0, 3.0,
        ],
        'z': [
            0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
            0.0, 2.0, 2.0, 0.0,
        ],
    },
)

print(surf)

chart = pe.Points3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(
        text='Points',
    ),
)
```
![Points3D - python](../../man/figures/readme-14/points3d-common-python.png)

[Executable source](../../inst/examples/plotengine/readme/points3d-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

print(surf)

chart <- Points3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(
    text = "Points"
  )
)
```
![Points3D - r](../../man/figures/readme-14/points3d-common-r.png)

[Executable source](../../inst/examples/plotengine/readme/points3d-common.R)

</details>

<a id="radar"></a>
<a id="radar-constructor"></a>
<a id="radar-customize"></a>
## Radar

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

radar = pl.DataFrame(
    {
        'profile': ['Harbor', 'Market'],
        'clarity': [8.0, 6.0],
        'coverage': [7.0, 9.0],
        'stability': [6.0, 7.0],
        'speed': [9.0, 5.0],
    },
)

print(radar)

chart = pe.Radar(
    data=radar,
    variables=['clarity', 'coverage', 'stability', 'speed'],
    bounds={
        'clarity': [0, 10],
        'coverage': [0, 10],
        'stability': [0, 10],
        'speed': [0, 10],
    },
    label='profile',
    TitleParams=pe.TitleParams(text='Profiles'),
)
```
![Radar - python](../../man/figures/readme-14/radar-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/radar-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

radar <- data.table(
  profile = c("Harbor", "Market"),
  clarity = c(8, 6),
  coverage = c(7, 9),
  stability = c(6, 7),
  speed = c(9, 5)
)

print(radar)

chart <- Radar(
  data = radar,
  variables = c("clarity", "coverage", "stability", "speed"),
  bounds = list(
    clarity = c(0, 10),
    coverage = c(0, 10),
    stability = c(0, 10),
    speed = c(0, 10)
  ),
  label = "profile",
  TitleParams = TitleParams(text = "Profiles")
)
```
![Radar - r](../../man/figures/readme-14/radar-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/radar-minimal.R)

</details>

<a id="sankey"></a>
<a id="sankey-constructor"></a>
<a id="sankey-customize"></a>
## Sankey

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(links)

chart = pe.Sankey(
    data=links,
    source='source',
    target='target',
    value='value',
    TitleParams=pe.TitleParams(
        text='Crate flow',
    ),
)
```
![Sankey - python](../../man/figures/readme-14/sankey-advanced-python.png)

[Executable source](../../inst/examples/plotengine/readme/sankey-advanced.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(links)

chart <- Sankey(
  data = links,
  source = "source",
  target = "target",
  value = "value",
  TitleParams = TitleParams(
    text = "Crate flow"
  )
)
```
![Sankey - r](../../man/figures/readme-14/sankey-advanced-r.png)

[Executable source](../../inst/examples/plotengine/readme/sankey-advanced.R)

</details>

<a id="scene"></a>
<a id="scene-constructor"></a>
<a id="scene-customize"></a>
## Scene

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

nodes = pl.DataFrame(
    {
        'id': [
            'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
            'retail',
        ],
        'label': [
            'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
            'Retail',
        ],
    },
)

links = pl.DataFrame(
    {
        'source': [
            'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
            'bar',
        ],
        'target': [
            'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
            'counter',
        ],
        'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
    },
)

print(nodes)

print(links)

chart = pe.Scene(
    nodes,
    links,
    layout='layered',
    TitleParams=pe.TitleParams(text='Scene'),
)
```
![Scene - python](../../man/figures/readme-14/scene-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/scene-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

print(nodes)

print(links)

chart <- Scene(
  nodes,
  links,
  layout = "layered",
  TitleParams = TitleParams(text = "Scene")
)
```
![Scene - r](../../man/figures/readme-14/scene-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/scene-minimal.R)

</details>

<a id="sunburst"></a>
<a id="sunburst-constructor"></a>
<a id="sunburst-customize"></a>
## Sunburst

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tree = pl.DataFrame(
    {
        'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
        'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
        'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
    },
)

print(tree)

chart = pe.Sunburst(
    data=tree,
    roots=['root'],
    label='label',
    TitleParams=pe.TitleParams(
        text='Rings',
    ),
)
```
![Sunburst - python](../../man/figures/readme-14/sunburst-common-python.png)

[Executable source](../../inst/examples/plotengine/readme/sunburst-common.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tree <- data.table(
  id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
  value = c(240, 90, 80, 40, 28, 32, 36),
  label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
)

print(tree)

chart <- Sunburst(
  data = tree,
  roots = c("root"),
  label = "label",
  TitleParams = TitleParams(
    text = "Rings"
  )
)
```
![Sunburst - r](../../man/figures/readme-14/sunburst-common-r.png)

[Executable source](../../inst/examples/plotengine/readme/sunburst-common.R)

</details>

<a id="surface3d"></a>
<a id="surface3d-constructor"></a>
<a id="surface3d-customize"></a>
## Surface3D

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
            0.0, 1.0, 2.0, 3.0,
        ],
        'y': [
            0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
            3.0, 3.0, 3.0, 3.0,
        ],
        'z': [
            0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
            0.0, 2.0, 2.0, 0.0,
        ],
    },
)

print(surf)

chart = pe.Surface3D(
    data=surf,
    x='x',
    y='y',
    z='z',
    TitleParams=pe.TitleParams(text='Brew temperature'),
)
```
![Surface3D - python](../../man/figures/readme-14/surface-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/surface-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

print(surf)

chart <- Surface3D(
  data = surf,
  x = "x",
  y = "y",
  z = "z",
  TitleParams = TitleParams(text = "Brew temperature")
)
```
![Surface3D - r](../../man/figures/readme-14/surface-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/surface-minimal.R)

</details>

<a id="surfaceviews"></a>
<a id="surfaceviews-constructor"></a>
<a id="surfaceviews-customize"></a>
## SurfaceViews

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

surf = pl.DataFrame(
    {
        'x': [
            0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
            0.0, 1.0, 2.0, 3.0,
        ],
        'y': [
            0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
            3.0, 3.0, 3.0, 3.0,
        ],
        'z': [
            0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
            0.0, 2.0, 2.0, 0.0,
        ],
    },
)

print(surf)

chart = pe.SurfaceViews(
    data=surf,
    x='x',
    y='y',
    z='z',
)
```
![SurfaceViews - python](../../man/figures/readme-14/surface-views-python.png)

[Executable source](../../inst/examples/plotengine/readme/surface-views.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

print(surf)

chart <- SurfaceViews(
  data = surf,
  x = "x",
  y = "y",
  z = "z"
)
```
![SurfaceViews - r](../../man/figures/readme-14/surface-views-r.png)

[Executable source](../../inst/examples/plotengine/readme/surface-views.R)

</details>

<a id="ternary"></a>
<a id="ternary-constructor"></a>
<a id="ternary-customize"></a>
## Ternary

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tern = pl.DataFrame(
    {
        'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
        'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
        'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
        'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
    },
)

print(tern)

chart = pe.Ternary(
    data=tern,
    a='a',
    b='b',
    c='c',
    TitleParams=pe.TitleParams(
        text='Cup compositions',
    ),
)
```
![Ternary - python](../../man/figures/readme-14/ternary-python.png)

[Executable source](../../inst/examples/plotengine/readme/ternary.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tern <- data.table(
  a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
  b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
  c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
  name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
)

print(tern)

chart <- Ternary(
  data = tern,
  a = "a",
  b = "b",
  c = "c",
  TitleParams = TitleParams(
    text = "Cup compositions"
  )
)
```
![Ternary - r](../../man/figures/readme-14/ternary-r.png)

[Executable source](../../inst/examples/plotengine/readme/ternary.R)

</details>

<a id="transitions"></a>
<a id="transitions-constructor"></a>
<a id="transitions-customize"></a>
## Transitions

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

states = pl.DataFrame(
    {
        'id': ['a', 'b', 'c', 'd'],
        'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
    },
)

trans = pl.DataFrame(
    {
        'source': ['a', 'b', 'c', 'b', 'c'],
        'target': ['b', 'c', 'd', 'b', 'b'],
        'value': [8.0, 6.0, 5.0, 2.0, 1.0],
    },
)

print(states)

print(trans)

chart = pe.Transitions(
    states,
    trans,
    value='value',
    TitleParams=pe.TitleParams(text='States'),
)
```
![Transitions - python](../../man/figures/readme-14/transitions-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/transitions-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

print(states)

print(trans_r)

chart <- Transitions(
  states,
  trans_r,
  source = "from",
  target = "to",
  value = "value",
  TitleParams = TitleParams(text = "States")
)
```
![Transitions - r](../../man/figures/readme-14/transitions-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/transitions-minimal.R)

</details>

<a id="tree"></a>
<a id="tree-constructor"></a>
<a id="tree-customize"></a>
## Tree

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

org = pl.DataFrame(
    {
        'id': [
            'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
            'lunch',
        ],
        'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
        'label': [
            'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
            'Tea station', 'Pastry bench', 'Lunch line',
        ],
        'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
    },
)

print(org)

chart = pe.Tree(
    data=org,
    id='id',
    parent='parent',
    label='label',
    value='value',
    TitleParams=pe.TitleParams(text='Cafe roles'),
)
```
![Tree - python](../../man/figures/readme-14/tree-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/tree-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

org <- data.table(
  id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
  label = c(
    "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
    "Pastry bench", "Lunch line"
  ),
  value = c(1, 1, 1, 4, 2, 3, 5)
)

print(org)

chart <- Tree(
  data = org,
  id = "id",
  parent = "parent",
  label = "label",
  value = "value",
  TitleParams = TitleParams(text = "Cafe roles")
)
```
![Tree - r](../../man/figures/readme-14/tree-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/tree-minimal.R)

</details>

<a id="treemap"></a>
<a id="treemap-constructor"></a>
<a id="treemap-customize"></a>
## Treemap

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

tree = pl.DataFrame(
    {
        'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
        'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
        'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
    },
)

print(tree)

chart = pe.Treemap(
    data=tree,
    roots=['root'],
    label='label',
    TitleParams=pe.TitleParams(text='Shelf area'),
)
```
![Treemap - python](../../man/figures/readme-14/treemap-minimal-python.png)

[Executable source](../../inst/examples/plotengine/readme/treemap-minimal.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

tree <- data.table(
  id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
  value = c(240, 90, 80, 40, 28, 32, 36),
  label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
)

print(tree)

chart <- Treemap(
  data = tree,
  roots = c("root"),
  label = "label",
  TitleParams = TitleParams(text = "Shelf area")
)
```
![Treemap - r](../../man/figures/readme-14/treemap-minimal-r.png)

[Executable source](../../inst/examples/plotengine/readme/treemap-minimal.R)

</details>

<a id="vectors"></a>
<a id="vectors-constructor"></a>
<a id="vectors-customize"></a>
## Vectors

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

plane = pl.DataFrame(
    {
        'x': [0.0, 0.0, 1.0, 1.0],
        'y': [0.0, 1.0, 0.0, 1.0],
        'xend': [1.4, 0.8, 2.2, 1.6],
        'yend': [0.6, 2.0, 0.4, 1.8],
    },
)

print(plane)

chart = pe.Vectors(
    data=plane,
    x='x',
    y='y',
    xend='xend',
    yend='yend',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
)
```
![Vectors - python](../../man/figures/readme-14/vectors-planar-python.png)

[Executable source](../../inst/examples/plotengine/readme/vectors-planar.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

plane <- data.table(
  x = c(0, 0, 1, 1),
  y = c(0, 1, 0, 1),
  xend = c(1.4, 0.8, 2.2, 1.6),
  yend = c(0.6, 2, 0.4, 1.8)
)

print(plane)

chart <- Vectors(
  data = plane,
  x = "x",
  y = "y",
  xend = "xend",
  yend = "yend",
  TitleParams = TitleParams(
    text = "Vectors"
  )
)
```
![Vectors - r](../../man/figures/readme-14/vectors-planar-r.png)

[Executable source](../../inst/examples/plotengine/readme/vectors-planar.R)

</details>

<a id="vectors3d"></a>
<a id="vectors3d-constructor"></a>
<a id="vectors3d-customize"></a>
## Vectors3D

<details>
<summary>Python / Polars</summary>

```python
import polars as pl

import plotengine as pe

vecs = pl.DataFrame(
    {
        'x': [0.0, 0.0, 0.0],
        'y': [0.0, 0.0, 0.0],
        'z': [0.0, 0.0, 0.0],
        'xend': [2.0, 1.0, 1.2],
        'yend': [1.0, 2.0, 0.4],
        'zend': [0.4, 0.2, 1.5],
    },
)

print(vecs)

chart = pe.Vectors3D(
    data=vecs,
    x='x',
    y='y',
    z='z',
    xend='xend',
    yend='yend',
    zend='zend',
    TitleParams=pe.TitleParams(
        text='Vectors',
    ),
)
```
![Vectors3D - python](../../man/figures/readme-14/vectors3d-python.png)

[Executable source](../../inst/examples/plotengine/readme/vectors3d.py)

</details>

<details>
<summary>R / data.table</summary>

```r
library(PlotEngine)

library(data.table)

vecs <- data.table(
  x = c(0, 0, 0),
  y = c(0, 0, 0),
  z = c(0, 0, 0),
  xend = c(2, 1, 1.2),
  yend = c(1, 2, 0.4),
  zend = c(0.4, 0.2, 1.5)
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
  TitleParams = TitleParams(
    text = "Vectors"
  )
)
```
![Vectors3D - r](../../man/figures/readme-14/vectors3d-r.png)

[Executable source](../../inst/examples/plotengine/readme/vectors3d.R)

</details>

<!-- native-domains-gallery -->

## Expanded plot types

12 additional named plot types use shared native engines. Grouped, stacked, stepped and smoothed charts are parameters of Bars, Areas and Lines. [Full-size views, complete R/Python programs and bounds](docs/NATIVE-DOMAINS.md). Geographic examples use a locally bundled Natural Earth 110m country map. SVG maps are not accepted. No online map service is required.

| Geographic | Native flow and symbols | Matrix and polar | Grouped, stacked, stepped, smoothed |
| --- | --- | --- | --- |
| <a href="docs/NATIVE-DOMAINS.md#choropleth"><img src="../../man/figures/domains/Choropleth-python.png" width="172" alt="Choropleth installed native preview"></a><br>[`Choropleth`](docs/NATIVE-DOMAINS.md#choropleth) | <a href="docs/NATIVE-DOMAINS.md#themeriver"><img src="../../man/figures/domains/ThemeRiver-python.png" width="172" alt="ThemeRiver installed native preview"></a><br>[`ThemeRiver`](docs/NATIVE-DOMAINS.md#themeriver) | <a href="docs/NATIVE-DOMAINS.md#matrixheatmap"><img src="../../man/figures/domains/MatrixHeatmap-python.png" width="172" alt="MatrixHeatmap installed native preview"></a><br>[`MatrixHeatmap`](docs/NATIVE-DOMAINS.md#matrixheatmap) | <a href="docs/NATIVE-DOMAINS.md#groupedbars"><img src="../../man/figures/domains/GroupedBars-python.png" width="172" alt="Grouped bars installed native preview"></a><br>[`Grouped bars`](docs/NATIVE-DOMAINS.md#groupedbars) |
| <a href="docs/NATIVE-DOMAINS.md#geopoints"><img src="../../man/figures/domains/GeoPoints-python.png" width="172" alt="GeoPoints installed native preview"></a><br>[`GeoPoints`](docs/NATIVE-DOMAINS.md#geopoints) | <a href="docs/NATIVE-DOMAINS.md#pictorialbar"><img src="../../man/figures/domains/PictorialBar-python.png" width="172" alt="PictorialBar installed native preview"></a><br>[`PictorialBar`](docs/NATIVE-DOMAINS.md#pictorialbar) | <a href="docs/NATIVE-DOMAINS.md#polarlines"><img src="../../man/figures/domains/PolarLines-python.png" width="172" alt="PolarLines installed native preview"></a><br>[`PolarLines`](docs/NATIVE-DOMAINS.md#polarlines) | <a href="docs/NATIVE-DOMAINS.md#stackedbars"><img src="../../man/figures/domains/StackedBars-python.png" width="172" alt="Stacked bars installed native preview"></a><br>[`Stacked bars`](docs/NATIVE-DOMAINS.md#stackedbars) |
| <a href="docs/NATIVE-DOMAINS.md#geobubbles"><img src="../../man/figures/domains/GeoBubbles-python.png" width="172" alt="GeoBubbles installed native preview"></a><br>[`GeoBubbles`](docs/NATIVE-DOMAINS.md#geobubbles) | <a href="docs/NATIVE-DOMAINS.md#effectscatter"><img src="../../man/figures/domains/EffectScatter-python.png" width="172" alt="EffectScatter installed native preview"></a><br>[`EffectScatter`](docs/NATIVE-DOMAINS.md#effectscatter) | <a href="docs/NATIVE-DOMAINS.md#polarbars"><img src="../../man/figures/domains/PolarBars-python.png" width="172" alt="PolarBars installed native preview"></a><br>[`PolarBars`](docs/NATIVE-DOMAINS.md#polarbars) | <a href="docs/NATIVE-DOMAINS.md#stackedareas"><img src="../../man/figures/domains/StackedAreas-python.png" width="172" alt="Stacked areas installed native preview"></a><br>[`Stacked areas`](docs/NATIVE-DOMAINS.md#stackedareas) |
| <a href="docs/NATIVE-DOMAINS.md#georoutes"><img src="../../man/figures/domains/GeoRoutes-python.png" width="172" alt="GeoRoutes installed native preview"></a><br>[`GeoRoutes`](docs/NATIVE-DOMAINS.md#georoutes) | <a href="docs/NATIVE-DOMAINS.md#flowgl"><img src="../../man/figures/domains/FlowGL-python.png" width="172" alt="FlowGL installed native preview"></a><br>[`FlowGL`](docs/NATIVE-DOMAINS.md#flowgl) | <a href="docs/NATIVE-DOMAINS.md#polarscatter"><img src="../../man/figures/domains/PolarScatter-python.png" width="172" alt="PolarScatter installed native preview"></a><br>[`PolarScatter`](docs/NATIVE-DOMAINS.md#polarscatter) | <a href="docs/NATIVE-DOMAINS.md#steplines"><img src="../../man/figures/domains/StepLines-python.png" width="172" alt="Step lines installed native preview"></a><br>[`Step lines`](docs/NATIVE-DOMAINS.md#steplines) |
|  |  |  | <a href="docs/NATIVE-DOMAINS.md#smoothlines"><img src="../../man/figures/domains/SmoothLines-python.png" width="172" alt="Smooth lines installed native preview"></a><br>[`Smooth lines`](docs/NATIVE-DOMAINS.md#smoothlines) |

[Capability ledger](../../inst/examples/plotengine/domains/CAPABILITIES.json): 28 distinct native series rendering types across the established adapters and this expansion; 45 named public plot constructors (33 families plus 12 domain constructors). Source-specific qualification and remaining outcomes are recorded separately.
