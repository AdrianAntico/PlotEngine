# Acceptance ledger 4.0

This is the current source-backed acceptance record for product API, schema, discovery, documentation, and the open qualification items. It does not award a readiness score. A passing test, a catalog row, or another agent's report is not an exhaustive release qualification.

`inst/ACCEPTANCE_LEDGER_3_0.md` stays the historical record for the schema-evidence closure. Its statements describe that witness. This file is the current disposition.

Statuses:

- **Verified closed.** Reproduced on the install built from the tree that adds this file.
- **Verified open.** Reproduced on that same install, and still failing the contract below.
- **Environment-limited.** The check could not be completed here.
- **Intentionally unsupported.** The product refuses the call on purpose.
- **Historical, not rerun.** The cited result belongs to an older commit or to another worktree. It is not a current witness.
- **Received, not independently qualified.** Another owner reported the result. This ledger does not rerun that suite, and the commit is not on `origin/main`.

The array-member correction is commit `99a8b4eed0c976fdd6034883840997025ae145a0` (tree `12a7778695bd6b86f52f54fe77900b73c7c291cc`, parent `fe29cf1ce193c81b4f96694fb907e740abe05e82`, tree `12ae4c9b14f5a3282f590e497b2d05e6014ec83a`). While that commit was unpushed, `origin/main` advanced to `820821fedacaf438c13dc7293557a2c3525a519b`, Dots' merge of `fe29cf1` and `3115f3cd7f05f5388f4c15a99d6683d5502be0d7`. The publish merges that main into the correction. This lane did not edit the theme implementation. Package versions stay R 0.3.0 and Python 0.1.0. `shared-assets.json` `source_sha` stays `3cd89c247c3f77c32bafdc58a84e7ddf6c82b06a`.

Host for the checks below: Windows, R 4.5.2, Python 3.12. R was installed from this worktree into `C:/Users/Bizon/AppData/Local/Temp/vi-consistency-lib`, with dependencies from `vi-dist-lib`. Python was installed with `pip install --no-deps --target C:/Users/Bizon/AppData/Local/Temp/vi-consistency-py`. The basis tests imported that installed `basis.py`.

## Flat primitive array members

Original tested commit: `fe29cf1`. Before the correction, Python `config_diagnose` returned no reason for all of these:

- `toolbox.feature.magicType.type` = `[1]`
- `toolbox.feature.magicType.type` = `["line", 1]`
- `toolbox.feature.brush.type` = `[1]`
- `toolbox.feature.dataZoom.type` = `["zoom", 2]`
- `title.padding` = `[8, "12"]`
- `brush.yAxisName` = `["price", true]`

The same commit admitted valid arrays: magicType `["line", "bar"]`, `title.padding` `[8, 12, 8, 12]`, `brush.yAxisName` `["price", 1]`, `dataZoom.xAxisIndex` `[0, 1]`, an empty magicType array, and a nested `[["line"]]`. `grid.left` `[1, 2]` was already refused with `expected an option object` because that property does not accept an array. `series.symbolSize` accepts `any`. `series.data` containing infinity produced no schema reason and was not walked.

R `vi_config_diagnose` at the same commit already refused `list(1)` on magicType. It still admitted `list("line", 1)`, `c(1, 2)`, `list(8, "12")` and `c("8", "12")` on padding, and `list("price", TRUE)` on `brush.yAxisName`. An empty `list()` was refused. A nested `list(list("line"))` was admitted.

Root cause: the shared basis stores `string` and `array` as two accepted types. Python treated any array as valid once `accepts_array` was true, and flatten kept only the first element kind. R compared that first kind only. A heterogeneous R list was coerced by `unlist` inside the scalar-array predicate, so the sampled kind could be the string while a later member was a number. An R atomic vector longer than one was classified as that primitive with length greater than one, so the array-member check never ran. This is the same rule for every flat primitive array, not a magicType exception.

Correction, in `python/src/visualization_intelligence/basis.py` and `R/config_basis.R`: a flat array records every distinct member kind. A known parameter that does not accept `any` is refused with `value does not match the option schema` when any member kind is outside its accepted non-array types. Empty arrays stay valid. Nested arrays such as `[["line"]]` stay one row and are not treated as object members. `series.data` and `dataset.source` stay opaque leaves. Tuple grids stay one row. `.vi_cfg_is_scalar_array` is unchanged.

Current evidence, verified closed:

