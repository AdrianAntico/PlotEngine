---
name: plotengine
description: Draw supplied data with PlotEngine. Use for chart construction, typed Params, themes, Display, Update, Save, Open, Export, resizing, and recovery from a refused call.
---

# PlotEngine

Use the installed package. Discover from the exported API, then construct. Do not invent a constructor or a parameter name.

## Discover

- `Discover()` returns families, operations, themes, and the example `Discover("Lines")`.
- `Discover("Lines")` returns parameter names, required names, roles, and one example. It does not return a documentation page.
- A name that is not exported raises an error that tells you to call `Discover()` again.

## Construct

- Pass a Polars frame in Python or a data.table in R. Map columns with the role names from Discover, such as `x` and `y`.
- A Date column and a timezone-aware datetime use a time axis, so irregular dates are spaced by elapsed time. Character dates stay categorical. `XAxisParams(type="category")` or `type="time"` selects the other axis. Python bars keep one slot per row. An R bar with a Date x column uses a time axis. A timezone-naive Python datetime stays categorical.
- Theme names come from `Discover()`. The ordinary default is `nocturne`.
- Typed configuration uses `TitleParams`, `XAxisParams`, `CalendarParams`, and the other `*Params` constructors. Omission inherits. `None` / `NULL` clears one property.
- `CalendarParams(cellSize=12)` sizes the cells. Do not also set `right`, `bottom`, `width`, or `height` on an axis that cell size owns. Omit those keys, or omit `cellSize` to fill the frame.
- Grouped lines can label the series at the last point. The supplied values stay unchanged.

## Edit, compose, keep

- `Update(chart, ...)` changes presentation. It does not replace the supplied values.
- `Display([...])` composes existing charts. Panel headers are the display titles.
- `Save` / `Open` round-trip the editable chart. `Export` writes HTML. `Assets(path)` copies the runtime scripts. `Mount(chart)` returns the host-page record for `VIR.mount` or `VIPython.mount`.
- `AddToDocument(chart, DocumentParams=DocumentParams(path, index, width, height))` places one chart in a .docx file. A native Office chart is a chart part and embedded workbook. Any other chart is a vector image, and the manifest names that fallback. `SavePDF(chart, PDFParams=PDFParams(path, width, height))` writes a vector PDF. `DocumentCapabilities()` lists which families are native charts.
- A resize made with the pointer or the arrow keys stays in the browser until Python `chart.capture_size(record)` or R `CaptureSize(chart, record)` stores that box.

## Recovery

- Read the error text. `VI_CALENDAR` means the cell size and a stretch edge own the same axis: omit one of them and call again.
- `VI_MAPPING` means a named column is absent: use a column that is in the table.
- `DataOnlyOption` refuses a chart whose formatter is library JavaScript. The default calendar-day labels on a Date time axis are that kind of formatter. Keep the interactive chart, or build the category-axis chart when a data-only option is required.
- An unknown theme names the valid themes, or `Discover()` lists them.
- If a constructor name fails, call `Discover()` and use a returned family. Do not retry a name that was not in the index.
- Do not replace the supplied numbers to make a chart draw. Fix the mapping or the Params value.

## Host notes

- Python uses Polars and `None`. R uses data.table and `NULL`.
- R Shiny uses `Output` and `Render`. Python uses `Live`, `State`, and `Snapshot` for a local session.
- A host page loads `Assets(path)` and mounts `Mount(chart)` in the host document. R uses `VIR.mount`. Python uses `VIPython.mount`. `Export` remains a standalone page.
- There is no MCP server. `Discover` plus these calls is the agent interface. The measured comparison is in `docs-site/source/docs/AGENT-INTERFACE.md`.
