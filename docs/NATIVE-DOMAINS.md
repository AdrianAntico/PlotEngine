# Supplied-data native domains

[README](../README.md) / [Gallery](../GALLERY.md) / [Source-to-capability ledger](../inst/examples/plotengine/domains/CAPABILITIES.json)

These are actual installed R and Python outputs. Construction keeps supplied values authoritative. Typed Params customize native presentation; partial Params inherit the constructor’s coordinate defaults. None/NULL as a constructor configuration argument means no additional configuration; explicit clearing inside Params and subsequent Update follows the existing typed lifecycle.

MapDefinition is a detached local GeoJSON resource, not an application-global map registry. It supports named Polygon/MultiPolygon FeatureCollections in longitude/latitude, with content-addressed native identity. The synthetic CC0 fixture is illustrative, not an actual country. Unknown regions, duplicate choropleth rows and invalid geographic coordinates refuse.

ThemeRiver requires a complete supplied x/category grid and nonnegative magnitudes. Typed dates/datetimes select native time axes; numeric ordered x selects a value axis. Textual dates require explicit SingleAxisParams(type="time"). Missing observations are never filled with zero. MatrixHeatmap consumes supplied cells, not correlations. Polar angles default to degrees over 0–360. GeoBubbles maps supplied magnitudes to a native diameter range; diameter is not area or a newly computed observation. Stacks never normalize. SmoothLines is graphical interpolation, not fitting.

FlowGL uses the locally bundled GL extension and native continuous particle advection over supplied vector components. Its graphical interpolation/trajectories are not scientific estimates. Actual native particles can remain model_applied indefinitely; wait_painted/Snapshot completion is not promised for continuous animation. No completion acknowledgment is fabricated. Static PNG export of GL is not newly qualified.

The new native-domain R objects retain their supplied table in supplied_data. Python charts expose data(). The delegated Bars/Areas/Lines variants keep those families’ established retained representation. Save/Open and HTML Export are verified in both hosts. Native map selection is distinct from arbitrary linked scientific identities; universal linked selection and atomic camera/zoom capture are not claimed.

## Customize, compose and continue

Use SeriesParams for compatible native presentation, matching coordinate Params for domains/axes and TitleParams for headings. Constructor-owned data and coordinate resource identities cannot be replaced through a style object. Display composes these ordinary charts. Update applies retained/targeted presentation through the existing lifecycle; use explicit full replacement when replacing native-domain observations. The new constructors do not silently reroute a presentation update through data resend.

## Choropleth

Color named local regions using caller-supplied values, without regional aggregation.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed Choropleth Python](../man/figures/domains/Choropleth-python.png)](../man/figures/domains/Choropleth-python.png)

<details>
<summary>Python / Polars — complete Choropleth program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'region':['West','East','North'],'value':[1.0000000000000002,2.,3.]}
)
print(data)

# Synthetic CC0 regions, not real jurisdictions. No geographic inference.
map = pe.MapDefinition(
    name="Synthetic regions",
    geojson={'type': 'FeatureCollection',
     'features': [{'type': 'Feature',
                   'properties': {'name': 'West'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[0, 0],
                                                 [10, 0],
                                                 [10, 10],
                                                 [0, 10],
                                                 [0, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'East'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[12, 0],
                                                 [22, 0],
                                                 [22, 10],
                                                 [12, 10],
                                                 [12, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'North'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[6, 12],
                                                 [16, 12],
                                                 [16, 22],
                                                 [6, 22],
                                                 [6, 12]]]}}]},
)

