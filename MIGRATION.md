# PlotEngine migration checkpoint

This branch preserves the complete ancestry of qualified VisualizationIntelligence main `bb42b5f25b908d25706591798ade181985b570a1`. The predecessor repository and licensing are unchanged. This is an implementation checkpoint, not a qualified final release.

## Implemented public model

Chart constructors create new charts. Typed Style constructors have real explicit R/Python formals generated from the single native schema. `Update` is the application/retained editing operation. `SeriesStyle` selects a unique native id or series name; `AxisStyle` selects native zero-based axes. Typed layers support mixed Cartesian construction. Group + Display, nesting, supplied-state Worlds, safe callback permission, archive/export and the existing live lifecycle remain the implementation basis.

The current generated surface includes 33 supplied-data families, five typed Cartesian layer constructors, 565 typed configuration constructors, typed Theme values and the expert `NativeChart` constructor using that same configuration vocabulary. No raw-option dictionary is the ordinary interface. Coverage inventory remains explicitly incomplete: generated signatures are not proof that every native path has been executed.

Canonical property names are preserved. Only genuine Python keywords gain a trailing underscore. The exhaustive current native-property audit finds four `global` declarations; Python exposes `global_`, R exposes `global`, both map to native `global`. `tools/check_plotengine_public_api.py` checks actual installed callable signatures and type hints.

## Construction and update boundaries

Supplied scientific data and native identities cannot be replaced by a presentation patch. New construction may author native stacking. `Update(data=...)` explicitly recompiles supplied observations; `Update(replacement=...)` explicitly supplies a newly constructed chart. Live structural operations use the established complete-chart lifecycle. Sparse Style updates do not silently fall back to data resend or engine recreation. R live sends remain asynchronous; actual native finished evidence determines completion.

Two reproduced defects were corrected while implementing this contract:

- Native component overlay matched two distinct explicit axis ids by their shared display name during data recompilation. Explicit id now takes priority over name, preserving both axes and avoiding a native ECharts exception.
- R scientific-context validation used partial `$subtext` matching, accidentally treating `subtextStyle` as an existing caption. Exact native property lookup now preserves actual caption protection without inventing one.

## Verification at this checkpoint

Focused installed Python API and capture tests: 32 passing tests. Focused installed R: 43 expectations pass. Nine finite README programs per language execute using installed packages; the tenth workflow is the interactive application. Actual installed R and Python browser tests verify sparse targeted styling, unchanged native instances and supplied data. The Python explicit data replacement now genuinely paints with two preserved axes; its companion option and revision remain unchanged. Direct native browser checks retain negative zero and the next binary64 value above one in that Python witness. Desktop/390px resizing emits native finished events with no document horizontal overflow in the bounded witnesses.

These are focused claims. Full predecessor test migration, all-family native-path execution, callback/export coverage, complete GL semantic typing, lifecycle parity, scientific and performance regression qualification remain required by the approved specification. The narrow R screenshot still shows a crowded long default Y-axis title; absence of document overflow does not prove freedom from label clipping. Typed `Update(theme=...)` uses the existing theme authority. Python resolves a whole-target theme replacement through the shared-spec compiler locally, then sends presentation only; it does not claim metadata-only CPU cost. Mounted initialization remains unchanged. The public Snapshot forwarding error exposed by actual browser use was corrected to the existing stable observed-position method. Physical selected identity survives style/data/theme/data and a saved/reopened snapshot in the installed witness. A fresh actual browser confirms restored selection, theme, targeted line width, both axes, signed zero, the next binary64 value above one, and supplied replacement observations. The initial file-URL attempt was unsupported by browser infrastructure; the actual acceptance uses a loopback server restricted to the generated export. No general visual, performance or release-completion claim is made.

## Documentation and generation

README teaches the ten fixed workflows with twenty standalone R/Python programs under `inst/examples/plotengine`. API and Theme references use typed configuration. The installed help is derived from real formals. The GL manual enrichment records exact downloaded hashes and its unversioned-documentation limitation separately from pinned GL 2.1.0 source defaults.

Core generators are `tools/build_plotengine_api.py`, `tools/build_plotengine_charts.py`, `tools/build_config_basis.py`, `tools/build_plotengine_help.R`, `tools/build_plotengine_readme.py` and `tools/build_plotengine_reference.py`. Python canonical assets use `python/tools/sync_assets.py`. Generated sources remain ordinary inspectable explicit functions/classes.

## Publication

Git HTTPS terminal authentication is unavailable. A private repository exists, but no history transfer is claimed. Preserve the full-history bundle and local branch; publish their actual Git objects through a non-force push when authenticated Git access is available. Do not substitute snapshot/API file uploads or an unrelated history.
