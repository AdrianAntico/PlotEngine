# PlotEngine migration - implementation in progress

The dedicated `codex/public-api-replacement` branch preserves the complete PlotEngine ancestry through `bb42b5f25b908d25706591798ade181985b570a1`. The predecessor repository and licensing remain unchanged. This is an implementation checkpoint, not the completed API candidate or release qualification.

## Implemented surface

At the preceding published checkpoint, the generated authority contained 33 supplied-data families, seven typed Cartesian layers, 565 configuration constructors and 10,360 configuration formal mappings. These are declaration counts, not complete executed coverage. Canonical ECharts names remain exact; only genuine Python keywords append `_`, including `global_`.

Constructors create charts. `Update()` edits retained/live charts, supplied data and existing composition placement. Multiple Y columns and axes need no extra layers. Typed layers and exact SeriesStyle targeting preserve supplied identities. Root components support ordered typed values, explicit NULL/None clearing, and canonical `replaceMerge` retirement. Native replacement carries existing responsive overrides through native media processing; no reset or synthetic paint is used.

Retained and mounted width/height edits reuse scientific data. Explicit host dimensions survive nested archive reopening through the existing recipe/display fields. Ordinary numeric Cartesian value/log scale changes are admitted in R; custom analytical painters keep their scale guard. Nested objects use pinned native structural compatibility and source-proven index signatures. Undeclared unions remain audit items, not proof of exhaustive type safety.

SurfaceViews exposes supplied axis registries and domains in both languages and configures its actual heatmap/line children. Scene exposes existing force/circular graph layouts alongside the maintained R custom scene. Shared mixed-family styling affects applicable children; a property supported by no existing series refuses. PlotOption reads actual nested composition/widget options. Python's obsolete customize/update/evolve/navigate/edit_view/relayout methods are private engine implementation; public Update, World and existing lifecycle functions delegate to them.

## Development evidence

The current focused Python new-API files pass 40 source cases. Six directly affected R files pass 65 expectations with pkgload/R 4.5.2. Prior source and installed witnesses remain attached to their exact historical sources; they are not transferred to this checkpoint. No fresh package installation, complete suite, broad browser matrix or large performance campaign was run here.

A two-chart Python source-development browser witness resizes to 320/480px, retires/restores legends twice, changes the existing board from two columns to one with public Update, and saves/reopens. Native finished, instance identities and supplied datasets are preserved; the companion revision remains zero. R public Shiny controls resize, retire and restore a legend with native finished and unchanged engine/data. Narrow-width checks show no page overflow in these fixtures. A long narrow heading still clips; this is not broad visual acceptance. JavaScript JSON comparison does not by itself distinguish signed zero; source/archive tests retain the binary64 checks.

Initial sizing CSS override, R empty-list JSON admission, native media replacement loss, parser/type metadata, generated local-import leakage and test-accessor failures are preserved in external development evidence. Nothing is reconstructed as an original raw receipt.

## Remaining implementation and qualification

`inst/config/plotengine-coverage-1.0.0.json` remains `complete: false`. The following historical qualification list is superseded, for source/signature/type/help/native-path auditing only, by the Issue #1 continuation below. Remaining work includes exhaustive accepted unions and native array elements; full ECharts GL camera/material/light/geometry semantics; all family-specific supplied roles and host parity; framed component retirement/scale paths; discovery/examples/help synchronization and remaining legacy object conveniences; callback/export/security cases; and complete regression migration. R custom Scene and Python graph Scene remain distinct source engines. Direct R grouped native-dimensional layers still need independent series or explicit partitioning. The earlier live aspect-wrapper remount limitation is superseded by the instance-preserving host update below. Mixed live layout and leaf-presentation edits are separate acknowledged operations.

Do not claim the full API complete, 100% coverage or release readiness. Finish implementation, then run one comprehensive installed R/Python coverage, browser, scientific-fidelity, persistence, security and performance qualification against the exact candidate.

## Publication

Full history through `5a162ec23dca72ddecf28b82b8dfaee02106afff` is published privately. HTTPS works through the existing Git Credential Manager account selected with `git -c credential.username=AdrianAntico`. Subsequent checkpoints remain non-force development-branch publications. Canonical main publication waits for the complete verified candidate.


## Issue #1 implementation continuation: native shapes and source audit

The current generated surface has 852 typed configuration constructors and 12,669 mappings. All original 10,360 mapping identities (constructor, R formal, Python formal and native path) from `31e592123be046d2198919ee592ad7d37b3edc16` are retained. The additional 2,309 mappings recover native generic states and omitted axis/component fields; they do not replace the original denominator.

The versioned inventory now includes a per-row source audit. Actual exported R formals/help and Python signatures/annotations are checked; native serialization roundtrips are executed in Python. Of the original mappings, 9,223 pass these checks and 1,137 remain unresolved. Across the expanded inventory, 11,443 pass and 1,226 remain unresolved. These statuses do not establish per-property native execution, R constructor execution, installed-package completeness or browser acceptance. `complete` remains false.

