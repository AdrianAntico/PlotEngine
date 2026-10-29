# Visual gallery

Actual installed VI output. Each card links runnable prepared fixtures and shows its real R/Python call. Native-option cards expose ECharts capabilities without inventing dedicated constructors. [Run every card](inst/examples/product-gallery/README.md). [Historical gallery](GALLERY-HISTORICAL.md).

## Bars, ready to present

![Bars, ready to present](man/figures/product-gallery/python-bars.png)

Every bar is a supplied value; no implicit aggregation.

API route: **constructor**.

**Python**

```python
vi.Bars(orders,'month','revenue',title='Revenue by month',y_label='Revenue')
```

**R**

```r
Bars(orders,'month','revenue',title='Revenue by month',y_label='Revenue')
```

## Lines with supplied gaps

![Lines with supplied gaps](man/figures/product-gallery/python-lines.png)

Connects supplied points; does not fit a model.

API route: **constructor**.

**Python**

```python
vi.Lines(xy,'x','y',title='A supplied relationship',show_symbol=True)
```

**R**

```r
Lines(xy,'x','y',title='A supplied relationship',native=list(series=list(list(showSymbol=TRUE))))
```

## Area and accumulation

![Area and accumulation](man/figures/product-gallery/python-areas.png)

Area fill is presentation; cumulative mathematics remains upstream.

API route: **constructor**.

**Python**

```python
vi.Areas(orders,'month','revenue',title='Prepared totals')
```

**R**

```r
Areas(orders,'month','revenue',title='Prepared totals')
```

## Scatter and identities

![Scatter and identities](man/figures/product-gallery/python-points.png)

Shows supplied coordinates; no fitted trend is added.

API route: **constructor**.

**Python**

```python
vi.Points(xy,'x','y',title='Supplied coordinates',symbol_size=16)
```

**R**

```r
Points(xy,'x','y',title='Supplied coordinates',native=list(series=list(list(symbolSize=16))))
```

## Bars + line + two axes

![Bars + line + two axes](man/figures/product-gallery/python-mixed.png)

Revenue and visits have separate explicit axes. Their scales are not comparable.

API route: **composition**.

**Python**

```python
vi.Bars(orders,'month','revenue',layers=[vi.layer('visits','line',axis=1)],y_label='Revenue',secondary_label='Visits',title='Two supplied measures')
```

**R**

```r
Bars(orders,'month','revenue',layers=list(vi_series('visits','line',axis=1L)),y_label='Revenue',secondary_label='Visits',title='Two supplied measures')
```

## Grouped comparisons

![Grouped comparisons](man/figures/product-gallery/python-grouped.png)

Both prepared series retain their supplied values.

API route: **constructor**.

**Python**

```python
vi.Bars(orders,'month',['revenue','plan'],title='Actual and plan',legend='bottom')
```

**R**

```r
Bars(orders,'month',c('revenue','plan'),title='Actual and plan',legend='bottom')
```

## Explicitly stacked series

![Explicitly stacked series](man/figures/product-gallery/python-stacked.png)

Illustrative additive components only; stacking is not an analytical claim.

API route: **constructor**.

**Python**

```python
vi.Bars(orders,'month',['revenue','plan'],stacked=True,title='Two additive supplied components')
```

**R**

```r
Bars(orders,'month',c('revenue','plan'),stack=TRUE,title='Two additive supplied components')
```

## Heatmaps

![Heatmaps](man/figures/product-gallery/python-heatmap.png)

Cell values and categorical axes are supplied.

API route: **constructor**.

**Python**

```python
vi.Heatmap(heat,'column','row','value',title='Supplied matrix')
```

**R**

```r
Heatmap(heat,'column','row','value',title='Supplied matrix')
```

## Candlesticks

![Candlesticks](man/figures/product-gallery/python-candles.png)

Open, close, low and high are supplied; no trading or return model.

API route: **constructor**.

**Python**

```python
vi.Candles(ohlc,'day',title='Supplied OHLC')
```

**R**

```r
Candles(ohlc,'day',title='Supplied OHLC')
```

## Parts of a whole

![Parts of a whole](man/figures/product-gallery/python-pie.png)

