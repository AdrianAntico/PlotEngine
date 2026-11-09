> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Acceptance ledger 3.0

This ledger is the source-backed record for the schema, discovery, and qualification-evidence closure. It does not award a readiness score. A passing example, a catalog row, or an implemented constructor is not an exhaustive release qualification.

Statuses used below:

- **Current verified pass.** Reproduced on the installed package built from the tree that introduces this ledger.
- **Current verified failure.** Reproduced on that same install.
- **Environment-limited.** The check could not be completed in this environment.
- **Intentional unsupported boundary.** The product refuses the call on purpose.
- **Historical, not rerun.** The cited result belongs to an older commit. It is not a current witness.
- **Received, not independently qualified.** Another owner reported the result. This ledger does not rerun that suite.

The commit that adds this file is the current witness source. Its parent is `19a4be48cacc24a64887440ea1902e5f63d46119` (tree `7792eb0b4a3c43f441ae14d441c191138318c7e6`). Package versions on that tree stay R 0.3.0 and Python 0.1.0.

## Source identity

| Record | Commit | What it is |
|---|---|---|
| DEC-016 baseline | `7b7f005ffa762a775bc139ebd9230eeaf09140fc` | Provisional scores BRD 7, UIV 6, UXC 6, PKG 6, ARC 7, SCI 6, REL 6, PRF 6, INT 5, MNT UNKNOWN. Historical. Not rescored. |
| Prior assessed SHA | `d0534316a5801ddae2a7193164b991b569a85888` | The comparison point used by the 130d3d3 recheck. |
| Grok Bot recheck | `130d3d3ba355776636e6d6ad057dc337889f0ddb` | Issue #13, comment `6560960000`. Run 2026-11-01 on Debian 13, R 4.5.0, Python 3.13.5, headless Chrome and SwiftShader. |
| Local recheck evidence | same `130d3d3` tree | `C:/Users/Bizon/Documents/GitHub/AnalyticsWorkstation-Development/product-readiness/VI_COMPETITIVE_RED_TEAM_1_0/rechecks/130d3d3/`. `RECHECK.md` sha256 `84f6f1e0f0ede2196354f89eb4b8f11f9e6369b9f26da0fd57f457b18a913326`. `RESULTS.csv` sha256 `2a6ec9cb25c633dbc89d4576a2b394604fccb11967dff3e53d8207149d2f82e1`. |
| Tracker | AnalyticsEcosystemGuide `11825c355817a73592008312ff4d0f76dcd2d85e` | Historical competitive record. This ledger does not rewrite it. |
| Codex integrated acceptance | `19a4be48cacc24a64887440ea1902e5f63d46119` | Issue #1, comment `6588182949`. Received. Not independently rerun here. |
| This witness | parent `19a4be48` | Windows, R 4.5.2, Python 3.12, Edge with SwiftShader. Installed to `vi-schema-lib` and `vi-schema-py`. |

## Configuration schema

`ToolboxMagicTypeFeatureOption.type` referenced `IconType$2`. The extractor treated every `typeof CONST[number]` as unresolved, so `IconType`, `IconType$1`, and `IconType$2` were open objects. A valid native string such as `"line"` failed the strict validator.

ECharts 6.1.0 declares those three names as flat readonly string tuples: brush icons, dataZoom icons, and `["line","bar","stack"]`. The extractor now classifies a flat readonly string tuple indexed by `number` as a string, the same contract as `'png' | 'jpeg'`. Nested tuples such as `dimPermutations` stay unresolved. `TITLE_TYPES` is collected and is not part of the slim option schema.

Both schema copies were regenerated from that rule and differ from the previous schema in exactly those three nodes. Each node is closed, has no keys, and has primitive `string`. The basis tables changed only `common:toolbox.feature.brush.type`, `common:toolbox.feature.dataZoom.type`, and `common:toolbox.feature.magicType.type`: accepted types are string and array, and the node is not open. A full basis rewrite was not committed, because the generator's only other difference was newline style.

Current verified pass, R `vi_config_validate(allow_unknown=FALSE)`:

