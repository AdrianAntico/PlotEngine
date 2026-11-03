# VisualizationIntelligence for Python

[Editable supplied scientific worlds](../inst/examples/living-worlds/README.md): reopen players and linked displays, revise supplied states or timing, retain mappings, and compare owner-produced constraint branches. Scientific and renderer limitations are explicit.

Native Polars visualization with the shared VisualizationIntelligence ECharts
6.1.0 / ECharts-GL 2.1.0 renderer. No R, Rscript, rpy2, Shiny, R service, or
installed R package is needed. Python compiles data, specifications, designs,
frames and public APIs natively. The small browser host adapter calls the shared `mount()` API and existing
update/selection/player interfaces. It neither loads nor defines HTMLWidgets.

## Themes and first-chart controls

[Actual six-profile gallery and complete bilingual programs](../THEMES.md). Ordinary constructors apply nocturne when you omit `theme`. Pass `theme="studio"` for the light canvas, or derive a reusable registry with `vi.designs().register("my-lab", extends="nocturne", colors=["#FFB454", "#67D4BF"])`. `data`, `x`, and `y` are the short mapping names. `dt`, `XVar`, and `YVar` remain accepted; supply each role once. `vi.option_keys("tooltip")` discovers pinned native properties; `vi.options(**{"series[1].lineStyle.width":4})` creates ordinary native options without nested dictionaries. Explicit named/native choices remain higher priority. Dense lines receive navigation; small categorical tables do not.

## Install and plot

From this repository:

```sh
python -m pip install ./python
# Optional Pandas boundary support:
python -m pip install "./python[pandas]"
# Or install the Python subdirectory directly from Git:
python -m pip install "git+https://github.com/AdrianAntico/VisualizationIntelligence.git#subdirectory=python"
```

A wheel is built with `python -m build python`. No PyPI publication is claimed.

```python
import polars as pl
import visualization_intelligence as vi

df = pl.DataFrame({"quarter": ["Q1", "Q2", "Q3"],
                   "actual": [42, 53, 68], "planned": [40, 55, 65]})
chart = vi.Bars(dt=df, XVar="quarter", YVar=["actual", "planned"],
                title="Actual and planned", y_label="Orders", labels=True)
chart.show()                 # Desktop browser, offline interactive HTML.
chart                       # Automatic iframe display in a notebook.
chart.export("report")      # report/index.html + local assets; no CDN.
chart.export("report.html") # One self-contained interactive HTML file.
chart.iframe(height=600)     # Embeddable HTML string.
```

Polars DataFrames are canonical. Optional Pandas DataFrames convert once at the
boundary, including nullable/categorical types. Caller data are not mutated.
LazyFrames never collect implicitly: use `vi.materialize(lazy_frame)` explicitly.
Only mapped plotting columns are transmitted, as column arrays for ordinary charts.
VI does not estimate or assess the statistical correctness of supplied results.

## Mixed layers and named edits

```python
mixed = vi.Bars(df, "quarter", "actual",
    layers=[vi.layer("planned", "line", axis=1)],
    y_label="Actual", secondary_label="Plan",
    y_formatter="{value} orders", secondary_formatter="{value} planned",
    tooltip_digits=2, padding=45)
edited = mixed.customize(title="Comparison", font_family="Georgia",
                         font_size=16, palette=["#2563eb", "#f59e0b"])
# Complete native ECharts options remain available.
# Executable JavaScript is allowed only after the developer opts in.
with vi.configure(trust=True):
    edited = edited.customize(native={"tooltip": {"formatter": vi.JS(
        "function(p){return 'Prepared comparison';}")}})
```

`Bars`, `Lines`, `Areas`, `Points` expose named signatures for autocomplete.
Grouping, stacks, horizontal bars, mixed series, two axes, labels, typography,
limits, tooltips, palettes, zoom, descriptions and callbacks are supported.
`customize()` is shared with scientific/3D charts; it includes `z_label`, `zlim`
and `z_formatter`. Constructor/native options override semantic presentation.
Explicit native overrides remain authoritative when reopening an editable chart.
Named edits never silently reinterpret an explicit native override.
Object edits return a retained chart; they do **not** claim a live browser update.