Implemented native shapes include typed records, source-declared array/tuple unions, inherited generic family states, callback-containing objects and object arrays. Line emphasis accepts the exact native `bolder` width while ordinary widths, invented strings, booleans and nonfinite values remain guarded. The existing shared validation catalog was corrected only for that native emphasis-width union. GL camera projection/direction/buttons, center/sensitivity tuples and material tiling/offset types are bound to pinned runtime source consumers. Stroke cap/join enums additionally cite the hash-bound TypeScript 5.9.3 browser declaration source. No new renderer, engine, registry or scientific calculation was introduced.

Focused source-development verification: 22 Python cases and 44 R expectations pass. The exhaustive source ledger has no constructor exceptions for resolved mappings. No new package install, full regression suite, browser campaign or performance benchmark was performed at this implementation step. Earlier witnesses remain source-specific.

Remaining blockers include unresolved native/generic/browser-object and GL array shapes; source-specific family applicability and R/Python runtime parity; framed lifecycle paths; complete public discovery/help/default semantics; final installed, browser, security, scientific and performance qualification. README modernization follows API finalization. No Product-Ready score or completion is claimed.

Reproduction uses existing development tools, with externally retained pinned input files:

```text
python dev/tools/enrich_plotengine_types.py /path/to/echarts-6.1.0-shared.d.ts /path/to/typescript-5.9.3-lib.dom.d.ts
python dev/tools/build_plotengine_api.py
python dev/tools/build_plotengine_charts.py
Rscript dev/tools/audit_plotengine_formals.R source /absolute/repository /absolute/r-formals.json
python dev/tools/audit_plotengine_mappings.py --root /absolute/repository --r-formals /absolute/r-formals.json --output /absolute/mapping-audit.json --source --write-inventory
```

The native source hashes and provenance are in the schema. Audit scripts distinguish static/source checks from installed or native paint evidence. Development continues on `codex/public-api-replacement`; main publication requires the latest explicit user approval.

## Issue #1: original mapping resolution (implementation, not release qualification)

This continuation resolves the checkpoint's 1,137 open original mappings by shared parser/runtime corrections. All 10,360 original records are accounted: 10,342 pass actual R formals/help plus Python signature/annotation/native serialization checks; ten were native instances or callback inputs incorrectly exposed as configuration factories; five were method parameters incorrectly exposed as properties; two were inert GraphGL defaults with no pinned native consumer; one is a native `never` field permitting only explicit clearing. The latter eighteen records are explicit dispositions, not working-property coverage.

All 12,669 checkpoint records are accounted: 12,638 pass those source/Python round-trip checks; thirteen duplicate anonymous factories are superseded by identical canonical constructors; the other eighteen dispositions are as above. There are zero unresolved records in that audit. This does **not** mean every property was executed in R or a browser.

The current generated surface contains 980 configuration constructors and 14,226 active mappings (14,225 source/Python-round-trip passes and one clear-only native declaration). Growth recovers actual array-item references omitted by the old reachability pass, native anonymous union arms, finite time formatter dictionaries and inherited native properties; no new chart family, registry, renderer or estimator was added. Two repeated regeneration runs produce identical schema, API, help authority and inventory bytes. The machine-readable per-record audit, original/checkpoint dispositions and qualification scopes are retained in `inst/config/plotengine-coverage-1.0.0.json`.

Shared corrections cover nested arrays/tuples/records, generic constraints and conditional states, finite mapped keys, callback return unions, canonical callback methods, date values, explicit clear semantics and trusted browser-object expressions. Python `__value` remains an actual explicit canonical parameter despite class name mangling; only genuine Python keywords use the approved trailing underscore. Native objects reuse explicit JS transport and remain rejected by safe data-only export. Portable `any`/`unknown` values are finite and data-shaped; arbitrary host objects do not become serializable by accident.

Native root variants (including continuous/piecewise visual maps and slider/inside zoom) are accepted through explicit typed formals. Conflicting formals for the same native component refuse; use one ordered typed collection. Concrete legend styles support native `inherit`/`auto`; time-axis formatter dictionaries have finite named constructors. Family-incompatible nested targeted styles refuse before admission. Explicit native palettes outrank theme defaults in R, and Python expert-native construction/update/reopen uses the same retained compiler. GL scalar/vector material inputs, positive row/column geometry, texture expressions, shading and camera values are bound to pinned consumers; this is shape/source evidence, not qualification of every rendered effect.

Focused source-development tests: 31 Python cases and 146 R expectations pass. The binary64, callback/trust, typed object/data array, targeted-family, native visual-map, save/open and native-host expression witnesses are bounded to these tests. No fresh installed/full-suite, browser or performance campaign was run for this implementation wave. Forty-six superseded generated help pages were removed after recording their hashes; lifecycle/historical documentation is preserved.

