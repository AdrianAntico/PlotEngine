# PlotEngine themes

## Themes


All 32 themes use the same supplied measurements and composition below. Each complete program demonstrates the theme on an area chart, bars and points. Themes change paper, type, palette and native presentation; they do not change data. Expand either host example to reproduce its image.

| Installed preview | Visual collection and themes |
| --- | --- |
| <a href="#theme-collection-signature"><img src="../../man/figures/readme-14/theme-studio-python.png" width="176" alt="Signature collection installed preview"></a> | **[Signature collection](#theme-collection-signature)**<br>[studio](#theme-studio) / [nocturne](#theme-nocturne) / [editorial](#theme-editorial) / [aurora](#theme-aurora) / [copper](#theme-copper) / [ink](#theme-ink) |
| <a href="#theme-collection-scientific"><img src="../../man/figures/readme-14/theme-laboratory-python.png" width="176" alt="Scientific and field notebooks installed preview"></a> | **[Scientific and field notebooks](#theme-collection-scientific)**<br>[laboratory](#theme-laboratory) / [fieldnotes](#theme-fieldnotes) / [blueprint](#theme-blueprint) / [observatory](#theme-observatory) / [clinical](#theme-clinical) / [atlas](#theme-atlas) |
| <a href="#theme-collection-publication"><img src="../../man/figures/readme-14/theme-journal-python.png" width="176" alt="Publication and print installed preview"></a> | **[Publication and print](#theme-collection-publication)**<br>[journal](#theme-journal) / [gazette](#theme-gazette) / [folio](#theme-folio) / [letterpress](#theme-letterpress) / [vellum](#theme-vellum) |
| <a href="#theme-collection-light"><img src="../../man/figures/readme-14/theme-silence-python.png" width="176" alt="Quiet and light installed preview"></a> | **[Quiet and light](#theme-collection-light)**<br>[silence](#theme-silence) / [porcelain](#theme-porcelain) / [linen](#theme-linen) / [arctic](#theme-arctic) / [contrast-light](#theme-contrast-light) |
| <a href="#theme-collection-dark"><img src="../../man/figures/readme-14/theme-graphite-python.png" width="176" alt="Dark and high contrast installed preview"></a> | **[Dark and high contrast](#theme-collection-dark)**<br>[graphite](#theme-graphite) / [slate](#theme-slate) / [velvet](#theme-velvet) / [ember](#theme-ember) / [circuit](#theme-circuit) / [contrast-dark](#theme-contrast-dark) |
| <a href="#theme-collection-expressive"><img src="../../man/figures/readme-14/theme-signal-python.png" width="176" alt="Expressive and graphic installed preview"></a> | **[Expressive and graphic](#theme-collection-expressive)**<br>[signal](#theme-signal) / [swiss](#theme-swiss) / [bauhaus](#theme-bauhaus) / [orchid](#theme-orchid) |

<a id="theme-collection-signature"></a>
<details>
<summary>Signature collection - Studio, Nocturne, Editorial, Aurora, Copper, Ink</summary>

<details>
<summary><a id="theme-studio"></a>Studio - full-size preview and R/Python programs</summary>

### Studio

![Installed studio theme - Python](../../man/figures/readme-14/theme-studio-python.png)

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

theme = pe.Theme(
    'studio',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme studio - python](../../man/figures/readme-14/theme-studio-python.png)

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

theme <- Theme(
  "studio"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme studio - r](../../man/figures/readme-14/theme-studio-r.png)

</details>

</details>

<details>
<summary><a id="theme-nocturne"></a>Nocturne - full-size preview and R/Python programs</summary>

### Nocturne

![Installed nocturne theme - Python](../../man/figures/readme-14/theme-nocturne-python.png)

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

theme = pe.Theme(
    'nocturne',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme nocturne - python](../../man/figures/readme-14/theme-nocturne-python.png)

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

theme <- Theme(
  "nocturne"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme nocturne - r](../../man/figures/readme-14/theme-nocturne-r.png)

</details>

</details>

<details>
<summary><a id="theme-editorial"></a>Editorial - full-size preview and R/Python programs</summary>

### Editorial

![Installed editorial theme - Python](../../man/figures/readme-14/theme-editorial-python.png)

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

theme = pe.Theme(
    'editorial',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme editorial - python](../../man/figures/readme-14/theme-editorial-python.png)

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

theme <- Theme(
  "editorial"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme editorial - r](../../man/figures/readme-14/theme-editorial-r.png)

</details>

</details>

<details>
<summary><a id="theme-aurora"></a>Aurora - full-size preview and R/Python programs</summary>

### Aurora

![Installed aurora theme - Python](../../man/figures/readme-14/theme-aurora-python.png)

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

theme = pe.Theme(
    'aurora',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme aurora - python](../../man/figures/readme-14/theme-aurora-python.png)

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

theme <- Theme(
  "aurora"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme aurora - r](../../man/figures/readme-14/theme-aurora-r.png)

</details>

</details>

<details>
<summary><a id="theme-copper"></a>Copper - full-size preview and R/Python programs</summary>

### Copper

![Installed copper theme - Python](../../man/figures/readme-14/theme-copper-python.png)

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

theme = pe.Theme(
    'copper',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme copper - python](../../man/figures/readme-14/theme-copper-python.png)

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

theme <- Theme(
  "copper"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme copper - r](../../man/figures/readme-14/theme-copper-r.png)

</details>

</details>

<details>
<summary><a id="theme-ink"></a>Ink - full-size preview and R/Python programs</summary>

### Ink

![Installed ink theme - Python](../../man/figures/readme-14/theme-ink-python.png)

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

theme = pe.Theme(
    'ink',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme ink - python](../../man/figures/readme-14/theme-ink-python.png)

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

theme <- Theme(
  "ink"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme ink - r](../../man/figures/readme-14/theme-ink-r.png)

</details>

</details>

</details>

<a id="theme-collection-scientific"></a>
<details>
<summary>Scientific and field notebooks - Laboratory, Fieldnotes, Blueprint, Observatory, Clinical, Atlas</summary>

<details>
<summary><a id="theme-laboratory"></a>Laboratory - full-size preview and R/Python programs</summary>

### Laboratory

![Installed laboratory theme - Python](../../man/figures/readme-14/theme-laboratory-python.png)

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

theme = pe.Theme(
    'laboratory',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme laboratory - python](../../man/figures/readme-14/theme-laboratory-python.png)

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

theme <- Theme(
  "laboratory"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme laboratory - r](../../man/figures/readme-14/theme-laboratory-r.png)

</details>

</details>

<details>
<summary><a id="theme-fieldnotes"></a>Fieldnotes - full-size preview and R/Python programs</summary>

### Fieldnotes

![Installed fieldnotes theme - Python](../../man/figures/readme-14/theme-fieldnotes-python.png)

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

theme = pe.Theme(
    'fieldnotes',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme fieldnotes - python](../../man/figures/readme-14/theme-fieldnotes-python.png)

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

theme <- Theme(
  "fieldnotes"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme fieldnotes - r](../../man/figures/readme-14/theme-fieldnotes-r.png)

</details>

</details>

<details>
<summary><a id="theme-blueprint"></a>Blueprint - full-size preview and R/Python programs</summary>

### Blueprint

![Installed blueprint theme - Python](../../man/figures/readme-14/theme-blueprint-python.png)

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

theme = pe.Theme(
    'blueprint',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme blueprint - python](../../man/figures/readme-14/theme-blueprint-python.png)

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

theme <- Theme(
  "blueprint"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme blueprint - r](../../man/figures/readme-14/theme-blueprint-r.png)

</details>

</details>

<details>
<summary><a id="theme-observatory"></a>Observatory - full-size preview and R/Python programs</summary>

### Observatory

![Installed observatory theme - Python](../../man/figures/readme-14/theme-observatory-python.png)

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

theme = pe.Theme(
    'observatory',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme observatory - python](../../man/figures/readme-14/theme-observatory-python.png)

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

theme <- Theme(
  "observatory"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme observatory - r](../../man/figures/readme-14/theme-observatory-r.png)

</details>

</details>

<details>
<summary><a id="theme-clinical"></a>Clinical - full-size preview and R/Python programs</summary>

### Clinical

![Installed clinical theme - Python](../../man/figures/readme-14/theme-clinical-python.png)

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

theme = pe.Theme(
    'clinical',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme clinical - python](../../man/figures/readme-14/theme-clinical-python.png)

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

theme <- Theme(
  "clinical"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme clinical - r](../../man/figures/readme-14/theme-clinical-r.png)

</details>

</details>

<details>
<summary><a id="theme-atlas"></a>Atlas - full-size preview and R/Python programs</summary>

### Atlas

![Installed atlas theme - Python](../../man/figures/readme-14/theme-atlas-python.png)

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

theme = pe.Theme(
    'atlas',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme atlas - python](../../man/figures/readme-14/theme-atlas-python.png)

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

theme <- Theme(
  "atlas"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme atlas - r](../../man/figures/readme-14/theme-atlas-r.png)

</details>

</details>

</details>

<a id="theme-collection-publication"></a>
<details>
<summary>Publication and print - Journal, Gazette, Folio, Letterpress, Vellum</summary>

<details>
<summary><a id="theme-journal"></a>Journal - full-size preview and R/Python programs</summary>

### Journal

![Installed journal theme - Python](../../man/figures/readme-14/theme-journal-python.png)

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

theme = pe.Theme(
    'journal',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme journal - python](../../man/figures/readme-14/theme-journal-python.png)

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

theme <- Theme(
  "journal"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme journal - r](../../man/figures/readme-14/theme-journal-r.png)

</details>

</details>

<details>
<summary><a id="theme-gazette"></a>Gazette - full-size preview and R/Python programs</summary>

### Gazette

![Installed gazette theme - Python](../../man/figures/readme-14/theme-gazette-python.png)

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

theme = pe.Theme(
    'gazette',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme gazette - python](../../man/figures/readme-14/theme-gazette-python.png)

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

theme <- Theme(
  "gazette"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme gazette - r](../../man/figures/readme-14/theme-gazette-r.png)

</details>

</details>

<details>
<summary><a id="theme-folio"></a>Folio - full-size preview and R/Python programs</summary>

### Folio

![Installed folio theme - Python](../../man/figures/readme-14/theme-folio-python.png)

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

theme = pe.Theme(
    'folio',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme folio - python](../../man/figures/readme-14/theme-folio-python.png)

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

theme <- Theme(
  "folio"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme folio - r](../../man/figures/readme-14/theme-folio-r.png)

</details>

</details>

<details>
<summary><a id="theme-letterpress"></a>Letterpress - full-size preview and R/Python programs</summary>

### Letterpress

![Installed letterpress theme - Python](../../man/figures/readme-14/theme-letterpress-python.png)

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

theme = pe.Theme(
    'letterpress',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme letterpress - python](../../man/figures/readme-14/theme-letterpress-python.png)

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

theme <- Theme(
  "letterpress"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme letterpress - r](../../man/figures/readme-14/theme-letterpress-r.png)

</details>

</details>

<details>
<summary><a id="theme-vellum"></a>Vellum - full-size preview and R/Python programs</summary>

### Vellum

![Installed vellum theme - Python](../../man/figures/readme-14/theme-vellum-python.png)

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

theme = pe.Theme(
    'vellum',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme vellum - python](../../man/figures/readme-14/theme-vellum-python.png)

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

theme <- Theme(
  "vellum"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme vellum - r](../../man/figures/readme-14/theme-vellum-r.png)

</details>

</details>

</details>

<a id="theme-collection-light"></a>
<details>
<summary>Quiet and light - Silence, Porcelain, Linen, Arctic, Contrast-Light</summary>

<details>
<summary><a id="theme-silence"></a>Silence - full-size preview and R/Python programs</summary>

### Silence

![Installed silence theme - Python](../../man/figures/readme-14/theme-silence-python.png)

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

theme = pe.Theme(
    'silence',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme silence - python](../../man/figures/readme-14/theme-silence-python.png)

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

theme <- Theme(
  "silence"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme silence - r](../../man/figures/readme-14/theme-silence-r.png)

</details>

</details>

<details>
<summary><a id="theme-porcelain"></a>Porcelain - full-size preview and R/Python programs</summary>

### Porcelain

![Installed porcelain theme - Python](../../man/figures/readme-14/theme-porcelain-python.png)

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

theme = pe.Theme(
    'porcelain',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme porcelain - python](../../man/figures/readme-14/theme-porcelain-python.png)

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

theme <- Theme(
  "porcelain"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme porcelain - r](../../man/figures/readme-14/theme-porcelain-r.png)

</details>

</details>

<details>
<summary><a id="theme-linen"></a>Linen - full-size preview and R/Python programs</summary>

### Linen

![Installed linen theme - Python](../../man/figures/readme-14/theme-linen-python.png)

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

theme = pe.Theme(
    'linen',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme linen - python](../../man/figures/readme-14/theme-linen-python.png)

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

theme <- Theme(
  "linen"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme linen - r](../../man/figures/readme-14/theme-linen-r.png)

</details>

</details>

<details>
<summary><a id="theme-arctic"></a>Arctic - full-size preview and R/Python programs</summary>

### Arctic

![Installed arctic theme - Python](../../man/figures/readme-14/theme-arctic-python.png)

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

theme = pe.Theme(
    'arctic',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme arctic - python](../../man/figures/readme-14/theme-arctic-python.png)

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

theme <- Theme(
  "arctic"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme arctic - r](../../man/figures/readme-14/theme-arctic-r.png)

</details>

</details>

<details>
<summary><a id="theme-contrast-light"></a>Contrast-Light - full-size preview and R/Python programs</summary>

### Contrast-Light

![Installed contrast-light theme - Python](../../man/figures/readme-14/theme-contrast-light-python.png)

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

theme = pe.Theme(
    'contrast-light',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme contrast-light - python](../../man/figures/readme-14/theme-contrast-light-python.png)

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

theme <- Theme(
  "contrast-light"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme contrast-light - r](../../man/figures/readme-14/theme-contrast-light-r.png)

</details>

</details>

</details>

<a id="theme-collection-dark"></a>
<details>
<summary>Dark and high contrast - Graphite, Slate, Velvet, Ember, Circuit, Contrast-Dark</summary>

<details>
<summary><a id="theme-graphite"></a>Graphite - full-size preview and R/Python programs</summary>

### Graphite

![Installed graphite theme - Python](../../man/figures/readme-14/theme-graphite-python.png)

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

theme = pe.Theme(
    'graphite',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme graphite - python](../../man/figures/readme-14/theme-graphite-python.png)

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

theme <- Theme(
  "graphite"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme graphite - r](../../man/figures/readme-14/theme-graphite-r.png)

</details>

</details>

<details>
<summary><a id="theme-slate"></a>Slate - full-size preview and R/Python programs</summary>

### Slate

![Installed slate theme - Python](../../man/figures/readme-14/theme-slate-python.png)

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

theme = pe.Theme(
    'slate',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme slate - python](../../man/figures/readme-14/theme-slate-python.png)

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

theme <- Theme(
  "slate"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme slate - r](../../man/figures/readme-14/theme-slate-r.png)

</details>

</details>

<details>
<summary><a id="theme-velvet"></a>Velvet - full-size preview and R/Python programs</summary>

### Velvet

![Installed velvet theme - Python](../../man/figures/readme-14/theme-velvet-python.png)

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

theme = pe.Theme(
    'velvet',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme velvet - python](../../man/figures/readme-14/theme-velvet-python.png)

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

theme <- Theme(
  "velvet"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme velvet - r](../../man/figures/readme-14/theme-velvet-r.png)

</details>

</details>

<details>
<summary><a id="theme-ember"></a>Ember - full-size preview and R/Python programs</summary>

### Ember

![Installed ember theme - Python](../../man/figures/readme-14/theme-ember-python.png)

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

theme = pe.Theme(
    'ember',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme ember - python](../../man/figures/readme-14/theme-ember-python.png)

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

theme <- Theme(
  "ember"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme ember - r](../../man/figures/readme-14/theme-ember-r.png)

</details>

</details>

<details>
<summary><a id="theme-circuit"></a>Circuit - full-size preview and R/Python programs</summary>

### Circuit

![Installed circuit theme - Python](../../man/figures/readme-14/theme-circuit-python.png)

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

theme = pe.Theme(
    'circuit',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme circuit - python](../../man/figures/readme-14/theme-circuit-python.png)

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

theme <- Theme(
  "circuit"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme circuit - r](../../man/figures/readme-14/theme-circuit-r.png)

</details>

</details>

<details>
<summary><a id="theme-contrast-dark"></a>Contrast-Dark - full-size preview and R/Python programs</summary>

### Contrast-Dark

![Installed contrast-dark theme - Python](../../man/figures/readme-14/theme-contrast-dark-python.png)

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

theme = pe.Theme(
    'contrast-dark',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme contrast-dark - python](../../man/figures/readme-14/theme-contrast-dark-python.png)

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

theme <- Theme(
  "contrast-dark"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme contrast-dark - r](../../man/figures/readme-14/theme-contrast-dark-r.png)

</details>

</details>

</details>

<a id="theme-collection-expressive"></a>
<details>
<summary>Expressive and graphic - Signal, Swiss, Bauhaus, Orchid</summary>

<details>
<summary><a id="theme-signal"></a>Signal - full-size preview and R/Python programs</summary>

### Signal

![Installed signal theme - Python](../../man/figures/readme-14/theme-signal-python.png)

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

theme = pe.Theme(
    'signal',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme signal - python](../../man/figures/readme-14/theme-signal-python.png)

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

theme <- Theme(
  "signal"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme signal - r](../../man/figures/readme-14/theme-signal-r.png)

</details>

</details>

<details>
<summary><a id="theme-swiss"></a>Swiss - full-size preview and R/Python programs</summary>

### Swiss

![Installed swiss theme - Python](../../man/figures/readme-14/theme-swiss-python.png)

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

theme = pe.Theme(
    'swiss',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme swiss - python](../../man/figures/readme-14/theme-swiss-python.png)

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

theme <- Theme(
  "swiss"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme swiss - r](../../man/figures/readme-14/theme-swiss-r.png)

</details>

</details>

<details>
<summary><a id="theme-bauhaus"></a>Bauhaus - full-size preview and R/Python programs</summary>

### Bauhaus

![Installed bauhaus theme - Python](../../man/figures/readme-14/theme-bauhaus-python.png)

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

theme = pe.Theme(
    'bauhaus',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme bauhaus - python](../../man/figures/readme-14/theme-bauhaus-python.png)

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

theme <- Theme(
  "bauhaus"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme bauhaus - r](../../man/figures/readme-14/theme-bauhaus-r.png)

</details>

</details>

<details>
<summary><a id="theme-orchid"></a>Orchid - full-size preview and R/Python programs</summary>

### Orchid

![Installed orchid theme - Python](../../man/figures/readme-14/theme-orchid-python.png)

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

theme = pe.Theme(
    'orchid',
)

print(theme.inspect())

main = pe.Areas(
    sales,
    x='month',
    y=['amount', 'plan'],
    theme=theme,
    height=460,
)

bars = pe.Bars(
    sales,
    x='month',
    y='amount',
    theme=theme,
    height=460,
)

points = pe.Points(
    sales,
    x='amount',
    y='plan',
    theme=theme,
    height=460,
)

chart = pe.Display(
    {'main': main, 'bars': bars, 'points': points},
    layout=['main main', 'bars points'],
    breakpoints=pe.ComponentsParams(
        pe.DisplayBreakpointParams(
            max_width=700,
            layout=['main', 'bars', 'points'],
        ),
    ),
    row_height=460,
)
```

![Theme orchid - python](../../man/figures/readme-14/theme-orchid-python.png)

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

theme <- Theme(
  "orchid"
)

print(theme)

main <- Areas(
  sales,
  x = "month",
  y = c("amount", "plan"),
  theme = theme,
  height = 460
)

bars <- Bars(
  sales,
  x = "month",
  y = "amount",
  theme = theme,
  height = 460
)

points <- Points(
  sales,
  x = "amount",
  y = "plan",
  theme = theme,
  height = 460
)

chart <- Display(
  list(
    main = main,
    bars = bars,
    points = points
  ),
  layout = c("main main", "bars points"),
  breakpoints = ComponentsParams(
    DisplayBreakpointParams(
      max_width = 700L,
      layout = c("main", "bars", "points")
    )
  ),
  row_height = 460
)
```

![Theme orchid - r](../../man/figures/readme-14/theme-orchid-r.png)

</details>

</details>

</details>

### Theme inheritance and targeted overrides

Derive a value with `Theme("research", extends=Theme("studio"), ...)`, save it, reopen it, and reuse that value. Custom themes do not create global registrations. Exact named targets change one series while preserving supplied observations.

<details>
<summary>Python / Polars - inherit, override, save and reuse</summary>

```python
import plotengine as pe

import polars as pl

from pathlib import Path

from tempfile import TemporaryDirectory

data = pl.DataFrame(
    {
        'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
        'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0],
        'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0],
    },
)

print(data)

base = pe.Theme(
    'studio',
)

research = pe.Theme(
    'research',
    extends=base,
    LineStyleParams=pe.LineStyleParams(
        width=4,
    ),
    TitleParams=pe.TitleParams(
        TextStyleParams=pe.TextStyleParams(
            fontSize=24,
            fontFamily='Georgia, serif',
        ),
    ),
)

print(research.inspect())

with TemporaryDirectory() as directory:
    path = Path(directory) / 'research.json'
    pe.Save(research, path)
    restored = pe.Open(path)

chart = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=base,
)

customized = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=restored,
)

customized = pe.Update(
    customized,
    SeriesParams=pe.SeriesParams(
        target='Comparison',
        LineStyleParams=pe.LineStyleParams(
            type='dashed',
            width=2,
        ),
    ),
)

chart = pe.Display(
    {'Inherited': chart, 'Targeted': customized},
    columns=2,
)
```

![Inheritance and targeted override - python](../../man/figures/readme-14/theme-inheritance-python.png)

</details>

<details>
<summary>R / data.table - inherit, override, save and reuse</summary>

```r
library(PlotEngine)

library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  Observed = c(24, 32, 29, 45, 48, 58),
  Comparison = c(27, 29, 36, 39, 47, 52)
)

print(data)

base <- Theme(
  "studio"
)

research <- Theme(
  "research",
  extends = base,
  LineStyleParams = LineStyleParams(
    width = 4
  ),
  TitleParams = TitleParams(
    TextStyleParams = TextStyleParams(
      fontSize = 24,
      fontFamily = "Georgia, serif"
    )
  )
)

print(research)

path <- tempfile(
  fileext = ".json"
)

Save(
  research,
  path
)

restored <- Open(
  path
)

chart <- Lines(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = base
)

customized <- Lines(
  data,
  x = "Month",
  y = c("Observed", "Comparison"),
  theme = restored
)

customized <- Update(
  customized,
  SeriesParams = SeriesParams(
    target = "Comparison",
    LineStyleParams = LineStyleParams(
      type = "dashed",
      width = 2
    )
  )
)

chart <- Display(
  list(
    Inherited = chart,
    Targeted = customized
  ),
  columns = 2
)
```

![Inheritance and targeted override - r](../../man/figures/readme-14/theme-inheritance-r.png)

</details>