## Reusable designs

```python
registry = vi.DesignRegistry().register("research", mode="dark",
    colors="#38bdf8", harmony="analogous", fill="gradient",
    style="scientific", font_family="Georgia", spacing="roomy")
chart = vi.Bars(df, "quarter", "actual", design="research", registry=registry)
registry.export("designs.json")
registry = vi.DesignRegistry.open("designs.json")
```

Designs use the existing `visualizationintelligence.designs` 1.0 contract.
Kinds `theme`, `style`, `preset`, `project` and `user`, versions and native settings
are preserved on import/export. Replacing a name requires `replace=True`.
Modes, preferred/monochromatic/analogous/complementary/contrasting colors,
flat/gradient fill, minimal/professional/scientific/presentation styles, typography,
spacing, labels, contrast and quiet interaction are available. `design()` with
no arguments is a light professional definition: system-ui at 13px, flat fill,
and the preferred blue and amber palette. `mode="dark"` uses paper `#0f172a`
and ink `#f1f5f9`. `style="scientific"` uses Georgia. `style="presentation"`
uses 18px type. Compact spacing is a 24 gap and roomy spacing is 64. A field
you set still wins. Color harmony
stays on `design()`. Family-specific series decoration stays with each language's
chart builder. Registry definitions are portable JSON.

## Trust

`vi.configure(trust=True)` permits `vi.JS()`, imported `{javascript:}` callbacks, and custom executable renderers in the current context. Use it only when the developer trusts the code source. The default is `False`: specifications stay data, and a JSON field named `trust` does not enable execution. One context does not change another. Hosted applications should enter and close the scope for each request:

```python
with vi.configure(trust=True):
    chart = vi.Bars(df, "quarter", "actual", on_click=vi.JS(
        "function(p){return p.name;}"))
```

A chart this context already admitted still updates and exports after the scope closes. `from_spec(..., trust_javascript=True)` and `open_chart(..., trust_javascript=True)` are the same boolean for one call. Saved specifications do not store the setting. Saved HTML marks admitted host functions with `"trust":"host"`. That marker is an authorization record, not a sandbox.

## Supplied scientific and analytical views

Use `Forest` for supplied estimates and bounds, `Boxes` for five supplied box
summaries, `Distribution` for supplied density/histogram/QQ coordinates, and
`Diagnostics` for supplied residual/calibration/ROC coordinates. These APIs do
not calculate quantiles, intervals, residuals, ROC/AUC or distributions.
`Forest` still paints that interval with a custom `renderItem` painter.
`data_only_option` returns a native option for the same supplied endpoints, or
for supplied diagnostic coordinates, with those numbers on series `data`. It
does not add `formatter` or `renderItem`, and it does not estimate an interval,
a residual, or a reference line. Pass `reference` only when that number was
supplied. A null interval endpoint omits that segment rather than drawing it as zero.
Calibration and ROC coordinates are drawn as supplied. They are not forced into 0 to 1.
A retained `Bars`, `Lines`, `Areas`, `Points`, `Surface3D`, `Sankey`, or `Forest`
may be passed instead of a table. That export drops library tooltip formatters and a
Forest library `renderItem`. A caller callback is refused. The interactive chart is unchanged.
R `data_only_option` still requires a data.frame.
`capabilities("data_only_option")` lists catalog id `scientific.data_only_option`
with Python route `direct_call`. That row names the existing function. It is
not a second chart constructor, and `from_spec` does not call it.

```python
interval = pl.DataFrame({"term": ["Yield index"], "estimate": [1.25],
                         "lower": [1.21], "upper": [1.29]})
option = vi.data_only_option(interval, kind="interval", label="term",
    estimate="estimate", lower="lower", upper="upper")
chart = vi.Chart(option)
```

