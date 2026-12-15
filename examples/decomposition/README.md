# District · Capital Bikeshare demand lab

Build one portable seven-page HTML file. No server, API key, or live data connection is required to read it. Each file contains the evaluation records. Only distribute it to readers who may see the whole sample.

## Reproduce from the repository root

Use a fresh Python 3.12 environment. Run the example from the 0.5.0 checkout with these published packages.

```sh
python -m pip install "plotengine[connected]==0.5.0" "numpy==2.3.2" "polars==1.35.2" "tableengine==2.0.2" "textengine-py==2.2.0" "diagramengine==8.0.0"
python examples/decomposition/build.py output/index.html
python examples/decomposition/audit.py output/index.html
python -m pip install playwright
python -m playwright install chromium
python examples/decomposition/check.py output/index.html
python examples/decomposition/interactions.py output/index.html
python examples/decomposition/profile_panels.py output/index.html
python examples/decomposition/paint.py output/index.html
```

[build.py](build.py) fits the models, assembles the tables, narrative and diagrams, and exports the page. [desk.html](desk.html) is the editable shell. It uses PlotOption series and axes for the page charts and the bundled browser renderer for dynamic data. The evidence boards use Display, ApplicationBundle and the public application handle. Repeated reader resources share a dictionary. The browser only mounts the requested board. Full-page exports require no additional files. Print captures the current analysis without the record explorer.

## An investigation to try

1. **Executive** shows how the two approaches compare on 184 evaluation days. Select August and then November. The result changes direction.
2. **Analytics** opens a daily reconciliation. Reset, choose October 29 and compare the unexplained gap to the individual contributions.
3. **Influencibility** prices a hypothetical pilot. Try the same response on workdays and other days. The response, net value and cost are user assumptions.
4. **Variable Explorer** separates the input values, signed contributions, rider segments and residuals for all twelve terms.
5. **PCA Explorer** shows frozen rotation weights, variance and score projections. Select a weight to open the underlying term.
6. **Model Statistics** ranks the worst misses. Select a date to return to the calculation.
7. **Categorization** explains observed quantities, derived features, contextual variables and assumptions.

Month, workday status and weather carry across pages. Filters are intersected. The record explorer has its own search, bar selections and filtered CSV. They narrow the local view. Changing the evidence source or page clears that local view. The evidence charts show means per day. All 30 boards have the same 184 days and three selector dimensions, with different measures and detail fields. The 90 selector views reuse this design. These boards share one layout, row identities and selector domains. Changing the measure rebinds the existing bar charts and updates the text and diagram. Only the grid is reconstructed when its columns change. Switching boards preserves page filters and clears local search and chart selections. A different layout, row identity or selector domain requires a full mount. The 33 page chart slots include repeated comparison charts. Variable and component selectors reuse slots.

## Data and interpretation

