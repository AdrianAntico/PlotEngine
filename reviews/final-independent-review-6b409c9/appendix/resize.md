# Displays, resizing, and embedding

The implementation is a custom CSS grid plus pointer handlers in `python/src/plotengine/assets/vi-resize.js` (the R copy is `inst/htmlwidgets/lib/vi-live/vi-resize.js`) and a `ResizeObserver` in `plotengine.js` that calls `resizeTo`, which calls `chart.resize({width, height})` on the existing instance. Dispose/re-init is a different path, used when the option is replaced. Nothing in this review suggested replacing that implementation. The drag code is about 370 lines, it clamps minima, and it distinguishes standalone charts, boards, tabs, sections, host pages, and iframes.

## What Chrome did

Numbers are from `evidence/interact.json`.

**Standalone.** `Lines(..., width=640, height=280)` opened at host 640 by 280, chart 638 by 278. Three handles: width, height, and both. A corner drag grew the host to 794 by 354 and the chart to 792 by 352. `getChart() ===` the object captured before the drag. A legend toggle to `{y: false}` was still false after another drag, on that same object. Dragging inward stopped at host 160 by 120 (chart 158 by 118). `PlotEngine.sizing.capture()` returned `{version: 1, hosts: [{id: "host-0", width: 160, height: 120}]}`.

**Keyboard.** Focusing the corner handle and pressing ArrowRight left the width at 740. The handles are in tab order and named. They do not implement arrow-key adjustment (PE-KEY-01).

**Touch.** A `PointerEvent` with `pointerType: "touch"` on the east handle changed the host width from 740 to 818 and kept the same chart object. The chart width was read in the same turn, before the async `ResizeObserver`, so it had not caught up yet. A physical phone was not used.

**Display.** A two-panel board started at columns `521px 521px` with one column handle and one row handle. Headers were “Panel line” and “Panel bar”. Chart titles were “Line title” and “Bar title”. After a column drag and a row drag the tracks were `651.766px 390.234px` and `573px`. Both chart objects were the originals. Capture reported widths `[1.251, 0.749]` and the panel boxes.

**Phone.** At a 400px viewport the board set `data-vi-phone="1"` and a single `380px` column. Screenshot: `evidence/probe-display-phone.png`.

**Nested.** Two boards, three charts, headers “Nested board”, “Panel line”, “Panel bar”, and “Again”. One column handle and three row handles were present. The inner divider was not itself dragged.

**Tabs.** ArrowRight selected the second tab and hid the first. A resize handle is present on the tab set.

**Host and iframe.** `to_html(host=True)` puts `data-vi-sizing="host"` on the body and renders no `.vi-resize-host` and no handle. The iframe page has no handle outside the frame. Inside the frame the chart reached `data-vi-render=ready` and had no handle. `vi-resize.js` treats `top !== self` as host-owned, which is what suppressed the iframe handles.

## Persistence

Python `capture_size` on a two-chart Display stored heights 280 and 340 and widths `[1.4, 0.6]` without changing the originals (still 460). `Save` / `Open` restored those heights and the rows, including a `-0.0`. A nested capture wrote the inner board’s widths onto the inner chart only.

R `CaptureSize` returns a `vi_board`. The probe in this review looked for `$charts` and `$height` and did not find them; the object’s names are `panels`, `layout_options`, and `partition_labels`. That was a bad probe accessor, not a demonstrated loss. The Python round trip is the one that was checked end to end.

Live browser geometry and the captured authoring box are different objects. The page changes size immediately. `capture_size` / `CaptureSize` copy that record onto a new chart. `Save` writes the chart it is given. The README says the same thing.

## Maintainability

The grid is generated in Python `display.py` / R layout code and then mutated by the pointer handlers (`gridTemplateColumns` as fractional tracks, `gridTemplateRows` as pixels). Minima are 160 by 120 for a standalone host and 100 for a board track. Phone layout starts at 560px. Repeated drags in one session did not replace the chart object or clear `data-vi-render`. A third-party grid would have to reimplement host detection, capture, phone stacking, and the ECharts resize hook. This review did not find a defect that such a replacement would fix.