`Surface3D`, `Points3D`, `Path3D`, `Vectors3D` represent supplied geometry.
The Python specification compiler accepts public constructor names `Points3D`, `Path3D`,
`Vectors3D` and `Sankey`, as well as their existing `vi_*` aliases and supported
capability IDs. `Points3D(..., symbol_size=31)` retains that explicit marker size
through specification compilation, editable save/reopen, data updates and boards.
Marker size controls presentation; it does not change supplied coordinates.
Exported specifications use the existing shared `vi_*` family names and
`point_size` argument. Python accepts either size spelling when compiling a spec,
but refuses both together. Cross-language capability parity remains partial;
for example, Python permits zero-size hidden points while R requires positive size.
Older archives that omitted an explicit size retain the historical default of 18;
the missing original size cannot be recovered from those archives.
Surface vertices are ordered for the ECharts mesh without changing values.
Cartesian vectors use the R foundation's `line3D` segments and endpoint marks;
`lines3D` does not support Cartesian geometry. No model trajectories are calculated.

`Scene`, `Network` and `Transitions` consume prepared nodes and relationships,
including numeric IDs and mapped edge values. They currently use native graph
layout. Group/relationship selection, full R nested process-group boxes, orthogonal connector routing and
specialized process annotations are not yet ported. Self relationships remain
in the graph data; native graph self-loop drawing is not qualified as equivalent
to R's process painter.

`Heatmap`, `Candles`, `Pie` and `Sankey` provide ordinary high-level access to
existing families. Other ECharts/GL capabilities remain available with
`vi.Chart(native_option)`. No second visualization engine or capability catalog
is introduced.

## Composition, supplied frames and editable reports

```python
board = vi.Display(chart, mixed, columns=2)
report = vi.Tabs(board, chart, titles=["Overview", "Detail"])
sections = vi.Sections(chart, mixed, titles=["Actual", "Comparison"])
report.save("editable.vi")
reopened = vi.open_chart("editable.vi").customize(font_size=17)
reopened.export("reopened-report")

history = pl.DataFrame({"time": [0, 3, 11], "id": ["A", "A", "A"],
                         "value": [42., 45., 53.]})
player = vi.Evolution(history, "id", "value", time="time", keys="id",
                      type="bar", interval=1000)
player = player.customize(title="Supplied evolution", font_size=18)
player.show()
```

Frames preserve irregular supplied times and scenario coordinates; controls
support play/pause, stepping, seeking, scenarios, linked playback, reduced motion,
and keyboard navigation through the existing player. Restyling uses small overlays
on preloaded frames. Interpolation is visual, never an estimated analytical state.

Editable `.vi` archives contain the existing shared specification and external
Polars IPC datasets, preserving types, nulls, dates, zones, categorical dictionaries,
integer/decimal storage and nanosecond timestamps. Large tables are not embedded
in shared spec JSON. HTML is a rendered snapshot; reopen the editable archive to
modify the analysis. Save/export refuse existing destinations unless overwrite is
explicit. Only trusted marked JavaScript executes when a visualization is rendered.

## Shared agent specifications and discovery

```python
spec = vi.spec("Bars", "sales", mapping={"XVar": "quarter", "YVar": "actual"},
               layers=[{"y": "planned", "type": "line", "axis": 1}])
chart = vi.from_spec(spec, data={"sales": df})
chart.inspect()  # Roles/schema/capabilities; no copy of observations.
vi.write_spec(chart.to_spec(), "chart.json")
chart = vi.from_spec(vi.read_spec("chart.json"), {"sales": df})
vi.capabilities("uncertainty")
```

This is the authoritative `visualizationintelligence.spec` 1.0 contract, not a
Python-only agent compiler grammar. External `data_ref`, mappings, layers, child
compositions, registered designs, frames, selection, marked callbacks and native
extensions flow through the same constructors as human-authored charts.
Unknown/unsupported families and arguments explicitly refuse. Catalog records
come from the packaged authoritative catalog; `python_bindings` and actual Python
signatures are derived from compiler bindings. Constructor availability does not
claim full R capability parity or independent acceptance. Where a constructor
exists in only one language, the README language-differences section names it.

