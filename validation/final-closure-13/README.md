# PlotEngine 13.0 engineering closure

The verified runtime is `051682a78dde966ed3a109b6d2c1863a7e016256`; acceptance source is `18f98a1afab932e1cce53656b868612b067fceac`. Subsequent changes in this directory are review evidence only. The parent baseline is `1a0566291aab095e677f3f5d9d9414ea57472e13`. Full ancestry is retained; publication uses non-force fast-forwards.

## Completed corrections

The README generator contained the corrupt separators. Its source now emits ASCII separators, reads UTF-8 explicitly, and regenerates README/GALLERY/THEMES. Proportional 640x400 thumbnails have consistent cards, full-resolution links, no empty table cells, and compact navigation. All 33 families and 32 themes remain. Original capture provenance is retained; regenerating documentation does not claim new rendering of every historical example.

Native GL media merging could leave phone box dimensions in the native base option. The existing spatial fitter now resolves the currently effective native queries, restores only box dimensions from retained configuration, and preserves caller-sized rectangles. It does not replace charts, series, data, scientific domains, or cameras. Queryless native defaults, height/aspect constraints, explicit media, and caller-owned multi-grid arrays retain their semantics. The existing retained-option merge also tracks grid3D presentation updates.

Two historical R assertions still required a 96px phone gutter. They now verify both 24px insets, preserving all other data, geometry, label, color-key and viewport assertions. This protects the shipped mobile-label improvement rather than reverting it.

## Actual installed verification

| Check | Result |
| --- | --- |
| Complete Python suite | 931 passed, 1 optional pandas skip, zero failures; 486.97s |
| Complete R suite | 786 cases; 9,800 passed expectations, 13 optional ecosystem skips; zero failures/errors/test warnings |
| Exact source/wheel/install | 53 Python files; identical packaged R/Python renderer; 93 R archive source files |
| Installed signatures | 235 configuration constructors per language; 3,200 typed parameter/callable pairs, 3,123 native typed fields; source/signature scope |
| Executable documentation | 14 installed R/Python primary/vectorized programs; all return zero |
| Documentation integrity | 961 relative references, four tests; local GFM previews at 1280px and 390px, all images loaded, no empty cells or overflow |
| Native 3D restoration | All three families in R/Python; 36 states across 1100 -> 390 -> 768 -> 1100 -> 390 -> 1100; exact native coordinate bits and engine identities |
| Caller ownership | 12 native-media/explicit-rectangle states; authored dimensions, camera settings, axis domains and engines preserved |
| Live and saved state | Physical linked Points selection, targeted vector configuration, four resize widths, theme edit, paused snapshot, Save/Open and three reopened widths; exact values, styles, roots and unaffected companion preserved |
| Tooltip interactions | 12 hover/resize states across Nocturne, Studio, Editorial, Journal; rich links accessible, hidden HTML boxes do not overflow |
| Original 200 replacements | 7.3041s engine loop; **7.8913s to final genuine native finish**; same engine; exact final 1200, 1200.5, 1200.3333333333333 |

The benchmark is one ordered local sample against the 12.0 8.0142s sample. No causal performance or general hardware claim follows. Queued replacements may coalesce intermediate paints; the observer verifies final native completion and exact values.

## Before and after

Before is explicitly reproduced from unchanged installed 12.0 HTML after phone -> desktop, not reconstructed from the candidate. Its box remains 72/72/50. After restores 48/48/120. Both use the same four supplied coordinate triples, including negative zero and an adjacent binary64 value; no scientific rescaling occurs.

| Reproduced previous desktop | Corrected desktop |
| --- | --- |
| [![Before](desktop-before.png)](desktop-before.png) | [![After](desktop-after.png)](desktop-after.png) |

[Actual phone rendering](phone.png) / [README desktop](readme-desktop.png) / [README phone](readme-phone.png). [Machine-readable results and evidence hashes](RESULTS.json).

## Known limits and qualification boundaries

- Windows R 4.5.2, Python 3.12 and headed Chrome on this host were tested. Linux/macOS and other GPU/browser configurations were not rerun. R locale startup warnings are retained. Optional owner-package tests were skipped; their mathematics is not newly qualified here.
- Camera rotation and wheel interaction work with the same engine. Native responsive camera-distance rules can still reapply distance on a breakpoint; exact post-wheel camera-pose persistence through resize or archive is not guaranteed. The box-restoration patch does not write camera fields. Explicit fixed camera configuration was verified separately.
- The new linked-selection witness uses supported 2D supplied identities. Passing `keys` to the generic Points3D constructor currently reaches an unsupported engine setting and raises TypeError. This campaign does not add or claim 3D identity linking. Caller-owned multiple-grid arrays are deliberately excluded from automatic fitting; their full browser choreography was not qualified.
- An immediate physical linked click can report model_applied before a later genuine paint. Targeted update and resize/reopen checks observed native completion. No acknowledgment or timer was substituted for paint.
- Safe-export/security, scientific families, retained updates and typed configuration are covered by the complete installed suites. Signature audits do not prove every native option combination renders.
- Actual signed-in GitHub DOM rendering remains unverified. Automatic approval review rejected sending private Markdown to GitHub's rendering API; no retry or workaround occurred. Local GitHub-compatible rendering, exact local references, images, and normal Git publication were verified.

## Reproduction

Run `python tools/check_plotengine_docs.py` and `python tools/test_plotengine_docs.py`. The documentation build workflow is in [BUILD-VISUAL-ATLAS](../../docs/BUILD-VISUAL-ATLAS.md). Run the ordinary installed Python tests and R `testthat::test_local(..., load_package="installed")`; the final tests include `test_spatial_media_restoration.py`. Use the maintained `tools/benchmark_plotengine_replacements.R` with `tools/benchmark_plotengine_browser.js` and retain final native events/values.

Original failures and intermediate logs remain in the external final-closure-13 evidence directory. They include the initial two stale R assertions, explicit rectangle failure, missing/export-overwrite and pytest-path harness mistakes, the initial click-target timeout, and the 3D keys limitation. Successful corrected runs are separately named; failed receipts were not reconstructed. No independent certification or Product-Ready score is assigned.