- `"line"`, `c("line","bar","stack")`, and `list("line")` are admitted.
- An unrecognized string such as `"future"` is admitted.
- A number and an object are refused.

Current verified pass, Python `config_diagnose`: a string, a string array, and `"future"` produce no reason. A scalar number is refused. A number inside an array is still admitted. Python basis checks the value's own kind and does not walk array elements the way R does. That element-kind gap stays with Codex. This lane did not add a second schema walker.

Current verified pass, native precedence on this install:

- R `Lines(..., native=list(toolbox=list(top=91, feature=list(magicType=list(type=c("line","bar"))))))` resolves toolbox top 91 and type `line,bar`.
- Python `Lines(..., native={"toolbox": {"feature": {"magicType": {"type": ["line","bar"]}}}})` keeps that list. Python explicit toolbox top 91 replaces 74.

Browser witness, saved HTML from this R install, Edge, viewport 1280, SwiftShader: the chart started as series type `line`. The canvas control titled `Bar` was clicked. The live series type became `bar`. The option's `magicType.type` was `["line","bar","stack"]`. The same toolbox also exposes brush titles for rect, polygon, lineX, lineY, keep, and clear, and dataZoom titles for zoom and back.

## Asset correspondence

`python/tools/sync_assets.py` was not run. `shared-assets.json` `source_sha` stays `3cd89c247c3f77c32bafdc58a84e7ddf6c82b06a`, the acceptance-source binding recorded at `19a4be48` and at its parent. It is not HEAD.

The catalog change updates the `capabilities.json` sha256 to `156e01cf10c2e52bd7f68f75a6fc5635b8c294e80095f81e46e24bbba21dc4d7`. The previous pin was `20ab36cf173f62724986c4d802781d47ddc2782074e6e73ccb7953ca2c5a4061`. Player sha256 stays `022b45e02121b683b780c3436d936567889fc290501bd8989f7dff7a542e6081`.

`python/tests/test_native.py` expected source sha `301367d220116492830656dc9eb69bc010d29abb`. That pin was older than the committed manifest. The test now expects `3cd89c247c3f77c32bafdc58a84e7ddf6c82b06a` and still checks each file hash. The focused asset test passed on the install. This was a stale expectation, not a packaged-byte mismatch.

The ECharts option schema is not one of the 14 manifest files. The two schema copies are byte-identical to each other.

## Discovery

The original 15 prompts are the ones in `evidence/probes/vi_r_discover_130d3d3.csv`. Historical top-1 correctness at `130d3d3` was 11 of 15. The four misses were "line and bar on two axes", "linked charts that highlight together", "transition matrix between states", and "box plot by group".

Current verified pass, both languages, first card only, on this install: 15 of 15.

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

Useful guidance on the four previously wrong cards, current verified:

- Mixed axes names `Bars` with `vi_layer` / `layer`, `type="line"`, and `axis=1`. Axis is the zero-based value-axis index. The layer column is supplied.
- Linked charts name R `Display(chart_a, chart_b, link="shared-group", link_mode="selection")`. The card says `link=TRUE` is refused. Python `Display` has no `link` argument.
- Transition matrix names `Transitions(states, transitions)` and `TransitionGraph(states, transitions)`. The graph retains supplied values and does not estimate a matrix.
- Box plot names `Boxes(..., group=group)`. The caller supplies the five summaries.

`world board of supplied charts` still ranks `compose.timeline` first. R public API includes `vi_world` and does not include `World`. Python routes include `World` and do not include `vi_world`. No symmetry alias was added.

No alias was added for the process diagram. The first card is `echarts.custom`. Python's resolved route on that card is not given a new `Scene` name. The uncertainty-band card stays `compose.interval_band`.

## Contract dispositions from the 130d3d3 recheck

Historical reproduction is `evidence/probes/probe_r.R` unless another file is named. Current calls use the same arguments on this install.