## Actual live Python updates

```python
live = chart.serve()         # Local Python HTTP server; no framework/R required.
live.show()                 # Or display live in a local notebook.
live.wait_ready()
receipt = live.update(chart.update(df, title="Updated comparison"))
live.wait_painted(receipt)   # Separate model application from completed paint.
live.customize(font_size=18, palette=['#2563eb', '#f59e0b'])
live.update_many({0: chart}) # Board indices are flattened chart order.
live.dispatch_action({"type": "showTip", "seriesIndex": 0, "dataIndex": 0})
live.on("click", lambda event: print(event))
state = live.state(include_option=True)
live.close()
```

Live updates reuse the existing VI bridge. Series addition/removal, option patches,
supported inline scatter/lines `append_data()`, actions, selection, frame seek,
play/pause, callbacks and coordinated chart updates are exposed. `live.customize()` sends small style/event patches, including future-frame
overlays, without retransmitting mapped datasets. Nonuniform frame series need
series styling at construction. Native unannotated
updates report unknown metadata. Renderer/theme initialization changes refuse;
use presentation options for live styling. Full DOM-composition replacement is
not supported; update its chart indices instead.

The transport targets one active browser per session, not multi-user hosting or
an authenticated deployment service. Remote notebooks need explicit port
forwarding; static notebook display needs no server. `VI_ADMISSION_TIMEOUT` means
the command was not queued and cannot apply later. Retry when admission is
available or with a longer timeout. After admission, `VI_TIMEOUT` means
unacknowledged, not canceled: the browser may apply the queued request later. `receipt(sequence)`
marks late ACKs. The queue and receipt history are bounded; engine rollback across
multiple outputs is not transactional. Exceptions from Python event handlers are
retained in a bounded error list. Close sessions/context managers to release servers.

## Fidelity and supported limits

Finite binary64 values, including nextafter and signed zero, retain round-trip
JSON precision. Numeric values outside JavaScript's safe integer range and decimals
not exactly representable as binary64 explicitly refuse; convert upstream or use
explicit string categories/identities. Nonfinite values refuse; nullable values
remain null. IPC archives preserve original types even in unused columns.
Date/time labels retain zone offsets and nanoseconds as strings; this does not
claim native ECharts time-axis precision below milliseconds. Unsupported durations
and object cells refuse. Text/categorical, boolean, Int32 and safe numeric selection
keys use the existing R primitive key encoding; temporal/int64-extension identity
parity is not claimed. Python Int64 keys map to R double/numeric identities, so
use matching explicit types for cross-language linking.

## Installed examples and qualification

```sh
python -m visualization_intelligence.examples.complete_workflow my-analysis
python -m visualization_intelligence.examples.gallery gallery
```

These installed examples cover every public visualization family, mixed layers,
semantic designs, scientific views, saved/reopened reports, player navigation and
compositions. `Dockerfile` installs the wheel in a pinned clean Python Linux image
with no R installed; `tools/no_r_check.py` verifies that absence and runs installed
examples/tests. `tools/live_exercise.py` qualifies actual browser ACKs, not merely
retained object edits. Source-bound receipts and parity limitations are recorded
in `NATIVE_PYTHON_1.md`. No Product-Ready 8+ or R acceptance is transferred to Python.

## Bounded Python event delivery

`live.on("click", callback)` and `live.on("viSelection", callback)` use two lazy
daemon workers per session and at most 64 queued event deliveries. Registered
handlers for one event run in registration order; two events may run concurrently.
An accepted delivery is not a claim that its callback has finished. Callback
exceptions remain in the bounded `live.callback_errors` list and do not kill the
workers. Slow handlers cannot create one new thread for every browser event.

