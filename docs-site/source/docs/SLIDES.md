# PowerPoint slides

PlotEngine writes one chart into a PowerPoint file. The manifest contract is
`slides/1.1`. A reader accepts `slides/1` and `slides/1.1`; this writer emits
`slides/1.1`. The classification table is `SlideCapabilities()`. The exporter
reads that same table. There is no second table and no configuration object.

`editability_class` is the class of each object:

- `native-chart` is a PowerPoint chart. Its values are in the chart cache and workbook.
- `editable-shapes` is autoshapes, connectors, freeforms, or a table. Each one can be moved or retyped. It is not a chart, and editing it does not recompute the graphic.
- `fallback-picture` is a picture. It also has `fallback_kind` `necessary` or `unsupported-by-format`. A picture is never described as editable.

The legacy component field `editability` is derived from those classes. It is not a second classification:

- `native` means every object is a native PowerPoint object, either a chart or an editable shape. It does not mean the object is a chart. Read `editability_class` for that.
- `fallback-picture` means every object is a picture.
- `mixed` means the component contains both a picture and a native object.

Install the optional writer with `pip install plotengine[slides]`
(`python-pptx>=1.0.2,<2`). Importing PlotEngine does not require it. Calling
the slide functions without it raises `SLIDES_UNAVAILABLE`.

## Export an R chart to an editable slide

Set `PLOTENGINE_PYTHON` to the Python executable with the matching
`plotengine[slides]` installation. With a category axis and one numeric
value per label, an inline bar or line chart can carry its values into
the PowerPoint workbook.

```r
library(PlotEngine)
orders <- NativeChart(
  XAxisParams = XAxisParams(type = "category", data = c("Jan", "Feb")),
  YAxisParams = YAxisParams(type = "value"),
  SeriesParams = SeriesParams(type = "bar", name = "Orders", data = c(12, 18))
)
receipt <- Export(orders, "Monthly orders.pptx", format = "pptx")
receipt$objects[[1]]$editability_class
```

For an R archive use `Open("orders.rds")` in R. The bridge sends the chart
options to the writer. The writer cannot read R serialization directly.
For complex options check the manifest before promising editable output.

## Constructors

```python
PptxFrameParams(left, top, width, height)
SlideExportParams(fallback="picture", picture=None, title=False, caption=False,
                  alt_text=None, values="display", sidecar=True)
SlideTargetParams(path, index)
```

The same names and defaults exist in R. Values are integers in English Metric
Units (914400 per inch). `width` and `height` are positive. `left` and `top`
are nonnegative. A float, boolean, or `None` is refused.

`SlideExportParams.title` and `caption` default to false so a host can draw
the report title itself. Painted data labels are the supplied value text
(`repr`, so `-0.0` and a binary64 value stay intact) whether `values` is
`display` or `exact`. Axis ticks keep their number format.
`picture` is a PNG produced by PlotEngine's own renderer. This package does
not rasterize a chart in Python.

## Export and AddToSlide

`Export(chart, path)` still writes the HTML folder. `Export(chart, path,
format="pptx")` writes one 16:9 slide (12192000 by 6858000 EMU) and
`<name>.slides.json`. The default frame is the slide inset by 457200 EMU.
`AddToSlide(chart, slide, PptxFrameParams(...))` writes into an existing
slide. In Python, `slide` is a python-pptx slide or `SlideTargetParams`. In
R, `slide` is `SlideTargetParams`. The call does not add slides or change
slide size.

R checks its arguments, saves the chart with `Save`, and runs
`python -m plotengine.slides`. `PLOTENGINE_PYTHON` selects the interpreter;
otherwise `python3` or `python` is used. The manifest records
`"executor": "python"` and the Python and python-pptx versions.

The component id is `metadata["id"]` when that is a nonempty string,
otherwise the chart family. Shape names look like
`PlotEngine:<id>:chart`.

## Native charts

Values come from the retained supplied columns, not from rendered text.

| Family | PowerPoint chart |
| --- | --- |
| Lines, category x, and a Date x | `LINE` or `LINE_MARKERS` |
| Lines, numeric x, and time x | `XY_SCATTER_LINES` or `XY_SCATTER_LINES_NO_MARKERS` |
| Bars | clustered, stacked, or 100% column; horizontal uses bar |
| Areas | `AREA`, `AREA_STACKED`, or `AREA_STACKED_100` |
| Points | `XY_SCATTER`; a `size_by` column is `BUBBLE` |
| Pie | `PIE`; `hole > 0` is `DOUGHNUT` |
| Radar | `RADAR`, `RADAR_MARKERS`, or `RADAR_FILLED` |
| Histogram | `COLUMN_CLUSTERED` with no gap. Categories are `[lower, upper)` labels |
| Distribution density, calibration, and ROC | scatter lines without markers |
| Distribution qq | `XY_SCATTER` |
| Candles | stock chart: open, high, low, close |
| Diagnostics residuals | XY scatter plus `reference:origin` |
| Effect scatter | `XY_SCATTER`; the ripple is not represented |
| Bar and line on one axis | column or bar chart plus a line chart |
| Numeric step lines | XY scatter-with-lines of derived step vertices |
| Scatter with a retained colour column | XY scatter with per-point fill |

