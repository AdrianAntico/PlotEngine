# Supplied-data native domains

[README](../../../README.md) / [Gallery](../GALLERY.md) / [Source-to-capability ledger](../../../inst/examples/plotengine/domains/CAPABILITIES.json)

These are actual installed R and Python outputs. Construction keeps supplied values authoritative. Typed Params customize native presentation; partial Params inherit the constructor’s coordinate defaults. None/NULL as a constructor configuration argument means no additional configuration; explicit clearing inside Params and subsequent Update follows the existing typed lifecycle.

MapDefinition is a detached local GeoJSON resource, not an application-global map registry. It supports named Polygon/MultiPolygon FeatureCollections in longitude/latitude, with content-addressed native identity. The geographic examples use Natural Earth 110m admin-0 countries, bundled in this package and dedicated to the public domain by Natural Earth. Properties are reduced to name and coordinates are rounded to 3 decimal degrees. The synthetic three-region CC0 fixture remains for contract tests and is not a country. SVG maps and executable projections are intentionally unsupported. Unknown regions, duplicate choropleth rows and invalid geographic coordinates refuse. No runtime map service is used.

ThemeRiver requires a complete supplied x/category grid and nonnegative magnitudes. Typed dates/datetimes select native time axes; numeric ordered x selects a value axis. Textual dates require explicit SingleAxisParams(type="time"). Missing observations are never filled with zero. MatrixHeatmap consumes supplied cells, not correlations. Polar angles default to degrees over 0–360. GeoBubbles maps one supplied magnitude to both a native diameter range and a color ramp; diameter is not area or a newly computed observation. Stacks never normalize. Lines(smooth=TRUE) is graphical interpolation, not fitting.

FlowGL uses the locally bundled GL extension and native continuous particle advection over supplied vector components. Its graphical interpolation/trajectories are not scientific estimates. Actual native particles can remain model_applied indefinitely; wait_painted/Snapshot completion is not promised for continuous animation. No completion acknowledgment is fabricated. Static PNG export of GL is not newly qualified.

The new native-domain R objects retain their supplied table in supplied_data. Python charts expose data(). Grouped, stacked, stepped and smoothed demonstrations keep the Bars, Areas and Lines retained representation. Save/Open and HTML Export are verified in both hosts. Native map selection is distinct from arbitrary linked scientific identities; universal linked selection and atomic camera/zoom capture are not claimed.

## Customize, compose and continue

Use SeriesParams for compatible native presentation, matching coordinate Params for domains/axes and TitleParams for headings. Constructor-owned data and coordinate resource identities cannot be replaced through a style object. Display composes these ordinary charts. Update applies retained/targeted presentation through the existing lifecycle; use explicit full replacement when replacing native-domain observations. The new constructors do not silently reroute a presentation update through data resend.

## Choropleth

<a id="choropleth"></a>

Color named local regions using caller-supplied values, without regional aggregation.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Choropleth Python](../../../man/figures/domains/Choropleth-python.png)](../../../man/figures/domains/Choropleth-python.png)

<details>
<summary>Python / Polars — complete Choropleth program</summary>

```python
"""Synthetic display index on Natural Earth countries. Not a measurement."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
index = pl.read_csv(here / "country-display-index.csv")
chart = pe.Choropleth(
    index,
    "region",
    "value",
    map=resource,
    height=620,
    TitleParams=pe.TitleParams(
        text="Synthetic display index by country",
        subtext="Natural Earth 110m. Not a measurement.",
    ),
)
print(index.height, "regions")
```

</details>

<details>
<summary>R / data.table — complete Choropleth program</summary>

