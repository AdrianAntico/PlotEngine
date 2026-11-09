# PlotEngine final independent product acceptance review

**Decision: B. Product-ready with targeted closure.**

PlotEngine at the resizing milestone can serve as the visualization package in this ecosystem. The 33 chart families and 32 themes render in R and Python, supplied values survive construction and Save/Open, and the new container resize keeps the existing ECharts instance. Four supported behaviors still fail in ordinary use. They are finite, and they do not justify another development campaign. They do block a freeze.

This review is frozen on commit `6b409c9eabcbc7275b4ad13de6090e5ca5077815`, tree `db4cd5ea302b8843ac9baf56590c8becf6d864c8` (Adrian Antico, 8 Nov 2026 22:12 -0700, “Fill each chart to its container and resize that container without rebuilding the chart”). After fetch, `origin/main` was that same commit and tree. No runtime, API, rendering, test, or other tracked product file was changed.

Disclosure: this organization previously published a bounded review against `d81a7527` (6 Nov 2026). That review was not a product-ready 10. Its findings were retested here from scratch and are not carried forward unless this commit reproduces them.

## Scores

No average. Each score is out of 10.

| Area | Score |
| --- | ---: |
| Functional completeness | 9 |
| Human usability | 8 |
| API design and discoverability | 8 |
| Visual excellence | 8 |
| Scientific correctness | 9 |
| R/Python parity | 7 |
| Displays, resizing, and interactions | 9 |
| Agent usability | 7 |
| Agent effectiveness | 6 |
| Performance | 8 |
| Reliability | 8 |
| Integration readiness | 8 |
| Documentation | 8 |

## What is ready

A prepared table becomes an interactive chart by naming columns. Lines, Bars, Areas, Points, Pie, Heatmap, Forest, Calendar, the 3D families, and the geographic domain constructors all produced a browser canvas marked `data-vi-render=ready` in Chrome 156 on Linux. All 32 themes were rendered as the installed three-panel program (area, bars, points) in both languages. Ordinary heatmaps show every supplied cell and keep the save icon outside the grid. Forest intervals follow the supplied lower, estimate, and upper. Python Save/Open kept a signed zero and `1.0000000000000002`. Display panel headers and chart titles stay distinct. Standalone resize, column dividers, and row dividers call `chart.resize` on the same instance, and a legend selection survives that resize.

## Targeted closure

Acceptance is objective. No new chart family, theme, or layout engine.

1. **PE-END-01 (Important).** Grouped line endpoint labels collide in both languages. On a two-series line whose April values are 18 and 18.25, Python paints “Harbor” and “Market” on the same point and their text boxes share an origin. R paints both names outside the axes, stacked in the top-right margin (`grid.right` is 44 in R and 120 in Python). Accept when, for that fixture in both languages, the two endpoint labels have non-overlapping boxes and both sit in the plot margin or a reserved gutter, at desktop width and at 420px.
2. **PE-DATE-01 (Important).** A date column is a category axis in Python and a time axis in R. Python `pl.Date` stays `xAxis.type = "category"` (`python/src/plotengine/charts.py` around the calendar-date comment). R `as.Date` becomes `type = "time"` (`R/highlevel_create.R`). Irregular gaps (1 Jan, 2 Jan, 20 Jan) are equally spaced in Python and spaced by elapsed time in R. Accept when the same three dates produce the same axis type and the same relative spacing in both languages, and the README states that contract in one sentence.
3. **PE-CAL-01 (Important).** `CalendarParams(cellSize=...)` is stored and does not change the picture. Python screenshots for cell sizes 12, 80, and `["auto", 80]` are byte-identical (SHA-256 `6bf1804f…e17a09`). The default and `["auto", 28]` are a second identical pair. R accepts `list("auto", 28)`, `28`, and `c(22, 28)`; `c("auto", 28)` fails because R coerces the number to a string. Accept when cell sizes 12 and 80 produce different measured cell heights, or when the constructor refuses `cellSize` with a message that the calendar box owns the cell size.
4. **PE-AGENT-01 (Important).** The installed R package still ships `inst/AGENT_USABILITY.md` and `inst/AGENT_EFFECTIVENESS.md` as current instructions for `vi_discover()`. That function is not exported. Calling it fails with “could not find function”. The README already tells agents to use `getNamespaceExports` / `pe.__all__` and `formals` / `inspect.signature`. Accept when those installed files either match that contract or are no longer installed as guidance.