| Id | Historical at 130d3d3 | Current result | Owner and status |
|---|---|---|---|
| Item 1 / D10 | `Unknown design: vi-dark` omitted the supported names. | The refusal lists the 32 registry names. `vi-dark` remains absent from the registry. | Current verified pass for the message. Intentional unsupported design name. |
| Item 1 / D12 legend | `Bars(..., legend=FALSE)` refused. | Still refused: `legend position: has an unsupported value. Choose auto, top, bottom, left, right, none`. Python `Bars(..., legend=False)` is accepted. | Intentional unsupported on R `Bars`. Python acceptance is a current verified language difference. Codex owns runtime if a shared boolean is required. This lane did not make `FALSE` succeed. |
| Item 1 / D12 link | `vi_board(..., link=TRUE)` refused. | `vi_board` and `Display` both refuse: `` `link` must be a single non-empty string or NULL. `` `Display(..., link="shared-group", link_mode="selection")` returns a `vi_board` with that id and mode. | Intentional unsupported for `TRUE`. Current verified pass for a group id. |
| Item 1 / D07 | `Bars(..., controls=vi_controls(theme="vi-dark"))` exported background `#F5F8FC`. | The call is accepted. Stored controls theme and the widget theme are `nocturne@1.0`. Background is `#100C2A`. The controls token does not survive the omitted-design apply. | Current verified failure of the controls theme. Owner Codex for runtime and Dots for theme paint. Contract: a short constructor applies the design, and that design sets the widget theme. `vi-dark` is not a design name. |
| Item 1 / D06 | `y_formatter="currency"` was drawn as the word currency. | R widget and `resolution$option` leave `axisLabel.formatter` unset. R `vi_plot_option` sets it to the string `currency`. Python `option` sets `axisLabel.formatter` to `currency`. | Current verified split. The word is not a currency format. Adaptive tokens `usd`, `eur`, `gbp`, `jpy`, `cny`, `dollar`, `dollars`, `euro`, `euros` are not wired to this argument. Owner Codex. No alias was added. |
| Item 6 | Top-1 discovery 11/15. | 15/15 first card, with the call strings above. | Current verified pass. |
| D13 | `compose.timeline` was already the top card for the evolution query. | World query still returns `compose.timeline`, with `vi_world` in R and `World` in Python. | Current verified pass. |
| D15 | Provenance subtitle present. | R short constructors still attach `Source: unspecified; currentness: unknown`. That line moves the toolbox from 74 to 81. | Deliberate documented behavior. Python has no subtitle, so the toolbox stays at 74. |
| R1 authoredWidth note | `test-adaptive-presentation.R` expected `authoredWidth` in widget JS. The field was already absent at 130d3d3 and at d053431. | The current test expects `restoreAuthoredRectangle` in its adaptive script. A Lines widget export from this install does not contain `authoredWidth`. The field is not reintroduced. | Stale expectation, already corrected in source before this ledger. Historical failure. |
| Toolbox position | Base token top 18 was confused with the painted position. | R resolved top 81, native specification top 74, item size 17, item gap 12. Explicit native top 91 wins in both languages on this install. | Current verified pass. Tests that expect 81 and native 91 stay. They were not weakened to 18. |
| Item 2 scientific refusals, T6, T7, D03, D04, D05, D17 | Recorded at 130d3d3. | Not rerun. | Historical. Owner Codex if a current failure remains. |
| Item 3 / R2 / D09 | 200 updates about 117 s. Bars construction about 400 ms. | Not rerun. | Historical. Owner Codex. |
| Item 4 parity, including R1 `axis="right"` and R5 candle theme customize | R layer axis `"right"` refused. `vi_customize(Candles(), theme=)` refused at 130d3d3. | Not rerun. | Historical. Owner Codex. |
| Item 3 / R3 | Narrow header and toolbox overlap at 390 px. | Not rerun. | Historical. Owner Dots for visual presentation. |
| Item 7 | Independent qualification untested. | Still not an exhaustive qualification. | No score is assigned. |
| One-call Sankey from `from`/`to`/`value` in R | Open at 130d3d3. | Not rerun. | Historical. |
| Codex auto-legend assertion | One existing discovery expectation compares explicit manual bottom with automatic single-series behavior. Codex left it failing. | Not weakened and not rerun here. | Received from Codex. Owner Codex. |

## ReportIntelligence import

