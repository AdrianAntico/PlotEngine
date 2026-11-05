# PlotEngine performance and visual qualification

Development branch: `codex/public-api-replacement`. No main branch, merge, release,
licensing or predecessor history was changed. Independent certification is separate.

## Frozen runtime

Runtime commit: `113875e5ce66d3372307cf8e091f5dbd74c8f8fa`

Tree: `1c5a25d283f6a1c325770b8f73c0284d3c4e9f17`

Parent: `949ce44a3748b584d9c3a7862cce6ca55ea7cd2a`.
The later atlas/documentation commit preserves these runtime trees.

| Installed boundary | Result |
| --- | --- |
| Python 3.12, isolated offline environment and full frozen-source suite | 905 passed; one optional-dependency skip |
| R 4.5.2, fresh own-package build/install and full frozen-source suite | 775 tests; 8,761 passing expectations; 13 external-producer skips; zero failures, errors or warnings |
| Installed R namespace retrieval | All 1,961 bindings retrieved, no lazy-load error |
| Source/install correspondence | 53 Python package files match the tested wheel and install; 93 R source files match the immutable build source, and 1,936 installed function bodies/formals match their direct source definitions; text EOL normalization is declared |
| Ten bilingual workflow sources | Nine executions per language; Python interactive workflow 08 syntax checked, R 08 application definition evaluated; actual live UI checked separately |

The final Python wheel is built from the frozen runtime above. Both final complete suites execute frozen source
`62e6bc81085473b86aff52ca0ea2b58727484375`, including the final visual documentation
and exact source/image assertions. Its report-only successor preserves those runtime,
example and test trees. The R runtime tree remains identical to `f739b482`.
R dependency libraries were reused on Windows. This is not a fresh closed dependency
or cross-platform qualification. Optional producer skips are not product failures.

## Full replacement performance

The matched public Shiny workload constructs and sends **200 complete replacement
charts**, each with three newly supplied rows, changing its literal title and values.
The UI uses a 300px chart; both mounts resolve to 1070 ? 300 at a 1100 ? 820 viewport.
The test waits for genuine native completion of the final replacement, keeps the
same native chart instance, and verifies exact final supplied values
`1200`, `1200.5`, `1200.3333333333333`.

| Boundary | Pinned baseline | Improved source |
| --- | ---: | ---: |
| Final native completion, seconds | 106.8800 | 8.5508 |
| R workload elapsed, seconds | 106.3158 | 7.9730 |
| Replacement construction, seconds | 99.91 | 1.74 |
| Update dispatch / serialization / transport queue, seconds | 6.39 | 6.21 |

This matched run is **12.50? faster**, with single-digit final native completion.
Its improved R source is `f739b48246d4f5d77636d7e1bcff100ac21ff3a2`, identical
to the final runtime R tree. An earlier confirmation
measured 8.6876s; both raw runs are preserved. It is one
controlled workstation pair, not a general performance guarantee. Browser/native
updates may coalesce: this is not 200 separately acknowledged paint events. The
native-minus-R interval includes queue/network/completion; it is not isolated GPU
paint time. The aspirational five-second target remains unmet.

Twenty warmed constructions recorded 249,404,088 gross R heap allocation bytes in
the baseline versus 13,931,472 after optimization. Rprofmem does not measure browser
or native-engine allocations or RSS. Rprof samples locate the repeated compilation
work; Windows sampling resolution does not justify exact per-function CPU claims.

[Machine-readable matched benchmark](validation/performance-visual-10/BENCHMARK.json), [sampled profile](validation/performance-visual-10/PROFILE.json), [R dispositions](validation/performance-visual-10/R-TESTS.csv), [Python dispositions](validation/performance-visual-10/PYTHON-TESTS.csv) and [first attempts](validation/performance-visual-10/FIRST-ATTEMPTS.md). Reproduce the public workload with [the R driver](tools/benchmark_plotengine_replacements.R) and [the native observer](tools/benchmark_plotengine_browser.js), substituting `URL` with its loopback URL.

### What changed and why