## Previously reported, retested

| Prior item | Result at this commit |
| --- | --- |
| PE-002a grouped-line endpoint overlap | Reproduced in both languages. Filed as PE-END-01. |
| PE-005 R heatmap tight margins and a save icon inside a cell | Not reproduced. Ordinary and dense heatmaps keep the save icon outside the cells. Dense windows still crowd category labels (PE-HEAT-01, minor). |
| PE-006 constructor vs `Update` line style | Not reproduced. In both languages, top-level `LineStyleParams` styles every line, and `SeriesParams(target=...)` styles one series, on construction and on `Update`. |
| PE-004 calendar `cellSize` unresolved | Reproduced as a silent no-op of the painted grid. Filed as PE-CAL-01. |

## Minor and cosmetic

- **PE-KEY-01 (Minor).** Resize handles are focusable separators. Arrow keys do not change the box. Tab order reaches them. Tabs themselves do move with the arrow keys.
- **PE-ERR-01 (Minor).** Python says `VI_MAPPING: missing columns ['missing']`. R says `mapping: missing` and does not name the column. The unknown-theme error in R does list the 32 theme names.
- **PE-HEAT-01 (Minor).** A 40 by 40 heatmap opens on a category window. The save and reset icons sit clear of the cells. Inside that window the R category labels still collide.
- **PE-LABEL-01 (Minor).** Very long bar categories are windowed, and a wrapped token (“lab”) can sit on its own under the axis.
- **PE-FOREST-01 (Minor).** The on-chart “supplied rows” table rounds pi to about 3.142. The series payload still carries the full supplied float in Python.
- **PE-TEST-01 (Minor for users, real for the suite).** The suites are not green. See the test appendix. The failures inspected are stale tests calling removed helpers, not a broken public constructor.

Pie does not offer a stack toolbox item. Lines do offer line, bar, and stack, which is appropriate for that family.

## Verified, not reproduced, untested

**Verified.** 33 family constructors and 32 themes in both languages; domain constructors in Python (choropleth, geo points, routes, bubbles, flow, polar, matrix heatmap, pictorial, effect scatter, theme river, and the grouped/stacked/smooth/step variants); Display board, tabs, sections, nested boards, panel headers versus chart titles; standalone width, height, and corner resize; minimum 160 by 120; explicit width and height as the initial box; legend selection across resize; column and row dividers; phone stacking at 400px; host and iframe pages with no resize handles; Python `capture_size` and Save/Open of nested display heights; signed zero and a 1 ulp float through Python Save/Open; missing values left null; category order West, East, North kept; forest intervals; 20k-point line and 80 by 80 heatmap constructed without dropping rows.

**Previously reported, not reproduced here.** PE-005 save icon inside a heatmap cell. PE-006 line-style disagreement between the constructor and `Update`.

**Untested.** Safari, Firefox, and any browser other than Chrome 156 on Linux. Physical touch hardware (pointer events with `pointerType: "touch"` did resize the host). Shiny sessions and Python `Live` paint acknowledgements. A current ReportIntelligence import against this commit. A fresh language-model agent (no MCP server and no skill package are in the repo). R wall-clock benchmarks. A long memory soak. The full 33 by 32 theme matrix. `data-vi-resize="off"` in the browser (the attribute is implemented; host and iframe paths were the ones exercised). Dragging a nested board’s own divider, as opposed to counting its handles.

## Remaining actions

Do the four acceptance checks above. Re-run the two test suites and either update the stale tests to the public API or show that a failure is a user-facing bug. Do not open a new visual system, a new dependency for the grid, or a new chart family as part of this closure.

Contact sheets of every family and every theme are in [the gallery appendix](appendix/gallery.md). Reproduction steps, the environment, tests, resize measurements, and the agent tasks are in the other appendices. The scorecard is `SCORECARD.md`.