[Hadi Fanaee-T (2013), Bike Sharing, UCI Machine Learning Repository](https://doi.org/10.24432/C5W894), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [day.csv](day.csv) is the daily table from the source archive. The application adds derived columns and model outputs. Counts represent rentals, not unique riders or unmet demand.

Ordinary least squares and PCA use January 2011 through June 2012 only. The lag comparison uses actual rentals seven days earlier. Realized weather makes the model a retrospective diagnostic. The fitted effects reconcile to predictions and are conditional associations. The pilot is a sensitivity analysis with no estimated causal return. The report does not identify station bottlenecks, provide prediction intervals or recommend an operating forecast.

[audit.py](audit.py) recomputes predictions from an unscaled design, checks each day and reconstructs standardized inputs from component scores. [check.py](check.py) records offline page loads in new browser contexts, an investigation ending in a verified CSV and a traversal of all seven pages and 30 boards. Times include automation and scrolling. [profile_panels.py](profile_panels.py) checks all selector values, table payloads, text and node labels, and full-precision filtered exports after switches. It also checks accessible chart names, reverse switches under an October filter, and a Workday bar click that leaves 22 days. [paint.py](paint.py) instruments the sandbox readers in memory. It measures from the change event through matching content and a subsequent animation frame in all four engines. The 1440 by 2400 viewport fits the complete board. This proxy includes one scripted scroll to the board and excludes locator checks. It does not measure physical screen presentation. [interactions.py](interactions.py) tests a real chart click, scenario changes, all terms and components, table search, appearance switching and state after PDF export.

## Performance qualification (PRF)

Use the installed packages above and Chromium on a quiet machine. The reader
needs a modern browser with offline gzip support via DecompressionStream.
Use a new output directory each time. The first run establishes a local
reference. Compare subsequent releases on the same computer.

```sh
python examples/decomposition/qualify.py run-1
python examples/decomposition/qualify.py run-2 --baseline run-1/result.json
```

[qualify.py](qualify.py) exits unsuccessfully on missing work, wrong results,
network requests during the offline stress test, or a budget failure. Keep
result.json with the exact source revision and installed builds. The receipt
records input and output hashes, versions, hardware, timings and limits.
Use --browser-python to select a separate Playwright interpreter.

| Engine | Work to avoid | Correctness to retain |
| --- | --- | --- |
| PlotEngine | Copying all designs for membership, rebuilding default registries, disposing charts on theme changes | Recheck changed settings, keep custom designs and verify actual selector values |
| TableEngine | Rebuilding grids on a row filter | Replace rows for the same schema, rebuild for changed columns, check dates and full-precision filtered CSV |
| TextEngine | Rebuilding identical narratives and packing unused math fonts into plain text panels | Verify the updated ride count and day count after each filter |
| DiagramEngine | Recreating the reader and redrawing constant geometry on each selection | Check node labels after rebinding and preserve updates to dynamic content |

[verify_bundle.py](verify_bundle.py) checks data and style edits against separate
renders. Pass two generated files to also compare every document and chart,
ignoring random document identifiers while preserving their relationships.

```sh
python examples/decomposition/verify_bundle.py previous/index.html run-1/index.html
```

Run `python examples/decomposition/trace_bars.py run-1/index.html` to time
the 90 selector builds on the saved values. Input preparation, comparison of
mounted records and the separate cold layout count are outside the timer.
The temporary borrowed-design run is a diagnostic for copy cost. Simple
two-column categorical bars reuse up to 32 data-free layouts per thread.
Each call still validates and encodes current rows. Grouped, layered and
custom-theme charts go through the full compiler.

For many linked displays, keep a single bundle per publication.

```python
publication = pe.ApplicationBundle()
records = [publication.mount(board) for board in boards]
scripts, notices = publication.resources()
```

Each entry in record["documents"] contains a prefix, the current JSON and
a suffix. Join them for the matching sandboxed iframe. Reuse only identical
text archives, verified grid structures and the static diagram wrapper. Keep
the owner-rendered data for each board. Include scripts and notices once
after mounting all boards. See [build.py](build.py) for a complete example.

For custom hosts, Mount(board, separate_readers=True) supplies documents in
index order. Assign each document to the corresponding sandboxed iframe's
srcdoc via its data-document index. The [shell](desk.html) shows how to
store shared assets once. Regular Mount embeds the documents as before.

Measure work from fresh publication through a browser launch, first open,
investigation and separate cold traversal. Visits must reach all seven pages,
33 plot slots and 30 boards. Panel timings are a separate diagnostic and
are never added again to the total. The [reader checks](profile_panels.py)
also exercise all 90 selectors. Include deferred work, print restoration,
CSV correctness and [repeated state changes](stress.py) in qualification.
The heap check measures retained JS after collection, not system memory.

Local limits are 12 s to publish, 950 ms to open, 2.2 s to investigate,
9 s to traverse, 24 s complete and 15 MB offline. Across three trials use
medians for durations, a 4 s panel total, 1.1 s first panel, 200 ms pooled
panel p95 and 450 ms filter p95 (the maximum of 12). Allow three initial
reader mounts, zero chart disposals on theme switches and less than 8 MiB
retained growth after warmup. A matched passing baseline also caps each
timing increase at 15%. Keep the raw failures when investigating regressions.

For alternating measurements use the same interpreter with a second version
installed in a separate target directory and its corresponding example source.

```sh
python examples/decomposition/paired.py trials /path/to/browser-python /previous/examples/decomposition /previous/installed
```

[paired.py](paired.py) matches the input bytes and runs three pairs in AB,
BA, AB order. Compare within pairs. This single Python workload is a local
regression gate. A top rating also requires repeated independent evidence
across supported hosts, hardware and releases, including peak loads,
concurrency, adverse inputs and graceful resource limits. A faster run with
lost precision, missing content or stale selections fails.


## Trace publication I/O

Run `python examples/decomposition/trace_io.py out/index.html` in the same
installed environment. The sibling `index.opens.json` counts calls to
`io.open` and records milliseconds spent opening each group. The diagnostic
includes imports, excludes subsequent reads and writes, and can include
overlapping worker time. Use the uninstrumented paired runs for elapsed time.

Fresh text and 2D diagram panels use their owners' native document readers.
TableEngine validates tables directly from archive bytes when it provides
OpenBytes. Expect zero temporary panel opens for this fixture, or 60 with
file-only TableEngine releases. Restored text and diagrams, edited wire text
and 3D scenes still use their file readers. Compare two complete publications with
`python examples/decomposition/verify_bundle.py old.html new.html`.

Run `python examples/decomposition/paint.py out/index.html --trace-grid`
to record grid reset, row replacement, mount and update calls alongside
the visible results in `out/grid-trace.json`. Durations for nested calls
overlap. Leave the flag off for benchmark runs.

## Scrolling and returning to a page

Run `python examples/decomposition/lifecycle.py out/index.html` to verify
four loops of ten route changes and 86 chart visits per loop. The script
checks series values, instance reuse, new filter and appearance state,
resizing, listener replacement, eviction and post-GC heap growth. The first
loop warms the cache. Each subsequent desktop loop must perform zero chart
constructions, disposals or option rebuilds. The small-screen check also
follows a point back to its filtered observation.

The 32 idle slots and 24 MiB canvas budget apply to this example. Up to
eight active figures stay available on a page. Canvas estimates exclude
JavaScript, GPU overhead and browser bookkeeping. Run with `--baseline`
only to measure an older publication without the chart cache. The ordinary
qualification command requires the current behavior.