```r
library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- args[grepl("^--file=", args)]
here <- if (length(file_arg)) dirname(sub("^--file=", "", file_arg[[1]])) else getwd()
local <- file.path(here, "ne_110m_admin_0_countries.geojson")
bundled <- system.file(
  "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
  package = "PlotEngine"
)
path <- if (file.exists(local)) local else bundled
if (!nzchar(path) || !file.exists(path)) stop("Natural Earth resource is not available")
root <- dirname(path)
world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
resource <- MapDefinition("Natural Earth 110m countries", world)
index <- fread(file.path(root, "country-display-index.csv"))
chart <- Choropleth(
  data = index,
  region = "region",
  value = "value",
  map = resource,
  height = 620,
  TitleParams = TitleParams(
    text = "Synthetic display index by country",
    subtext = "Natural Earth 110m. Not a measurement."
  )
)
cat(nrow(index), "regions\n")
```

![Installed Choropleth R](../../../man/figures/domains/Choropleth-r.png)

</details>

## GeoPoints

<a id="geopoints"></a>

Place supplied longitude/latitude locations over a local map.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GeoPoints Python](../../../man/figures/domains/GeoPoints-python.png)](../../../man/figures/domains/GeoPoints-python.png)

<details>
<summary>Python / Polars — complete GeoPoints program</summary>

```python
"""Cities on a local Natural Earth map. Coordinates are supplied."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
cities = pl.read_csv(here / "cities.csv")
chart = pe.GeoPoints(
    cities,
    "longitude",
    "latitude",
    map=resource,
    name="city",
    symbolSize=9,
    height=620,
    TitleParams=pe.TitleParams(
        text="Cities on a local world map",
        subtext="Natural Earth 110m. Supplied city centers.",
    ),
)
print(cities.height, "cities")
```

</details>

<details>
<summary>R / data.table — complete GeoPoints program</summary>

```r
library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- args[grepl("^--file=", args)]
here <- if (length(file_arg)) dirname(sub("^--file=", "", file_arg[[1]])) else getwd()
local <- file.path(here, "ne_110m_admin_0_countries.geojson")
bundled <- system.file(
  "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
  package = "PlotEngine"
)
path <- if (file.exists(local)) local else bundled
if (!nzchar(path) || !file.exists(path)) stop("Natural Earth resource is not available")
root <- dirname(path)
world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
resource <- MapDefinition("Natural Earth 110m countries", world)
cities <- fread(file.path(root, "cities.csv"))
chart <- GeoPoints(
  data = cities,
  longitude = "longitude",
  latitude = "latitude",
  name = "city",
  symbolSize = 9,
  height = 620,
  map = resource,
  TitleParams = TitleParams(
    text = "Cities on a local world map",
    subtext = "Natural Earth 110m. Supplied city centers."
  )
)
cat(nrow(cities), "cities\n")
```

![Installed GeoPoints R](../../../man/figures/domains/GeoPoints-r.png)

</details>

## GeoRoutes

<a id="georoutes"></a>

Draw directed supplied origin/destination segments; no route finding.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GeoRoutes Python](../../../man/figures/domains/GeoRoutes-python.png)](../../../man/figures/domains/GeoRoutes-python.png)

<details>
<summary>Python / Polars — complete GeoRoutes program</summary>

```python
"""Supplied city-to-city segments. These are not navigated paths."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
routes = pl.read_csv(here / "routes.csv")
chart = pe.GeoRoutes(
    routes,
    "from_longitude",
    "from_latitude",
    "to_longitude",
    "to_latitude",
    map=resource,
    name="segment",
    height=620,
    TitleParams=pe.TitleParams(
        text="Supplied city-to-city segments",
        subtext="Natural Earth 110m. Segments are not navigated paths.",
    ),
)
print(routes.height, "segments")
```

</details>

<details>
<summary>R / data.table — complete GeoRoutes program</summary>

