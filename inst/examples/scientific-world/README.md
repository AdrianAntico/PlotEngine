> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Living Scientific Worlds: one reusable public lifecycle

`World` (Python) and `vi_world` (R) bind ordinary retained chart templates to a prepared supplied state table. They return existing editable displays, not a second scientific system. Time, persistent keys and scenario columns are explicit. VI does not estimate states, optimize allocations, calculate uncertainty, assess feasibility or infer causal motion.

## Python: construct, reopen, modify

```python
world = vi.World(data,
    vi.Lines(data, "resource", "outcome", title="Frontier"),
    vi.Bars(data, "candidate_id", ["unit_a", "unit_b", "unit_c"], stacked=True),
    vi.Forest(data, "candidate_id", "outcome", "lower", "upper"),
    time="date", keys="candidate_id", scenario=["cadence", "policy"])
world.save("allocation.vi")
opened = vi.open_chart("allocation.vi")
edited = opened.edit_view("Frontier", title="Revised frontier")
edited = edited.update(changed_supplied_data).evolve(interval=400)
edited.save("revised.vi")
edited.export("revised.html")
```

Use `data.head(n)` for chart templates if you already have a representative first frame; it is an optional construction optimization, not a preparation contract. World assigns existing typed entity selection with entity scope and a private group by default; separate worlds do not cross-link accidentally. Supply explicit `selection_group`/`playback_group` to coordinate deliberately. `linked_selection=False` preserves chart-specific selection configuration. Full native options and already-authorized JS remain on ordinary chart templates. Native charts without retained mappings and heterogeneous process structures use their existing `evolve`/scene APIs instead of guessed roles.

`caption="Fixture only\nNo coverage claim"` adds visible native chart subtitles in every view and survives save/reopen/export without HTML wrappers. Native per-view subtitles and grid overrides remain authoritative; `description` remains accessibility text. Named Python Lines/Areas `show_symbol`, `symbol_size`, `smooth`, `line_width` expose ordinary line style without native lists.

`edit_view` targets an immediate zero-based child index or unique display title; untouched children retain their objects and preloaded collections. Existing tabs/sections can contain worlds. `update(data)` replaces the common supplied table; heterogeneous displays use explicit `data_refs`. `data_refs` and `data(name)` expose existing retained Polars tables with caller-owned wrappers. Scientific observations are not embedded in shared-spec JSON; the existing editable archive stores their native tables. Current composition archives namespace per-view tables; no serialized deduplication or O(1) full-data edit claim is made.

## R/data.table

```r
world <- vi_world(data,
  vi_line(data, "resource", "outcome"),
  vi_bar(data, "candidate_id", c("unit_a", "unit_b", "unit_c"), stack=TRUE),
  time="date", keys="candidate_id", scenario=c("cadence", "policy"))
vi_save(world, "allocation.rds")
edited <- vi_edit_view(vi_open("allocation.rds"), 1L, title="Revised frontier")
edited <- vi_evolution(edited, changed_supplied_data, interval=400)
vi_save(edited, "revised.rds")
vi_save(edited, "revised.html")
```

R worlds propagate the requested height into the existing htmlwidgets sizing policy as well as board cells, and default to640px panels to accommodate the existing native source/currentness captions and frame controls. The example uses named short axes, bottom legends and660px panels; this keeps the plot readable without suppressing scientific context.

R `vi_edit_view` uses a one-based leaf index across existing boards/tabs/sections/layouts. Optional `frames=` replaces only the selected player's supplied states. It delegates to ordinary evolution/customization; no browser application occurs. R world construction snapshots the supplied frame structure once through the existing semantic owner. Native/process structures keep their existing constructors and explicit roles. Saved R equality uses `all.equal(tolerance=0)` because restored data.table internal pointers are not identical objects.

## Calendar flagship fixture and runnable files