Values are supplied; the visual share does not estimate uncertainty.

API route: **constructor**.

**Python**

```python
vi.Pie(orders,'month','revenue',title='Prepared composition')
```

**R**

```r
Pie(orders,'month','revenue',title='Prepared composition')
```

## Sankey flows

![Sankey flows](man/figures/product-gallery/python-sankey.png)

Flows are supplied; no conservation/balance inference is performed.

API route: **constructor**.

**Python**

```python
vi.Sankey(flows,'source','target','value',title='Prepared flow')
```

**R**

```r
Sankey(flows,'source','target','value',title='Prepared flow')
```

## Network relationships

![Network relationships](man/figures/product-gallery/python-network.png)

Nodes, relationships and positions are supplied.

API route: **constructor**.

**Python**

```python
vi.Network(nodes,edges,x='x',y='y',title='Supplied relationships')
```

**R**

```r
Network(nodes,edges,x='x',y='y',title='Supplied relationships')
```

## Process scenes

![Process scenes](man/figures/product-gallery/python-scene.png)

Represents supplied entities and edges, not a process estimator.

API route: **constructor**.

**Python**

```python
vi.Scene(nodes,edges,x='x',y='y',title='Prepared process')
```

**R**

```r
Scene(nodes,edges,title='Prepared process')
```

## Supplied intervals

![Supplied intervals](man/figures/product-gallery/python-forest.png)

Bounds and estimates are supplied. No confidence or coverage level is inferred.

API route: **constructor**.

**Python**

```python
vi.Forest(intervals,'label','estimate','lower','upper',reference=0,title='Supplied estimates and bounds')
```

**R**

```r
Forest(intervals,'label','estimate','lower','upper',reference=0,title='Supplied estimates and bounds')
```

## Prepared distribution density

![Prepared distribution density](man/figures/product-gallery/python-density.png)

R uses an ordinary line here; Python has a supplied Distribution adapter. Neither estimates density.

API route: **constructor**.

**Python**

```python
vi.Distribution(xy,'x','density',title='Supplied density')
```

**R**

```r
Lines(xy,'x','density',title='Supplied density')
```

## Prepared cumulative distribution

![Prepared cumulative distribution](man/figures/product-gallery/python-cdf.png)

Cumulative mass is supplied, not a confidence interval.

API route: **constructor**.

**Python**

```python
vi.Lines(xy,'x','cdf',title='Supplied cumulative mass')
```

**R**

```r
Lines(xy,'x','cdf',title='Supplied cumulative mass')
```

## Prepared five-number geometry

![Prepared five-number geometry](man/figures/product-gallery/python-boxes.png)

No quartiles/outliers are estimated. The summaries are caller-supplied.

API route: **constructor**.

**Python**

```python
vi.Boxes(boxes,'label','lower','q1','median','q3','upper',title='Supplied summaries')
```

**R**

```r
Boxes(boxes,'label','lower','q1','median','q3','upper',title='Supplied summaries')
```

## Model diagnostic results

![Model diagnostic results](man/figures/product-gallery/python-diagnostics.png)

Fitted values/residuals come from the analytical owner; no model is fitted.

API route: **constructor**.

**Python**

```python
vi.Diagnostics(xy,'x','residual',title='Supplied residuals')
```

**R**

```r
Diagnostics(xy,'x','residual',title='Supplied residuals')
```

## Supplied 3D surfaces

![Supplied 3D surfaces](man/figures/product-gallery/python-surface3d.png)

A supplied grid is rendered using ECharts-GL; no new mathematical surface is estimated.

API route: **constructor**.

**Python**

```python
vi.Surface3D(surface,'x','y','z',title='Supplied surface')
```

**R**

```r
Surface3D(surface,'x','y','z',title='Supplied surface')
```

## Supplied 3D points

![Supplied 3D points](man/figures/product-gallery/python-points3d.png)

All three coordinates are supplied.

API route: **constructor**.

**Python**

```python
vi.Points3D(surface,'x','y','z',symbol_size=14,title='Supplied spatial points')
```

**R**

