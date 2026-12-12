# Newly integrated native-family styling

This additive visual-design change reconciles the earlier cross-family candidate
`6df7855cf1d057b3f9dc44defd1efbefdd506920` with Codex's native-family main commit
`f3dbb9cfb50ff1e9df3012fa0a5072f1f6d9afd1`. Both histories are retained.

## Reusable changes

- Calendar: separate the native year/day header from controls and cells; theme empty cells, separators and labels together; use the theme's continuous value ramp consistently. Sparse dates, missing observations and hover encodings remain untouched.
- Radar: quieter rings, readable axis names, stronger profile strokes and sufficient label inset at 390px. Explicit per-variable bounds and original values remain untouched.
- Tree: position labels above nodes, with theme-colored backing, distinct nodes and quiet links. Topology, annotations and native expand/collapse stay unchanged.
- Bar3D: use a restrained native display width of 8 instead of the engine's automatic broad footprint. R reuses VI's existing responsive spatial frame. Coordinates and signed heights remain untouched; explicit native width/camera/frame options take precedence.

No constructors, layout architecture, README, gallery generator or product screenshots are changed. No additional themes were introduced.

## Reproduction

Install the reconciled package, then run the supplied same-data fixtures:

```text
python dev/tools/visual_quality/native-four.py .qualification/cross/native-after/python
Rscript dev/tools/visual_quality/native-four.R <installed-R-library> .qualification/cross/native-after/r
python -m http.server 8876 --bind 127.0.0.1 --directory .qualification/cross
```

`native-four-browser.js` runs through Playwright CLI against these installed pages.
It captures original pixels for both hosts, Nocturne/Journal, 1200px/390px and
checks real mouse hover, legend selection, node collapse and camera rotation.
Fixtures use minimal constructors; no evidence-only style overrides are applied.

Focused installed tests: `test_native_families.py`, `test_native_family_styling.py`,
`test_theme_transitions.py`, `test_cross_family_presentation.py`; corresponding
four R test files. They check sparse data, exact bounds/topology/coordinates,
theme cycles, native override precedence and editable persistence.

Final focused Python run: 19 passed. Final four R files: 84 expectations passed,
zero failures/warnings/skips. Browser coverage: 32 final host/family/theme/width
combinations; no page errors or document overflow, and supplied series data stayed
unchanged. Nocturne interactions passed at both widths in both hosts: Calendar
date/value hover, Radar legend toggle, Tree collapse, Bar3D rotation and actual
Reset view clicks restoring camera state. The final R Calendar and GL frames were
recaptured after pixel-driven corrections; earlier captures remain preserved.

## Limits and owner handoff

Bar width is a display default, not an inferred bin interval. Dense or irregular
point locations may need an explicit native `barSize`. GL labels/marks can still
occlude after camera rotation; this patch does not fabricate geometry or camera
dependent data. R and Python retain their existing host sizing defaults, so a
full-height R widget and Python's default-height page have different aspect ratios.
This targeted extension does not repeat the previous all-family campaign or claim
an exhaustive every-theme/family/device certification. Earlier comparison evidence
and sources remain in `CROSS-FAMILY.md` and the accessible cross-family review.

Grok should regenerate its maintained README/gallery from the confirmed integrated
source after publication; this handoff does not claim that regeneration occurred.
