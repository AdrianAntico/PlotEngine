# PlotEngine migration - implementation candidate

Current installed results and remaining acceptance gaps are summarized in [PLOTENGINE-CLOSURE.md](PLOTENGINE-CLOSURE.md). Both reported blockers are resolved; the synchronous full-replacement performance workload remains a material gap. Historical checkpoint sections below retain their own source-specific scope.

The dedicated `codex/public-api-replacement` branch preserves the complete VisualizationIntelligence ancestry through `bb42b5f25b908d25706591798ade181985b570a1`. The predecessor repository and licensing remain unchanged. This is an implementation checkpoint, not the completed API candidate or release qualification.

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
python tools/enrich_plotengine_types.py /path/to/echarts-6.1.0-shared.d.ts /path/to/typescript-5.9.3-lib.dom.d.ts
python tools/build_plotengine_api.py
python tools/build_plotengine_charts.py
Rscript tools/audit_plotengine_formals.R source /absolute/repository /absolute/r-formals.json
python tools/audit_plotengine_mappings.py --root /absolute/repository --r-formals /absolute/r-formals.json --output /absolute/mapping-audit.json --source --write-inventory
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


## Regression closure continuation (development checkpoint)

The immutable installed baseline at `8e13b4935c65209d864744e369498c5767edddd4` produced 878 Python passes, 13 failures and one optional-pandas skip. Its complete R run recorded 747 tests, 5,799 expectation results, eight failed assertions, 173 runtime errors, one warning and 14 skips. Errors were recovered from raw testthat conditions, not omitted by the tabular expectation summary. These counts are the earlier baseline, not this checkpoint's final qualification.

Genuine production corrections in this continuation:

- R shared-spec loading now selects the existing captured scientific compiler through the existing family whitelist. The prior implementation incorrectly passed preserved role names such as XVar/YVar to replacement public formals.
- R native runtime validation reuses resolved array/tuple shapes where its legacy flags incorrectly rejected valid supplied arrays as scalars. Specialized dataset alternatives, hostile-value checks, finite values, explicit NULL, strict typed constructors and raw unknown-field policy remain enforced. Invalid nested fields retain bounded name-only diagnostics. No supplied observations are rewritten.
- R grouped single-display construction no longer sends a conflicting redundant axis argument. Multiple grouped measures reuse existing supplied series components; extra measures can use separate axes. The first grouped measure currently requires native axis zero. Closure-valued do.call callers produce the intended grouping refusal instead of an unrelated coercion error.
- Python theme application reuses the compiler's repeated component order instead of splitting stable typed group identities on colons. Explicit layer widths therefore survive construction, reorder, targeted edits and saved replay.
- Generated Python typing imports support the declared Python 3.10 floor using NoReturn only when typing.Never is unavailable. This was verified by 3.10 grammar parsing and a simulated missing import, not an actual Python 3.10 interpreter.
- Shared asset synchronization reads immutable Git bytes and records canonical source and packaged hashes separately. Existing package/legal bytes are preserved when only CRLF differs. The stale layout hash is corrected; no renderer implementation or licensing text changed.
- Human-authorized internal catalog correction reconnects existing customization/edit/evolution intents. Current public exports are separately derived from actual __all__ signatures; no retired method or compatibility alias is exported.

Legacy regression tests now call their captured implementation explicitly rather than imposing removed convenience parameters on the replacement API. The first R migration changed only 558 parsed call tokens in 71 files, preserving all 2,334 assertion tokens and literal arguments; a second pass covers 18 parsed function references in six files. Public replacement tests remain separate. Test-only contract corrections distinguish empty native objects from arrays, current exported names from private bindings, required keyword parameters, supported live aspect updates and explicit retained dimension defaults.

Focused source checks: 74 replacement Python cases pass before the newly added grouped-multiple-measure case, which passes separately. Affected native/lifecycle/discovery suites retain their raw outcomes; final installed/full-suite results are pending. R grouped/public typed checks pass 54 expectations; existing grouping, facet and scientific-group regressions pass 99, 27 and 14 expectations respectively. The broader affected R diagnostic run is still in progress at this checkpoint.

