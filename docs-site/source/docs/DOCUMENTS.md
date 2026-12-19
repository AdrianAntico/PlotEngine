# Word and PDF

PlotEngine writes one chart into a Word file and writes one chart as a PDF.
The manifest contracts are `documents/1` and `pdf/1`.

`acceptance.evidence` is `LibreOffice`. These writers do not claim Microsoft
Office or Windows acceptance. A file that LibreOffice opens is LibreOffice
evidence only.

Native Word charts use the PowerPoint chart writer. `harvest_office_chart`
calls `_write_chart` and `patch_chart`, then the document stores that chart
part and its embedded workbook. There is no second chart-XML builder.

## Constructors

```python
DocumentParams(path, index, width, height)
DocumentExportParams(fallback="vector", title=False, caption=False,
                     alt_text=None, values="display", sidecar=True)
PDFParams(path, width, height, title=False)
```

The same names and defaults exist in R.

`DocumentParams` width and height are positive integers in English Metric
Units (914400 per inch). `index` is the 0-based paragraph where the chart is
inserted. A missing file is created when `index` is 0. `PDFParams` width and
height are positive integers in PDF points (72 per inch).

```python
AddToDocument(chart, DocumentParams=DocumentParams(path=path, index=0, width=width, height=height))
SavePDF(chart, PDFParams=PDFParams(path=path, width=width, height=height))
```

R uses the same argument names. R checks them, saves the chart, and runs
`python -m plotengine.documents`.

## Native chart or vector image

`DocumentCapabilities()` reads the same table as `SlideCapabilities()`.
`placement` is the Word decision:

- `native-chart` is a DrawingML chart part plus an embedded workbook. The
  supplied numbers are rewritten with the same signed-zero and binary64 text
  the PowerPoint writer uses. `numeric.workbook_exact` is true. A painted
  data label is that same text, with `showVal` off, so a host does not format
  `-0.0` as `0`. Axis ticks keep their number format.
- `native-table` is a Word table of the supplied values. Boxes and heatmaps
  use it. Office has no chart type for either family. The cell text is
  Python `repr`, so `-0.0` stays `-0.0`. This is not a picture.
- `vector-image` is a high-resolution SVG. It is used when the family has no
  Office chart and is not a box or a heatmap. The manifest `fallback_reason`
  says which, and why. Treemap, sunburst, and funnel are chartex charts in
  PowerPoint. Word keeps the vector image for those families. Sankey, tree,
  network, chord, theme river, pictorial bar, scene, transitions, surface
  views, the 3D and GL families, and geographic charts stay pictures because
  Office has no equivalent chart, not because a layout could not be supplied.
  Distribution ridge and violin stay pictures for the same reason. The SVG
  metadata lists the supplied numbers with Python `repr`, so `-0.0` stays
  `-0.0`.

`fallback="refuse"` raises `DOCUMENT_UNSUPPORTED` instead of writing the SVG.
Nothing is left blank and described as a chart.

A native family can still take the vector path for one chart when the
planner already refuses a native Office chart, for example a secondary axis
or a mark band. The manifest for that call is the record of which path ran.

## PDF

`SavePDF` draws the chart with PDF path and text operators. The page has no
image XObject. A data label is the supplied value text, including `-0.0` and
a full binary64 value. Exact values are also stored in the document
information dictionary. A chart with no drawable Office or shape geometry is a vector
table of the supplied values, and `fallback_reason` says the interactive
layout was not drawn.

## Install

Native Word charts need `pip install plotengine[slides]` because they reuse
that chart writer. Vector images and PDF do not import python-pptx.
