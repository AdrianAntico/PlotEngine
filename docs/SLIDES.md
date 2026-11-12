# PowerPoint slides

PlotEngine writes one chart into a PowerPoint file. The contract is `slides/1`.
A chart that PowerPoint can edit is a native chart object. A chart that it
cannot is a picture, and the manifest says `fallback-picture` with the reason.
A written file is not, by itself, evidence that the chart is editable.

Install the optional writer with `pip install plotengine[slides]`
(`python-pptx>=1.0.2,<2`). Importing PlotEngine does not require it. Calling
the slide functions without it raises `SLIDES_UNAVAILABLE`.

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
the report title itself. `values="display"` uses a General or simple number
format on data labels. `values="exact"` writes the shortest round-trip text.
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

Date values are category labels. A time value on a numeric axis is POSIX
seconds, and the manifest says so. Histogram bins are categories, not a
numeric axis. A single-series line may carry a hidden value-color gradient;
the slide uses one series color and lists that gradient as not represented.

## Picture fallback

These families are pictures, each with its own reason: Heatmap, Calendar,
Candles (python-pptx has no stock-chart writer), Boxes, Forest (no error-bar
API), Sankey, Chord, Network, Tree, Treemap, Sunburst, Parallel, Funnel,
Gauge, Transitions, Scene, SurfaceViews and other 3D or ECharts-GL charts,
Ternary, Vectors, geographic and map charts, polar charts, pictorial bars,
theme rivers, and effect scatter.

A chart is also a picture when it uses a step line, a rose pie, a secondary
axis, a markLine, markArea, or markPoint, a visualMap color encoding other
than the automatic single-line gradient, a line combined with bars, a ridge
or violin, a JavaScript number formatter, or evolution frames. The automatic
calendar-day axis label is not one of those formatters; the dates are
written as categories.

`fallback="picture"` requires `picture`. `fallback="refuse"` raises
`SLIDES_UNSUPPORTED`. Nothing is left blank and described as editable.

## Numbers

Chart-cache text uses Python `repr`, so `-0.0` stays `-0.0`. After
python-pptx writes the workbook, numeric cells are rewritten. Signed zero is
the workbook text `-0`. Missing points are gaps (`dispBlanksAs="gap"`), not
zeros. The file we write is exact. LibreOffice 24.2, like 25.2, can round
values when it saves again. That is a target-application limit. The manifest
and the chart archive remain the authority.

`not_represented` lists tooltip, brush selection, animation, data zoom,
toolbox, and any other dropped encoding.

## Manifest

Every call returns a `slides/1` object and, for `Export(format="pptx")`,
writes it beside the deck. `editability` is `native`, `fallback-picture`, or
`mixed`. `sidecar.part` is the custom XML part when `sidecar=True`.
`sidecar.document_sha256` is always the digest of the native spec and
datasets.
