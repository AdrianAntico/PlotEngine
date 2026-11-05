# PlotEngine

**Supplied data. Distinctive visual worlds. Canonical typed ECharts control.**

R with data.table. Python with Polars. Your observations, intervals and identities stay supplied.

[33-family atlas](#chart-atlas) Ãƒâ€šÃ‚Â· [Start here](#start-here) Ãƒâ€šÃ‚Â· [32 themes](#themes) Ãƒâ€šÃ‚Â· [Compose and explore](#compose-and-explore) Ãƒâ€šÃ‚Â· [API guide](docs/PUBLIC-API-WORKFLOWS.md) Ãƒâ€šÃ‚Â· [Reference](API.md) Ãƒâ€šÃ‚Â· [Verified scope](PLOTENGINE-API-CONSISTENCY.md)

[Configure one series or dozens](#configure-one-series-or-dozens)

## Chart atlas

Choose a chart. Every tile opens defaults, typed customization and complete executable R/Python source.

### Follow measurements and compare categories

|   |   |   |
| --- | --- | --- |
| **[Areas](GALLERY.md#areas)**<br>[![Areas](man/figures/plotengine-atlas/areas-customized-python.png)](GALLERY.md#areas)<br>[Constructor](GALLERY.md#areas-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#areas-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/areas.R) / [Python](inst/examples/plotengine/atlas/areas.py) | **[Lines](GALLERY.md#lines)**<br>[![Lines](man/figures/plotengine-atlas/lines-customized-python.png)](GALLERY.md#lines)<br>[Constructor](GALLERY.md#lines-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#lines-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/lines.R) / [Python](inst/examples/plotengine/atlas/lines.py) | **[Bars](GALLERY.md#bars)**<br>[![Bars](man/figures/plotengine-atlas/bars-customized-python.png)](GALLERY.md#bars)<br>[Constructor](GALLERY.md#bars-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#bars-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/bars.R) / [Python](inst/examples/plotengine/atlas/bars.py) |
| **[Points](GALLERY.md#points)**<br>[![Points](man/figures/plotengine-atlas/points-customized-python.png)](GALLERY.md#points)<br>[Constructor](GALLERY.md#points-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#points-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/points.R) / [Python](inst/examples/plotengine/atlas/points.py) | **[Candles](GALLERY.md#candles)**<br>[![Candles](man/figures/plotengine-atlas/candles-customized-python.png)](GALLERY.md#candles)<br>[Constructor](GALLERY.md#candles-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#candles-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/candles.R) / [Python](inst/examples/plotengine/atlas/candles.py) | **[Calendar](GALLERY.md#calendar)**<br>[![Calendar](man/figures/plotengine-atlas/calendar-customized-python.png)](GALLERY.md#calendar)<br>[Constructor](GALLERY.md#calendar-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#calendar-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/calendar.R) / [Python](inst/examples/plotengine/atlas/calendar.py) |
| **[Pie](GALLERY.md#pie)**<br>[![Pie](man/figures/plotengine-atlas/pie-customized-python.png)](GALLERY.md#pie)<br>[Constructor](GALLERY.md#pie-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#pie-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/pie.R) / [Python](inst/examples/plotengine/atlas/pie.py) |  |  |

### Read supplied distributions and evidence

|   |   |   |
| --- | --- | --- |
| **[Histogram](GALLERY.md#histogram)**<br>[![Histogram](man/figures/plotengine-atlas/histogram-customized-python.png)](GALLERY.md#histogram)<br>[Constructor](GALLERY.md#histogram-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#histogram-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/histogram.R) / [Python](inst/examples/plotengine/atlas/histogram.py) | **[Boxes](GALLERY.md#boxes)**<br>[![Boxes](man/figures/plotengine-atlas/boxes-customized-python.png)](GALLERY.md#boxes)<br>[Constructor](GALLERY.md#boxes-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#boxes-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/boxes.R) / [Python](inst/examples/plotengine/atlas/boxes.py) | **[Distribution](GALLERY.md#distribution)**<br>[![Distribution](man/figures/plotengine-atlas/distribution-customized-python.png)](GALLERY.md#distribution)<br>[Constructor](GALLERY.md#distribution-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#distribution-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/distribution.R) / [Python](inst/examples/plotengine/atlas/distribution.py) |
| **[Diagnostics](GALLERY.md#diagnostics)**<br>[![Diagnostics](man/figures/plotengine-atlas/diagnostics-customized-python.png)](GALLERY.md#diagnostics)<br>[Constructor](GALLERY.md#diagnostics-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#diagnostics-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/diagnostics.R) / [Python](inst/examples/plotengine/atlas/diagnostics.py) | **[Forest](GALLERY.md#forest)**<br>[![Forest](man/figures/plotengine-atlas/forest-customized-python.png)](GALLERY.md#forest)<br>[Constructor](GALLERY.md#forest-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#forest-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/forest.R) / [Python](inst/examples/plotengine/atlas/forest.py) | **[Gauge](GALLERY.md#gauge)**<br>[![Gauge](man/figures/plotengine-atlas/gauge-customized-python.png)](GALLERY.md#gauge)<br>[Constructor](GALLERY.md#gauge-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#gauge-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/gauge.R) / [Python](inst/examples/plotengine/atlas/gauge.py) |
| **[Funnel](GALLERY.md#funnel)**<br>[![Funnel](man/figures/plotengine-atlas/funnel-customized-python.png)](GALLERY.md#funnel)<br>[Constructor](GALLERY.md#funnel-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#funnel-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/funnel.R) / [Python](inst/examples/plotengine/atlas/funnel.py) |  |  |

### Explore multivariate and scientific geometry

|   |   |   |
| --- | --- | --- |
| **[Heatmap](GALLERY.md#heatmap)**<br>[![Heatmap](man/figures/plotengine-atlas/heatmap-customized-python.png)](GALLERY.md#heatmap)<br>[Constructor](GALLERY.md#heatmap-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#heatmap-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/heatmap.R) / [Python](inst/examples/plotengine/atlas/heatmap.py) | **[Parallel](GALLERY.md#parallel)**<br>[![Parallel](man/figures/plotengine-atlas/parallel-customized-python.png)](GALLERY.md#parallel)<br>[Constructor](GALLERY.md#parallel-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#parallel-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/parallel.R) / [Python](inst/examples/plotengine/atlas/parallel.py) | **[Radar](GALLERY.md#radar)**<br>[![Radar](man/figures/plotengine-atlas/radar-customized-python.png)](GALLERY.md#radar)<br>[Constructor](GALLERY.md#radar-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#radar-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/radar.R) / [Python](inst/examples/plotengine/atlas/radar.py) |
| **[Ternary](GALLERY.md#ternary)**<br>[![Ternary](man/figures/plotengine-atlas/ternary-customized-python.png)](GALLERY.md#ternary)<br>[Constructor](GALLERY.md#ternary-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#ternary-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/ternary.R) / [Python](inst/examples/plotengine/atlas/ternary.py) | **[Surface3D](GALLERY.md#surface3d)**<br>[![Surface3D](man/figures/plotengine-atlas/surface3d-customized-python.png)](GALLERY.md#surface3d)<br>[Constructor](GALLERY.md#surface3d-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#surface3d-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/surface3d.R) / [Python](inst/examples/plotengine/atlas/surface3d.py) | **[SurfaceViews](GALLERY.md#surfaceviews)**<br>[![SurfaceViews](man/figures/plotengine-atlas/surfaceviews-customized-python.png)](GALLERY.md#surfaceviews)<br>[Constructor](GALLERY.md#surfaceviews-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#surfaceviews-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/surfaceviews.R) / [Python](inst/examples/plotengine/atlas/surfaceviews.py) |
| **[Points3D](GALLERY.md#points3d)**<br>[![Points3D](man/figures/plotengine-atlas/points3d-customized-python.png)](GALLERY.md#points3d)<br>[Constructor](GALLERY.md#points3d-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#points3d-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/points3d.R) / [Python](inst/examples/plotengine/atlas/points3d.py) | **[Path3D](GALLERY.md#path3d)**<br>[![Path3D](man/figures/plotengine-atlas/path3d-customized-python.png)](GALLERY.md#path3d)<br>[Constructor](GALLERY.md#path3d-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#path3d-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/path3d.R) / [Python](inst/examples/plotengine/atlas/path3d.py) | **[Bar3D](GALLERY.md#bar3d)**<br>[![Bar3D](man/figures/plotengine-atlas/bar3d-customized-python.png)](GALLERY.md#bar3d)<br>[Constructor](GALLERY.md#bar3d-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#bar3d-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/bar3d.R) / [Python](inst/examples/plotengine/atlas/bar3d.py) |
| **[Vectors](GALLERY.md#vectors)**<br>[![Vectors](man/figures/plotengine-atlas/vectors-customized-python.png)](GALLERY.md#vectors)<br>[Constructor](GALLERY.md#vectors-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#vectors-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/vectors.R) / [Python](inst/examples/plotengine/atlas/vectors.py) | **[Vectors3D](GALLERY.md#vectors3d)**<br>[![Vectors3D](man/figures/plotengine-atlas/vectors3d-customized-python.png)](GALLERY.md#vectors3d)<br>[Constructor](GALLERY.md#vectors3d-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#vectors3d-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/vectors3d.R) / [Python](inst/examples/plotengine/atlas/vectors3d.py) |  |

### Trace relationships and hierarchies

|   |   |   |
| --- | --- | --- |
| **[Network](GALLERY.md#network)**<br>[![Network](man/figures/plotengine-atlas/network-customized-python.png)](GALLERY.md#network)<br>[Constructor](GALLERY.md#network-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#network-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/network.R) / [Python](inst/examples/plotengine/atlas/network.py) | **[Sankey](GALLERY.md#sankey)**<br>[![Sankey](man/figures/plotengine-atlas/sankey-customized-python.png)](GALLERY.md#sankey)<br>[Constructor](GALLERY.md#sankey-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#sankey-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/sankey.R) / [Python](inst/examples/plotengine/atlas/sankey.py) | **[Chord](GALLERY.md#chord)**<br>[![Chord](man/figures/plotengine-atlas/chord-customized-python.png)](GALLERY.md#chord)<br>[Constructor](GALLERY.md#chord-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#chord-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/chord.R) / [Python](inst/examples/plotengine/atlas/chord.py) |
| **[Tree](GALLERY.md#tree)**<br>[![Tree](man/figures/plotengine-atlas/tree-customized-python.png)](GALLERY.md#tree)<br>[Constructor](GALLERY.md#tree-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#tree-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/tree.R) / [Python](inst/examples/plotengine/atlas/tree.py) | **[Treemap](GALLERY.md#treemap)**<br>[![Treemap](man/figures/plotengine-atlas/treemap-customized-python.png)](GALLERY.md#treemap)<br>[Constructor](GALLERY.md#treemap-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#treemap-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/treemap.R) / [Python](inst/examples/plotengine/atlas/treemap.py) | **[Sunburst](GALLERY.md#sunburst)**<br>[![Sunburst](man/figures/plotengine-atlas/sunburst-customized-python.png)](GALLERY.md#sunburst)<br>[Constructor](GALLERY.md#sunburst-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#sunburst-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/sunburst.R) / [Python](inst/examples/plotengine/atlas/sunburst.py) |
| **[Scene](GALLERY.md#scene)**<br>[![Scene](man/figures/plotengine-atlas/scene-customized-python.png)](GALLERY.md#scene)<br>[Constructor](GALLERY.md#scene-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#scene-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/scene.R) / [Python](inst/examples/plotengine/atlas/scene.py) | **[Transitions](GALLERY.md#transitions)**<br>[![Transitions](man/figures/plotengine-atlas/transitions-customized-python.png)](GALLERY.md#transitions)<br>[Constructor](GALLERY.md#transitions-constructor) Ãƒâ€šÃ‚Â· [Customize](GALLERY.md#transitions-customize) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/transitions.R) / [Python](inst/examples/plotengine/atlas/transitions.py) |  |

## Configure one series or dozens

Copy `series` from `Update`, then `lineStyle` from `series`. Each property resolves independently. Scalars broadcast, unnamed vectors require every target, and named values change only those targets. Subsequent Updates retain everything omitted.

### Single-series customization

<details><summary>R - complete executable example</summary>

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = "Revenue",
    lineStyle = lineStyle(
      width = 4
    )
  )
)

print(PlotOption(chart))
```

</details>

<details><summary>Python - complete executable example</summary>

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    series=pe.series(
        target="Revenue",
        lineStyle=pe.lineStyle(
            width=4,
        ),
    ),
)

print(pe.PlotOption(chart))
```

</details>

### Scalar broadcast

<details><summary>R - complete executable example</summary>

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = 3
    )
  )
)

print(PlotOption(chart))
```

</details>

<details><summary>Python - complete executable example</summary>

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width=3,
        ),
    ),
)

print(pe.PlotOption(chart))
```

</details>

### Complete positional settings with mixed property modes

<details><summary>R - complete executable example</summary>

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = c(4, 2, 3),
      type = c(Costs = "dashed"),
      opacity = 0.8
    )
  )
)

print(PlotOption(chart))
```

</details>

<details><summary>Python - complete executable example</summary>

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width=[4, 2, 3],
            type={"Costs": "dashed"},
            opacity=0.8,
        ),
    ),
)

print(pe.PlotOption(chart))
```

</details>

### Selective named settings

<details><summary>R - complete executable example</summary>

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = c(Costs = 2),
      type = c(Revenue = "solid", Profit = "dashed")
    )
  )
)

print(PlotOption(chart))
```

</details>

<details><summary>Python - complete executable example</summary>

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width={"Costs": 2},
            type={"Revenue": "solid", "Profit": "dashed"},
        ),
    ),
)

print(pe.PlotOption(chart))
```

</details>

### Successive Updates retain earlier properties

<details><summary>R - complete executable example</summary>

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = "Revenue",
    lineStyle = lineStyle(
      width = 4
    )
  )
)
chart <- Update(
  chart,
  series = series(
    target = "Costs",
    lineStyle = lineStyle(
      width = 2
    )
  )
)
chart <- Update(
  chart,
  series = series(
    target = "Costs",
    lineStyle = lineStyle(
      type = "dashed"
    )
  )
)

print(PlotOption(chart))
```

</details>

<details><summary>Python - complete executable example</summary>

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    series=pe.series(
        target="Revenue",
        lineStyle=pe.lineStyle(
            width=4,
        ),
    ),
)
chart = pe.Update(
    chart,
    series=pe.series(
        target="Costs",
        lineStyle=pe.lineStyle(
            width=2,
        ),
    ),
)
chart = pe.Update(
    chart,
    series=pe.series(
        target="Costs",
        lineStyle=pe.lineStyle(
            type="dashed",
        ),
    ),
)

print(pe.PlotOption(chart))
```

</details>

### Named settings, save, reopen and continue

<details><summary>R - complete executable example</summary>

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = c(Costs = 2),
      type = c(Revenue = "solid", Profit = "dashed")
    )
  )
)
path <- tempfile(fileext = ".rds")
Save(
  chart = chart,
  path = path
)
chart <- Open(
  path = path
)
chart <- Update(
  chart,
  series = series(
    target = "Costs",
    lineStyle = lineStyle(
      opacity = 0.7
    )
  )
)

