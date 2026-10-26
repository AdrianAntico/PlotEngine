# Native Python 1.0 delivery

Status: **working native Python package; cross-language parity PARTIAL**. Engineering evidence does not confer independent acceptance or Product-Ready 8+.

## Exact source and installation

Tested runtime: `ea7cc542b62aea8edf30d6cf88c8c54a1a6369c9` on main. Evidence/documentation-only successors do not change this runtime attribution.

```sh
python -m pip install "git+https://github.com/AdrianAntico/VisualizationIntelligence.git@ea7cc542b62aea8edf30d6cf88c8c54a1a6369c9#subdirectory=python"
python -m visualization_intelligence.examples.complete_workflow my-analysis
python -m visualization_intelligence.examples.gallery gallery
```

Distribution `visualization-intelligence` 0.1.0; import `visualization_intelligence`. Only Polars is required. Pandas/Arrow and notebook dependencies are optional. No PyPI publication is claimed.

The installed wheel runs without R, Rscript, rpy2, Shiny, HTMLWidgets, an R package, or an R service. Native compilation, mapping, designs, frames, archives, live hosting and updates are implemented in Python. Shared JavaScript assets are bundled without an R build step. Python directly calls Grok's shared `mount()` API and existing lifecycle; there is no second renderer or capability registry.

## Implemented experience

```python
import polars as pl
import visualization_intelligence as vi

prepared = pl.DataFrame({"quarter": ["Q1", "Q2", "Q3"],
                         "actual": [42, 53, 68], "planned": [40, 55, 65]})
chart = vi.Bars(prepared, "quarter", "actual",
    layers=[vi.layer("planned", "line", axis=1)],
    title="Actual and planned", y_label="Actual", secondary_label="Plan")
chart = chart.customize(font_size=16, palette=["#2563eb", "#f59e0b"])
chart.save("analysis.vi")
restored = vi.open_chart("analysis.vi").customize(title="Reopened analysis")
restored.export("report.html")
restored.show()
```

- Named Bars/Lines/Areas/Points signatures, grouping, stacks, horizontal orientation, multiple measures, mixed layers, secondary axes, limits, formatting, labels, descriptions, controls, JavaScript callbacks and native overrides.
- Supplied Forest intervals, distributions, diagnostic coordinates, five-summary Boxes, heatmaps, candles, pie, Sankey, network/process/transition graphs; Surface3D, Points3D, Path3D and Vectors3D. Scientific estimates and model states are supplied upstream.
- Display, Tabs and Sections use the same chart lifecycle. Evolution supplies play/pause, stepping, irregular times, scenarios, stable keys and future-frame presentation overlays. Native Polars grouping/ordering preserves nanosecond coordinates and supplied scenario order.
- Reusable designs share `visualizationintelligence.designs` 1.0, semantic styling and explicit native precedence. Shared specification `visualizationintelligence.spec` 1.0 compiles through the human public API, with external data references, layers, callbacks, designs, children, interactions and frames. Unsupported families refuse explicitly.
- Editable `.vi` archives carry the shared specification, external Polars IPC tables and designs. Reopening/modification preserves explicit NULL clears and native overrides. HTML supports local assets or one self-contained offline file; notebook output uses an iframe.
- Python `serve()` provides browser-acknowledged update/update_many, small presentation patches, frame restyling, selection, append_data where native ECharts supports it, dispatch_action, frame seek/play/pause, paint receipts and Python click/selection callbacks. Retained `Chart.update()` alone is not a live update.

```python
with chart.serve() as live:
    live.show()
    live.wait_ready()
    receipt = live.update(chart.customize(title="Updated in place"))
    live.wait_painted(receipt)
    live.customize(font_size=18)  # small patch, no dataset retransmission
```

The notebook/iframe should stay visible while the Python live session remains open. A local browser connection is required before acknowledged commands can complete.

## Data and fidelity

Polars DataFrames are canonical; Pandas converts at the boundary. LazyFrame collection is explicit via `materialize()`. Caller data are isolated. Ordinary transport sends mapped column arrays, not row objects. Presentation edits retain the dataset object and avoid repeated observation validation.

Finite binary64, nextafter, signed zero and nullable values are covered. Date/time labels retain offsets and nanoseconds as strings; native time-axis precision below milliseconds is not promised. Unsafe integer measures/native numbers, lossy Decimal numeric conversions, nonfinite values and unsupported cells refuse explicitly. Explicit categorical integers/Decimals retain exact string labels; IPC preserves original table types. VI performs mapping/transport safeguards, not statistical validation or estimation.

## Source-bound evidence

Machine-readable receipts and SHA-256 hashes: [RESULTS.json](evidence/native-1/RESULTS.json).