- Installed Python `tests/test_basis.py` and `tests/test_intent_benchmark.py`: 9 passed. The member test refuses a number inside magicType and brush arrays, refuses a string inside `title.padding`, refuses a boolean inside `brush.yAxisName`, and admits the valid arrays above, including an empty array, a nested array, `symbolSize` `[1, "native"]`, and series data containing infinity. `Lines.customize` refuses `["line", 1]`, leaves the chart unchanged, keeps an explicit `["line", "bar"]`, and keeps padding `[8, 12, 8, 12]`.
- Installed R `tests/testthat/test-config-basis.R` and `tests/testthat/test-intent-benchmark.R` completed without failure. The R member test covers the same admissions and refusals, including `c(1, 2)` and `c("8", "12")`. `vi_customize` refuses `list("line", 1)` and keeps `c("line", "bar")` and numeric padding.

`vi_config_validate` already walked list members. That strict walker was not replaced.

## Discovery and public API

The original 15 prompts and first cards are unchanged from ledger 3.0. Both installed intent benchmarks passed on this witness. First card, both languages:

| Prompt | First card |
|---|---|
| bar chart of revenue by month | `echarts.bar` |
| line and bar on two axes | `compose.mixed_axes` |
| forest plot of effect sizes with confidence intervals | `analytical.effect_intervals` |
| 3d surface | `echarts.surface` |
| sankey flow between stages | `echarts.sankey` |
| animate supplied frames over time | `compose.timeline` |
| linked charts that highlight together | `interaction.linked` |
| save chart as editable file and reopen | `workflow.editable_archive` |
| uncertainty band around forecast | `compose.interval_band` |
| heatmap of correlation matrix | `echarts.heatmap` |
| process diagram with nodes and arrows | `echarts.custom` |
| dark theme report | `config.theme` |
| transition matrix between states | `echarts.graph` |
| distribution histogram | `analytical.histogram` |
| box plot by group | `echarts.boxplot` |

`world board of supplied charts` still ranks `compose.timeline` first. Verified on this R install: exports include `Scene`, `vi_scene`, and `vi_world`, and do not include `World` or `Facet`. Python `Display` parameters are `charts`, `columns`, `titles`, `height`, `width`, `layout`, `widths`, `breakpoints`, `ids`, `gap`, `min_column`, `row_height`, `aspects`, `design`, `theme`, `registry`, `panels`. There is no `link` parameter. `Lines` accepts `group`, `display`, `legend`, `theme`, `design`, and `native` in both languages. No symmetry alias was added.

Current calls, verified closed for the card text and rechecked for the runtime messages:

- Mixed axes: R `Bars(data, x, y, layers=list(vi_layer(other, type="line", axis=1L)))`. Python `Bars(data, x, y, layers=[layer(other, type="line", axis=1)])`.
- Linked charts: R `Display(chart_a, chart_b, link="shared-group", link_mode="selection")`. The card says `link=TRUE` is refused. Python `Display(chart_a, chart_b)`.
- Transitions: `Transitions(states, transitions); TransitionGraph(states, transitions)`.
- Boxes: `Boxes(data, label, lower, q1, median, q3, upper, group=group)`.

Rechecked refusals and differences on this install:

| Contract | Result | Status |
|---|---|---|
| R `Bars(..., legend=FALSE)` | `legend position: has an unsupported value. Choose auto, top, bottom, left, right, none` | Intentionally unsupported |
| Python `Bars(..., legend=False)` | Accepted. Legend `show` is false. | Verified language difference |
| R `Display(..., link=TRUE)` | `` `link` must be a single non-empty string or NULL. `` | Intentionally unsupported |
| Python `Display` | No `link` argument | Verified |
| R `vi_theme("vi-dark")` | Lists these 32 names and does not include `vi-dark`: studio, nocturne, editorial, aurora, copper, ink, laboratory, fieldnotes, blueprint, observatory, clinical, journal, gazette, folio, atlas, letterpress, contrast-light, contrast-dark, signal, vellum, swiss, graphite, silence, porcelain, linen, arctic, slate, velvet, ember, circuit, bauhaus, orchid | Intentionally unsupported name |
| Python `Bars(..., design="vi-dark")` and `theme="vi-dark"` | `VI_DESIGN: unknown registered name 'vi-dark'` | Verified. The Python message does not list the 32 names. |
| `y_formatter="currency"` | Python writes `currency` on the axis formatter. R `vi_plot_option`, `resolution$option`, and `vi_widget()$x$option` also set `yAxis[[1]]$axisLabel$formatter` to the word `currency`. The specification native slot does not. | Verified open. The word is not a currency format. Owner Codex. |
| Omitted short-constructor theme | Lines background `#100C2A` in both languages | Verified closed for that background |
| Toolbox | Python top 74, item size 17, item gap 12, no provenance subtitle. R top 81 with subtitle `Source: unspecified; currentness: unknown`. Explicit native top 91 wins in both. | Verified closed |
| Catalog hash and `source_sha` | Unchanged. `capabilities.json` sha256 remains `156e01cf10c2e52bd7f68f75a6fc5635b8c294e80095f81e46e24bbba21dc4d7`. | Verified unchanged |