`calendar-allocation.csv` contains255 literal illustrative rows:51frames, five persistent competing allocation identities,12monthly/fourquarterly/oneannual dates across three policies. It supplies concave nonlinear frontier coordinates, caps, illustrative bounds, and explicit allocation reversals. **These are authored representation fixtures, NOT optimization results, qualified decisions, confidence intervals or real-world uncertainty estimates.** FIXTURE.json states authority NONE. No curve fitting, optimizer or estimation code is included. Dates and reversals are supplied, not inferred/interpolated trajectories. Separate authenticated Decision producer examples remain in `../living-worlds` and retain their original deterministic/no-uncertainty scope.

Run `python world.py NEW_OUTPUT` after installation. Run `Rscript world.R NEW_OUTPUT calendar-allocation.csv` with installed R package. Both save, reopen, change exactly monthly/restricted/2028-04-01/choice-3 outcome8.2to8.25, preserve bounds/other inputs, restyle one view and save/export. Python uses native interval glyphs; the R example explicitly labels lower/outcome/upper point series. These are equivalent supplied values, not a claim of identical glyphs. Standalone worlds use existing keyboard scenario/frame/step/play controls and selection; observations remain exact at supplied frames.

## Motion and live-update boundaries

Native ECharts interpolation is visual presentation, not additional calculated scientific states. Use native `animation=False` for exact endpoint-only changes as these examples do. Supplied dates can be irregular; `interval` is playback cadence and is not scientific elapsed time. Defaults keep autoplay off. Earlier playback, cadence and native-paint failures remain historical source-specific evidence; successful model application alone is never proof of paint. Manual and automatic navigation still require real browser verification for the source and workload being qualified.

Retained edits are separate from live updates: `live=world.serve(); live.show(); live.wait_ready(); receipt=live.update(edited)` explicitly applies a new object. `wait_painted` must observe genuine completion. `paused = live.snapshot(capture_position=True)` requires two stable, paused, genuinely painted readbacks matching the retained recipe, then saves the existing supplied indices and selected scientific identity roots. `open_chart()` restores those supported states, and ordinary edits preserve them. Playing, pending, unpainted, inconsistent or changing outputs refuse. Camera, zoom, arbitrary native edits and playing state are not captured. Multi-output observations are sequential, not atomic or transactional. Default `live.snapshot()` keeps its local acknowledged-recipe behavior.

R uses the same existing player/archive lifecycle through `vi_snapshot(proxy)` or `vi_save(proxy,"world.rds")`. For linked outputs use `vi_snapshot(list(first_proxy,second_proxy))`; initialize proxies from the authored player with `vi_proxy("plot",session,chart=player,frames=supplied_frames)`. Pause and observe the latest applied `render_finished` state; `vi_readback()` requests a fresh asynchronous observation. `vi_open()` returns an ordinary editable player or board. Capture preserves acknowledged supplied position, cadence, selected identity roots and retained edits; inconsistent linked states and unsupported native edits refuse. R remains asynchronous, and neither language claims atomic browser-state capture.

Python `Tabs` can contain boards, sections and nested tabs. Each tab controls its own panel, and arrow/Home/End keyboard navigation stays in that tab group. Supplied playback position and selection belong to the chart lifecycle; active tab choice/focus are presentation state and are not currently saved in the editable archive. Hiding a panel does not by itself prove it painted a newer revision: reveal it and observe genuine paint when that is required.

Optional Report integration uses the existing public Report adapter in `../living-worlds/report.py`; source values/provenance/fixture limits must accompany reports. No Report runtime dependency or competing reporting system is added. See private evidence for exact installed/browser qualification and preserved failures. No readiness score or competitive superiority is self-awarded.

## Navigate supplied mathematics through the live APIs

Python can select a supplied coordinate without calculating a frame position:

```python
receipt = live.seek(time=21, scenario="wide")  # These exact roles must be supplied.
live.step(-1)                               # Pause, then previous supplied state.
live.rewind()                               # Pause, then first state in this branch.
live.play()                                 # Preserve registered interval and loop.
live.play(interval=125, loop=False)          # Explicit presentation cadence.
live.pause()
```

