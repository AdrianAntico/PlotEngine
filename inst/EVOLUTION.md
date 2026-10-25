# Supplied-state evolution

vi_evolution(chart,frames) returns a normal VI widget with accessible native frame, slider and play/pause controls. vi_bind_frames adds the same lifecycle to a live Shiny chart; vi_seek, vi_play and vi_pause are public commands. Add frames= to vi_proxy to synchronize R customization templates lazily to the current browser frame. Existing vi_update_frame and vi_update_many remain available for server-driven streams.

The player preloads existing native chart/frame options and metadata. It selects supplied states, including explicit empty registries, without estimating intermediate states. Playback groups align typed scenario/time keys, so differently ordered views coordinate. Every participating registry must explicitly contain a requested key; register empty states where appropriate. Joining a group inherits its current key. Standalone, boards/tabs/sections and Shiny use the same chart identity/update mechanisms. Ordinary frame changes reuse instances; poisoned-engine recovery remains an explicit remount.

Presentation is a registration snapshot. Rebind a changed template to change all frame presentations. Live event handlers persist across frames. Manual full-chart updates pause playback and synchronize the current supplied key when known; otherwise controls report an out-of-sync chart until an explicit seek/play restores a registered state. Groups have one clock; it stops at the last frame unless loop is requested. Autoplay is off by default. Detached widgets release their player/frame references and timers.

JavaScript consumers use VisualizationIntelligence.registerFrames, seek, play, pause and frameState over the existing update1.0.0 contract. Readback includes playback id/key/index/label/count/playing/in_sync and the same scientific metadata. R-object construction is not a live update. Saved widgets restart from their authored initial supplied state; they do not capture a later browser state implicitly.

This is bounded preloaded playback, not an unbounded streaming store or cross-session transaction. Use existing server-driven updates for very large or continuously arriving frame sets. Full native ECharts options and explicit JavaScript callbacks remain supported.

Ordinary ungrouped Cartesian frame collections reuse fixed presentation within one player construction. Data, transport metadata and identity maps are still built separately per supplied frame. Scenes, dynamic color/size mappings, grouped charts and specialized compositions retain per-frame compilation; no global configuration or dataset cache is introduced.