- Repeated resolution of identical immutable presentation dominated construction.
  The existing bounded cache now reuses an eligible resolved recipe after checking
  typed metadata and presentation identity. Every replacement still prepares and
  transports its new supplied data. Changed categories, types, callbacks, groups,
  layers or inline data-derived style take the normal path. Cold/warm outputs,
  caller isolation, archive restoration and changed-data behavior are tested.
- The old XOR fingerprint could cancel repeated field changes. The existing
  digest dependency now provides a serialized SHA-256 key; it is a runtime import.
- A fast literal-title patch avoids rebuilding unrelated typed configuration.
  Native query arrays retain their array semantics. Callback admission is unchanged.
- Native GL host width is no longer confused with an old engine stroke-width
  argument. Generated GL display boxes/camera distance preserve supplied coordinates
  while fitting the scene. Explicit caller cameras and geometry remain authoritative.
- Forest generated title media now restores desktop typography and inspector
  ownership after phone resizing. Generated inspector ink follows the theme.
  Theme-only row updates compare scientific projections while allowing only declared
  native itemStyle/lineStyle objects; unknown/scientific objects remain protected.
- Numeric axis-name placement and generated unknown-unit line breaks reserve room
  without dropping unit meaning. Navigator room uses authored native intent rather
  than accidentally treating old generated spacing as a caller override. Explicit
  native grid/media constraints retain priority.

The old tests requiring the previous 180 camera default and digest only in Suggests
were updated to protect the new framing/runtime contract. Scientific arrays,
explicit camera overrides and callback security remain tested. No renderer, new
scientific estimator, registry, state machine or dependency framework was introduced.

## Actual native visual and lifecycle evidence

The [33-family gallery](GALLERY.md) shows both minimal and typed-customized outputs
in both languages. The [32-theme gallery](THEMES.md) uses identical illustrative
observations and explicit child viewports; R retains required provenance/unit
context. All image sources execute through installed public PlotEngine, save/reopen,
export and then render in actual Chrome. The [manifest](inst/examples/plotengine/atlas/BUILD-MANIFEST.json)
binds each source, exported artifact and image hash. The [build guide](docs/BUILD-VISUAL-ATLAS.md)
contains the reproducible pipeline. Screenshots are actual native HTML/WebGL output,
not ImageGen concepts or reused predecessor images.

Forest checks include Nocturne/Editorial, generated and caller grid/native media,
long headings, 1100?390?1100 resizing, live presentation updates and saved/reopened
artifacts. Inspector rows, exact negative zero/adjacent binary64 values, same chart
instances and caller-owned settings are checked separately from native events.
The supplied-state World examples physically select the supplied B identity,
advance/reverse, switch scenarios, rewind, play/pause and resize while retaining
linked selection and exact encoded values. A GIF illustrates actual observed frames;
its dwell time is editorial, not a speed benchmark.

[Complete machine-readable qualification](validation/performance-visual-10/QUALIFICATION.json). All 202 source/image hashes also match the frozen Git archive. Local GitHub-style previews load every image; signed-in GitHub DOM rendering was not tested.

## Deliberate limits

- Five-second full-replacement timing is aspirational; the measured order-of-magnitude
  target is met. No full replacement was silently changed into a style-only update.
- The existing 14,484-mapping audit is preserved. Source/signature/serialization
  evidence is not exhaustive runtime verification of every GL material, camera,
  union branch or native property. Representative GL scenes render in Chrome;
  native GL PNG export is not independently certified by browser screenshots.
- Explicit rich/multiple-title/custom layouts and extremely short/dense panels
  remain caller-owned. This is not universal collision avoidance or an accessibility,
  font/platform or compositor certification.
- Empty live media/options are not silently treated as retirement instructions;
  use the documented explicit full-replacement boundary when required.
- Safe data-only export and interactive callbacks have distinct security contracts.
  Archive restoration does not grant trust to executable code.
- World states and fixture parameters are supplied traversal, not automatically
  calendar time, forecasts, optimization or statistically qualified uncertainty.
  Capture means last acknowledged native-painted scientific state, not atomic camera,
  zoom, active-tab or focus capture.

No unexplained supported-behavior failures remain in the executed installed suites.
These bounded results do not assign an independent Product-Ready score.