print(PlotOption(chart))
```

</details>

<details><summary>Python - complete executable example</summary>

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width={"Costs": 2},
            type={"Revenue": "solid", "Profit": "dashed"},
        ),
    ),
)
with TemporaryDirectory() as directory:
    path = Path(directory) / "revenue.json"
    pe.Save(
        chart=chart,
        path=path,
    )
    chart = pe.Open(
        path=path,
    )
chart = pe.Update(
    chart,
    series=pe.series(
        target="Costs",
        lineStyle=pe.lineStyle(
            opacity=0.7,
        ),
    ),
)

print(pe.PlotOption(chart))
```

</details>

### Native arrays and explicit clearing

A native `symbolSize=[8,12]` (R `c(8,12)`) remains one two-dimensional size. Use `symbolSize=perTarget(values=[[8,12],[9,13]])` (R `perTarget(values=list(c(8,12),c(9,13)))`) for distinct native sizes on two targets. The same explicit representation supports arrays, gradients, callbacks and other structured native values; their native schema is still validated. Native data/coordinate/dimension arrays are never implicitly expanded.

Omission inherits. Python `width={"Costs": None}` or R `width=perTarget(values=list(Costs=NULL))` explicitly clears Costs alone. R uses a value list here because `c(Costs=NULL)` discards that entry before the constructor can inspect it. Empty or mixed/duplicated names and incorrect lengths refuse. Single-target configurations keep their native meanings; unresolved per-target values require an explicit multiple-target selector.