These numeric coordinates are an API example, not additional calendar or
optimization results. For the existing Decision fixture the time role is
`step`, not calendar time. For the calendar fixture use an actual supplied
Date value/typed one-element Polars Series and name both cadence and policy
roles. Nanosecond coordinates may be a one-element native Polars Series;
Python datetime scalars can truncate precision and will not match a missing
coordinate. Unsupplied, ambiguous and out-of-scenario boundary moves refuse;
no nearest-value interpolation is performed. Partial coordinates preserve
omitted roles from a paused acknowledged current frame. Context changes or
pending commands refuse before admission. One deadline covers all calls.
Browser users can still act between commands: this is not a transaction.

A returned model receipt is not a paint receipt. `live.wait_painted(receipt)`
continues to require the genuine renderer signal and can time out on the
known renderer-owned multi-view frame-paint issue. Do not catch that timeout
and call it successful paint. Explicit stable paused capture remains
`live.snapshot(capture_position=True)`, which refuses unproved paint/context.

In R/Shiny, commands are asynchronous. First pause and observe its actual
`vi_state(proxy)` acknowledgement; then `vi_step(proxy, -1L)` or
`vi_rewind(proxy)`. These methods require a paused in-sync acknowledged
collection, with no outstanding command. They preserve its supplied scenario
and order, and reuse `vi_seek`. `vi_play(proxy)` already retains registered
settings when interval/loop are omitted. Neither language reconstructs charts
or estimates missing scientific states to navigate. Full scientific
qualification and renderer playback/paint corrections remain separate.


### Native playback completion

Play and pause change the player, not necessarily the chart model. Their receipts
retain the current model revision and its genuine native paint status; pause does
not manufacture a finished event. Selection and supplied-frame changes await
ECharts finished events for the affected linked charts. Pending animation remains
pending, and a newer supplied frame supersedes an earlier target. A successful
model receipt alone is not proof of paint. Rebinding a collection applies its
registered cadence and loop to the existing player group. Presentation cadence
is not scientific time and does not create intermediate analytical states.

Python paused `snapshot(capture_position=True)` preserves selected identity keys
and supplied position in the existing editable archive. `open_chart()` restores
them, and playback can resume from that supplied state. R now provides the corresponding acknowledged capture through `vi_snapshot()`
and proxy `vi_save()`, with asynchronous observation and the same explicit
non-atomic/native-state limitations described above.

Rebinding a mounted collection without a new playback group preserves its current
linked group. An explicit different group still moves the view. This keeps a
retained R presentation edit from silently disconnecting companion views.


### Capture a live R world without reconstructing the analysis

Pass the authored player to the ordinary proxy: `vi_proxy("plot", session,
chart = player, frames = supplied_frames)`. After `vi_pause(proxy)` and an
acknowledged `render_finished` receipt, `vi_save(proxy, "world.rds")` saves its
supplied position, cadence and selected identity roots. `vi_open("world.rds")`
returns a normal editable player. For coordinated outputs use
`vi_save(vi_snapshot(list(first_proxy, second_proxy)), "world.rds")`.

Capture is the latest acknowledged paused state, not an atomic browser read.
`vi_readback(proxy)` requests a fresh asynchronous observation. Playing, pending,
unpainted, mismatched or unretained state refuses explicitly. Camera/zoom and
unretained native edits are not silently reconstructed. Capturing reuses the
existing preloaded wire and does not rerun scientific calculations.

## Edit a nested scientific view directly

Use the existing display titles as an explicit path, without reconstructing the parent display:

```python
edited = experience.edit_view(("Dynamics", "Phase"), title="Revised phase portrait")
edited = edited.edit_view(("Dynamics", "Phase"), data=changed_supplied_states)
edited.save("revised.vi")
```

```r
edited <- vi_edit_view(experience, list("Dynamics", "Phase"), title="Revised phase portrait")
edited <- vi_edit_view(edited, list("Dynamics", "Phase"), frames=changed_supplied_states)
vi_save(edited, "revised.rds")
```

Each title must identify one immediate child at its level. Explicit child indices also work (zero-based Python, one-based R); Python's existing scalar immediate selectors and R's scalar leaf indices retain their meanings. The targeted view changes through ordinary update/customization. Untouched views, prepared tables and preloaded frame collections remain retained. These calls edit the saved object; live application is still explicit. Invalid, ambiguous and beyond-leaf paths refuse.
