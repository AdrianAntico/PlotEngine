# Independent evaluation visual closure — candidate handoff

Implementation commit: `91f5bb2962974de9aaa887a2892e8335ad9448d2`

Implementation tree: `f9678d470833b8be83aaf72991fea2f8f7752177`

Parent / evaluated baseline: `70d2ee9834e6cf904d895c8ee2c911d809cbcfce`

Branch: `dots/independent-visual-closure`. Codex is the sole main integration coordinator. This delivery does not update main. Evidence is stored only in this task-owned validation directory.

Final boundary correction: the delivery also adds a finite-double guard to both `theme_readings` implementations. Four-digit rounding of `Number.MAX_VALUE` otherwise becomes numeric Infinity. The guard renders an approximate scientific string instead. Freshly installed R/Python focused tests passed again; the browser callback `repro/boundary.js` asserts both signs of the largest finite double, the smallest subnormal, negative zero and one third. Earlier comparison screenshots remain bound to the implementation commit above; the added guard does not alter their values or pixels. The final candidate includes this finite-boundary correction and the evidence together.

## Implemented

- Generated unitless Heatmap cell labels use four significant digits, short scientific notation at magnitudes below 0.001 or at least 1,000,000, and an approximation sign when the displayed number differs from the supplied double. Zero, negative zero, subnormal values and missingness remain distinguishable. This is display precision, not an assertion about measurement uncertainty. Full native numbers and hover values remain unchanged. R unit-aware readings retain their existing unit contract.
- Both retained R charts and native R theme painting use the same compact reading. Python uses the existing theme application interface. Caller native formatters, visibility and persisted customization win. Dense-cell visibility/overlap policies remain unchanged.
- Narrow R Vectors and Ternary plots gain header clearance at the existing 700/420 breakpoints. Vectors use a 280px square at the smallest breakpoint to retain left tick text; Ternary keeps its existing 300px width. Domains, supplied endpoints, barycentric coordinates and aspect ratios are unchanged. Explicit native media remains authoritative. Python's current manifest examples already have sufficient header clearance and were not modified.

Changed product files: `R/design_native.R`, `R/design_registry.R`, `R/theme_readings.R`, `python/src/visualization_intelligence/theme_application.py`, `python/src/visualization_intelligence/theme_readings.py`. Two focused test files accompany them. No constructors, runtime, Group/Display architecture, README or product gallery files changed.

## Witness provenance and browser acceptance

Grok Bot's report `VI_FINAL_EVAL_REPORT.md` (Library `libfile_c22a65d8d90c8191b9906bfa841a99c8`) identifies NI-02 and the 390px scientific examples. Its referenced `repro/`, `NEW_ISSUES.md` and screenshot bundle were not found in the connected Library or repository evidence. The precision witness is therefore explicitly reconstructed, not claimed as exact replay. Vectors, Ternary, Points3D and protected examples replay the evaluated source's MANIFEST constructors and data.

Both hosts were freshly installed from the candidate source into isolated libraries. Actual Chromium output was captured at 1200 and 390px. The 24 protected/scientific views had no page errors or document horizontal overflow. Four native Parallel legend/restore sequences retained series values. Heatmap hover was exercised with actual mouse movement in both hosts at both widths and exposed `0.3333333333333333`, while the cell showed approximately 0.3333. Exact before/after native heat values were compared. Editorial theme customization, save/open/export and explicit native label overrides were rendered in both hosts. Theme changes rebuild/reopen charts in these fixtures; no same-instance preservation claim is made.

Pixel inspection covered the before/after mobile Heatmaps and R scientific panels, both mobile Points3D outputs, explicit R Nocturne, Python Parallel, R Treemap and grouped Lines, and the AutoPlots comparison. Remaining desktop/protected captures are browser-smoke coverage, not a claim of exhaustive visual inspection. No 32-theme cross product or broad campaign was repeated.

Focused Python tests: 15 passed; protected Parallel/Group tests: 11 passed. R focused theme/readings checks: 67 expectations passed; protected Parallel/hierarchy checks: 212 passed. The initial Python run encountered an inaccessible pre-existing temporary test directory; rerunning with a new task-local temporary directory passed. Initial R test assertions incorrectly inspected retained charts through `$option`; corrected tests use `vi_plot_option`. These were test-harness corrections, not suppressed product failures. Export safely refused existing output directories; final captures used fresh directories.

