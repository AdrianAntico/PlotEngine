# Four-engine performance qualification

Run this alongside the [seven-page investigation](../../examples/decomposition/README.md#performance-qualification-prf).
Both checks belong to PRF. A pass on one workstation establishes a reference for that configuration.
A release comparison requires the previous qualified reference and the same inputs, host, browser and machine.

Use a quiet desktop and fresh output directories outside the repository. Install all four engines from the
builds under test in both hosts, plus Polars, data.table, jsonlite and Playwright with Chromium.
Use the same Python and R libraries for scoring as for publication. Keep the package revisions, installed
builds, raw run directories and result files together. Rscript must be on PATH. Leave assertions enabled.

```sh
python dev/performance/run.py /results/current
python dev/performance/lines.py /results/current
python dev/performance/verify_filters.py /results/current
python dev/performance/verify_large.py /results/current/volume1000000
python dev/performance/check.py /results/current
python examples/decomposition/qualify.py /results/investigation
```

On subsequent releases pass `--baseline /results/previous/result.json` to check.py and the
corresponding prior investigation receipt to qualify.py. A scored run cannot overwrite a result.
Keep failed runs. Diagnostic subsets via `--cases`, `--hosts`, `--runs` and `--stage`
do not satisfy the full check. The board runner accepts `--browser-python` for isolated Playwright.

Run verify_filters.py outside the timing window with the installed engines and Playwright.
It exercises rapid changes and native column filters on both published hosts at 10,000
and 100,000 rows. A separate public Python export checks all five aggregate modes,
including nulls and nonalphabetical group order.

## What the numbers measure

* Three fresh publishers per size and language alternate host order. Each publisher records whole process
  time separately from elapsed stages after imports. Three offline Chromium trials check visible chart data,
  actual table rows, text totals and diagram counts for North, West and reset. At 10,000 rows compare
  all 2,500 East CSV records in order. Separately run 100 selection changes alternating with 100
  appearance changes per host. Heap measurements follow requested garbage collection and exclude GPU memory.
* The volume board aggregates 10,000, 100,000 and 1,000,000 source rows into four bars. The separate
  line export draws every point at each size. Check the series count, first, middle and last values,
  labels, rendered line and two animation frames in three fresh browsers per export.
* The chart workload publishes 100, 500 and 1,000 distinct Mount records and a 10,000-row board.
  Ten visible slots advance, go back and return. Each visit checks all four values in each chart.
  Compare reuse with manual disposal and recreation using identical options. Traversal sums in-page
  changes through verified frames. It excludes test-driver transfer, injected setup and GC probes.
  The task metric sums timed publication stages, browser launch, board opening, three selections
  and traversal where applicable. It excludes the separate stress, CSV and line checks.
* [check.py](check.py) applies absolute limits, including p95 interaction budgets, and a maximum
  15% increase over matched qualified timings and retained heap. Growth after warmup has fixed
  ceilings of 8 MiB for repeated selections and 12 MiB for chart traversal. Reuse must build each
  distinct chart exactly once, stay within 20 idle surfaces and 16 MiB of estimated idle pixels,
  and finish within 115% of the direct control. Missing observations or incorrect values fail the run.
  Inspect the individual JSON files for ranges, CPU-independent work counts and local outliers.


## Dense numeric lines

Use `python dev/performance/profile_line.py /results/current/line1000000` separately
for a diagnostic comparison of stroke submission, forced readback, shadow removal
and stroke removal in temporary browser contexts. The last two deliberately change
pixels and must never count as performance results.

After both runs, use `python dev/performance/verify_lines.py /results/previous /results/current`
with the same offline browser. It compares the first and zoomed screenshots within each host,
checks every x and y value, and requires two rendered coordinates per point at 100k and 1M.
These checks are outside the timed run.

For eligible non-animated canvas lines with two finite numeric columns and no symbols,
the initial caption and axis layout uses the first, last and extreme observations.
The full dataset is applied synchronously before the first visible frame. The final
line, any later zoom and the exported data retain every observation.

With the built-in continuous value gradient and hidden symbols, the initial
paint uses the gradient stops directly. Marker colors for tooltips are resolved
from the same map on access. The check also compares the item and tooltip colors
at selected points before and after zoom against the previous publication.
It also compares the resized chart and counts canvas commands on initial paint.
The continuous stress fixture must produce exactly one large stroke with one
subpath. During layout a gradient bounds calculation can rebuild the line.
Detaching the old canvas from the renderer's path proxy before installing the
full dataset keeps that measurement out of the visible stroke.

## Large connected tables

For a large single-select linked table in an offline Display, PlotEngine compresses
the inert table payload before embedding it in the iframe. Opening requires
DecompressionStream. The reader decodes the payload locally and TableEngine
can serve the grid in blocks of 200 rows from the full columns. Changing a
column filter or quick search computes matching indices across the full dataset.
The chart, text, diagram and filtered CSV share those indices. A sort changes
display order while the export retains source order.

This path requires the TableEngine local reader hook and at least 50,000 rows
in a plain read-only grid. Trees, annotations, suppression, editing, pagination,
multiple selection, fit-to-page printing and supplied windows retain the ordinary
row model. No partial result is sent to a linked chart. The entire dataset
remains in the file, including rows excluded by filters.

Run verify_large.py with Playwright and assertions enabled. It requires both
host exports, checks the last row, selects a record, verifies all 250,000 East
CSV records, then checks search, reset, descending numeric sort and dark mode.
These checks are outside the timed traversal.

Current 10/10 qualification also requires the [API Design 2.0 checks](../../CONTRIBUTING.md#api-design-20-qualification) on the candidate revision.
