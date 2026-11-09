# Supplied-state evolution

`World(data, views = list(chart), time = , keys = )` returns a display of supplied-state players with frame, slider, and play or pause controls. `Play`, `Pause`, `Step`, `Rewind`, `Seek`, and `Snapshot` are the exported player commands. `chart` is a retained constructor result such as `Lines` or `Bars`. `Scene`, `Surface3D`, and `Path3D` are separate exported charts. `World` admits those retained line and bar templates.

```r
library(PlotEngine)
d <- data.frame(t = c(1, 1, 2, 2), id = c("a", "b", "a", "b"), y = c(1, 2, 3, 4))
chart <- Lines(d[d$t == 1, ], x = "id", y = "y")
player <- World(d, views = list(chart), time = "t", keys = "id", autoplay = FALSE)
Play(player)
Seek(player, time = 2)
Pause(player)
```

The player preloads supplied chart and frame options and metadata. It selects supplied states, including explicit empty registries, without estimating intermediate states. Playback groups align typed scenario and time keys, so differently ordered views coordinate. Every participating registry must explicitly contain a requested key. Joining a group inherits its current key. Ordinary frame changes reuse instances. Poisoned-engine recovery remains an explicit remount.

Presentation is a registration snapshot. Rebuild the template to change every frame's presentation. `Update` on the player pauses playback and synchronizes the current supplied key when known. Groups have one clock. It stops at the last frame unless `loop` is requested. Autoplay is off by default.

JavaScript consumers use `PlotEngine.registerFrames`, seek, play, pause, and frameState over the existing update contract. Readback includes playback id, key, index, label, count, playing, and in-sync, plus the same scientific metadata. R-object construction is not a live update. Saved widgets restart from their authored initial supplied state.

This is bounded preloaded playback, not an unbounded streaming store or a cross-session transaction. Full native options remain supported through typed `*Params`.

Ordinary ungrouped Cartesian frame collections reuse a fixed presentation within one player construction. Data, transport metadata, and identity maps are still built separately per supplied frame. Scenes, dynamic color or size mappings, grouped charts, and specialized compositions retain per-frame compilation.

## Scenario and irregular-time navigation

`frame_order = "time"` sorts only the small key registry, including Date and POSIXct keys. `frame_order = "supplied"` keeps the authored order. Scenario changes keep an exactly matching supplied time when available, otherwise select the first supplied state. No nearest-time matching, inferred state, regularization, or interpolation occurs. Explicit registered empty states remain navigable.

The slider addresses supplied states, not elapsed-time distance. `interval` controls presentation cadence uniformly between supplied states. Readback keeps a one-based index and the exact typed key. `Seek` uses that index, time, or scenario.

Repeated supplied entities use the constructor `keys` argument. The player preserves those identities across repeated observations and grouped marks. A known entity that is absent from the current frame can remain selected without inventing an observation.

The installed scripts `examples/scenario-evolution.R` and `examples/entity-evolution.R` are archived demonstrations. They are not the current procedure.