chart = pe.Choropleth(
    data=data,
    region='region',
    value='value',
    map=map,
    TitleParams=pe.TitleParams(text="Choropleth"),
)
```

</details>

<details>
<summary>R / data.table — complete Choropleth program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    region=c('West','East','North'),value=c(1.0000000000000002,2,3)
)
print(data)

# Synthetic CC0 regions, not real jurisdictions.
map <- MapDefinition(
    name="Synthetic regions",
    geojson=jsonlite::fromJSON(
        paste0(
            '{"type":"FeatureCollection","features":[{"type":"Feature","p',
            'roperties":{"name":"West"},"geometry":{"type":"Polygon","coo',
            'rdinates":[[[0,0],[10,0],[10,10],[0,10],[0,0]]]}},{"type":"F',
            'eature","properties":{"name":"East"},"geometry":{"type":"Pol',
            'ygon","coordinates":[[[12,0],[22,0],[22,10],[12,10],[12,0]]]',
            '}},{"type":"Feature","properties":{"name":"North"},"geometry',
            '":{"type":"Polygon","coordinates":[[[6,12],[16,12],[16,22],[',
            '6,22],[6,12]]]}}]}'
        ),
        simplifyVector=FALSE
    )
)

chart <- Choropleth(
    data=data,
    region='region',
    value='value',
    map=map,
    TitleParams=TitleParams(text="Choropleth")
)
```

![Installed Choropleth R](../man/figures/domains/Choropleth-r.png)

</details>

## GeoPoints

Place supplied longitude/latitude locations over a local map.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GeoPoints Python](../man/figures/domains/GeoPoints-python.png)](../man/figures/domains/GeoPoints-python.png)

<details>
<summary>Python / Polars — complete GeoPoints program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'lon':[5.,17.,11.],'lat':[5.,5.,17.],'value':[1.,2.,3.]}
)
print(data)

# Synthetic CC0 regions, not real jurisdictions. No geographic inference.
map = pe.MapDefinition(
    name="Synthetic regions",
    geojson={'type': 'FeatureCollection',
     'features': [{'type': 'Feature',
                   'properties': {'name': 'West'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[0, 0],
                                                 [10, 0],
                                                 [10, 10],
                                                 [0, 10],
                                                 [0, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'East'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[12, 0],
                                                 [22, 0],
                                                 [22, 10],
                                                 [12, 10],
                                                 [12, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'North'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[6, 12],
                                                 [16, 12],
                                                 [16, 22],
                                                 [6, 22],
                                                 [6, 12]]]}}]},
)

chart = pe.GeoPoints(
    data=data,
    longitude='lon',
    latitude='lat',
    map=map,
    TitleParams=pe.TitleParams(text="GeoPoints"),
)
```

</details>

<details>
<summary>R / data.table — complete GeoPoints program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    lon=c(5,17,11),lat=c(5,5,17),value=c(1,2,3)
)
print(data)

# Synthetic CC0 regions, not real jurisdictions.
map <- MapDefinition(
    name="Synthetic regions",
    geojson=jsonlite::fromJSON(
        paste0(
            '{"type":"FeatureCollection","features":[{"type":"Feature","p',
            'roperties":{"name":"West"},"geometry":{"type":"Polygon","coo',
            'rdinates":[[[0,0],[10,0],[10,10],[0,10],[0,0]]]}},{"type":"F',
            'eature","properties":{"name":"East"},"geometry":{"type":"Pol',
            'ygon","coordinates":[[[12,0],[22,0],[22,10],[12,10],[12,0]]]',
            '}},{"type":"Feature","properties":{"name":"North"},"geometry',
            '":{"type":"Polygon","coordinates":[[[6,12],[16,12],[16,22],[',
            '6,22],[6,12]]]}}]}'
        ),
        simplifyVector=FALSE
    )
)

chart <- GeoPoints(
    data=data,
    longitude='lon',
    latitude='lat',
    map=map,
    TitleParams=TitleParams(text="GeoPoints")
)
```

![Installed GeoPoints R](../man/figures/domains/GeoPoints-r.png)

</details>

## GeoRoutes

Draw directed supplied origin/destination segments; no route finding.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GeoRoutes Python](../man/figures/domains/GeoRoutes-python.png)](../man/figures/domains/GeoRoutes-python.png)

