> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Living mathematical explanations

Use installed PlotEngine. Python: `python worlds.py NEW_OUTPUT`.
R: `Rscript worlds.R THIS_EXAMPLE_DIRECTORY NEW_OUTPUT`.
Both save, reopen, edit one nested view and export an offline HTML display. Python includes linked coefficient views, a separate supplied-signal view and a central distribution-mass interval. R uses the same supplied coefficients and probability rows. Player controls navigate only supplied states.

The Fourier example uses actual MathematicalIntelligence 0.6.2 public FFT outputs at source 8c0e17e278f65b37090fcbb7dd4046a574bee369. The input is an explicitly authored finite impulse and its circular shifts. Frequency identities persist. Shift is a discrete parameter, not elapsed time. Owner confidence remains `not_established`; this is no empirical model qualification. Real/imaginary coordinates use equal physical axis scales in the bounded example, so phase geometry is not distorted.

The probability example uses ProbabilityEngine 2.6.3 public normal-law quantile/pdf/cdf outputs at source 48e0b1e7f5cf7220b3a4c783a98149edd37e3f47. Location and spread are declared assumptions, not fitted estimates. The interval contains central 95% distribution mass; it is NOT a confidence interval or prediction qualification. Probability levels provide stable cross-view identities.

PRODUCER.json binds CSV and full FFT artifacts by SHA256. `produce.py NEW_DIRECTORY` regenerates with those installed owner APIs (NumPy and Polars); producer dependencies are optional and do not enter VI runtime. CSV uses 17 decimal digits. Playback displays exact supplied states; no interpolated point is a newly calculated scientific result.

The dated nonlinear-allocation flagship remains separate: the available DecisionIntelligence frontier has traversal steps and unavailable uncertainty. No calendar trajectories, changing constraint results or uncertainty are invented here. Those require qualified supplied producer outputs.

Nested edits: Python `world.edit_view(("Fourier shift", "Coefficients", "A shift becomes rotation"), title="Revised")`; R `vi_edit_view(world, list("Fourier shift", 1L), title="Revised")`. Python indices are zero-based immediate children; R list paths are one-based immediate children. R scalar indices preserve the existing leaf-index convention. Untouched views retain their objects and frames. A retained edit is not a live-browser application; use existing session/proxy update APIs explicitly.

## Edit a running nested world without replacing its supplied collection

```python
live = world.serve()
# Open live.url and wait for the mounted browser.
live.wait_ready()
receipt = live.customize(
    view=("Fourier shift", "Coefficients", "A shift becomes rotation"),
    title="Phase at the currently supplied shift", x_label="Real coefficient")
live.wait_painted(receipt)
# Pause/reveal and genuinely paint required outputs before position capture.
saved = live.snapshot(capture_position=True)
saved.save("edited-live-world.vi")
live.close()
```

The view path uses the same immediate titles/indices as retained `edit_view`.
It must end at one chart. Existing `index=` remains available; use one targeting
strategy per call. Invalid paths refuse before admission. Chart titles may change;
the mounted composition's panel labels remain the selectors until a new layout
is mounted. The existing frame presentation overlay preserves current supplied
position, group, selection and all unaffected views without resending data.
Full `live.update(chart)` retains its explicit replacement semantics; replacing
an authored collection can restore its authored frame index. Use `customize`
for presentation edits and `update` for changed supplied data. Genuine paint,
pending-operation and stable paused capture requirements remain unchanged.

## Add, replace or remove a scientific layer in the current supplied state

```python
path = ("Probability mass", "Distribution", "Where does probability live?")
current = live.snapshot(capture_position=True)  # explicitly paused, genuinely painted
edited = current.edit_view(path,
    layers=[vi.layer("cumulative", axis=1, name="Cumulative probability")],
    secondary_label="Cumulative probability")
receipt = live.update(edited, view=path)  # one target; other views stay untouched
live.wait_painted(receipt)
```

`Chart.update(layers=[vi.layer(...)])` and nested `edit_view(..., layers=...)`
reuse the original data, mappings, supplied frame index, designs and identity
roots. Omission preserves layers; `layers=[]` removes added layers. Supply
`data=prepared_table` in the same edit to replace the target's retained table.
VI does not derive the added variable: this example's CDF is supplied by PE.
New layer callbacks require their own explicit authorization; retained callback
admission never authorizes a new imported script. Native layer options remain
available through `vi.layer(..., native=...)`.