| Check | Result | Scope |
|---|---|---|
| Installed no-R suite | 52 tests passed, 0 failures/errors, 3.42 s | Python 3.12.15, Polars 1.44.2, optional Pandas 3.1.0, Linux clean container |
| Minimal dependency install | Passed | Base image runs installed workflow with no R, Pandas or Arrow; qualification stage adds optional test dependencies |
| Installed browser gallery | 20 checks passed | 19 public plot examples plus sections; these are not 19 distinct ECharts engine families |
| Saved report and frames | 6 checks passed | Five engines, mixed axes, supplied GL geometry/intervals, relationship data retention and future-frame style |
| Notebook/offline/responsive | 4 checks passed | Actual iframe paint, no CDN requests, keyboard tabs, 390 px report |
| Live Python assertions | 25 passed | Browser reuse, values, selection, add/remove series, 20 concurrent commands, multi-output update, playback, timeout/late ACK, refusal and recovery |
| Live browser driver | 3 checks passed | Actual pointer callback exactly once, no R/Shiny/HTMLWidgets |
| R/Python rendered references | 6 + 3 checks passed | Numeric/mapping/explicit style/surface/interval/signed-zero comparison and irregular scenario navigation |
| Primitive identities | Exact match | UTF-8 text, factor/category, Int32, double, logical |
| Design registry round-trip | Exact parsed JSON match | Existing registry read and written by R |

Browser: Windows HeadlessChrome 155. R comparison source is **`9081d39914ee267eff9cb892abac4728f31c699b`**, installed R 4.5.2 in a separate developer witness library. That R installation is exclusively a comparison tool, not part of the Python runtime. R/Python use the committed identical reference tables/specifications. No independent R score or previous update endurance is transferred.

Canonical shared asset source: **`35feb8c49a7c6929cd44b8356c7673f4a0431c5c`**; all 13 bundled canonical files match the authoritative Windows source worktree byte for byte, and all 30 wheel package files match that tested worktree. Git text blobs can normalize CRLF; separate Git blob hashes and successful content comparison after CRLF normalization are recorded in wheel-provenance.json. Receipt bytes are preserved through Git attributes. Wheel SHA-256: `f81cb959126b836c70c40711b70e4579a015e1b985d87f4c1b7741f034717911`.

Clean image: `sha256:6e31b5cda6f1a009a7bb86352cab640646a581e3f1de747df2544fd54b245a04`. Pinned base and complete environment are in the receipts. Compilation/export also run with subprocess creation prohibited.

The integrated live check exposed an omitted-initialization control regression. The first correction incorrectly expected controls in public state readback. The tested correction caches actual mount initialization in the Python host, inherits only absent fields and preserves explicit initialization-change refusals. Both chart and coordinated replacements use it. Prior adverse runs remain recorded as source-specific findings in RESULTS; they are not counted as successes.

## Measured performance

Windows Python 3.12.6 / Polars 1.35.2, same tested source: 50,000-row Lines construction median **42.5 ms** across 10 calls; 100 font edits **16.4 ms total**, retaining the dataset object. Traced Python allocation peak for edits: **6,304 bytes**. Single-file export: **186 ms**, 2,033,894 bytes. Tracing excludes Polars native memory, browser and GPU allocations. No comparative or sustained-memory claim follows.

Live presentation payload fields measured 161 bytes for frame_style and 313 bytes for style, excluding the transport wrapper. Neither retransmitted charts/data. See [raw benchmark](evidence/native-1/benchmark.json).

## Material remaining gaps

- This is a substantial Python subset, not complete R constructor/spec-family parity. R-specific analytical object adapters, nested process groups, sophisticated routing, relationship selection and self-loop glyph paint need further Python qualification. Retained link data alone does not prove self-loop painting.
- Explicit compared controls agree; default styling, all formatters, all families and pixel-identical R/Python output are not claimed. Native ECharts/ECharts-GL remains available for unwrapped capabilities.
- Primitive key encoding agrees for the tested types. Temporal identities, int64 extensions and opaque R frame-key representations are not universally interchangeable. Native JavaScript numerical/time limits remain.
- The live transport supports one active local browser with bounded history. It is not yet qualified for multiuser deployment, reconnect/replay, transactional rollback or prolonged production load. Initialization renderer/registered-theme changes explicitly require remount; appearance changes use supported live patches. Python forwarding currently covers click and selection; other events can use JavaScript.
- Notebook protocol and actual iframe painting are verified, not every notebook frontend, remote hosting environment, browser or operating system. Full accessibility/WCAG, GPU memory stability and long-duration performance are unqualified.
- Independent Python acceptance remains pending. This delivery makes no Product-Ready 8+ declaration.

AnalyticsWorkstation and AutoPlots remain clean at the protected identities in RESULTS. No other Intelligence package or commercial evaluation engine was edited.

![Installed editable report](evidence/native-1/report.png)
![Installed supplied scientific surface](evidence/native-1/surface.png)