<details>
<summary>Python / Polars — complete GeoRoutes program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':[5.,17.],'y':[5.,5.],'tx':[17.,11.],'ty':[5.,17.]}
)
print(data)

# Synthetic CC0 regions, not real jurisdictions. No geographic inference.
map = pe.MapDefinition(
    name="Synthetic regions",
    geojson={'type': 'FeatureCollection',
     'features': [{'type': 'Feature',
                   'properties': {'name': 'West'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[0, 0],
                                                 [10, 0],
                                                 [10, 10],
                                                 [0, 10],
                                                 [0, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'East'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[12, 0],
                                                 [22, 0],
                                                 [22, 10],
                                                 [12, 10],
                                                 [12, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'North'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[6, 12],
                                                 [16, 12],
                                                 [16, 22],
                                                 [6, 22],
                                                 [6, 12]]]}}]},
)

chart = pe.GeoRoutes(
    data=data,
    from_longitude='x',
    from_latitude='y',
    to_longitude='tx',
    to_latitude='ty',
    map=map,
    TitleParams=pe.TitleParams(text="GeoRoutes"),
)
```

</details>

<details>
<summary>R / data.table — complete GeoRoutes program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=c(5,17),y=c(5,5),tx=c(17,11),ty=c(5,17)
)
print(data)

# Synthetic CC0 regions, not real jurisdictions.
map <- MapDefinition(
    name="Synthetic regions",
    geojson=jsonlite::fromJSON(
        paste0(
            '{"type":"FeatureCollection","features":[{"type":"Feature","p',
            'roperties":{"name":"West"},"geometry":{"type":"Polygon","coo',
            'rdinates":[[[0,0],[10,0],[10,10],[0,10],[0,0]]]}},{"type":"F',
            'eature","properties":{"name":"East"},"geometry":{"type":"Pol',
            'ygon","coordinates":[[[12,0],[22,0],[22,10],[12,10],[12,0]]]',
            '}},{"type":"Feature","properties":{"name":"North"},"geometry',
            '":{"type":"Polygon","coordinates":[[[6,12],[16,12],[16,22],[',
            '6,22],[6,12]]]}}]}'
        ),
        simplifyVector=FALSE
    )
)

chart <- GeoRoutes(
    data=data,
    from_longitude='x',
    from_latitude='y',
    to_longitude='tx',
    to_latitude='ty',
    map=map,
    TitleParams=TitleParams(text="GeoRoutes")
)
```

![Installed GeoRoutes R](../man/figures/domains/GeoRoutes-r.png)

</details>

## ThemeRiver

Show supplied category magnitudes as a native stream layout.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed ThemeRiver Python](../man/figures/domains/ThemeRiver-python.png)](../man/figures/domains/ThemeRiver-python.png)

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

![Installed ThemeRiver R](../man/figures/domains/ThemeRiver-r.png)

</details>

## PictorialBar

Represent supplied category magnitudes through repeated native symbols.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PictorialBar Python](../man/figures/domains/PictorialBar-python.png)](../man/figures/domains/PictorialBar-python.png)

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

![Installed PictorialBar R](../man/figures/domains/PictorialBar-r.png)

</details>

## EffectScatter

Emphasize exact Cartesian points with native hover-triggered ripples.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed EffectScatter Python](../man/figures/domains/EffectScatter-python.png)](../man/figures/domains/EffectScatter-python.png)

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

![Installed EffectScatter R](../man/figures/domains/EffectScatter-r.png)

</details>

## MatrixHeatmap

Display supplied labeled matrix cells without computing correlations or covariances.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed MatrixHeatmap Python](../man/figures/domains/MatrixHeatmap-python.png)](../man/figures/domains/MatrixHeatmap-python.png)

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

![Installed MatrixHeatmap R](../man/figures/domains/MatrixHeatmap-r.png)

</details>

## PolarLines