The mapping denominator is unchanged: all original 10,360 and checkpoint 12,669 records have explicit dispositions; current generated surface is 14,226 mappings, 980 configuration constructors, 33 families and seven layers. Prior R sampled constructor serialization passes are not exhaustive rendered effect coverage. No new browser or performance acceptance is claimed here. README modernization, final installed qualification and remaining source-specific failures still block declaring the API complete. Main is not authorized for publication.


## Concrete-series and native opaque-value closure

The R saved-stack defect used the aggregate SeriesStyle union's open string domain to validate a concrete line/area stack, rejecting even native `all`. Validation now uses the concrete installed series node's accepted shape; no finite list was invented. Custom-series `data: unknown` now follows the existing portable-data validation path instead of being mistaken for an option object. Generic materialization preserves source-declared top-level `any` intersection semantics; a nested Dictionary<any> does not make its containing object open. Unknown fields admitted by a source-open node still pass hostile-value and finite-number checks. Tests explicitly reject environments and nested infinity under otherwise open custom selection/data. This does not claim every arbitrary unknown option has a rendered native effect.

A preserved transition composition helper now calls the existing captured transition factory rather than the replacement public formals. Explicit native numeric geographic bounds reject missing coordinates; ordinary supplied data gaps remain supported. The corrected test verifies finite bounds unchanged and missing geometry refused.

Fresh source audit: all 14,226 mapping samples pass actual R exported constructor admission/native readback, including the clear-only declaration; 14,225 pass Python signature/native serialization checks and one is classified native clear-only. Original 10,360 and checkpoint 12,669 identities remain accounted, including the original 1,137 exception dispositions. Constructor count remains 980: no inventory expansion. These are sampled constructor checks, often empty arrays/objects, not exhaustive branch, browser or native-effect qualification. Full installed suites and final README/browser/performance correspondence are pending.

Focused source evidence includes 37 Python native-shape/nested-component cases; R native-shape, custom-scene, transition and native-precedence files pass 103, 62, 20 and 59 expectations respectively. The preserved affected-run diagnostics (314 tests / 4,500 passing expectations / 13 failure/error records) predate these final root corrections and are not the final status. Remaining README tests still refer to the predecessor page until the finalized documentation is generated and installed examples replayed.


## Installed rendering and provenance follow-up

The clean installed Python suite at `0c8a134` produced 891 passes, two failures and one optional-pandas skip in 463.11 seconds. The failures are predecessor README correspondence and a real provenance generator defect: its manifest hashed a CRLF working copy while canonical Git/wheel bytes were LF. The wheel itself preserved the committed runtime. Synchronization now binds immutable Git package blobs, preserves committed legal text bytes, rejects independent content changes, and verifies all fourteen exact package hashes against canonical inputs. This is not a renderer implementation change.

Seven new bilingual README visual programs execute through installed public packages and save/reopen. R retains mandatory source captions and its directory/index export contract. The first Python redirected-console encoding failures, R context/export-harness failures and corrected receipts remain external; no original receipt was reconstructed. All fourteen installed exports completed actual Chrome tablet/phone/desktop resizing with observed native finished events and stable chart instances. R child frames and outer pages showed no horizontal overflow in these bounded cases.

Visual review found an actual Forest inset overlap: Python's obsolete margin condition did not reserve its generated table width; both languages also failed to restore reserved space after a narrow-to-wide native media cycle. Existing family configuration now reserves space and supplies a native default media branch. Generated defaults refresh with theme changes; explicit native grid/media intent retains priority. The existing Update route resolves these generated presentation branches for retained/frame/live use without sending supplied tables or rebuilding native engines. No renderer, second layout authority or analytical computation was introduced. Focused Python family/update/component checks pass 22 cases; R supplied-family checks verify every retained estimate/lower/upper value. Actual installed post-fix Forest images, final full suites, remaining lifecycle/browser/security/performance qualification and finalized README correspondence are still pending. Earlier captures are preserved as failing visual evidence.


### Current grouped-axis and Forest style parity correction

The public grouped R constructor previously rejected a nonzero first native Y axis even though the replacement signature and Python implementation support explicit native indexes. The existing grouped specification now retains that index, builds the required native axis slots, and keeps the supplied series in input order. This also closes the optional empty areaStyle merge error in additional grouped Area measures. No observations are synthesized. Focused cases exercise all four Cartesian families, reverse/sparse axes, binary64 including negative zero, targeted style changes, and editable save/reopen.