Ordinary R live charts can use `Snapshot(live)` after `State(live)` reports the latest request genuinely painted and no sends remain pending. Save the captured value with `Save`; frame players additionally require an acknowledged paused collection. Capture restores the retained recipe and observed selected roots, not unretained native edits, camera or zoom.

Targets are exact stable ids or unambiguous names. Two aliases resolving to one series refuse. Positional assignments are resolved once against the declared identities before admission and retained as native patches, never as instructions to reassign after reordering. Duplicate Python dictionary keys cannot be recovered after Python itself has collapsed them; use distinct dictionary keys.

Singleton components and common chart-level styling do not acquire a second vector authority. Use target-aware `series(...)` for per-series settings. Repeated components without a multiple-target selector retain their existing native interface.

## Start here

Create a chart from supplied columns. No session, registration or configuration object is required. Nocturne is the default.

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

<details open><summary>Python</summary>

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

### Three levels, one vocabulary

1. **Create:** `Lines`, `Forest`, `Surface3D` and the other supplied-data constructors.
2. **Customize:** explicit typed `title`, `lineStyle`, `axis`, `series` and nested native components. Your IDE exposes their signatures.
3. **Author native detail:** `NativeChart` and typed ECharts configuration for independently configurable series, axes, materials, lights and cameras.