## Actual AutoPlots comparison

Maintained source checkout: `AdrianAntico/AutoPlots` commit `fd94ec27898eaadb01b1351044cb1fab1591bae3`, `R/PlotFunctions_NEW.R`, `HeatMap` starting at line 20076; the constructor calls `apply_theme_defaults`, `.ap_prep_grid_family_data`, `e_heatmap_full` and native visual-map/toolbox wrappers. Installed `AutoPlots::HeatMap` was rendered with the identical nine supplied observations, `PreAgg=FALSE`, categorical x/y, default dark theme and 720px height. Its native payload turns numeric values into formatted strings (for example `3.333333e-01`); VI retains numeric doubles. Thus the inputs match, while native numerical representation does not. The accompanying JSON records both.

In this actual mobile comparison, AutoPlots' long scientific labels and side controls crowd cells. VI's compact approximate labels improve cell reading while retaining full hover precision. This is a bounded Heatmap finding, not a universal superiority claim or a claim about every AutoPlots theme. No direct AutoPlots Ternary/Vector equivalence was invented.

Source: https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/PlotFunctions_NEW.R#L20076

## Codex functional/default handoff and remaining limits

1. **R public spatial default decision:** the manifest's R Points3D example calls low-level `vi_points_3d`. `R/spatial_3d.R:84` deliberately resolves omitted design to Studio. Explicit Nocturne paints correctly, including after retained theme application. Python public `Points3D` defaults to Nocturne. Preserve low-level/archive compatibility; if public parity is desired, Codex should provide/define the public wrapper's omitted-design contract, then Grok can regenerate that example. This candidate does not change constructor semantics.
2. **Provenance and control behavior:** repeated unspecified-source/currentness text remains intact. Current grouped Lines reproduces a dense full toolbox wrapping onto two rows; the minimal scientific examples expose only save-image. A compact control policy or conditional provenance disclosure is a behavioral choice for Codex, with all native actions and metadata still discoverable. Do not silently remove controls or scientific caveats. The original evaluator's precise 12-icon fixture remains unavailable.
3. **Caption fitting:** the current R Treemap mobile witness still brings the root heading close to the final provenance line. Preserve this screenshot for the runtime caption-fitting owner; theme changes here do not move hierarchy coordinates or alter the fitter.
4. **3D viewport:** Python Points3D has partially clipped edge points at the initial narrow camera. This existing camera/viewport issue remains for Codex; no scientific coordinates or camera protocol were changed.
5. Four significant digits can intentionally make nearby cell labels equal; approximation markers and full hover communicate this. Explicit caller precision remains available. Very dense grids retain native hiding/overlap behavior; this is not a promise to display every cell label at every width. Unit-specific R formatting is preserved rather than replaced with unitless notation.

## Reproduction

Install this branch into clean R/Python libraries. Run `repro/fixtures.R <installed-R-library> <new-output-directory>` and `repro/fixtures.py <new-output-directory>` with Python importing the installed package. The fixture contains the evaluated MANIFEST data and selected constructors, plus the labeled reconstructed precision witness. Run `repro/lifecycle.R` and `.py` similarly for archive/export checks. `repro/autoplots.R` requires the installed maintained AutoPlots package and writes its comparison under `.qualification/closure/browser/autoplots`.

For the supplied browser callbacks, serve the repository on port 8876, place each fresh host export under `.qualification/closure/browser/verified/{r,python}`, and run `repro/verify.js` through an installed Playwright browser session. Heatmap and lifecycle callbacks specify their respective `final` and `lifecycle` export directories. Callbacks capture actual screenshots; they contain no chart-specific option overrides. `acceptance.json` records native values, hover readings, browser checks and scope. `REVIEW.md` and `review.html` show original screenshot pixels.

Before integration, Codex should reconcile the branch against latest main, preserve concurrent changes and run the focused tests against the combined installed source. No integration approval or main mutation was performed by this builder.
