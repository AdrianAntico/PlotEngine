# Methodology

Frozen commit `6b409c9eabcbc7275b4ad13de6090e5ca5077815`, tree `db4cd5ea302b8843ac9baf56590c8becf6d864c8`. `git fetch origin main` showed `origin/main` at that commit. The local `main` ref in the snapshot was stale (`1d925a3e`) before the fetch and was not used.

The worktree was not used for installs. Python 3.12.3 ran from `/tmp/pe-venv` with an editable install of `python/` plus pytest, polars 1.44.2, pandas, and pyarrow. R 4.3.3 used apt packages `r-base`, `r-cran-testthat` 3.2.1, `r-cran-htmlwidgets`, `data.table`, `jsonlite`, `digest`, `htmltools`, `knitr`, and `shiny`. PlotEngine 0.3.0 was installed with `R CMD INSTALL --library=/tmp/r-lib`. Debian’s htmlwidgets package omits `LICENSE`; the upstream htmlwidgets license file was copied into the installed library so `Export` could attach the notice it requires. That file is not a product change.

Browser: Google Chrome 156.0.8078.47, headless, Linux, via puppeteer-core and the system Chrome. Viewport 1280 by 900 for the gallery, full page. No other browser or OS was used.

Gallery: each installed atlas program under `inst/examples/plotengine/atlas` (33 families and 32 themes, Python and R) and the Python domain examples were executed. Python used `to_html()`. R used `Export()`. Pages were opened from `file://` and screenshots were taken after `data-vi-render=ready` or a canvas. One page, the iframe probe, timed out in the parent document because the canvas lives in the frame; a later interaction check found the frame ready and handle-free.

Resize and Display checks drove real pointer events on pages generated from the public API: explicit 640 by 280 lines, a two-panel Display, a nested Display, tabs, `to_html(host=True)`, and `iframe()`. Identity of the ECharts instance was the JavaScript object identity of `getChart()` before and after the drag.

Scientific and API probes called the public constructors and compared `PlotOption` / `chart.option` with the input, then screenshotted the cases that can only be judged as pixels (endpoint labels, heatmaps, calendars, forests).

Agent tasks were deterministic public-API scripts, not a language model. There is no MCP server and no skill directory in the repository. Historical agent-effectiveness essays were read and not treated as evidence for this commit.

Test suites were the checked-in pytest tree (`python -m pytest -q --tb=line`) and `testthat::test_dir("tests/testthat", package="PlotEngine", load_package="installed")`. The R summary reporter prints at most 10 failure reports (`testthat.summary.max_reports`, default 10) and then says how many were omitted. The run itself reached `DONE`.

Working HTML bundles stayed in `/tmp`. They inline ECharts and are about 1.4MB each. They are not in this folder.