Date values are category labels. A time value on a numeric axis is POSIX
seconds, and the manifest says so. Histogram bins are categories, not a
numeric axis. A single-series line may carry a hidden value-color gradient;
the slide uses one series color and lists that gradient as not represented.
A category step line stays a picture. A constant mark line on an XY chart is
an extra dashed series. Any other mark, a secondary axis, a JavaScript
number formatter, and evolution frames stay pictures.

## Editable shapes

These are not charts. The supplied numbers are in the shape text, the alt
text, and the sidecar.

| Family | Objects |
| --- | --- |
| Boxes | IQR rectangle, median, whiskers, caps, outliers, value axis |
| Forest | estimate marker and a line from the supplied lower to upper. Custom chart error bars did not survive LibreOffice 24.2 or 25.2 |
| Heatmap, matrix heatmap, calendar | native table; a rectangle grid above 40 on a side or 1,600 cells; a picture above 2,500 cells |
| Rose pie | one pie wedge per stage, or a block arc when the pie has a hole |
| Polar bars, lines, and scatter | block arcs, a polyline, or ovals |
| Parallel, ternary, vectors, gauge | polylines, a triangle and points, arrow connectors, or a gauge arc |

Treemap, sunburst, and funnel are Office chartex charts (`cx:chart`,
content type `application/vnd.ms-office.chartex+xml`). Office lays out the
rectangles, rings, and stages from the category levels and the supplied
values. The point text uses Python `repr`, so `-0.0` stays `-0.0`. The
embedded sheet writes signed zero as `-0`. The graphic frame is inside
`mc:AlternateContent`. `mc:Choice Requires="cx1"` is the chartex frame.
`cx1` is `http://schemas.microsoft.com/office/drawing/2015/9/8/chartex` and
is listed in `mc:Ignorable`. `mc:Fallback` is a picture of static chart shapes for a reader that has no
chartex. Funnel trapezoids follow the supplied stage values, the geometry
the slide drew at `14ccf324`. Treemap and sunburst had no static geometry
at that commit: a slide without a caller-supplied picture was refused, and
Word and PDF drew a table of the values. The fallback now draws rectangles
and rings from the supplied hierarchy. It is not the ECharts layout. This
is not a PowerPoint acceptance test. LibreOffice 24.2.7.2 draws those
shapes. The pages are `docs/evidence/libreoffice-chartex-fallback/`. That
is LibreOffice evidence.

Boxes stay editable shapes. Office `boxWhisker` recomputes quartiles from
raw observations, and Boxes stores a supplied five-number summary. A native
box would not be those quartiles. PlotEngine has no waterfall or pareto
family. Histogram stays a column chart of the supplied bins; a chartex
histogram would recompute the bins.

Sankey, tree, and network stay pictures because Office has no chart of those
data. Tree is not SmartArt. Chord, theme river, pictorial bars, scenes, and
transitions stay pictures for the same reason. Surface views and ECharts-GL
surfaces are not the Office `surfaceChart` grid. 3D scatter, path, vector,
bar, and flow charts have no Office chart. Geographic charts stay
`unsupported-by-format`: `regionMap` resolves known region names and does not
plot these geometries. Radar, bubble, and stock are already native charts.
A secondary value axis is an Office combo axis, and the planner still refuses
it because that mapping is not verified.

## Picture fallback

`fallback="picture"` requires `picture`. `fallback="refuse"` raises
`SLIDES_UNSUPPORTED`. Nothing is left blank and described as editable.

## Numbers

Chart-cache text uses Python `repr`, so `-0.0` stays `-0.0`. After
python-pptx writes the workbook, numeric cells are rewritten. Signed zero is
the workbook text `-0`. Missing points are gaps (`dispBlanksAs="gap"`), not
zeros. The file we write is exact. LibreOffice 24.2, like 25.2, can round
values when it saves again. That is a target-application limit. The manifest
and the chart archive remain the authority.

`numeric.workbook_exact` is true only when the component contains a
`native-chart` object. For that object the chart workbook was rewritten to
the supplied values. It is false for `editable-shapes` and for pictures,
including when `editability` is `native`, because those objects have no chart
workbook. Their exact values are in the shape text, the alt text, and the
sidecar.

LibreOffice 25.2.7.2 keeps that shape alt text. LibreOffice 24.2.7.2 drops it
on an ordinary save. Both versions keep the shape names, and they keep rose
wedge angles. A box moves by a few hundred EMU, which is smaller than the gap
between the supplied statistics.

`not_represented` lists tooltip, brush selection, animation, data zoom,
toolbox, and any other dropped encoding.

## Manifest

Every call returns a `slides/1.1` object and, for `Export(format="pptx")`,
writes it beside the deck. Readers accept `slides/1` and `slides/1.1`.
`editability` is the legacy summary described above. Every object has
`editability_class`, and a picture also has `fallback_kind`.
`numeric.workbook_exact` is true only for a native chart, as described under
Numbers. `SlideCapabilities()` returns the classification without writing a file.
`sidecar.part` is the custom XML part when `sidecar=True`.
`sidecar.document_sha256` is always the digest of the native spec and
datasets.