A full event queue returns HTTP 429 with `VI_EVENT_QUEUE` and records the refusal
in `live.callback_errors`. The current browser forwarder does not retry refused
events. Events larger than 1 MiB receive HTTP 413; normal command receipts keep
the existing 16 MiB transport limit. No truncation or invented success occurs.
Consumers requiring lossless high-rate delivery need a suitable producer policy;
this local evaluation bridge is not a durable event bus.

`close()` stops accepting handlers, discards queued callbacks and wakes command
waiters. A callback already running must return cooperatively; Python cannot
safely interrupt arbitrary user code. Workers are daemon threads, not a sandbox.
Chart instance reuse, supplied values, callback authorization and the shared
browser renderer are unchanged.

## Overlapping live updates

Python retained context follows acknowledged browser command sequence, not the
order in which waiting Python threads resume. An older `update`, `update_many`,
data `patch` or `append_data` cannot overwrite a newer acknowledged context.
Bookkeeping stays in Python; it is not serialized into chart commands and does
not copy the supplied datasets or reinitialize chart instances.

A call that times out after admission raises `VI_TIMEOUT`: its later browser ACK is recorded as
`late` and synchronizes retained context if no newer command superseded it.
That late ACK does not retroactively complete the timed-out Python call.
Unacknowledged retained contexts are bounded to 256 commands and released on
close. A presentation edit constructed against replaced data invalidates its
uncertain retained recipe; use a known `update` before further high-level edits.
It does not silently restore the earlier dataset. Completion and completed paint
remain distinct; use `wait_painted` when the latter is required.

## Signed zero in live readback

The Python host reuses the shared live API's `serializeState` serializer, the
same signed-zero-preserving implementation already used by the R/Shiny bridge.
`state(include_option=True)` and forwarded event values retain negative zero as
`-0.0`, including nested arrays. Positive zero, nulls, strings and other binary64
values are unchanged. No value is inferred from a retained Python template.
The rendering engine, serializer algorithm, saved specifications and existing
request-size limits are unchanged. Language hosts can use `serializeState` for
plain live-state values; ordinary chart callers need no additional arguments.


## Completion receipt ownership and failed updates

Live calls return independent state snapshots. Editing a returned dictionary or a
`receipt()` snapshot does not edit the stored completion. The first valid ACK for
an issued command is authoritative; retries are acknowledged without replacing
that result. Malformed or unknown completions are refused. At most 256 issued
commands can await completion, including timed-out commands that may still apply;
a later valid completion releases transport capacity. Active calls also count
against the 256-command capacity until they return or time out. Receipts retain
the latest 256 completions. A descheduled active caller retains its first ACK
even after public receipt-history eviction, without extending that history. Closing the session is the recovery for a permanently lost consumer.

A failed mutating command conservatively invalidates its affected retained Python
recipes. A multi-chart operation may apply some outputs before another fails; it
is not a transaction. Inspect `state(index=...)` and the existing browser batch
status, then supply complete known charts with `update()` or `update_many()` before
further high-level customization. Newer successful contexts are never erased by
older failures. Read-only failures do not invalidate retained charts. A failed
preflight can also require a complete update because the Python host does not
infer which earlier recipe remains safe.


`update_many({index: chart, ...})` reports the first requested output in its
ordinary state fields and adds `outputs`, a list of `{index, state}` snapshots
for every requested output in supplied order. An unrelated failed chart does
not turn a successful subset update into a failure. These snapshots describe
application, not completed paint. `wait_painted(receipt)` follows the single
output index or waits for every batch output under one shared timeout.
`wait_painted(receipt, index=1)` selects just that requested batch output.
Single state receipts include their zero-based `index`; older single receipts
without it still default to zero (or an explicit index). Batch paint results
retain the ordered `outputs` shape. Each output is observed independently,
not as an atomic multi-chart snapshot. Already observed paints are not polled
again. Genuine renderer completion is required; application alone is insufficient.
A failed batch still raises `VI_BROWSER`; inspect each output with `state()`
to see partial application and recovery requirements.