The API is still **not declared complete**. Remaining implementation review includes the distinct R/Python Scene hosts, framed component retirement and scale updates, live aspect/layout boundaries, public discovery and final defaults/help coherence. Complete installed R/Python, native browser/lifecycle/scientific/security/performance qualification and the final README gallery follow the genuinely complete candidate. No Product-Ready score is claimed. Main publication still requires explicit approval; development checkpoints remain non-force on `codex/public-api-replacement`.

## Grouped dimensional runtime parity

R's existing grouped compiler now transports every supplied OHLC/boxplot dimension in native order, retains categorical absences as missing tuples, and places linked selection identities after the scientific dimensions. Authored layer IDs expand through the existing typed identity encoder into distinct stable per-group IDs. Python's grouped compiler now uses that same existing identity mechanism rather than duplicating an authored layer ID across groups, and its default grouped identities remain stable when group order changes. Targeted edits and save/reopen retain the supplied values. R Distribution's internal delegate now calls the already retained Cartesian engine rather than reentering the replaced public API with obsolete arguments.

Focused source checks pass 35 Python cases and 246 R expectations across typed native configuration, dimensional layers, current grouped API and existing selection contracts. Original tests that asserted old `vi_layer`/`design`/`native` calls were migrated to typed layers, native Style constructors and `Update`, preserving the independent-axis, override, identity and scientific-value assertions. This is not installed or native-browser qualification. Initial fixture assumptions about retained versus widget selection metadata and a missing `.rds` suffix are preserved in external development logs.

## Live aspect continuity through the existing layout adapter

`Update(live, aspects={"main": 1})` in Python and `Update(board, aspects=list(main=1), session=session)` in R now move existing leaf DOM hosts into or out of the existing aspect viewport. They do not recreate ECharts instances, resend scientific data or introduce another layout model. Empty aspects restore ordinary sizing. Nested compositions remain ineligible for a leaf aspect and mounted panel identities cannot change. Existing native `finished` events remain the only completion evidence for changed chart dimensions; unchanged and hidden geometry keep their distinct existing dispositions.

Focused admission checks pass two Python cases and twelve R expectations. Separate source-development Chrome/Shiny witnesses physically select a supplied point, preserve linked selection during square/wide/ordinary layout edits, resize between 1420px and 390px, and verify saved authoring layout reopening. Native DOM and engine references remain identical within each mount, with 66 direct binary64 comparisons preserving `-0` and `1.0000000000000002`. These are source-development witnesses, not clean installed/full-suite qualification. R's asynchronous API remains asynchronous. Saved authoring layout is not an automatic capture of uncaptured native selection/camera state.

The first Python final diagnostic used incorrectly quoted CLI JavaScript; the original error is retained and a separate clear-only fixture supplies the missing native data/identity readback. No original receipt was reconstructed. Explicit 2:1 panels at phone width visibly compress the plot below headers and controls; arbitrary short-panel visual usability is not claimed. Full installed and product-wide browser, security, scientific, performance and README qualification remain pending after API completion.

## Supplied-frame component and retained-reference corrections

Plain R World edits now reuse the retained-aware board editor, keeping each targeted panel's retained chart and widget synchronized while leaving companions unchanged. The typed Update adapter normalizes existing native replacement markers with the existing materializer, so retiring and restoring a component cannot nest replacement sentinels. A materialized R player initialized with `Live()` now sends supported presentation edits through the existing sparse frame-style path, using its preloaded wire as the sole supplied-collection authority. Pending acknowledgements and structural guards remain enforced; no observations, registry, or replacement chart are silently sent.

Python frame-component reintroduction now obtains appearance defaults from the existing design and native-appearance resolvers. It does not resurrect retired authored fields or recompile scientific observations. This closes the reproduced immediate-versus-reopen legend mismatch.

Focused checks pass 29 R component-lifecycle expectations, 21 R World expectations and two Python component-lifecycle cases. A current-source real R Shiny witness advances to supplied state 2, retires the legend, restores it, captures the paused acknowledged player, saves/reopens/exports it, then resumes in a fresh standalone mount at desktop and phone widths. The same native instance survives each live operation; current supplied metadata remains state 2 rather than the template's state 1. Fourteen native binary64 comparisons preserve both supplied states, including negative zero and one ULP above one. These are bounded source-development checks, not installed/full-suite qualification.

Frame presentation operations retain their structural boundary: component identity/topology changes outside that path require an explicit supplied collection binding. No scientific guard, JavaScript trust boundary, paint acknowledgement, renderer engine or license was changed. The old frame-presentation test file still contains four replacement-API migration errors: description/y_formatter/native convenience calls need current typed equivalents, and Scene's old groups/annotation capability is not yet exposed with R/Python parity. The latter is a genuine API completeness item, not excused as a stale assertion. Full final qualification and README modernization remain pending; the API is not declared closed.