```r
library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- args[grepl("^--file=", args)]
here <- if (length(file_arg)) dirname(sub("^--file=", "", file_arg[[1]])) else getwd()
local <- file.path(here, "ne_110m_admin_0_countries.geojson")
bundled <- system.file(
  "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
  package = "PlotEngine"
)
path <- if (file.exists(local)) local else bundled
if (!nzchar(path) || !file.exists(path)) stop("Natural Earth resource is not available")
root <- dirname(path)
world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
resource <- MapDefinition("Natural Earth 110m countries", world)
routes <- fread(file.path(root, "routes.csv"))
chart <- GeoRoutes(
  data = routes,
  from_longitude = "from_longitude",
  from_latitude = "from_latitude",
  to_longitude = "to_longitude",
  to_latitude = "to_latitude",
  name = "segment",
  height = 620,
  map = resource,
  TitleParams = TitleParams(
    text = "Supplied city-to-city segments",
    subtext = "Natural Earth 110m. Segments are not navigated paths."
  )
)
cat(nrow(routes), "segments\n")
```

![Installed GeoRoutes R](../../../man/figures/domains/GeoRoutes-r.png)

</details>

## ThemeRiver

<a id="themeriver"></a>

Show supplied category magnitudes as a native stream layout.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed ThemeRiver Python](../../../man/figures/domains/ThemeRiver-python.png)](../../../man/figures/domains/ThemeRiver-python.png)

<details>
<summary>Python / Polars — complete ThemeRiver program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':[0.,0.,1.,1.,2.,2.],'value':[1.,2.,2.,3.,1.,4.],'group':['A','B']*3}
)
print(data)

chart = pe.ThemeRiver(
    data=data,
    x='x',
    value='value',
    group='group',
    TitleParams=pe.TitleParams(text="ThemeRiver"),
)
```

</details>

<details>
<summary>R / data.table — complete ThemeRiver program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=c(0,0,1,1,2,2),value=c(1,2,2,3,1,4),group=rep(c('A','B'),3)
)
print(data)

chart <- ThemeRiver(
    data=data,
    x='x',
    value='value',
    group='group',
    TitleParams=TitleParams(text="ThemeRiver")
)
```

![Installed ThemeRiver R](../../../man/figures/domains/ThemeRiver-r.png)

</details>

## PictorialBar

<a id="pictorialbar"></a>

Represent supplied category magnitudes through repeated native symbols.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PictorialBar Python](../../../man/figures/domains/PictorialBar-python.png)](../../../man/figures/domains/PictorialBar-python.png)

<details>
<summary>Python / Polars — complete PictorialBar program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'category':['A','B','C'],'value':[20.,40.,30.]}
)
print(data)

chart = pe.PictorialBar(
    data=data,
    x='category',
    y='value',
    TitleParams=pe.TitleParams(text="PictorialBar"),
)
```

</details>

<details>
<summary>R / data.table — complete PictorialBar program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    category=c('A','B','C'),value=c(20,40,30)
)
print(data)

chart <- PictorialBar(
    data=data,
    x='category',
    y='value',
    TitleParams=TitleParams(text="PictorialBar")
)
```

![Installed PictorialBar R](../../../man/figures/domains/PictorialBar-r.png)

</details>

## EffectScatter

<a id="effectscatter"></a>

Emphasize exact Cartesian points with native hover-triggered ripples.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed EffectScatter Python](../../../man/figures/domains/EffectScatter-python.png)](../../../man/figures/domains/EffectScatter-python.png)

<details>
<summary>Python / Polars — complete EffectScatter program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':[1.,2.,3.],'y':[3.,1.,4.]}
)
print(data)

chart = pe.EffectScatter(
    data=data,
    x='x',
    y='y',
    TitleParams=pe.TitleParams(text="EffectScatter"),
)
```

</details>

<details>
<summary>R / data.table — complete EffectScatter program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=c(1,2,3),y=c(3,1,4)
)
print(data)

chart <- EffectScatter(
    data=data,
    x='x',
    y='y',
    TitleParams=TitleParams(text="EffectScatter")
)
```

![Installed EffectScatter R](../../../man/figures/domains/EffectScatter-r.png)

</details>

## MatrixHeatmap

<a id="matrixheatmap"></a>

