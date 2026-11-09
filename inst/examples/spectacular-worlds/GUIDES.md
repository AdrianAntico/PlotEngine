> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Guided mathematical states, one ordinary lifecycle

```python
world = vi.World(prepared, vi.Points(prepared, "real", "imag"),
    time="shift", scenario="direction", keys="frequency",
    guide={"heading": "chapter", "text": "explanation",
           "xlim": ["view_min", "view_max"]})
world.save("explanation.vi")
```

```r
world <- vi_world(prepared, vi_scatter(prepared, "real", "imag"),
  time="shift", scenario="direction", keys="frequency",
  guide=list(heading="chapter", text="explanation",
             xlim=c("view_min", "view_max")))
vi_save(world, "explanation.rds")
```

The first supplied observation in each scientific state provides that state's
presentation cues. Keep cue columns consistent upstream; VI does not analyze or
estimate them. Text is rendered as text, not executable HTML or JavaScript.
Missing text is omitted. A fully missing limit pair leaves the ordinary axis;
partial, nonnumeric, infinite or reversed limits refuse. Viewports frame the
supplied data; they do not alter endpoints or calculate states. These mappings
are optional, stored with the existing recipe, and use the existing preloaded
frame options, state navigation, native animation and paint lifecycle.

Cue text precedes existing source/scope captions. Rewind and scenario navigation
restore their own cues instead of accumulating an imperative annotation history.
Normal native customization remains available. R timing-only edits reuse the
wire; changing guide mappings in a retained R player requires replacement frames,
so no nonexistent source table is reconstructed. Python retains its external
Polars references and can recompile mappings with `evolve(guide=...)`.

`guided.py NEW_OUTPUT [OWNER_FRONTIERS_JSON]` constructs all three demonstrations
with this same World machinery. Fourier/PE CSVs retain their producer receipt.
The optional Decision JSON must be the authenticated owner-produced deterministic
frontier fixture, not hidden evaluation material. No dated trajectory or
uncertainty is invented. The explanation is not a scientific qualification.

Motion is a presentation interpolation between exact supplied states. Navigation
settles at supplied coordinates; native paint is required before live capture.
Use existing session/proxy APIs to apply a retained edit; saving an R/Python object
alone is never described as a live update. Report consumers can embed ordinary
exported HTML, preserve the existing editable archive and shared specification,
and render the authored paused state as their static fallback. VI does not
publish a report or transfer a chart's scientific authority to ReportIntelligence.

An ordinary Python World can replace its supplied table and timing in one call:
`reopened.evolve(revised_prepared, interval=850)`. This delegates to the existing
all-view `update(data)` operation, retaining exact supplied positions. For a
heterogeneous display use `update(data_refs=...)` so unrelated tables are not
replaced. No live update or current-position capture is implied.


## Anchor an explanation to an exact supplied coordinate

Add `point=["note_x", "note_y", "note"]` to the Python guide, or
`point=c("note_x", "note_y", "note")` in R. Each state's first supplied row
provides one finite numeric Cartesian x/y pair and literal text. This is an
annotation location, not an estimated observation. Use a chart whose axes have
the same coordinate meaning. A World applies its guide to every view; for
different coordinate meanings build ordinary individual players with their own
guides and combine them through the existing board/link APIs.

The note uses native ECharts markPoint on the first drawing series, appending to
existing native annotations. Coordinates and text reverse with supplied states,
and normal archives retain the mapping. A fully missing x/y/text triple omits
that state's note; partial, nonnumeric, nonfinite or nontext cues refuse. Numeric
Cartesian axes are required; categorical/3D placement is not silently guessed.
VI performs no point-to-observation lookup, inference, nearest match or scan.

Native series markPoint `label`, `itemStyle`, `symbol` and `symbolSize` customize
presentation. Labels use `{b}` to show the exact supplied note as literal text,
including braces; a guide note does not execute formatter code. Existing native
notes and scientific datasets remain. Native axis clipping/collision limits still
apply; this is not an arbitrary camera or label-placement engine. Saved edits are
retained changes until explicitly applied to a live consumer and genuinely painted.
