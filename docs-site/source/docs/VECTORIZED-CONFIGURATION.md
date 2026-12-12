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