Connect supplied angle/radius observations in native polar coordinates.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PolarLines Python](../man/figures/domains/PolarLines-python.png)](../man/figures/domains/PolarLines-python.png)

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

![Installed PolarLines R](../man/figures/domains/PolarLines-r.png)

</details>

## PolarBars

Display supplied radial magnitudes at declared angles.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PolarBars Python](../man/figures/domains/PolarBars-python.png)](../man/figures/domains/PolarBars-python.png)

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

![Installed PolarBars R](../man/figures/domains/PolarBars-r.png)

</details>

## PolarScatter

Place supplied points in angle/radius coordinates.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed PolarScatter Python](../man/figures/domains/PolarScatter-python.png)](../man/figures/domains/PolarScatter-python.png)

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

![Installed PolarScatter R](../man/figures/domains/PolarScatter-r.png)

</details>

## GroupedBars

Compare supplied groups side by side through the existing Bars engine.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GroupedBars Python](../man/figures/domains/GroupedBars-python.png)](../man/figures/domains/GroupedBars-python.png)

<details>
<summary>Python / Polars — complete GroupedBars program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.GroupedBars(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=pe.TitleParams(text="GroupedBars"),
)
```

</details>

<details>
<summary>R / data.table — complete GroupedBars program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- GroupedBars(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=TitleParams(text="GroupedBars")
)
```

![Installed GroupedBars R](../man/figures/domains/GroupedBars-r.png)

</details>

## StackedBars

Stack supplied group magnitudes without inferring a denominator.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed StackedBars Python](../man/figures/domains/StackedBars-python.png)](../man/figures/domains/StackedBars-python.png)

<details>
<summary>Python / Polars — complete StackedBars program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.StackedBars(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=pe.TitleParams(text="StackedBars"),
)
```

</details>

<details>
<summary>R / data.table — complete StackedBars program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- StackedBars(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=TitleParams(text="StackedBars")
)
```

![Installed StackedBars R](../man/figures/domains/StackedBars-r.png)

</details>

## StackedAreas

Stack supplied areas using the existing native graphical layout.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed StackedAreas Python](../man/figures/domains/StackedAreas-python.png)](../man/figures/domains/StackedAreas-python.png)

<details>
<summary>Python / Polars — complete StackedAreas program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.StackedAreas(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=pe.TitleParams(text="StackedAreas"),
)
```

</details>

<details>
<summary>R / data.table — complete StackedAreas program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- StackedAreas(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=TitleParams(text="StackedAreas")
)
```

![Installed StackedAreas R](../man/figures/domains/StackedAreas-r.png)

</details>

## StepLines

Use native piecewise-constant drawing between supplied observations.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed StepLines Python](../man/figures/domains/StepLines-python.png)](../man/figures/domains/StepLines-python.png)

<details>
<summary>Python / Polars — complete StepLines program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.StepLines(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=pe.TitleParams(text="StepLines"),
)
```

</details>

<details>
<summary>R / data.table — complete StepLines program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- StepLines(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=TitleParams(text="StepLines")
)
```

![Installed StepLines R](../man/figures/domains/StepLines-r.png)

</details>

## SmoothLines

Use native graphical curve interpolation without analytical resampling or fitting.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed SmoothLines Python](../man/figures/domains/SmoothLines-python.png)](../man/figures/domains/SmoothLines-python.png)

<details>
<summary>Python / Polars — complete SmoothLines program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
)
print(data)

chart = pe.SmoothLines(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=pe.TitleParams(text="SmoothLines"),
)
```

</details>

<details>
<summary>R / data.table — complete SmoothLines program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
)
print(data)

chart <- SmoothLines(
    data=data,
    x='x',
    y='value',
    group='group',
    TitleParams=TitleParams(text="SmoothLines")
)
```

![Installed SmoothLines R](../man/figures/domains/SmoothLines-r.png)

</details>

## GeoBubbles

Encode supplied geographic magnitudes with an explicit native diameter range.