`live.update(display, view=path)` selects just that same-layout display leaf;
`live.update(chart, view=path)` targets the supplied chart directly. No automatic
position capture is implied. Capture the current paused recipe explicitly when
the observed position/selection is wanted, then edit it. Replacing a complete
display without `view=` keeps its existing all-view replacement semantics.
Recompiling changed layers/data is structural work, not a presentation overlay.
Existing explicit secondary-axis/native settings remain ordinary chart settings;
revise them explicitly when removing a layer if the axis presentation should change.

Run `python edit_layers.py NEW_OUTPUT [PREPARED_PROBABILITY_CSV]` with installed VI for a saved/reopened mixed density/CDF experience and a separate layer-removal export. The supplied median-mass reference line is a presentation annotation, not a calculated estimate. The optional prepared table remains the caller/scientific producer's responsibility.

### Linked-peer paint after restoring an existing selection

Earlier source could leave a linked peer `model_applied` after structural
replacement restored the same selected identity. Whole-world position capture
correctly refused even though the target had genuinely painted. The bounded
selection repair requests a real redraw of the existing native display list
following selection actions. It does not synthesize `finished`, alter ACKs,
resend data, recreate a chart, or transfer another revision's paint.

The selected six-view scientific example now adds/removes a supplied CDF layer,
then captures and saves the current paused world without resizing a peer or
making a later presentation edit. Save/reopen/resume preserves supplied positions
and identities. Target paint alone still is not peer paint: every relevant
output must genuinely settle before browser-position capture. Other native
engine failure/recovery and offscreen/compositor guarantees remain separately
qualified; this bounded witness is not general production acceptance.

Malformed reusable layer envelopes refuse with `VI_LAYER` and the zero-based layer index before new table materialization. Use `vi.layer("column")` for defaults; shared-spec objects explicitly name `y` and `type`, with integer axis 0 or 1 and an object for `options`. This checks mapping/transport structure, not supplied analytical observations. Full native series properties remain available inside the option object.

## Inspect retained scientific position and selected identities

`opened.inspect()` now includes stable `titles` alongside composition children.
At each leaf, `position` describes the retained one-based index, frame key, label
and exact typed supplied coordinates. `view_state` is the existing saved selection
envelope: `None` means no selection was retained; `selection=[]` is an explicitly
retained empty selection. These are detached readbacks; changing them cannot edit
the chart. Encoded identity keys are stable identities, not display labels.

This method performs no live browser read. For a current observation, explicitly
pause and genuinely settle the display, call `live.snapshot(capture_position=True)`,
then inspect that returned retained chart. Ordinary `live.snapshot()` returns the
retained recipes and does not assert their positions match a moving browser.
Save/open preserves the same existing state envelope; no new persistence format
or scientific metadata is introduced.

Changed prepared frame tables preserve the retained **typed supplied frame key**,
not its old ordinal. Removing an earlier state or reordering an input-ordered
registry can change `inspect()["position"]["index"]` while keeping the same exact
scientific coordinate. If that supplied state itself is absent, `update(data)`,
implicit-index `evolve(data)`, and display data-reference updates refuse with
`VI_UPDATE_POSITION`. Choose a genuinely supplied replacement explicitly with
`chart.evolve(data=new_table, index=...)`. This does not estimate, interpolate,
or choose a nearest state. Live full replacements still use the supplied recipe;
capture a current paused browser recipe explicitly before editing when needed.

In R, `vi_evolution(player, frames=new_frames)` also retains the exact typed
supplied frame key when `index` is omitted. New registries may reorder ordinal
positions. An absent key refuses with `VI_UPDATE_POSITION`; supplying `index`
explicitly chooses a declared replacement. Raw-table edits inherit the retained
`frame_registry`, so an explicitly declared empty state can remain a valid
position. This distinction preserves caller declarations rather than inventing
observations or imposing an implicit nearest-state policy.

### Replace a live R supplied registry without manual ordinal remapping

After pausing and observing genuine paint with `vi_state(proxy)`, call
`vi_bind_frames(proxy, replacement_frames, index=NULL)`. VI matches the observed
typed supplied state in the new registry; removing earlier frames does not
change its scientific coordinate. Missing current states refuse before sending;
choose `index=...` explicitly to select another supplied state. The default
`index=1` remains first-state binding. This is last observed state, not atomic
browser capture. Use `vi_snapshot(proxy)` after the new paint to save the result.