Forest retained R grid patches previously left generated responsive branches stale, so those branches could override explicit caller grid fields. The same retained native intent now resolves those generated branches; caller-owned media still wins. Live style patches carry the resulting media only when it changes and do not resend series/datasets. The focused live test is a wire-contract check, not native browser acceptance.

The grouped typed-layer regression now binds to the replacement public constructor rather than a captured legacy constructor that cannot accept typed layers. The superseded contiguous-only axis refusal is replaced by explicit sparse-axis and exact supplied-data checks. Other assertions remain. The approved discovery correction also exposes actual exported operations/signatures and replaces obsolete workflow prose; it adds no public aliases.

Evidence: qualification-api-candidate4/R-FAMILY-ROLES-FINAL.log (90 passing expectations), R-GROUP-REBIND.log (25), prior affected scientific-group (14) and sizing (13). New installed/native browser checks and final full suites remain pending. README/gallery work remains a separate unfinished working draft and is not included in this checkpoint.


### Installed R group-display serialization portability

The Q4 and Q5 serialized `.vi_present_groups` records are byte-identical except for the five-byte native encoding declaration (`UTF-8` versus `ASCII`). Q5 installation inherited invalid Windows `C.UTF-8` locale settings and serialized under ASCII; the function contained an unmarked mojibake separator literal. Fetching it in the UTF-8 consumer produced `embedded nul in string`. The identical no-bytecompile installation reproduced, excluding byte compilation as the fix. External diagnostic copies changing only the encoding header load successfully; installed databases were never patched.

A minimal source reproduction serializes the original and corrected function under `LC_ALL=C`, then reads both in a fresh UTF-8 R process. Original fails identically; the explicit `\u2014` separator succeeds. The source now uses that canonical Unicode escape, preserving intended group-title behavior and avoiding native-encoding ambiguity. Three focused encoding and25 grouped expectations pass. Full fresh installed cross-locale validation remains required before closure. Evidence is in `closure-blockers/` outside the repository; all failing installations remain preserved.


### Forest native default-media graphic restoration

The pinned ECharts option manager preprocesses the base option, timeline options and queried media options, but omits the queryless media default. Our generated default used graphic-element shorthand, so that branch did not produce the intended native graphic component. Native options retained element-looking data while the actual display list lacked the supplied-rows table, including on the initial wide render in the latest predecessor. Genuine finished events alone therefore did not qualify the view.

The R/Python generated Forest default now supplies canonical `graphic: {elements: ...}`. Native queried branches and caller-owned media remain authoritative, without renderer changes, chart recreation or synthetic paint. A controlled Chrome diagnostic using that one shape correction restores the visible table and survives actual390->1100 resizing; installed public-API verification follows separately. The focused assertions now protect the canonical component envelope rather than the superseded shorthand.

The R serialization source fix was built from immutable `dbef9cc339319778f078b6e7f0f5f7b71b09ecc5` under the original ASCII locale with normal byte compilation, then loaded in a fresh UTF-8 process. `.vi_present_groups` and the exact Heatmap fixture execute;13 installed relevant regression tests pass141 expectations, zero failures/errors/skips. This closes the original R loading reproduction without editing databases, suppressing errors, aliases, or disabled byte compilation. Evidence: `closure-blockers/R-INSTALLED-ENCODING-REGRESSION.{log,json,rds}`.


### Caller-owned native media collection continuity

The focused Forest override witness found that root media/options arrays were being treated like native model-component arrays: positional merging retained generated query fields, and replaceMerge could incorrectly name these option-manager collections. The existing native overlay now replaces these collections as arrays rather than merging component slots. R uses the existing vi_replace intent encoding so the same caller collection survives recipe recompilation; Python preserves it directly through its existing native overlay. Native replaceMerge excludes media/options, which are not GlobalModel components. No constructors, mappings, data model or renderer were added.

New tests require exact caller media units, unchanged scientific series/tables, editable reopen and explicit rejection of invalid native replaceMerge targets. Focused Python family tests19 pass; R family94, component21 and component-lifecycle29 expectations pass. The earlier archive comparison also identified two redundant generated grid fields inherited unchanged from the root; browser acceptance records these separately rather than claiming byte-identical derivative caches.


### Forest responsive visibility completion