Use `Update` for an existing chart, targeted composition panel or live handle. Explicit caller configuration outranks generated defaults. Native component retirement uses `replaceMerge`; clearing live media/options requires explicit full replacement.

[Ten self-contained bilingual workflows](docs/PUBLIC-API-WORKFLOWS.md) cover multiple Y columns, multiple axes, mixed typed layers, targeted series edits, composition and persistence.

## Themes

The same observations and three-panel composition under every maintained theme, with explicit 460px child viewports. R retains its required provenance and unit context; native host geometry is recorded separately. Open a tile for full R/Python renders and executable source.

|   |   |   |   |
| --- | --- | --- | --- |
| **[studio](THEMES.md#studio)**<br>[![studio](man/figures/plotengine-atlas/studio-theme-python.png)](THEMES.md#studio) | **[nocturne](THEMES.md#nocturne)**<br>[![nocturne](man/figures/plotengine-atlas/nocturne-theme-python.png)](THEMES.md#nocturne) | **[editorial](THEMES.md#editorial)**<br>[![editorial](man/figures/plotengine-atlas/editorial-theme-python.png)](THEMES.md#editorial) | **[aurora](THEMES.md#aurora)**<br>[![aurora](man/figures/plotengine-atlas/aurora-theme-python.png)](THEMES.md#aurora) |
| **[copper](THEMES.md#copper)**<br>[![copper](man/figures/plotengine-atlas/copper-theme-python.png)](THEMES.md#copper) | **[ink](THEMES.md#ink)**<br>[![ink](man/figures/plotengine-atlas/ink-theme-python.png)](THEMES.md#ink) | **[laboratory](THEMES.md#laboratory)**<br>[![laboratory](man/figures/plotengine-atlas/laboratory-theme-python.png)](THEMES.md#laboratory) | **[fieldnotes](THEMES.md#fieldnotes)**<br>[![fieldnotes](man/figures/plotengine-atlas/fieldnotes-theme-python.png)](THEMES.md#fieldnotes) |
| **[blueprint](THEMES.md#blueprint)**<br>[![blueprint](man/figures/plotengine-atlas/blueprint-theme-python.png)](THEMES.md#blueprint) | **[observatory](THEMES.md#observatory)**<br>[![observatory](man/figures/plotengine-atlas/observatory-theme-python.png)](THEMES.md#observatory) | **[clinical](THEMES.md#clinical)**<br>[![clinical](man/figures/plotengine-atlas/clinical-theme-python.png)](THEMES.md#clinical) | **[journal](THEMES.md#journal)**<br>[![journal](man/figures/plotengine-atlas/journal-theme-python.png)](THEMES.md#journal) |
| **[gazette](THEMES.md#gazette)**<br>[![gazette](man/figures/plotengine-atlas/gazette-theme-python.png)](THEMES.md#gazette) | **[folio](THEMES.md#folio)**<br>[![folio](man/figures/plotengine-atlas/folio-theme-python.png)](THEMES.md#folio) | **[atlas](THEMES.md#atlas)**<br>[![atlas](man/figures/plotengine-atlas/atlas-theme-python.png)](THEMES.md#atlas) | **[letterpress](THEMES.md#letterpress)**<br>[![letterpress](man/figures/plotengine-atlas/letterpress-theme-python.png)](THEMES.md#letterpress) |
| **[contrast-light](THEMES.md#contrast-light)**<br>[![contrast-light](man/figures/plotengine-atlas/contrast-light-theme-python.png)](THEMES.md#contrast-light) | **[contrast-dark](THEMES.md#contrast-dark)**<br>[![contrast-dark](man/figures/plotengine-atlas/contrast-dark-theme-python.png)](THEMES.md#contrast-dark) | **[signal](THEMES.md#signal)**<br>[![signal](man/figures/plotengine-atlas/signal-theme-python.png)](THEMES.md#signal) | **[vellum](THEMES.md#vellum)**<br>[![vellum](man/figures/plotengine-atlas/vellum-theme-python.png)](THEMES.md#vellum) |
| **[swiss](THEMES.md#swiss)**<br>[![swiss](man/figures/plotengine-atlas/swiss-theme-python.png)](THEMES.md#swiss) | **[graphite](THEMES.md#graphite)**<br>[![graphite](man/figures/plotengine-atlas/graphite-theme-python.png)](THEMES.md#graphite) | **[silence](THEMES.md#silence)**<br>[![silence](man/figures/plotengine-atlas/silence-theme-python.png)](THEMES.md#silence) | **[porcelain](THEMES.md#porcelain)**<br>[![porcelain](man/figures/plotengine-atlas/porcelain-theme-python.png)](THEMES.md#porcelain) |
| **[linen](THEMES.md#linen)**<br>[![linen](man/figures/plotengine-atlas/linen-theme-python.png)](THEMES.md#linen) | **[arctic](THEMES.md#arctic)**<br>[![arctic](man/figures/plotengine-atlas/arctic-theme-python.png)](THEMES.md#arctic) | **[slate](THEMES.md#slate)**<br>[![slate](man/figures/plotengine-atlas/slate-theme-python.png)](THEMES.md#slate) | **[velvet](THEMES.md#velvet)**<br>[![velvet](man/figures/plotengine-atlas/velvet-theme-python.png)](THEMES.md#velvet) |
| **[ember](THEMES.md#ember)**<br>[![ember](man/figures/plotengine-atlas/ember-theme-python.png)](THEMES.md#ember) | **[circuit](THEMES.md#circuit)**<br>[![circuit](man/figures/plotengine-atlas/circuit-theme-python.png)](THEMES.md#circuit) | **[bauhaus](THEMES.md#bauhaus)**<br>[![bauhaus](man/figures/plotengine-atlas/bauhaus-theme-python.png)](THEMES.md#bauhaus) | **[orchid](THEMES.md#orchid)**<br>[![orchid](man/figures/plotengine-atlas/orchid-theme-python.png)](THEMES.md#orchid) |

Start with `Theme("nocturne")`, derive an immutable value with typed overrides, inspect it, then `Save` / `Open` and reuse it across families. There is no global registration step. [Inheritance, targeted overrides and portable themes](THEMES.md#inspect-derive-save-and-reuse).

## Compose and explore

Assemble independent charts with `Display`: automatic grids, asymmetric bento layouts, nested boards, tabs and sections. Target a panel with `Update(view=...)`; supported linked selection uses explicitly supplied identities.

[Composition examples](docs/PUBLIC-API-WORKFLOWS.md#9-compose-multiple-charts) Ãƒâ€šÃ‚Â· [Multiple axes and layers](docs/PUBLIC-API-WORKFLOWS.md) Ãƒâ€šÃ‚Â· [Supplied-state World: Python](inst/examples/plotengine/atlas/lifecycle/world.py) / [R](inst/examples/plotengine/atlas/lifecycle/world.R)

World and Evolution traverse supplied states and scenarios. A position is not automatically calendar time. Scientific intervals retain their supplied meaning; a distribution mass is not a confidence interval. Captures record the last acknowledged native-painted scientific position, not an atomic camera, zoom or browser-focus snapshot.

|   |   |
| --- | --- |
| ![python: supplied states and reversible scenarios](man/figures/plotengine-atlas/world-python.gif) | ![R: supplied states and reversible scenarios](man/figures/plotengine-atlas/world-R.gif) |

## Keep editing

`Save` preserves editable charts and compositions. `Open` returns an editable value; `Export` produces the native browser artifact. A portable file does not authorize executable callbacks. Safe data-only export and interactive native charts have distinct contracts.

[Save/Open/Export](docs/PUBLIC-API-WORKFLOWS.md#10-save-and-export-results) Ãƒâ€šÃ‚Â· [API and language details](API.md) Ãƒâ€šÃ‚Â· [Representation contract](CONTRACT.md)

## Measured scope

The R 200-full-replacement workload is measured through real native completion, with source-specific profiles and exact values. Current timings, complete installed test totals and bounded limitations are recorded in [API and native qualification](PLOTENGINE-API-CONSISTENCY.md). No independent readiness certification is implied.

The generated naming audit accounts for all 980 predecessor constructors, 3,200 typed public parameter/callable pairs and 3,123 native typed fields. [Copy a parameter name and call it](docs/NATIVE-NAME-CONFIGURATION.md), recursively. Shared constructors retain native context refusals. Declaration checks are distinguished from actual native execution; every GL property and union arm is not individually certified.

## Reproduce the gallery

The [build guide](docs/BUILD-VISUAL-ATLAS.md) executes complete sources against installed packages, exports editable archives, captures native browser output and checks the source-to-image chain. The [machine-readable manifest](inst/examples/plotengine/atlas/BUILD-MANIFEST.json) records source and image hashes. Historical screenshots remain in Git history and separate historical documentation; they are not used as current atlas evidence.
