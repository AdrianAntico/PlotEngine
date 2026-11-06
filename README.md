# PlotEngine

**Supplied data. Distinctive visual worlds. Canonical typed ECharts control.**

R with data.table. Python with Polars. Your observations, intervals and identities stay supplied.

[33-family atlas](#chart-atlas) / [Start here](#start-here) / [32 themes](#themes) / [Compose and explore](#compose-and-explore) / [API guide](docs/PUBLIC-API-WORKFLOWS.md) / [Reference](API.md) / [Verified scope](PLOTENGINE-API-CONSISTENCY.md)

[Configure one series or dozens](#configure-one-series-or-dozens)

## Chart atlas

Chart names open defaults and executable R/Python source. Thumbnails open full-resolution renders.

### Follow measurements and compare categories

| **[Areas](GALLERY.md#areas)**<br><a href="man/figures/plotengine-atlas/areas-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/areas-customized-python.png" alt="Areas" width="320"></a><br>[Create](GALLERY.md#areas-constructor) / [Customize](GALLERY.md#areas-customize) / [R](inst/examples/plotengine/atlas/areas.R) / [Python](inst/examples/plotengine/atlas/areas.py) | **[Lines](GALLERY.md#lines)**<br><a href="man/figures/plotengine-atlas/lines-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/lines-customized-python.png" alt="Lines" width="320"></a><br>[Create](GALLERY.md#lines-constructor) / [Customize](GALLERY.md#lines-customize) / [R](inst/examples/plotengine/atlas/lines.R) / [Python](inst/examples/plotengine/atlas/lines.py) |
| :---: | :---: |
| **[Bars](GALLERY.md#bars)**<br><a href="man/figures/plotengine-atlas/bars-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/bars-customized-python.png" alt="Bars" width="320"></a><br>[Create](GALLERY.md#bars-constructor) / [Customize](GALLERY.md#bars-customize) / [R](inst/examples/plotengine/atlas/bars.R) / [Python](inst/examples/plotengine/atlas/bars.py) | **[Points](GALLERY.md#points)**<br><a href="man/figures/plotengine-atlas/points-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/points-customized-python.png" alt="Points" width="320"></a><br>[Create](GALLERY.md#points-constructor) / [Customize](GALLERY.md#points-customize) / [R](inst/examples/plotengine/atlas/points.R) / [Python](inst/examples/plotengine/atlas/points.py) |
| **[Candles](GALLERY.md#candles)**<br><a href="man/figures/plotengine-atlas/candles-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/candles-customized-python.png" alt="Candles" width="320"></a><br>[Create](GALLERY.md#candles-constructor) / [Customize](GALLERY.md#candles-customize) / [R](inst/examples/plotengine/atlas/candles.R) / [Python](inst/examples/plotengine/atlas/candles.py) | **[Calendar](GALLERY.md#calendar)**<br><a href="man/figures/plotengine-atlas/calendar-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/calendar-customized-python.png" alt="Calendar" width="320"></a><br>[Create](GALLERY.md#calendar-constructor) / [Customize](GALLERY.md#calendar-customize) / [R](inst/examples/plotengine/atlas/calendar.R) / [Python](inst/examples/plotengine/atlas/calendar.py) |

| **[Pie](GALLERY.md#pie)**<br><a href="man/figures/plotengine-atlas/pie-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/pie-customized-python.png" alt="Pie" width="320"></a><br>[Create](GALLERY.md#pie-constructor) / [Customize](GALLERY.md#pie-customize) / [R](inst/examples/plotengine/atlas/pie.R) / [Python](inst/examples/plotengine/atlas/pie.py) |
| :---: |

### Read supplied distributions and evidence

| **[Histogram](GALLERY.md#histogram)**<br><a href="man/figures/plotengine-atlas/histogram-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/histogram-customized-python.png" alt="Histogram" width="320"></a><br>[Create](GALLERY.md#histogram-constructor) / [Customize](GALLERY.md#histogram-customize) / [R](inst/examples/plotengine/atlas/histogram.R) / [Python](inst/examples/plotengine/atlas/histogram.py) | **[Boxes](GALLERY.md#boxes)**<br><a href="man/figures/plotengine-atlas/boxes-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/boxes-customized-python.png" alt="Boxes" width="320"></a><br>[Create](GALLERY.md#boxes-constructor) / [Customize](GALLERY.md#boxes-customize) / [R](inst/examples/plotengine/atlas/boxes.R) / [Python](inst/examples/plotengine/atlas/boxes.py) |
| :---: | :---: |
| **[Distribution](GALLERY.md#distribution)**<br><a href="man/figures/plotengine-atlas/distribution-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/distribution-customized-python.png" alt="Distribution" width="320"></a><br>[Create](GALLERY.md#distribution-constructor) / [Customize](GALLERY.md#distribution-customize) / [R](inst/examples/plotengine/atlas/distribution.R) / [Python](inst/examples/plotengine/atlas/distribution.py) | **[Diagnostics](GALLERY.md#diagnostics)**<br><a href="man/figures/plotengine-atlas/diagnostics-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/diagnostics-customized-python.png" alt="Diagnostics" width="320"></a><br>[Create](GALLERY.md#diagnostics-constructor) / [Customize](GALLERY.md#diagnostics-customize) / [R](inst/examples/plotengine/atlas/diagnostics.R) / [Python](inst/examples/plotengine/atlas/diagnostics.py) |
| **[Forest](GALLERY.md#forest)**<br><a href="man/figures/plotengine-atlas/forest-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/forest-customized-python.png" alt="Forest" width="320"></a><br>[Create](GALLERY.md#forest-constructor) / [Customize](GALLERY.md#forest-customize) / [R](inst/examples/plotengine/atlas/forest.R) / [Python](inst/examples/plotengine/atlas/forest.py) | **[Gauge](GALLERY.md#gauge)**<br><a href="man/figures/plotengine-atlas/gauge-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/gauge-customized-python.png" alt="Gauge" width="320"></a><br>[Create](GALLERY.md#gauge-constructor) / [Customize](GALLERY.md#gauge-customize) / [R](inst/examples/plotengine/atlas/gauge.R) / [Python](inst/examples/plotengine/atlas/gauge.py) |

| **[Funnel](GALLERY.md#funnel)**<br><a href="man/figures/plotengine-atlas/funnel-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/funnel-customized-python.png" alt="Funnel" width="320"></a><br>[Create](GALLERY.md#funnel-constructor) / [Customize](GALLERY.md#funnel-customize) / [R](inst/examples/plotengine/atlas/funnel.R) / [Python](inst/examples/plotengine/atlas/funnel.py) |
| :---: |

### Explore multivariate and scientific geometry

| **[Heatmap](GALLERY.md#heatmap)**<br><a href="man/figures/plotengine-atlas/heatmap-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/heatmap-customized-python.png" alt="Heatmap" width="320"></a><br>[Create](GALLERY.md#heatmap-constructor) / [Customize](GALLERY.md#heatmap-customize) / [R](inst/examples/plotengine/atlas/heatmap.R) / [Python](inst/examples/plotengine/atlas/heatmap.py) | **[Parallel](GALLERY.md#parallel)**<br><a href="man/figures/plotengine-atlas/parallel-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/parallel-customized-python.png" alt="Parallel" width="320"></a><br>[Create](GALLERY.md#parallel-constructor) / [Customize](GALLERY.md#parallel-customize) / [R](inst/examples/plotengine/atlas/parallel.R) / [Python](inst/examples/plotengine/atlas/parallel.py) |
| :---: | :---: |
| **[Radar](GALLERY.md#radar)**<br><a href="man/figures/plotengine-atlas/radar-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/radar-customized-python.png" alt="Radar" width="320"></a><br>[Create](GALLERY.md#radar-constructor) / [Customize](GALLERY.md#radar-customize) / [R](inst/examples/plotengine/atlas/radar.R) / [Python](inst/examples/plotengine/atlas/radar.py) | **[Ternary](GALLERY.md#ternary)**<br><a href="man/figures/plotengine-atlas/ternary-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/ternary-customized-python.png" alt="Ternary" width="320"></a><br>[Create](GALLERY.md#ternary-constructor) / [Customize](GALLERY.md#ternary-customize) / [R](inst/examples/plotengine/atlas/ternary.R) / [Python](inst/examples/plotengine/atlas/ternary.py) |
| **[Surface3D](GALLERY.md#surface3d)**<br><a href="man/figures/plotengine-atlas/surface3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/surface3d-customized-python.png" alt="Surface3D" width="320"></a><br>[Create](GALLERY.md#surface3d-constructor) / [Customize](GALLERY.md#surface3d-customize) / [R](inst/examples/plotengine/atlas/surface3d.R) / [Python](inst/examples/plotengine/atlas/surface3d.py) | **[SurfaceViews](GALLERY.md#surfaceviews)**<br><a href="man/figures/plotengine-atlas/surfaceviews-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/surfaceviews-customized-python.png" alt="SurfaceViews" width="320"></a><br>[Create](GALLERY.md#surfaceviews-constructor) / [Customize](GALLERY.md#surfaceviews-customize) / [R](inst/examples/plotengine/atlas/surfaceviews.R) / [Python](inst/examples/plotengine/atlas/surfaceviews.py) |
| **[Points3D](GALLERY.md#points3d)**<br><a href="man/figures/plotengine-atlas/points3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/points3d-customized-python.png" alt="Points3D" width="320"></a><br>[Create](GALLERY.md#points3d-constructor) / [Customize](GALLERY.md#points3d-customize) / [R](inst/examples/plotengine/atlas/points3d.R) / [Python](inst/examples/plotengine/atlas/points3d.py) | **[Path3D](GALLERY.md#path3d)**<br><a href="man/figures/plotengine-atlas/path3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/path3d-customized-python.png" alt="Path3D" width="320"></a><br>[Create](GALLERY.md#path3d-constructor) / [Customize](GALLERY.md#path3d-customize) / [R](inst/examples/plotengine/atlas/path3d.R) / [Python](inst/examples/plotengine/atlas/path3d.py) |
| **[Bar3D](GALLERY.md#bar3d)**<br><a href="man/figures/plotengine-atlas/bar3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/bar3d-customized-python.png" alt="Bar3D" width="320"></a><br>[Create](GALLERY.md#bar3d-constructor) / [Customize](GALLERY.md#bar3d-customize) / [R](inst/examples/plotengine/atlas/bar3d.R) / [Python](inst/examples/plotengine/atlas/bar3d.py) | **[Vectors](GALLERY.md#vectors)**<br><a href="man/figures/plotengine-atlas/vectors-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/vectors-customized-python.png" alt="Vectors" width="320"></a><br>[Create](GALLERY.md#vectors-constructor) / [Customize](GALLERY.md#vectors-customize) / [R](inst/examples/plotengine/atlas/vectors.R) / [Python](inst/examples/plotengine/atlas/vectors.py) |

| **[Vectors3D](GALLERY.md#vectors3d)**<br><a href="man/figures/plotengine-atlas/vectors3d-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/vectors3d-customized-python.png" alt="Vectors3D" width="320"></a><br>[Create](GALLERY.md#vectors3d-constructor) / [Customize](GALLERY.md#vectors3d-customize) / [R](inst/examples/plotengine/atlas/vectors3d.R) / [Python](inst/examples/plotengine/atlas/vectors3d.py) |
| :---: |

### Trace relationships and hierarchies

| **[Network](GALLERY.md#network)**<br><a href="man/figures/plotengine-atlas/network-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/network-customized-python.png" alt="Network" width="320"></a><br>[Create](GALLERY.md#network-constructor) / [Customize](GALLERY.md#network-customize) / [R](inst/examples/plotengine/atlas/network.R) / [Python](inst/examples/plotengine/atlas/network.py) | **[Sankey](GALLERY.md#sankey)**<br><a href="man/figures/plotengine-atlas/sankey-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/sankey-customized-python.png" alt="Sankey" width="320"></a><br>[Create](GALLERY.md#sankey-constructor) / [Customize](GALLERY.md#sankey-customize) / [R](inst/examples/plotengine/atlas/sankey.R) / [Python](inst/examples/plotengine/atlas/sankey.py) |
| :---: | :---: |
| **[Chord](GALLERY.md#chord)**<br><a href="man/figures/plotengine-atlas/chord-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/chord-customized-python.png" alt="Chord" width="320"></a><br>[Create](GALLERY.md#chord-constructor) / [Customize](GALLERY.md#chord-customize) / [R](inst/examples/plotengine/atlas/chord.R) / [Python](inst/examples/plotengine/atlas/chord.py) | **[Tree](GALLERY.md#tree)**<br><a href="man/figures/plotengine-atlas/tree-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/tree-customized-python.png" alt="Tree" width="320"></a><br>[Create](GALLERY.md#tree-constructor) / [Customize](GALLERY.md#tree-customize) / [R](inst/examples/plotengine/atlas/tree.R) / [Python](inst/examples/plotengine/atlas/tree.py) |
| **[Treemap](GALLERY.md#treemap)**<br><a href="man/figures/plotengine-atlas/treemap-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/treemap-customized-python.png" alt="Treemap" width="320"></a><br>[Create](GALLERY.md#treemap-constructor) / [Customize](GALLERY.md#treemap-customize) / [R](inst/examples/plotengine/atlas/treemap.R) / [Python](inst/examples/plotengine/atlas/treemap.py) | **[Sunburst](GALLERY.md#sunburst)**<br><a href="man/figures/plotengine-atlas/sunburst-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/sunburst-customized-python.png" alt="Sunburst" width="320"></a><br>[Create](GALLERY.md#sunburst-constructor) / [Customize](GALLERY.md#sunburst-customize) / [R](inst/examples/plotengine/atlas/sunburst.R) / [Python](inst/examples/plotengine/atlas/sunburst.py) |
| **[Scene](GALLERY.md#scene)**<br><a href="man/figures/plotengine-atlas/scene-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/scene-customized-python.png" alt="Scene" width="320"></a><br>[Create](GALLERY.md#scene-constructor) / [Customize](GALLERY.md#scene-customize) / [R](inst/examples/plotengine/atlas/scene.R) / [Python](inst/examples/plotengine/atlas/scene.py) | **[Transitions](GALLERY.md#transitions)**<br><a href="man/figures/plotengine-atlas/transitions-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/transitions-customized-python.png" alt="Transitions" width="320"></a><br>[Create](GALLERY.md#transitions-constructor) / [Customize](GALLERY.md#transitions-customize) / [R](inst/examples/plotengine/atlas/transitions.R) / [Python](inst/examples/plotengine/atlas/transitions.py) |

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
2. **Customize:** explicit typed `title`, `lineStyle`, `xAxis` / `yAxis`, `series` and nested native components. Your IDE exposes their signatures.
3. **Author native detail:** `NativeChart` and typed ECharts configuration for independently configurable series, axes, materials, lights and cameras.

Use `Update` for an existing chart, targeted composition panel or live handle. Explicit caller configuration outranks generated defaults. Native component retirement uses `replaceMerge`; clearing live media/options requires explicit full replacement.

[Ten self-contained bilingual workflows](docs/PUBLIC-API-WORKFLOWS.md) cover multiple Y columns, multiple axes, mixed typed layers, targeted series edits, composition and persistence.

## Themes

The same observations and three-panel composition under every maintained theme, with explicit 460px child viewports. R retains its required provenance and unit context; native host geometry is recorded separately. Open a tile for full R/Python renders and executable source.

| **[studio](THEMES.md#studio)**<br><a href="man/figures/plotengine-atlas/studio-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/studio-theme-python.png" alt="studio" width="320"></a> | **[nocturne](THEMES.md#nocturne)**<br><a href="man/figures/plotengine-atlas/nocturne-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/nocturne-theme-python.png" alt="nocturne" width="320"></a> | **[editorial](THEMES.md#editorial)**<br><a href="man/figures/plotengine-atlas/editorial-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/editorial-theme-python.png" alt="editorial" width="320"></a> |
| :---: | :---: | :---: |
| **[aurora](THEMES.md#aurora)**<br><a href="man/figures/plotengine-atlas/aurora-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/aurora-theme-python.png" alt="aurora" width="320"></a> | **[copper](THEMES.md#copper)**<br><a href="man/figures/plotengine-atlas/copper-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/copper-theme-python.png" alt="copper" width="320"></a> | **[ink](THEMES.md#ink)**<br><a href="man/figures/plotengine-atlas/ink-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/ink-theme-python.png" alt="ink" width="320"></a> |
| **[laboratory](THEMES.md#laboratory)**<br><a href="man/figures/plotengine-atlas/laboratory-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/laboratory-theme-python.png" alt="laboratory" width="320"></a> | **[fieldnotes](THEMES.md#fieldnotes)**<br><a href="man/figures/plotengine-atlas/fieldnotes-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/fieldnotes-theme-python.png" alt="fieldnotes" width="320"></a> | **[blueprint](THEMES.md#blueprint)**<br><a href="man/figures/plotengine-atlas/blueprint-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/blueprint-theme-python.png" alt="blueprint" width="320"></a> |
| **[observatory](THEMES.md#observatory)**<br><a href="man/figures/plotengine-atlas/observatory-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/observatory-theme-python.png" alt="observatory" width="320"></a> | **[clinical](THEMES.md#clinical)**<br><a href="man/figures/plotengine-atlas/clinical-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/clinical-theme-python.png" alt="clinical" width="320"></a> | **[journal](THEMES.md#journal)**<br><a href="man/figures/plotengine-atlas/journal-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/journal-theme-python.png" alt="journal" width="320"></a> |
| **[gazette](THEMES.md#gazette)**<br><a href="man/figures/plotengine-atlas/gazette-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/gazette-theme-python.png" alt="gazette" width="320"></a> | **[folio](THEMES.md#folio)**<br><a href="man/figures/plotengine-atlas/folio-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/folio-theme-python.png" alt="folio" width="320"></a> | **[atlas](THEMES.md#atlas)**<br><a href="man/figures/plotengine-atlas/atlas-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/atlas-theme-python.png" alt="atlas" width="320"></a> |
| **[letterpress](THEMES.md#letterpress)**<br><a href="man/figures/plotengine-atlas/letterpress-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/letterpress-theme-python.png" alt="letterpress" width="320"></a> | **[contrast-light](THEMES.md#contrast-light)**<br><a href="man/figures/plotengine-atlas/contrast-light-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/contrast-light-theme-python.png" alt="contrast-light" width="320"></a> | **[contrast-dark](THEMES.md#contrast-dark)**<br><a href="man/figures/plotengine-atlas/contrast-dark-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/contrast-dark-theme-python.png" alt="contrast-dark" width="320"></a> |
| **[signal](THEMES.md#signal)**<br><a href="man/figures/plotengine-atlas/signal-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/signal-theme-python.png" alt="signal" width="320"></a> | **[vellum](THEMES.md#vellum)**<br><a href="man/figures/plotengine-atlas/vellum-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/vellum-theme-python.png" alt="vellum" width="320"></a> | **[swiss](THEMES.md#swiss)**<br><a href="man/figures/plotengine-atlas/swiss-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/swiss-theme-python.png" alt="swiss" width="320"></a> |
| **[graphite](THEMES.md#graphite)**<br><a href="man/figures/plotengine-atlas/graphite-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/graphite-theme-python.png" alt="graphite" width="320"></a> | **[silence](THEMES.md#silence)**<br><a href="man/figures/plotengine-atlas/silence-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/silence-theme-python.png" alt="silence" width="320"></a> | **[porcelain](THEMES.md#porcelain)**<br><a href="man/figures/plotengine-atlas/porcelain-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/porcelain-theme-python.png" alt="porcelain" width="320"></a> |
| **[linen](THEMES.md#linen)**<br><a href="man/figures/plotengine-atlas/linen-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/linen-theme-python.png" alt="linen" width="320"></a> | **[arctic](THEMES.md#arctic)**<br><a href="man/figures/plotengine-atlas/arctic-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/arctic-theme-python.png" alt="arctic" width="320"></a> | **[slate](THEMES.md#slate)**<br><a href="man/figures/plotengine-atlas/slate-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/slate-theme-python.png" alt="slate" width="320"></a> |
| **[velvet](THEMES.md#velvet)**<br><a href="man/figures/plotengine-atlas/velvet-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/velvet-theme-python.png" alt="velvet" width="320"></a> | **[ember](THEMES.md#ember)**<br><a href="man/figures/plotengine-atlas/ember-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/ember-theme-python.png" alt="ember" width="320"></a> | **[circuit](THEMES.md#circuit)**<br><a href="man/figures/plotengine-atlas/circuit-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/circuit-theme-python.png" alt="circuit" width="320"></a> |

| **[bauhaus](THEMES.md#bauhaus)**<br><a href="man/figures/plotengine-atlas/bauhaus-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/bauhaus-theme-python.png" alt="bauhaus" width="320"></a> | **[orchid](THEMES.md#orchid)**<br><a href="man/figures/plotengine-atlas/orchid-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/orchid-theme-python.png" alt="orchid" width="320"></a> |
| :---: | :---: |

Start with `Theme("nocturne")`, derive an immutable value with typed overrides, inspect it, then `Save` / `Open` and reuse it across families. There is no global registration step. [Inheritance, targeted overrides and portable themes](THEMES.md#inspect-derive-save-and-reuse).

## Compose and explore

Assemble independent charts with `Display`: automatic grids, asymmetric bento layouts, nested boards, tabs and sections. Target a panel with `Update(view=...)`; supported linked selection uses explicitly supplied identities.

[Composition examples](docs/PUBLIC-API-WORKFLOWS.md#9-compose-multiple-charts) / [Multiple axes and layers](docs/PUBLIC-API-WORKFLOWS.md) / [Supplied-state World: Python](inst/examples/plotengine/atlas/lifecycle/world.py) / [R](inst/examples/plotengine/atlas/lifecycle/world.R)

World and Evolution traverse supplied states and scenarios. A position is not automatically calendar time. Scientific intervals retain their supplied meaning; a distribution mass is not a confidence interval. Captures record the last acknowledged native-painted scientific position, not an atomic camera, zoom or browser-focus snapshot.

| <a href="man/figures/plotengine-atlas/world-python.gif"><img src="man/figures/plotengine-atlas/world-python.gif" alt="python: supplied states and reversible scenarios" width="320"></a> | <a href="man/figures/plotengine-atlas/world-R.gif"><img src="man/figures/plotengine-atlas/world-R.gif" alt="R: supplied states and reversible scenarios" width="320"></a> |
| :---: | :---: |

## Keep editing

`Save` preserves editable charts and compositions. `Open` returns an editable value; `Export` produces the native browser artifact. A portable file does not authorize executable callbacks. Safe data-only export and interactive native charts have distinct contracts.

[Save/Open/Export](docs/PUBLIC-API-WORKFLOWS.md#10-save-and-export-results) / [API and language details](API.md) / [Representation contract](CONTRACT.md)

## Measured scope

The R 200-full-replacement workload is measured through real native completion, with source-specific profiles and exact values. Current timings, complete installed test totals and bounded limitations are recorded in [API and native qualification](PLOTENGINE-API-CONSISTENCY.md). No independent readiness certification is implied.

The generated naming audit accounts for all 980 predecessor constructors, 3,200 typed public parameter/callable pairs and 3,123 native typed fields. [Copy a parameter name and call it](docs/NATIVE-NAME-CONFIGURATION.md), recursively. Shared constructors retain native context refusals. Declaration checks are distinguished from actual native execution; every GL property and union arm is not individually certified.

## Reproduce the gallery

The [build guide](docs/BUILD-VISUAL-ATLAS.md) executes complete sources against installed packages, exports editable archives, captures native browser output and checks the source-to-image chain. The [machine-readable manifest](inst/examples/plotengine/atlas/BUILD-MANIFEST.json) records source and image hashes. Historical screenshots remain in Git history and separate historical documentation; they are not used as current atlas evidence.
