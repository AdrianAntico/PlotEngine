# Test suites

Both suites were run once against the frozen commit. Neither is green. The failures that were opened are stale calls into removed helpers, not a constructor that rejects a normal chart.

## Python

Command: `/tmp/pe-venv/bin/python -m pytest -q --tb=line` in `python/`.

Result: **36 failed, 1023 passed**, 357 seconds, exit 1.

The failure names are `evidence/pytest-failures.txt`. The traceback lines group as follows.

| Cause | Tests |
| --- | --- |
| `NameError`: `TitleParams`, `GuideParams`, or `ComponentsParams` used without importing them | `test_basis.py` (4), `test_guides.py` (several), `test_layout_milestone3.py` (3), `test_representation.py` |
| `AttributeError`: `Chart` has no `GuideParams` | `test_annotation_identity.py` (2), most of `test_guides.py` |
| `TypeError`: `MediaParams` or `DataParams` cardinality | `test_plotengine_component_lifecycle.py`, `test_plotengine_family_api.py`, `test_plotengine_native_shapes.py`, `test_responsive_3d_margins.py` (3) |
| Assertion `title == []` after `TitleParams(text=None)` received a theme title object | `test_plotengine_component_lifecycle.py` |
| `DID NOT RAISE` | `test_config_consistency.py`, one layout test |
| A workflow source string is absent from `README.md` and `docs/PUBLIC-API-WORKFLOWS.md` | `test_readme_m6.py::test_readme_examples_run_and_match_the_page` |

`TitleParams` is exported. The tests that fail with `NameError` never import it. That is a test bug. The MediaParams cardinality errors and the title-clear assertion are contract drift between those tests and the current Params rules. They were not turned into product findings because the public `Update(LineStyleParams=...)`, `Update(TitleParams=...)`, and `CalendarParams(cellSize=...)` calls in this review behaved as recorded in the findings, and a normal chart still builds.

## R

Command: `testthat::test_dir("tests/testthat", package="PlotEngine", load_package="installed", stop_on_failure=FALSE, reporter="summary")` with PlotEngine 0.3.0 on `/tmp/r-lib`.

The run printed a progress line for every test file and ended `DONE`. The summary reporter’s `max_reports` is 10, so the log shows 10 failure reports and then “and 35 more”. That is **45 failure reports**. Exit code was 0 because `stop_on_failure` was false.

Progress glyphs on the context lines put about 20 of those marks in `config-consistency`, plus marks in `agent-effectiveness` (1), `annotation-identity` (1), `facets` (3), `highlevel-parameters-030` (1), `plotengine-axis-scale` (3), `plotengine-component-lifecycle` (2), `plotengine-native-precedence` (1), `plotengine-native-shapes` (2), `plotengine-responsive-3d` (1), and `vectorized-configuration` (1). Container sizing, calendar presentation, and the display tests in the progress listing stayed on dots.

Sampled messages:

- `test-annotation-identity.R`: `vi_evolution(...)` unused argument `GuideParams`. `vi_evolution` is not part of the public signature exercise in the README.
- `test-config-consistency.R`: `AxisParams.axis requires the axis types to configure`, and `.pe_public_values` did not throw the expected error. The same file then continued and recorded many further expectation failures.
- `test-agent-effectiveness.R` contributed one failure glyph. The historical effectiveness essay already says it is not a product-ready claim.

`test_local()` could not be used. Installed testthat 3.2.1 pulls `pkgload::load_all`, and the apt `pkgload` 1.3.4 calls `rlang::env_unlock()`, which this rlang rejects. The installed-package runner is the suite that matches a user install.

## How to read this

A red suite matters for the people who maintain the package. It is not, on the cases opened here, evidence that `Lines`, `Heatmap`, `Display`, or `Save` fail for an analyst. Closure acceptance for the suite is: re-run both runners and either update the stale tests or attach a user-facing reproduction for any failure that is kept.
