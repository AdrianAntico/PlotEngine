> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# One analytical workspace across boards and sections

Layout integration `41e5ea0`; composed-player sizing correction `2387b4aeb75d3aecc939aa7d3d8ce33beefc068d`.

Run `source(system.file("examples/tabbed-workspace.R",package="PlotEngine"))` or pass a new export directory to Rscript. Existing `vi_board()` and `vi_sections()` displays can be tab entries. No new layout/data model is introduced. Composed entries default to auto height; explicit fixed-height entries scroll. Ordinary direct-widget tabs keep their default height. Shared `link_mode="selection"` maps supplied identities across all children while native positional actions stay local.

Ten actual Chromium checks cover four existing players, physical selection into hidden report peers, explicit empty frames/latent selection, returning rows, keyboard tab reveal, report collapse, mobile board flow, inner control/canvas bounds, unchanged instance/frame state and restoring original height/priority when controls are removed. Eighteen new installed composition expectations plus existing composition/keyboard/link suites pass. Screenshots show actual mobile and report layouts.

Visual inspection found the old board CSS forced 100% chart height below its controls, clipping the bottom axes even when the outer panel fitted. Player sizing now reserves actual controls/margins with an inline priority that survives board/section styles, resizes through the existing widget entry point and restores the authored height/priority on disposal. The original clipped screenshot and failed development checks remain in local sprint evidence; the committed screenshots/receipt show the corrected source. A zero-height supplied bar is not used as a physical click witness.

Nested tab strips remain unsupported. Explicit widget IDs duplicated across copied displays are regenerated consistently with existing direct-tab behavior; arbitrary caller JavaScript strings referring to those IDs are not rewritten. This is bounded supported composition, not a general DOM/component framework or full accessibility qualification.

Saved/readback check: saveRDS/readRDS preserves native options/controls and exact frame wire strings; metadata is equivalent while data.table external pointers are refreshed. Re-exported readback actually opens with all four players, authored initial frame, original source identity and exact nextafter/signed-zero values. It is an authored snapshot, not a capture of subsequent live browser interaction. Gallery verification checks93local HTML image references against exact tracked Git paths; it is not a browser rendering audit of GitHub.
