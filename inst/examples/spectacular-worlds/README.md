# Living mathematical explanations

Use installed VisualizationIntelligence. Python: `python worlds.py NEW_OUTPUT`.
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