Supplied-data construction, targeted presentation, save/reopen and responsive native scene; scientific estimation excluded

[![Installed GeoBubbles Python](../man/figures/domains/GeoBubbles-python.png)](../man/figures/domains/GeoBubbles-python.png)

<details>
<summary>Python / Polars — complete GeoBubbles program</summary>

```python
import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'lon':[5.,17.,11.],'lat':[5.,5.,17.],'value':[1.,2.,3.]}
)
print(data)

# Synthetic CC0 regions, not real jurisdictions. No geographic inference.
map = pe.MapDefinition(
    name="Synthetic regions",
    geojson={'type': 'FeatureCollection',
     'features': [{'type': 'Feature',
                   'properties': {'name': 'West'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[0, 0],
                                                 [10, 0],
                                                 [10, 10],
                                                 [0, 10],
                                                 [0, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'East'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[12, 0],
                                                 [22, 0],
                                                 [22, 10],
                                                 [12, 10],
                                                 [12, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'North'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[6, 12],
                                                 [16, 12],
                                                 [16, 22],
                                                 [6, 22],
                                                 [6, 12]]]}}]},
)

chart = pe.GeoBubbles(
    data=data,
    longitude='lon',
    latitude='lat',
    value='value',
    map=map,
    TitleParams=pe.TitleParams(text="GeoBubbles"),
)
```

</details>

<details>
<summary>R / data.table — complete GeoBubbles program</summary>

```r
library(PlotEngine)
library(data.table)

data <- data.table(
    lon=c(5,17,11),lat=c(5,5,17),value=c(1,2,3)
)
print(data)

# Synthetic CC0 regions, not real jurisdictions.
map <- MapDefinition(
    name="Synthetic regions",
    geojson=jsonlite::fromJSON(
        paste0(
            '{"type":"FeatureCollection","features":[{"type":"Feature","p',
            'roperties":{"name":"West"},"geometry":{"type":"Polygon","coo',
            'rdinates":[[[0,0],[10,0],[10,10],[0,10],[0,0]]]}},{"type":"F',
            'eature","properties":{"name":"East"},"geometry":{"type":"Pol',
            'ygon","coordinates":[[[12,0],[22,0],[22,10],[12,10],[12,0]]]',
            '}},{"type":"Feature","properties":{"name":"North"},"geometry',
            '":{"type":"Polygon","coordinates":[[[6,12],[16,12],[16,22],[',
            '6,22],[6,12]]]}}]}'
        ),
        simplifyVector=FALSE
    )
)

chart <- GeoBubbles(
    data=data,
    longitude='lon',
    latitude='lat',
    value='value',
    map=map,
    TitleParams=TitleParams(text="GeoBubbles")
)
```

![Installed GeoBubbles R](../man/figures/domains/GeoBubbles-r.png)

</details>

## FlowGL

Animate native graphical particles over a supplied vector field.

Continuous native animation: actual particles and exact vectors verified; render_finished/Snapshot not promised

[![Installed FlowGL Python](../man/figures/domains/FlowGL-python.png)](../man/figures/domains/FlowGL-python.png)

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

![Installed FlowGL R](../man/figures/domains/FlowGL-r.png)

</details>

## Reproduce

Install the current R source package and Python wheel into isolated libraries. Run each independent program under inst/examples/plotengine/domains, then Export(chart, directory). The maintained browser driver tools/qualify_native_domains.js accepts CASES and OUTPUT substitutions, uses actual native readback and screenshots, and checks exact binary64 values and stable chart instances through 1100 → 390 → 768 → 1100 widths. FlowGL is checked through its native particle surface instead of a fictitious finished event. Regenerate this page with python tools/build_domain_gallery.py, then run python tools/build_readme_m6.py.

Only implemented and source-bound evidence is counted. The ledger explicitly lists the remaining custom-series, advanced interval/statistical and expanded GL work; generic NativeChart access does not qualify a missing named plot type.
