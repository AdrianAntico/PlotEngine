# Comprehensive README restoration

This migration uses PlotEngine **bb42b5f25b908d25706591798ade181985b570a1**, tree **9f3104915b8c694e974057b9239e3b8601f7739c**, as its structural and editorial reference. The exact original README, generator, examples and image directory were retrieved from that source. PlotEngine's runtime/API/theme source remains identical to the qualified **fba51406ca0672306bbe002522ea014b487ab6ff** baseline.

| Coverage | Original VI | Restored PlotEngine |
| --- | ---: | ---: |
| README lines | 8,183 | 14,044 |
| Image references | 325 | 391 |
| Independent verified programs | 266 | 344: 172 R and 172 Python |
| Original demonstration coverage | 266 | All 266 mapped individually |
| Chart families / themes | Original progression | All 33 families / all 32 themes |
| Actual current installed images | Historical source images | 326 regenerated, zero reused |
| Prepared-table literals preserved | 147 per language | 147 Python AST matches and 147 strict R parse-AST matches |

The additional programs cover the full bilingual 32-theme composition presentation, native theme inheritance/targeted overrides, and six bilingual vectorized workflows. Connected Python/R live snippets are separately labeled interactive; they are not counted as 344 noninteractive executions. R app construction was checked without pretending to exercise a browser session.

## Original and restored experience

Both pages were rendered with identical local GitHub-compatible CSS. Full-sized chart pictures remain beside complete matching R/Python programs. There is no thumbnail-table gallery. Themes have visible full-sized lead compositions rather than requiring another document. The original major section progression is retained from gallery through limitations.

| Original VI desktop | Restored PlotEngine desktop |
| --- | --- |
| [![Original](../../../man/figures/readme-14-review/original-desktop.png)](../../../man/figures/readme-14-review/original-desktop.png) | [![Restored](../../../man/figures/readme-14-review/plotengine-desktop.png)](../../../man/figures/readme-14-review/plotengine-desktop.png) |

[Original phone](../../../man/figures/readme-14-review/original-phone.png) / [Restored phone](../../../man/figures/readme-14-review/plotengine-phone.png) / [Expanded code on phone](../../../man/figures/readme-14-review/expanded-lines-phone.png) / [Scientific section on phone](../../../man/figures/readme-14-review/scientific-phone.png) / [Visible themes](../../../man/figures/readme-14-review/themes-desktop.png).

All 391 final image references loaded at 1280px and 390px, with no outer horizontal overflow or empty table cells. Ordinary, scientific and World disclosures were expanded to check code/image pairing. Opening gallery, Start here, foundational, scientific, themes and lifecycle sections were inspected. Signed-in GitHub DOM was unavailable: the owned Chrome session received 404 for the private candidate with a Sign in link. No private Markdown was submitted to a remote rendering API.

## Exact correspondence and genuine changes

The [coverage inventory](../../../inst/examples/plotengine/readme/COVERAGE.json) maps every original id/language pair. The [execution and image manifest](../../../inst/examples/plotengine/readme/MANIFEST.json) binds each exact executed program to the matching full-size PNG. The [original-source identities](../../../inst/examples/plotengine/readme/REFERENCE.json) pin README/generator hashes. Exact program/image bytes were also checked against staged canonical Git blobs; subtree attributes prevent checkout normalization from invalidating those receipts.

Changed or unsupported demonstrations are stated rather than hidden:

- **Points:** the public replacement API does not expose the old column-driven color_by/size_by shortcuts. The changed example explicitly uses grouped color and fixed marker size.
- **Tree:** Python demonstrates radial layout. The R admission guard refuses that geometry change, so its example shows the same supplied rectangular hierarchy and theme.
- **Evolution:** one-view World replaces the retired constructor. The supplied registry, keys, cadence and scenario remain. R does not expose the emphasize shortcut.
- **Catalog/specification:** removed discovery and recipe interfaces are replaced by installed signatures/exports and typed NativeChart. The native expert example keeps all 12 original observations.
- **Navigation/inspection:** typed dataZoom authors the viewport. Retained viewport()/selection_keys() are not public operations; PlotOption and live State/Snapshot are identified explicitly.
- **Other interface changes:** R targeted panels use one-based indices, Chord relationship ids use the supplied id column, long Parallel labels are explicit column renames, and R Funnel ordering is performed explicitly on prepared rows. Supplied observations and values are retained.

Visual inspection also corrected one-view Worlds to use the public columns=1 setting. Earlier half-empty captures, initial migration failures, line-ending repairs and the abbreviated development NativeChart attempt are retained externally; only the final exact source/capture pairs appear in the manifest. No renderer or analytical change was made for a screenshot.

## Verification and maintained workflow

- All **344** final independent programs passed against isolated installed R 4.5.2 / Python 3.12 PlotEngine packages.
- **326** current native captures passed with real render_finished state, stable native instances and unchanged binary64-native values through capture sizing.
- Maintained affected tests: **3 Python tests passed; 32 R expectations passed**, zero failures/skips.
- Documentation: **six restoration tests, four integrity tests**, 1,123 local-reference checks. All original prepared-table ASTs match.
- Runtime full-suite qualification from 13.0 remains source-specific and unchanged; unrelated full product suites were not rerun for this documentation-only campaign. No independent readiness score is assigned.

`dev/tools/build_readme_m6.py` now emits the comprehensive README from the preserved content model and executable programs. The retired assembler redirects to it. Deterministic regeneration refuses source/image hash drift. [Build instructions](BUILD-VISUAL-ATLAS.md) explain installed execution, native capture, finalization and checks. [Machine-readable results](README-MIGRATION.json) distinguish executed, rendered and unavailable boundaries.