Display supplied labeled matrix cells without computing correlations or covariances.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed MatrixHeatmap Python](../../../man/figures/domains/MatrixHeatmap-python.png)](../../../man/figures/domains/MatrixHeatmap-python.png)

<details>
<summary>Python / Polars — complete MatrixHeatmap program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'column':['A','B','A','B'],'row':['p','p','q','q'],'value':[1.,2.,3.,4.]}
)
print(data)

chart = pe.MatrixHeatmap(
    data=data,
    x='column',
    y='row',
    value='value',
    TitleParams=pe.TitleParams(text="MatrixHeatmap"),
)
```

</details>

<details>
<summary>R / data.table — complete MatrixHeatmap program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    column=c('A','B','A','B'),row=c('p','p','q','q'),value=c(1,2,3,4)
)
print(data)

chart <- MatrixHeatmap(
    data=data,
    x='column',
    y='row',
    value='value',
    TitleParams=TitleParams(text="MatrixHeatmap")
)
```

![Installed MatrixHeatmap R](../../../man/figures/domains/MatrixHeatmap-r.png)

</details>

## PolarLines

<a id="polarlines"></a>

Connect supplied angle/radius observations in native polar coordinates.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PolarLines Python](../../../man/figures/domains/PolarLines-python.png)](../../../man/figures/domains/PolarLines-python.png)

<details>
<summary>Python / Polars — complete PolarLines program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
)
print(data)

chart = pe.PolarLines(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=pe.TitleParams(text="PolarLines"),
)
```

</details>

<details>
<summary>R / data.table — complete PolarLines program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    angle=c(0,90,180,270),radius=c(1,3,2,4)
)
print(data)

chart <- PolarLines(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=TitleParams(text="PolarLines")
)
```

![Installed PolarLines R](../../../man/figures/domains/PolarLines-r.png)

</details>

## PolarBars

<a id="polarbars"></a>

Display supplied radial magnitudes at declared angles.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PolarBars Python](../../../man/figures/domains/PolarBars-python.png)](../../../man/figures/domains/PolarBars-python.png)

<details>
<summary>Python / Polars — complete PolarBars program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
)
print(data)

chart = pe.PolarBars(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=pe.TitleParams(text="PolarBars"),
)
```

</details>

<details>
<summary>R / data.table — complete PolarBars program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    angle=c(0,90,180,270),radius=c(1,3,2,4)
)
print(data)

chart <- PolarBars(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=TitleParams(text="PolarBars")
)
```

![Installed PolarBars R](../../../man/figures/domains/PolarBars-r.png)

</details>

## PolarScatter

<a id="polarscatter"></a>

Place supplied points in angle/radius coordinates.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PolarScatter Python](../../../man/figures/domains/PolarScatter-python.png)](../../../man/figures/domains/PolarScatter-python.png)

<details>
<summary>Python / Polars — complete PolarScatter program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
)
print(data)

chart = pe.PolarScatter(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=pe.TitleParams(text="PolarScatter"),
)
```

</details>

<details>
<summary>R / data.table — complete PolarScatter program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    angle=c(0,90,180,270),radius=c(1,3,2,4)
)
print(data)

chart <- PolarScatter(
    data=data,
    angle='angle',
    radius='radius',
    TitleParams=TitleParams(text="PolarScatter")
)
```

![Installed PolarScatter R](../../../man/figures/domains/PolarScatter-r.png)

</details>

## Grouped bars

<a id="groupedbars"></a>

Compare supplied groups side by side through the existing Bars engine.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Grouped bars Python](../../../man/figures/domains/GroupedBars-python.png)](../../../man/figures/domains/GroupedBars-python.png)

<details>
<summary>Python / Polars — complete Grouped bars program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.Bars(
    data=data,
    x='x',
    y='value',
    group='group',
    barGap='10%',
    TitleParams=pe.TitleParams(text="GroupedBars"),
)
```

</details>

<details>
<summary>R / data.table — complete Grouped bars program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- Bars(
    data=data,
    x='x',
    y='value',
    group='group',
    barGap='10%',
    TitleParams=TitleParams(text="GroupedBars")
)
```