The next actual-browser transition showed that native empty element arrays did not retire already-created graphics; inspecting only the option shape or finished event missed the clipped inspector still occupying narrow space. The generated supplied-row group now has a stable native id and explicit default ignore=false. Queried branches hide that same group with native ignore=true; the canonical default restores it on return to desktop. This is ordinary native graphic visibility, with no chart recreation or synthetic rendering event. A Chrome native diagnostic verifies both actual390px absence and1100px restored/readable table. Focused Python19 tests and R100 family expectations pass; final installed public-API cases remain separately required.


### Finite native graphic Pick projection closure

The public caller-media exercise demonstrated that GraphicComponentGroupStyle and related constructors omitted `ignore`/`silent` and native transform/event fields explicitly selected by `GraphicComponentBaseElementOption extends Partial<Pick<Element,...>>` in the pinned declaration. The existing reader now resolves finite literal/constant key aliases and queries the pinned class property types only for those selected fields. It does not promote whole engine classes or unrelated methods to configuration APIs.

Exactly258 declared properties were recovered across12 existing nodes. Constructor count remains980; the current existing audit now accounts for14,484 mappings, including every prior14,226 mapping. Source/signature/Python constructor-serialization checks pass14,483 with one native clear-only declaration; original1,137 dispositions remain unchanged. This is not exhaustive browser execution. Focused shared/family/component tests26 pass, security/native-shape tests20 pass and R encoding/graphic-formal tests12 expectations pass. Raw script strings and unauthorized JS remain refused. R help for the12 affected constructors is generated by the existing API generator. Final installed audit and full suites remain the acceptance boundary.

The completed R encoding proof also forces all1,958 namespace bindings from the normal-bytecompiled ASCII build in a fresh UTF-8 consumer: zero failed bindings. This complements the141 installed grouped/display regression expectations and exact supplied Heatmap execution.


### Final implementation closure: installed regressions and native presentation

The clean 2261fed Python install completes its full suite: 900 passed, one optional-dependency skip. The first complete R run records 757 tests / 8596 expectations, 8577 passing expectations, five assertion failures, five errors, one warning and thirteen external-package skips. These are preserved, not presented as final results. Current-contract corrections replace stale typed calls into captured legacy constructors, an obsolete reversed-group-axis refusal and a historical removed-API cross-language gallery. The cross-language subprocess explicitly uses UTF-8 when printing Polars tables. The internal mixed-dimensional engine fixture now namespaces its unexported calls without exporting aliases or removing its binary64/scientific checks.

Actual visual review found a generated R Editorial heading inheriting a 20px line height for a 28px font, followed by native design repaint overriding its resolved metrics. Generated defaults now follow the theme font and the existing native repaint preserves authored wrapping/line height. The Forest reference separator is source-escaped Unicode. No renderer architecture, chart engine or scientific calculation changed.

Native ECharts ignores empty media/timeline-option collections on lightweight setOption. Public live Update now refuses those clears before transport with UPDATE_OPTION_COLLECTION and requests an explicit replacement. Static clear/save/reopen remains supported. This is a truthful bounded limitation, not silent full-data substitution or a successful paint claim. Other partial native collection semantics remain ECharts-owned.

The final full installed rerun, representative native/browser checks, source-byte bindings and benchmark receipts are recorded separately; final qualification is not inferred from generated declarations or the initial run above.

### Visible mobile inspector acceptance correction

The previous native repair restored the desktop inspector but deliberately collapsed it on mobile. That did not satisfy the founder's visibility requirement. The existing R/Python graphic helpers now produce a compact native table below the narrow plot, reserve its vertical space and explicitly restore all desktop anchors. No renderer, state authority, new API, generated declaration, supplied value or chart instance is replaced. Caller-authored media remains highest priority.

Immutable installed source08664496 has901 passing Python tests/one optional skip and758 R tests/8629 passing expectations/thirteen external-package skips/zero failures, errors or warnings. Twelve Chrome default/GridStyle/caller-media/reopen cases retain visible mobile rows; four actual R theme/reopen cases pass. Actual installed live GridStyle and contrasting-theme edits, captures and fresh-process reopened snapshots retain exact data and the same chart engine across the six phone/desktop observations. The earlier collapse receipts remain preserved under their own sources and are not relabeled as visibility acceptance.