```r
vi_points_3d(surface,'x','y','z',point_size=14,title='Supplied spatial points')
```

## Supplied 3D paths

![Supplied 3D paths](man/figures/product-gallery/python-path3d.png)

Connects supplied vertices; visual segments are not extra scientific states.

API route: **constructor**.

**Python**

```python
vi.Path3D(path,'x','y','z',title='Supplied spatial path')
```

**R**

```r
vi_path_3d(path,'x','y','z',path='path_id',title='Supplied spatial path')
```

## Supplied 3D vectors

![Supplied 3D vectors](man/figures/product-gallery/python-vectors3d.png)

Both endpoints are supplied; no vector field is calculated.

API route: **constructor**.

**Python**

```python
vi.Vectors3D(vectors,'x','y','z','xend','yend','zend',id='id',title='Supplied vector endpoints')
```

**R**

```r
vi_vectors_3d(vectors,'x','y','z','xend','yend','zend',id='id',title='Supplied vector endpoints')
```

## Hierarchical treemaps

![Hierarchical treemaps](man/figures/product-gallery/python-treemap.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['treemap'])
```

**R**

```r
vi_chart(native$treemap)
```

## Sunburst hierarchy

![Sunburst hierarchy](man/figures/product-gallery/python-sunburst.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['sunburst'])
```

**R**

```r
vi_chart(native$sunburst)
```

## Funnel stages

![Funnel stages](man/figures/product-gallery/python-funnel.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['funnel'])
```

**R**

```r
vi_chart(native$funnel)
```

## Native gauges

![Native gauges](man/figures/product-gallery/python-gauge.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['gauge'])
```

**R**

```r
vi_chart(native$gauge)
```

## Radar profiles

![Radar profiles](man/figures/product-gallery/python-radar.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['radar'])
```

**R**

```r
vi_chart(native$radar)
```

## Native trees

![Native trees](man/figures/product-gallery/python-tree.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['tree'])
```

**R**

```r
vi_chart(native$tree)
```

## Calendar heatmaps

![Calendar heatmaps](man/figures/product-gallery/python-calendar.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['calendar'])
```

**R**

```r
vi_chart(native$calendar)
```

## Parallel-coordinate ensembles

![Parallel-coordinate ensembles](man/figures/product-gallery/python-parallel.png)

Native ECharts options using the shared VI renderer. Values/hierarchy are supplied; no dedicated Python constructor is claimed.

API route: **native**.

**Python**

```python
vi.Chart(native['parallel'])
```

**R**

```r
vi_chart(native$parallel)
```

## Prepared histogram bins

![Prepared histogram bins](man/figures/product-gallery/r-histogram.png)

R-only named constructor. Boundaries, counts and closure are supplied; VI does not bin observations.

API route: **constructor**.

**Python**

No same-named Python adapter is claimed by this example. Use the documented native route or R adapter.

**R**

```r
Histogram(bins,'lower','upper','count',title='Supplied bins and counts')
```

## Supplied ternary coordinates

![Supplied ternary coordinates](man/figures/product-gallery/r-ternary.png)

R-only high-level constructor in this gallery; no Python parity claimed. Supplied fractions are not inferred.

API route: **constructor**.

**Python**

No same-named Python adapter is claimed by this example. Use the documented native route or R adapter.

**R**

```r
Ternary(ternary,'a','b','c',id='id',title='Supplied composition')
```

## Supplied vector geometry

![Supplied vector geometry](man/figures/product-gallery/r-vectors2d.png)

R-only named vector adapter here; no field estimation.

API route: **constructor**.

**Python**

No same-named Python adapter is claimed by this example. Use the documented native route or R adapter.

**R**

```r
Vectors(vectors,'x','y','xend','yend',id='id',title='Supplied planar endpoints')
```

## Surface and cross-sections

![Surface and cross-sections](man/figures/product-gallery/r-surfaceviews.png)

R-only high-level composition. Cross-sections use supplied grid coordinates.

API route: **constructor**.

**Python**

No same-named Python adapter is claimed by this example. Use the documented native route or R adapter.

**R**

```r
SurfaceViews(surface,'x','y','z',at_x=0,at_y=0)
```