`vi_controls(theme="vi-dark")` overwriting the stored token was not rerun. Ledger 3.0 remains the witness: the call was accepted and the widget theme became nocturne. Historical, not rerun. Owner Codex for the runtime token, Dots for theme paint.

## Other owners, not qualified here

Codex integrated acceptance at `19a4be48cacc24a64887440ea1902e5f63d46119` is the receipt in ledger 3.0 (issue #1, comment `6588182949`). Full-suite counts from that handoff stay historical, not rerun. No all-suite-green claim follows.

Codex local branch `codex/vi-runtime-closure-4.0` was at `760c27e` during this witness, with uncommitted edits in `R/highlevel_configure.R`, `R/highlevel_customize.R`, and `tests/testthat/test-runtime-closure-4.R`. It was not on `origin/main`. Commits `d8594b6`, `8246693`, and `3d12dba` are on that branch only. Their tests expect R `legend=FALSE` to hide the legend, `y_formatter="currency"` to raise `VI_FORMATTER`, and Python `Display(..., link=True)` to raise `VI_LINK`. Those expectations are not the behavior of this witness. Received, not independently qualified.

Dots' `820821f` is now an ancestor of this publish. `tools/theme_integrity_v3/HANDOFF.md` and `tools/theme_integrity_v3/integration/INTEGRATION.md` report a mixed `zAxis3D` repair, Cartesian Date-axis nameGap 60, 1333 R expectations, 82 Python tests, lifecycle fixtures, and a bounded browser camera run. This lane reran only `tests/testthat/test-theme-integrity-v3.R` on the merged install. It passed. That file is current evidence for three cases: a 3D reading keeps a `zAxis3D` object or array and still carries the supplied min, max, and formatter; `Surface3D` then design apply, customize, design apply, save, and reopen keeps one axis, the supplied scale, the formatter, the label, and the series data; `Lines` on a Date column uses nameGap 60 for nocturne, studio, and editorial, keeps 60 after `theme="journal"`, and keeps an explicit native nameGap 79. Those three cases are verified closed on this install. The test title says calendar; the call is `Lines` on a date column, not the calendar heatmap. Calendar `nameGap` 60 is not a documented product default. The handoff's 1333 R expectations, 82 Python tests, fixtures, and browser run were not rerun here. The handoff still leaves four-row Surface3D camera clipping open. That limit stays received, not independently qualified.

Grok Bot issue #13, comment `6560960000`, run 2026-11-01 at `130d3d3`, stays historical, not rerun. Scores at `7b7f005` stay historical. The Guide tracker at `11825c355817a73592008312ff4d0f76dcd2d85e` was not rewritten.

ReportIntelligence at `24a009cec3eb57debeb70dee425b35084938e012`: ledger 3.0 is the latest witness. Forest, Surface3D, and Sankey still failed `assert_data_only` there because of `tooltip.formatter`. Not rerun. Owner Codex. Native rendering does not establish RI compatibility.

These 3.0 items were not rerun: scientific refusals, live-update throughput, candle theme customize, narrow-header overlap, one-call R Sankey, and the auto-legend assertion Codex left failing. Historical, not rerun. Owners remain Codex, and Dots for the narrow-header presentation.

## Documentation

Active guidance checked against this install: `README.md` and `tools/build_readme_m6.py`, `GALLERY.md`, `THEMES.md`, `python/README.md`, and `inst/CONFIGURATION_0_3_0.md`. `GALLERY-HISTORICAL.md` and ledger 3.0 are retained history. They were not rewritten.

The README generator and `README.md` now state the flat-array member rule and point here. Seven collapsible categories and the three API levels were not regenerated. Screenshots were not regenerated, because Codex `760c27e` and Dots `820821f` are still off `origin/main`.

`THEMES.md` matches this install for omitted nocturne (`#100C2A`), the 32-name registry, toolbox 74 and 81, and explicit native top 91. `GALLERY.md` does not teach `Facet` or `vi-dark`. `Scene` in the gallery is the exported constructor.

## Still open before an independent evaluation

- Codex runtime, scientific, performance, and safe-export work is not in this publish and was not rerun. `y_formatter="currency"` still stores the word.
- Dots' broader theme claim, beyond the three passed checks in `test-theme-integrity-v3.R`, was not rerun. Camera clipping of the four-row Surface3D witness remains their open limit.
- Forest, Surface3D, and Sankey tooltip formatters against ReportIntelligence were not rerun.
- The gallery and its screenshots were not regenerated. Codex's runtime branch is still outside this main.
- This ledger assigns no readiness score.