A command that times out after admission retains its `late` marker until its first ACK or session
closure. Other completed commands cannot age that marker out. Completion releases
it; the stored receipt retains the classification. Marker storage is bounded by
the existing outstanding-command capacity, not by a separate rolling history.
A late failure remains a failure, and a late success never retroactively changes
the timed-out caller's result.


Oversize uploads receive an immediate 413. To prevent unread-body connection
resets from hiding that response on Windows, the host then discards at most
16 MiB in chunks of at most 64 KiB for at most one second. It never parses or
delivers a refused event. Slower or larger unfinished uploads may still end in
connection closure; this bounded grace does not admit larger messages. Normal
requests and chart updates use their existing limits and lifecycle.


A presentation edit can apply while an earlier data command's ACK is delayed.
Its success does not certify a recipe built from the preceding dataset. When
that output still has an earlier unacknowledged retained mutation, the host
marks its recipe unavailable. The delayed ACK cannot revive the superseded
recipe. Other outputs remain independent. Inspect browser state and supply a
known complete `update()` before further high-level edits; native inspection
and patching remain available. This guard adds no data copies or wire fields.


`wait_painted()` preserves target identity/revision checks (`VI_SUPERSEDED`).
For the matching target, a known failed, refused, disposed, unmounted or
recovery-required state raises `VI_BROWSER` with the reported error immediately.
It neither polls a known failure until timeout nor treats an old finished stage
as successful paint when recovery is required. Healthy unfinished targets still
wait for actual `render_finished`; missing ACKs still time out normally.


Python event handlers receive independent payloads. Mutating or retaining one
handler's nested values or selection keys cannot alter another handler's event,
even when the mutating handler fails. Copies are made only for additional
handlers at delivery time; one handler uses the original payload. The existing
two workers, 64-event queue, 1 MiB event limit and bounded error history remain.
Handlers for one admitted event run in registration order; separate events can
execute concurrently. Callback acceptance remains distinct from completion.


Detach Python handlers without closing the live visualization:

```python
live.on("click", on_click)
live.off("click", on_click)  # Remove all matching registrations.
live.off("click")            # Remove all click handlers; keep other event kinds.
```

`off()` returns the session for chaining and is idempotent. Matching uses callable
identity, including fresh access to the same Python or built-in bound method;
it does not invoke a user callable's equality operator. Registration and removal
share the existing admission lock. Events admitted before removal retain their
handler snapshots, including queued work; running callbacks finish cooperatively.
Later admissions omit removed handlers. A handler may detach itself. Reuse the
same session and chart when rebinding handlers for a new consumer or view.

Completed event deliveries release the worker's callback and payload references
before it waits for another event. Detaching an unqueued, otherwise unreferenced
consumer does not require another click or closing the visualization to release
its closure. Accepted queued work and references retained by user code still
have their ordinary ownership.


The local Python bridge refuses malformed readiness/event routing with HTTP 400
and a `VI_READY`, `VI_EVENT` or `VI_INDEX` error. Readiness requires a mounted
integer output index (not a boolean) and a state object. Events require a string
name; when an index is supplied it must name a mounted output. Unindexed events,
unknown string event names, extra fields and arbitrary supplied values remain
compatible. Refusal does not poison readiness, invoke callbacks or prevent a
subsequent valid packet. These are routing checks, not analytical validation.


Public live operations use zero-based integer output indices from the mounted
chart/display. Boolean, string, negative and unavailable indices raise `VI_INDEX`
before a command is queued. `update_many()` requires a nonempty mapping and
checks every key before serializing or applying any chart. Sparse mappings such
as `{1: updated_chart}` remain supported. String keys are not coerced: this avoids
updating browser output 1 while retaining a separate Python recipe under `"1"`.
These routing checks inspect only output indices, not observations.


