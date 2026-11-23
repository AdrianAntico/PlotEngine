# Suite triage, 2026-11-23

Recorded before the fixes. The start suites on `b80e3799` are the counts below. Neither failure is new in the chartex commits.

## Python

`python/tests/test_params_contract.py::test_complete_explicit_params_and_callback_signatures`

The start suite was 1 failed, 1101 passed, 1 skipped. This is the failure.

`pe.__all__` names that end in `Params` are compared with the schema constructors plus an explicit host set: `DisplayParams`, `DisplayBreakpointParams`, `DisplayAspectParams`, `ComponentsParams`, `NamedComponentsParams`, `GuideParams`, `PptxFrameParams`, `SlideExportParams`, `SlideTargetParams`.

The discovered set has three extra names: `PDFParams`, `DocumentExportParams`, `DocumentParams`. They are the public host parameters for `SavePDF` and `AddToDocument`, exported from `python/src/plotengine/__init__.py`. The signature loop still walks every schema constructor. The expected host set was not updated when those three parameters were added. The fix is to record them in that set. The test is not weakened and not skipped.

## R

`tests/testthat/test-host-mount.R`

The start suite was 2 failed, 0 warnings, 16 skipped, 21747 passed. Both failures are `Assets()` stopping with `VI_ASSETS: installed runtime file missing: vi-layout.js`, at the copy test and at the host-page test.

`Assets` joins `find.package("PlotEngine")` to `htmlwidgets/lib/vi-live/vi-layout.js`. `testthat::test_local` loads the source tree, and `find.package` then returns the repository root. The file is at `inst/htmlwidgets/lib/vi-live/vi-layout.js`. `system.file` finds it. The joined path does not. `vi-layout.js` is the first name in the map, so the error names it. The same lookup misses the later runtime files for the same reason.

`vi-layout.js` is PlotEngine's layout host adapter. The same file is in `python/src/plotengine/assets/vi-layout.js`, and the installed library copy also has it. It is not an absent AutoPlots or VisualizationIntelligence file. The fix is to resolve each asset with `system.file`, which answers both an installed package and this source tree. The script stays. A second copy is not added.

## Not in this triage

Chartex fallback pictures are a separate change. Pull request 2 and `cursor/final-acceptance-6b409c9-4a37` are not touched.