![Installed Grouped bars R](../../../man/figures/domains/GroupedBars-r.png)

</details>

## Stacked bars

<a id="stackedbars"></a>

Stack supplied group magnitudes without inferring a denominator.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Stacked bars Python](../../../man/figures/domains/StackedBars-python.png)](../../../man/figures/domains/StackedBars-python.png)

<details>
<summary>Python / Polars — complete Stacked bars program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.Bars(
    data=data,
    x='x',
    y='value',
    group='group',
    stacked=True,
    TitleParams=pe.TitleParams(text="StackedBars"),
)
```

</details>

<details>
<summary>R / data.table — complete Stacked bars program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- Bars(
    data=data,
    x='x',
    y='value',
    group='group',
    stacked=TRUE,
    TitleParams=TitleParams(text="StackedBars")
)
```

![Installed Stacked bars R](../../../man/figures/domains/StackedBars-r.png)

</details>

## Stacked areas

<a id="stackedareas"></a>

Stack supplied areas using the existing native graphical layout.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Stacked areas Python](../../../man/figures/domains/StackedAreas-python.png)](../../../man/figures/domains/StackedAreas-python.png)

<details>
<summary>Python / Polars — complete Stacked areas program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.Areas(
    data=data,
    x='x',
    y='value',
    group='group',
    stacked=True,
    TitleParams=pe.TitleParams(text="StackedAreas"),
)
```

</details>

<details>
<summary>R / data.table — complete Stacked areas program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- Areas(
    data=data,
    x='x',
    y='value',
    group='group',
    stacked=TRUE,
    TitleParams=TitleParams(text="StackedAreas")
)
```

![Installed Stacked areas R](../../../man/figures/domains/StackedAreas-r.png)

</details>

## Step lines

<a id="steplines"></a>

Use native piecewise-constant drawing between supplied observations.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Step lines Python](../../../man/figures/domains/StepLines-python.png)](../../../man/figures/domains/StepLines-python.png)

<details>
<summary>Python / Polars — complete Step lines program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.Lines(
    data=data,
    x='x',
    y='value',
    group='group',
    step='end',
    TitleParams=pe.TitleParams(text="StepLines"),
)
```

</details>

<details>
<summary>R / data.table — complete Step lines program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- Lines(
    data=data,
    x='x',
    y='value',
    group='group',
    step="end",
    TitleParams=TitleParams(text="StepLines")
)
```

![Installed Step lines R](../../../man/figures/domains/StepLines-r.png)

</details>

## Smooth lines

<a id="smoothlines"></a>

Use native graphical curve interpolation without analytical resampling or fitting.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Smooth lines Python](../../../man/figures/domains/SmoothLines-python.png)](../../../man/figures/domains/SmoothLines-python.png)

<details>
<summary>Python / Polars — complete Smooth lines program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.Lines(
    data=data,
    x='x',
    y='value',
    group='group',
    smooth=True,
    TitleParams=pe.TitleParams(text="SmoothLines"),
)
```

</details>

<details>
<summary>R / data.table — complete Smooth lines program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- Lines(
    data=data,
    x='x',
    y='value',
    group='group',
    smooth=TRUE,
    TitleParams=TitleParams(text="SmoothLines")
)
```

![Installed Smooth lines R](../../../man/figures/domains/SmoothLines-r.png)

</details>

## GeoBubbles

<a id="geobubbles"></a>

Encode supplied geographic magnitudes with an explicit native diameter range.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GeoBubbles Python](../../../man/figures/domains/GeoBubbles-python.png)](../../../man/figures/domains/GeoBubbles-python.png)

<details>
<summary>Python / Polars — complete GeoBubbles program</summary>