Native `patch()` forwards ECharts settings unchanged. A `notMerge` replacement,
or `replaceMerge` targeting `series`/`dataset`, makes the retained Python recipe
unavailable even when those keys are absent from the option: ECharts can remove
omitted components. This uses the existing ACK, timeout and sequence rules;
a delayed older ACK cannot revive a superseded recipe. Ordinary presentation
patches (including title/legend replacement) retain their existing context.
After native data replacement, supply a known complete `update(chart)` before
high-level `customize()`. Native inspection and patches remain available.
Shared-renderer metadata reporting for replacement settings remains an owner
handoff; Python recipe invalidation does not qualify that metadata.


Live commands are serialized once when admitted, using the existing callback-aware
JSON serializer. Later caller edits to an option/settings dictionary cannot
rewrite an already queued command, even if its caller timed out before browser
delivery. The queue stores immutable wire JSON; the HTTP handler sends those
bytes without a second serialization. Unsupported JSON values are refused at
admission, without a pending command or a misleading timeout receipt. A timeout
after successful admission retains its existing may-apply-later semantics.
Do not mutate input objects concurrently while a call is admitting them.


Command encoding is serialized by an admission mutex, separately from the
existing ACK/event lifecycle condition. Large native options therefore do not
hold that lifecycle lock while encoding. Other admissions cannot overtake an
encoding command; the queue and outstanding-command bounds are unchanged.
Closing during encoding refuses that command before enqueue. Python scheduling
and encoder/GIL time can still delay other threads; this does not promise
real-time ACK latency or parallel serialization.

Live command timeouts share one budget across admission-lock waiting, encoding
and browser acknowledgement. A positive budget exhausted before enqueue refuses
with `VI_ADMISSION_TIMEOUT`, without allocating a sequence, receipt or retained
context. Encoding is synchronous and cannot be interrupted; an over-budget
encoding is refused when it finishes. Payload construction before `_send` and
Python scheduling are not hard real-time bounded. `timeout=0` still enqueues
immediately when admission is available, then reports an unacknowledged command;
if another admission holds the mutex it refuses immediately without enqueueing.
Refusal does not cancel or change any other command. Retrying an already admitted
`VI_TIMEOUT` request can duplicate an operation; inspect its receipt instead.


## Discover, evolve and modify supplied experiences

```python
cards = vi.discover("How can I represent supplied uncertainty across scenarios?")
# Compact cards distinguish actual named callables from executable shared specs.
# External tables stay external; discovery never reads observations or infers roles.
print(cards)
points = vi.Points(df, "planned", "actual", symbol_size=16, legend="bottom",
                   tooltip_fields=["quarter", "planned", "actual"])
# legend accepts booleans, auto, none, top, bottom, left or right.
# Native options keep final precedence. Native series lists replace whole lists;
# a partial native series is not an indexed style patch.
```

Any retained mapped chart can use `chart.evolve(supplied, time="time", keys="id", scenario="scenario")`.
For network nodes use the existing declared node reference; relationships remain static.
No analytical intermediate states are generated. `display.update(table)` applies one
prepared table to each child's primary mapping; for heterogeneous inputs use
`display.update(data_refs={existing_reference: table})`, with reference names from
`display.to_spec()`. Untouched external tables remain retained. Both operations
return objects and do not imply live browser updates. Send them through the
existing `LiveSession.update()` and `wait_painted(receipt)` lifecycle when live.

Run the installed `inst/examples/supplied-system/experience.py` for an offline,
editable multi-view experience. The fixture is illustrative supplied data, not
optimizer output. Imported JavaScript still requires explicit host authorization;
named `tooltip_fields` uses native dimension encoding and needs no script trust.

Full `capabilities()` bindings include `python_qualified`: resolve that public
attribute path (for example `Chart.save`) for method routes. The short `python`
field is the callable name, not a promise of a same-named top-level export.
Compact `discover()` cards already show the qualified direct-call path.


### Update and preserve a mounted display

```python
with board.serve() as live:
    live.show()
    live.wait_ready()
    receipt = live.update(board.update(changed_prepared_table))
    live.wait_painted(receipt)  # All requested output receipts, shared deadline.
    live.snapshot().save("acknowledged.vi")
```