Historical, VI `130d3d3` against RI `0ef0c50`: `chart_points` 0 of 7. Data-only clean 4 of 7 (bar, two bars, bar and line, line). Surface3D, Forest, and Sankey carried a JavaScript `tooltip.formatter`. `data_only_option(kind="interval")` passed `assert_data_only`. RI HTML render was not run.

Current, Python VI 0.1.0 from this tree against RI `24a009cec3eb57debeb70dee425b35084938e012`. `assert_data_only` is `reportintelligence.trust.assert_data_only`. Banned keys remain `formatter` and `renderItem`. This lane did not change RI.

| Case | assert_data_only | chart_points | read_chart |
|---|---|---|---|
| bar | OK | OK, 2 points | cartesian |
| bar_two_series | OK | refused: not a single bar or line | cartesian |
| mixed_bar_line | OK | refused: not a single bar or line | cartesian |
| line | OK | OK, 2 points | cartesian |
| forest | `ARBITRARY_SCRIPT` on `tooltip.formatter` | same refusal | same refusal |
| surface3d | `ARBITRARY_SCRIPT` on `tooltip.formatter` | same refusal | same refusal |
| sankey | `ARBITRARY_SCRIPT` on `tooltip.formatter` | same refusal | same refusal |

`data_only_option(kind="interval")` still passes `assert_data_only`. RI HTML render was not run.

`chart_points` now reads a single dataset-encoded bar or line, so those two cases differ from the historical 0 of 7. That change is in current RI ingest. `chart_points` still accepts only one category series. `read_chart` accepts the two multi-series Cartesian charts. Forest, Surface3D, and Sankey still fail because their tooltip formatter is executable text. Native VI rendering does not establish RI compatibility. The formatter-free export of those three charts stays with Codex.

## Codex suite, received and not rerun

Integrated at `19a4be48` / tree `7792eb0`. From `HANDOFF.md` and issue #1 comment `6588182949`:

- Full frozen baseline: Python 759 pass and 31 fail. R 7656 passing expectations, 78 failures, 3 errors, 13 skips.
- Final affected checks: 61 Python tests pass. Installed R 713 expectations pass.
- Reconciled discovery: 73 pass and 1 existing auto-legend assertion left failing.
- 72 maintained constructor, save, and reopen exports painted.
- 14 cross-language ordered native scientific-channel comparisons equal.

No all-suite-green claim follows from those receipts. This lane did not rerun them.

Dots, received and not rerun: after `Surface3D` then `vi_design_apply(..., mode="dark")`, `vi_customize` refuses because `zAxis3D` names are `c("", "axisLabel", "nameTextStyle")`. Minimum contract: preserve the native axis object or array, and merge appearance into the actual axis component. Do not emit a mixed named and unnamed container. Runtime does not heuristically salvage it. Owner Dots. Logs: `LEGACY-GL-DIAGNOSIS.log`, `LEGACY-GL-COMPONENTS.log`.

## Documentation

The seven-category README is unchanged in structure. `tools/build_readme_m6.py` remains the generator. Screenshots were not regenerated. The generator and `README.md` now state the magicType string contract, the R legend and link refusals, the currency-formatter split, the controls-theme boundary, the data-only boundary, and the pointer to this ledger. Nocturne, the three API levels, group and display, World versus `vi_world`, and toolbox positions 74 and 81 were already stated and match this install.

`inst/catalog/OVERVIEW-0.3.0.md` remains a historical overview. It already says Product-Ready 8+ is partial. It was not rewritten.

## What this ledger does not close

- Python basis still admits a number inside a string-or-array icon list. Owner Codex.
- `y_formatter="currency"` is still not a currency format. Owner Codex.
- `vi_controls(theme=)` does not survive short-constructor design apply. Owner Codex, with Dots for theme paint.
- Forest, Surface3D, and Sankey tooltip formatters fail RI `assert_data_only`. Owner Codex. RI HTML render was not run.
- Scientific refusals, live-update throughput, candle theme customize, narrow-header overlap, and the full Codex suite were not rerun.
- The legacy `zAxis3D` container remains open. Owner Dots.
- The one auto-legend assertion Codex left failing was not weakened. Owner Codex.
