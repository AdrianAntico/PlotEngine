# Supplied-state evolution

vi_evolution(chart,frames) returns a normal VI widget with accessible native frame, slider and play/pause controls. vi_bind_frames adds the same lifecycle to a live Shiny chart; vi_seek, vi_play and vi_pause are public commands. Add frames= to vi_proxy to synchronize R customization templates lazily to the current browser frame. Existing vi_update_frame and vi_update_many remain available for server-driven streams.

The player preloads existing native chart/frame options and metadata. It selects supplied states, including explicit empty registries, without estimating intermediate states. Playback groups align typed scenario/time keys, so differently ordered views coordinate. Every participating registry must explicitly contain a requested key; register empty states where appropriate. Joining a group inherits its current key. Standalone, boards/tabs/sections and Shiny use the same chart identity/update mechanisms. Ordinary frame changes reuse instances; poisoned-engine recovery remains an explicit remount.

Presentation is a registration snapshot. Rebind a changed template to change all frame presentations. Live event handlers persist across frames. Manual full-chart updates pause playback and synchronize the current supplied key when known; otherwise controls report an out-of-sync chart until an explicit seek/play restores a registered state. Groups have one clock; it stops at the last frame unless loop is requested. Autoplay is off by default. Detached widgets release their player/frame references and timers.

JavaScript consumers use VisualizationIntelligence.registerFrames, seek, play, pause and frameState over the existing update1.0.0 contract. Readback includes playback id/key/index/label/count/playing/in_sync and the same scientific metadata. R-object construction is not a live update. Saved widgets restart from their authored initial supplied state; they do not capture a later browser state implicitly.

This is bounded preloaded playback, not an unbounded streaming store or cross-session transaction. Use existing server-driven updates for very large or continuously arriving frame sets. Full native ECharts options and explicit JavaScript callbacks remain supported.

Ordinary ungrouped Cartesian frame collections reuse fixed presentation within one player construction. Data, transport metadata and identity maps are still built separately per supplied frame. Scenes, dynamic color/size mappings, grouped charts and specialized compositions retain per-frame compilation; no global configuration or dataset cache is introduced.

Wait for the applied vi_state receipt when replacing a frame collection before queueing another collection replacement. The proxy retains only the latest requested and acknowledged bindings. If an unretained intermediate collection is current after overlapping rebinds, R-side frame mapping becomes unknown rather than inventing a source; rebind the intended collection to restore typed-key R navigation. Browser index controls remain available.

## Scenario and irregular-time navigation

The default `navigation="auto"` separates scenario choice from supplied-time choice. Playback, stepping and looping stay in the selected scenario. `frame_order="time"` sorts only the small key registry, including Date/POSIXct keys; `frame_order="supplied"` keeps its authored order. Scenario changes keep an exactly matching supplied time when available, otherwise select the first supplied state. No nearest-time matching, inferred state, regularization or interpolation occurs. Explicit registered empty states remain navigable.

The slider addresses supplied states, not elapsed-time distance. Actual irregular coordinates appear in the selector, status and readback `playback$navigation`. `interval` controls presentation cadence uniformly between supplied states. Use `navigation="frames"` for the original flat registry navigation. Both modes retain global one-based `index` and exact typed `key` in readback and public seek commands.

Run `inst/examples/scenario-evolution.R` for an offline coordinated process/state-space display, including irregular times, multiple scenarios and an explicit empty state. It needs no Shiny server.

Repeated supplied entities can use `vi_selection(...,scope="entity")`. The player preserves those identities across repeated observations, grouped marks, registered empty states and reordered returning groups. A bound supplied entity registry permits explicit selection of a temporarily absent known entity, recording a latent selection without inventing an observation. See `inst/examples/entity-evolution.R` and its Shiny companion.

## Existing scientific charts as frame builders

`vi_evolution(function(frame) vi_vector_field(frame,...), frames)` uses the same player for a supplied native scientific adapter. The function receives one existing `vi_frame_data()` result (or `vi_relationship_frame()` for relationship/process frames) and returns a normal `vi_visualization` or `vi_chart`. It runs once per registered state at player construction in R; no R function runs in the browser. No estimates or new data model are introduced.

A Shiny proxy can use `vi_proxy("plot",session,chart=builder,frames=frames)`, then the existing `vi_seek`, `vi_bind_frames`, `vi_update_frame` and `vi_update_many(...,frames=...)` commands. Registered event handlers persist across frame changes. Native results without metadata remain explicitly unknown. Keep builders deterministic and their captured settings stable while bound; rebind after changing presentation settings. Preloading remains bounded supplied-state playback.