```python
"""One supplied index controls both diameter and color. Not a measurement."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
cities = pl.read_csv(here / "cities.csv")
chart = pe.GeoBubbles(
    cities,
    "longitude",
    "latitude",
    "magnitude",
    map=resource,
    name="city",
    symbolSize=(10, 36),
    height=620,
    TitleParams=pe.TitleParams(
        text="Supplied magnitudes as geographic symbols",
        subtext="Diameter and color encode the same synthetic display index.",
    ),
)
print(cities.height, "cities")
```

</details>

<details>
<summary>R / data.table — complete GeoBubbles program</summary>

```r
library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- args[grepl("^--file=", args)]
here <- if (length(file_arg)) dirname(sub("^--file=", "", file_arg[[1]])) else getwd()
local <- file.path(here, "ne_110m_admin_0_countries.geojson")
bundled <- system.file(
  "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
  package = "PlotEngine"
)
path <- if (file.exists(local)) local else bundled
if (!nzchar(path) || !file.exists(path)) stop("Natural Earth resource is not available")
root <- dirname(path)
world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
resource <- MapDefinition("Natural Earth 110m countries", world)
cities <- fread(file.path(root, "cities.csv"))
chart <- GeoBubbles(
  data = cities,
  longitude = "longitude",
  latitude = "latitude",
  value = "magnitude",
  name = "city",
  symbolSize = c(10, 36),
  height = 620,
  map = resource,
  TitleParams = TitleParams(
    text = "Supplied magnitudes as geographic symbols",
    subtext = "Diameter and color encode the same synthetic display index."
  )
)
cat(nrow(cities), "cities\n")
```

![Installed GeoBubbles R](../../../man/figures/domains/GeoBubbles-r.png)

</details>

## FlowGL

<a id="flowgl"></a>

Animate native graphical particles over a supplied vector field.

Continuous native animation: actual particles and exact vectors verified; render_finished/Snapshot not promised

[![Installed FlowGL Python](../../../man/figures/domains/FlowGL-python.png)](../../../man/figures/domains/FlowGL-python.png)

<details>
<summary>Python / Polars — complete FlowGL program</summary>

```python
import plotengine as pe
import polars as pl

# Supplied synthetic constant vectors, not an estimated scientific field.
data = pl.DataFrame(
    {
        'x': [0., 1., 0., 1.],
        'y': [0., 0., 1., 1.],
        'u': [1., 1., 1., 1.],
        'v': [.5, .5, .5, .5],
    }
)
print(data)
chart = pe.FlowGL(
    data=data,
    x='x',
    y='y',
    u='u',
    v='v',
    TitleParams=pe.TitleParams(text='FlowGL'),
)
```

</details>

<details>
<summary>R / data.table — complete FlowGL program</summary>

```r
library(PlotEngine)
library(data.table)

# Supplied synthetic constant vectors, not an estimated scientific field.
data <- data.table(
    x=c(0, 1, 0, 1),
    y=c(0, 0, 1, 1),
    u=c(1, 1, 1, 1),
    v=c(.5, .5, .5, .5)
)
print(data)
chart <- FlowGL(
    data=data,
    x='x',
    y='y',
    u='u',
    v='v',
    TitleParams=TitleParams(text='FlowGL')
)
```

![Installed FlowGL R](../../../man/figures/domains/FlowGL-r.png)

</details>

## Reproduce

Install the current R source package and Python wheel into isolated libraries. Run each independent program under inst/examples/plotengine/domains, then Export(chart, directory). The maintained browser driver dev/tools/qualify_native_domains.js accepts CASES and OUTPUT substitutions, uses actual native readback and screenshots, and checks exact binary64 values and stable chart instances through 1100 → 390 → 768 → 1100 widths. FlowGL is checked through its native particle surface instead of a fictitious finished event. Regenerate this page with python dev/tools/build_domain_gallery.py, then run python dev/tools/build_readme_m6.py.

Only implemented and source-bound evidence is counted. The ledger explicitly lists the remaining custom-series, advanced interval/statistical and expanded GL work; generic NativeChart access does not qualify a missing named plot type.
