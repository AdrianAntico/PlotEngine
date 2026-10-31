# Family coverage

Visual design status for the public chart families. The layout and grid sprint stays unstarted until every supported plot family has had this treatment and the results have been reviewed.

Completed visual design means an atlas of installed R and Python browser captures, with the defaults and the known gaps recorded. A concept image is a design reference. It is not installed output.

## Completed visual design

| Family | Where | Remaining visual work | R/Python parity | Unrelated limits |
|---|---|---|---|---|
| Lines | `3ef1fdb`, [lines and bars atlas](../lines-bars-atlas) | Header fitting for several titles. R end labels have no reserved right margin. | High-level `Lines` with a second axis fails the mapping check. `vi_line` accepts `axis="right"` and the named-constructor themes. Python `Lines(..., axis=1)` accepts `ink`. | Missing values stay missing. `connectNulls` stays false. |
| Bars | `3ef1fdb`, [lines and bars atlas](../lines-bars-atlas) | Same header and grid limits as lines. | Horizontal value domains are `x_min` / `x_max` in R. R refuses a duplicate y name and a structural native series name. Python can encode one column twice and can rename a series. | Waterfalls, ranges, and progress use supplied columns and explicit domains. |
| Areas | [visual excellence 2](../visual-excellence-2), on this tree before the points work | None in that atlas's own notes beyond the recorded fill and marker behavior. | Both languages. | Supplied gaps stay open. The chart does not estimate a band. |
| Heatmap | [visual excellence 2](../visual-excellence-2) | None in that atlas's own notes beyond native label contrast. | Both languages. R cells can use the theme texture when a pattern is explicit. | No clustering, imputation, or normalization. |
| Points, scatter, bubble | This points atlas, [points](../points-atlas) | `Points3D` is a separate family. A single-series Python `legend='bottom'` can still hide the legend. That existing expectation was not weakened. | Python grouped series are named `East / y`. R names are `East`, `West`, `North`. R adds a provenance subtitle when no source metadata is passed. | Size is a linear pixel map of the supplied column. Dense clouds are not sampled. No regression or smoother is added. The piecewise color bar can also report a numeric range of 0 to 200 beside its categories. |
| Distributions | This distributions atlas, [distributions](../distributions-atlas) | Python histograms are category bars, so they are not variable-width. Python `Boxes` has no outlier argument. Narrow category axes can omit some bin names. Histogram fills are lighter at the top of each bar. | R `Histogram` draws supplied lower, upper, count, and closure. Python `Distribution(kind='histogram')` draws supplied category counts. Density opacity is 0.28 in R and 0.30 in Python. R `vi_distribution` refuses a group column. Python `Distribution(group=)` overlays supplied curves. R `vi_distribution` does not apply a theme by itself. | No binning, density, quantile, fit, tail probability, or curve area is computed. The residual dashed line is the constant 0. Include-0 padding is display space, snapped outward to two significant figures. A caller minimum or maximum wins. The unit square is used only when every finite supplied coordinate is already inside it. |
| Part to whole | This part-to-whole atlas, [part to whole](../part-whole-atlas) | More than six slices use a scroll legend and hide overlapping outside labels. A zero slice has no arc. Neighboring thin slices can crowd inside numbers at 390 pixels. Cartesian bars still hatch by default. | Python `Pie` accepts a hole and a rose. Funnel and gauge are R constructors. R `Pie` refuses a missing slice value. Python keeps a missing value as an empty slice. | Labels print the supplied name and value. No share, total, conversion rate, or gauge target is computed. Funnel `sort = "none"` keeps the supplied stage order. A gauge domain is the caller's `min` and `max` and must contain the value. Gauge ticks mark that domain. |
| Hierarchies | This hierarchy atlas, [hierarchies](../hierarchy-atlas) | Children fill the parent rectangle, so unused parent mass is not a visible hole and is not a remainder node. A sunburst drill keeps the ancestor value in the inner disk without the ancestor name. A default treemap breadcrumb can name a child while the full tree is still drawn. Thin sunburst labels rotate. | No matching Python constructor. | Area is the supplied value. Ring radius and containment are depth. Sibling color is paint. A zero stays zero area. A missing value is refused. A child sum above the supplied parent is refused. No share is computed. |

## Remaining visual work

These families have public constructors. They have not had this program's visual-excellence pass.

| Group | Families | Parity to respect | Scientific or renderer limit |
|---|---|---|---|
| Relational | `Sankey`, `Network`, `Scene`, `Transitions` in both languages. Python `Network` and `Transitions` call `Scene`. | Same public names, different argument layout. | Endpoint identity is supplied. Weights are not assessed. |
| Parallel | R `vi_parallel`. | No matching Python constructor. | Supplied coordinates across the named variables. |
| Spatial geometry | R `Vectors`, `Forest`, `Ternary`, `SurfaceViews`. Python `Forest`. | Ternary, 2D vectors, and surface views are R constructors. | Forest draws supplied estimate, lower, and upper. Vectors draw supplied endpoints. |
| 3D | R `Surface3D`, `vi_points_3d`, `vi_path_3d`, `vi_vectors_3d`. Python `Surface3D`, `Points3D`, `Path3D`, `Vectors3D`. | Both languages have the four geometry roles. | Supplied coordinates. A native GL export can be blank; automatic image export of that surface stays withheld. |
| Time and playback | `Candles` in both languages. `Evolution` in both languages. | Candles use supplied open, close, low, and high. Evolution plays supplied line, bar, area, or scatter frames. | The player does not forecast. Candle geometry is the supplied OHLC. |
| Composition | `Display`, tabs, sections, and worlds. | Already shared. | This is the later layout and grid sprint. It is not started. |

## Catalog rows without a public chart constructor

These ECharts catalog rows are unsupported chart families here. They are not unfinished visual work, and they are not a reason to add a renderer: map, radar, tree, pictorialBar, themeRiver, calendar, matrix, chord, globe, bar3D, graphGL, map3D, scatterGL, linesGL, flowGL.

`data_only_option` is a native option for supplied interval or diagnostic coordinates. It is not a chart constructor.

The six themes stay: studio, nocturne, editorial, aurora, copper, and ink. Native ECharts options stay available on the families above.