Same-layout display updates delegate to the existing batch protocol. They are
not transactional; one output's failure does not certify another. Changes to
DOM layout or panel titles need a new display session. `snapshot()` returns
model-acknowledged recipes, not an automatic capture of browser selection or
the player's interactive position, and refuses pending/unknown contexts.

A refreshed live page uses acknowledged retained leaves, rather than reviving
the original data. One active page consumes a session; refreshing supersedes
the earlier page's poll/event URLs. Refresh while admitted work is unresolved
returns `VI_RELOAD_PENDING`; unknown native data context returns
`VI_RELOAD_CONTEXT`. Complete a known update in the existing page, or close it
and create a new session from a known chart. Timed-out operations can still
apply; refresh does not manufacture completion. A new page creates new browser
instances. Supported live updates within a page preserve existing instances.


`LiveSession` is discoverable at the package root for autocomplete and method
inspection; ordinary chart construction does not import the HTTP server. The
catalog's update/patch/action routes point to these actual public methods.
`wait_painted()` requires a genuine renderer completion acknowledgment; a model
ACK or visible values alone do not certify that acknowledgment. Supplied-frame
display updates currently have a reproduced completion timeout under independent
consumer use; preserve the receipt and inspect `state()` rather than treating a
timeout as success. This limitation is handed to the rendering owner.


[Living scientific worlds: named World/vi_world construction, targeted editing, and supplied calendar fixtures](../inst/examples/scientific-world/README.md).

Exact supplied live navigation: `live.seek(time=value, scenario=...)`,
`live.step(delta=1)` and `live.rewind()` reuse the existing frame registry.
Step/rewind pause first; partial coordinates require a paused acknowledged
current frame. `live.play()` now preserves registered cadence and loop; pass
`interval=`/`loop=` only to change them. See the scientific-world example for
nanosecond coordinates, explicit refusals, deadlines and paint limitations.

Paused interactive captures now preserve selected scientific identity keys in
VI's existing editable archive storage envelope. The shared scientific
construction specification and supplied tables are unchanged. Opening/exporting
the archive restores those keys through the existing native selection API;
subsequent frame changes retain the same identities, including latent keys.
Presentation and supplied-data edits preserve this captured UI state. It is not
scientific metadata or a second chart model. The capture still refuses unproved
paint, changed selection/context, native selection errors or playing state.
Control-only Play/Pause retains the current model revision and its genuine
paint or pending-paint status. Selection subscribes before native actions for
each linked view; partial native failures remain explicit. Initial and recovered
engines consume a matching native finished receipt or await the next real event.
No timer is treated as paint. A newer frame supersedes an older paint target. Authored/native browser option edits and actively playing state are
not automatically captured. These additions do not claim full R snapshot parity.

### Named marker and line edits

`chart.customize(symbol_size=18, show_symbol=False, line_width=4)` updates existing Cartesian line/scatter presentation without rebuilding the supplied table. Marker size supports line/scatter; visibility and stroke width support line series. Unsupported families/invalid scalars refuse `VI_STYLE`; explicit native overrides win. The same settings pass through `LiveSession.customize()` and nested `edit_view()`, using existing genuine-paint receipt semantics. Saved charts and frame overlays retain these settings. Explicit `None` is not a reset command for these three fields.


### Explicit navigation choices and live boundary

`chart.customize(zoom=False)` removes generated navigation spacing and range tools from retained renders and saved/reopened charts. Named legend choices, padding and authored native media/toolbox options keep their priority. `zoom=True` restores the existing range tool; supplied tables are reused.

Live limitation: an already mounted chart can retain native media/navigation components after `live.customize(zoom=False)`, even when that revision genuinely finishes painting. A paint receipt establishes completion, not equality of every requested option. The retained saved chart reopens with navigation disabled; this does not establish that the existing live mount changed. No automatic engine rebuild or silent fallback is performed. This boundary requires a separate native-update correction.
