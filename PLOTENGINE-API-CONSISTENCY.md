# Native-name API qualification

The configuration workflow is now **copy parameter name ? call the same name ? inspect its signature**, recursively. `grid3D(viewControl=viewControl(...))`, `lineStyle(...)`, `itemStyle(...)`, `light(main=main(...))` and `postEffect(...)` are actual exported R/Python constructors. Retired Style-name callables are not exported.

## Exact source and verification

- Frozen implementation: `b00e512fd15ac91d8bb4aef8a99cbc429d132b32`, tree `a1c8618f03fd85b15ddfdfd411995c1cf9ac60d4`.
- Final R test-only source: `a803a7183995483457dadc9b1da0857b232bee4b`, tree `bc023acf17b7276016beceaec84c62dff0893a9b`. Production and Python trees are identical to the implementation source.
- Python: **910 passed, 1 optional pandas skip**, complete clean-installed suite.
- R: **9,718 passed expectations, 13 external-package skips**, across **778 tests**; zero failures, errors or warnings. Clean own-package Windows R 4.5.2 install; existing dependencies reused.
- All **53 Python package files** bind Git ? wheel ? installation, with Python-text CRLF/LF normalization only and exact wheel/install bytes. All **1,191 R function bodies/formals** match source.

[Machine-readable qualification](validation/public-api-consistency-10/QUALIFICATION.json) ? [Build bindings](validation/public-api-consistency-10/RUNTIME-BINDINGS.json) ? [R dispositions](validation/public-api-consistency-10/R-TESTS.csv) ? [Python dispositions](validation/public-api-consistency-10/PYTHON-TESTS.csv).

## Complete naming audit

The original checkpoint has **3822 mismatched or ambiguous typed formals** in its actual generated Python signatures, including **861 ambiguous formals**. The final generation check reports zero. [Exact baseline records and counting method](validation/public-api-consistency-10/NAMING-BASELINE.json). Shared unions change the denominator rather than carrying thousands of aliases forward.

| Check | Result |
| --- | --- |
| Predecessor constructors accounted for | 980 |
| Shared native-field constructors | 235 |
| Typed nested parameter/callable pairs | 1,211 |
| Typed operation parameter/callable pairs | 1,989 |
| Total typed public pairs | 3,200 |
| Original native typed-field declarations checked | 3,123 |
| Native properties with generated applicability/value documentation | 6,198 |
| Generation-invariant errors | 0 |

The reduced constructor count comes from shared native-field unions, not reduced chart coverage. Three former declarations describe engine callback inputs or a generic type descriptor rather than authorable options. Their exact dispositions remain in the schema audit. Shared unions preserve their native mappings; known series types and declared axis targets choose their existing native context before validation. For example, a 3D-only `grid3DIndex` on a 2D axis refuses before admission. Incompatible fields never become a silent fallback to data replacement.

[Parameter/constructor/native-path/applicability audit](inst/config/plotengine-naming-audit.json) ? [Generated context guide](docs/NATIVE-NAME-CONFIGURATION.md) ? [API reference](API.md).

Python `global_` maps exactly to native/R `global`; this is a genuine host-keyword exception. R retains canonical names, using backticks for reserved-word arguments and package qualification for collisions: `PlotEngine::matrix(...)` is native configuration, `base::matrix(...)` creates a data matrix. Target selectors are explicit scalar controls, not scientific observations. NativeChart series use canonical `type` because no enclosing family supplies it; family constructors do not require a redundant plot-type selector.

## Actual browser and scientific evidence

The existing atlas remains complete: **33 families, 32 themes, 202 native capture cases**, with installed R/Python construction, save/reopen and export. Captures check real native completion, chart identity and containment at 1140, 390, 768 and 1100px. Actual supplied-state Worlds cover 20 observed positions across R/Python, physical linked selection, forward/reverse/scenario/rewind/play/pause and resizing.

The final installed runtime reproduces all **132 captured R/Python family native option payloads exactly**. The JavaScript renderer assets are unchanged. Capture producer/source/HTML records and final package bindings are separate; the atlas does not pretend every image was recaptured after a validation-only correction.

Final installed live checks additionally exercise named-series updates, theme changes, native completion, exact signed-zero/one-ULP values, scientific axis-domain edits, 390px/desktop resizing, save/reopen and persistent engine identity within each mount. The 3D check preserves all **48 supplied coordinates** across live update and fresh reopen. Data, identities, callback admission, native overrides and array/NULL semantics remain protected by regression tests.

Local GFM-compatible previews load all 67 README, 132 gallery and 68 theme image references without horizontal overflow. Signed-in private GitHub DOM verification was unavailable and is not claimed. Source/image hashes are checked in the committed atlas manifest.

## Matched performance

The original **200 full replacements ? three rows** workload completes in **7.9445 seconds** to final native paint, versus the preserved **106.88-second** baseline: **13.45?** on this matched replay. The same native engine, 1070?300 canvas and exact final binary64 values are preserved. R elapsed time is recorded separately.

This is one workstation replay, not a general causal speed or memory claim. Native updates coalesce; it does not mean 200 separately acknowledged paints. The five-second aspiration remains unmet. [Exact benchmark record](validation/public-api-consistency-10/BENCHMARK.json).

## Corrections and remaining limits

Production changes enforce native-field naming in the existing generator/compiler, validate shared typed records and context-specific fields, qualify internal R base-function calls masked by native names, and preserve the existing live media-retirement refusal under its canonical name. No renderer, scientific engine, configuration registry, transport architecture or dependency framework was replaced.

Test-only migrations replace superseded names, make native series type explicit where the family constructor no longer implies it, preserve empty-array and early-refusal checks, qualify base R test helpers, and assert flat object names/values without imposing object-key order. Scientific arrays, values, identities and observation order retain strict checks. Raw initial attempts and harness/environment failures remain in the local evidence checkpoint; no overwritten screenshot receipt is reconstructed.

Remaining bounds: optional pandas and external scientific-package cases require those dependencies; R qualification is Windows 4.5.2; all GL union arms and open/opaque native host values are not individually browser-qualified. Captures are last observed native paint, not atomic camera/zoom/tab/focus snapshots. No independent Product-Ready certification or readiness score is assigned.
