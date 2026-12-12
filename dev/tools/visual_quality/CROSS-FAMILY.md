# Cross-family visual correction

This change targets observed rendering weaknesses; it does not claim universal visual superiority.

## Implemented

- Parallel Coordinates: retain visible axis scaffolding when Cartesian themes hide their own axes; separate captions, cohort legends and axis names; provide a first-call title; remove axis-name glow; enlarge narrow text. Preserve existing density-dependent strokes, straight connections, numeric domains and native overrides.
- Boxes: reserve header space, show all short category names for up to eight supplied summaries, and remove the redundant single-series legend.
- Treemap: theme breadcrumb surfaces, text, borders and emphasis together in R and Python.
- R prepared density/QQ: use the shared Nocturne default while retaining explicit renderer themes and reapplying authored native options. No density fitting, normalization or smoothing added.
- R captions: reserve room for native controls below provenance text, leaving authored toolbox/grid/media positions authoritative.
- R Scene: position complete labels below narrow supplied rectangles, preserving every rectangle coordinate and size.
- New Python scientific families from Codex: theme only the existing ternary boundary/grid and supplied vector strokes. No changes to projection, endpoints, domains, grouping or builders.

## Source and reproduction

AutoPlots source inspected at `fd94ec27898eaadb01b1351044cb1fab1591bae3`:
- https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/PlotFunctions_NEW.R
- https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/theme_helpers.R
- https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/revised_echarts4r_functions.R
- https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/inst/ParallelPlot.PNG

`cross-family-data.json` contains deterministic illustrative supplied observations. Both packages receive the same numeric values. AutoPlots chooses zero-inclusive defaults; VI keeps its existing native supplied-range behavior. The comparison does not change domains to imitate a screenshot. AutoPlots's helper requests native smoothing; VI preserves its existing straight parallel connections.

Install each package into a separate local library/target, then run:

```text
Rscript dev/tools/visual_quality/cross-family.R <installed-R-library> <R-output>
Rscript dev/tools/visual_quality/cross-autoplots.R <installed-AutoPlots-library> <AutoPlots-output>
python dev/tools/visual_quality/cross-family.py <Python-output>
python dev/tools/visual_quality/cross-primary.py <primary-output>
Rscript <primary-output>/render-r.R <installed-R-library> <R-primary-output>
```

The primary fixture runner reads the maintained gallery source definitions without invoking its generator or changing README/screenshots. Chart options are not hand-styled for acceptance. `cross-interactions.js` uses actual mouse brushing and legend clicks, then checks dataset and brush persistence through resize. Serve output locally for browser capture. Existing `excellence-live.R` and `.py` reproduce live theme/style/save-reopen checks.

## Acceptance and limitations

Focused tests cover native precedence, data fidelity, all 32 theme definitions, persistence, Scene geometry, distribution marks and new scientific parity. Actual installed captures cover primary families, selected subfamilies, desktop and 390px, plus all 32 identities on Parallel/Treemap. Theme changes in the live hosts remount; the evidence does not claim instance preservation. Parallel brush intervals survive resize; original data stay unchanged.

Parallel currently admits numeric dimensions only in both public constructors. A categorical-dimension interface requires Codex's parity/functionality work; no invented category encoding was introduced. Dense six-axis mobile plots remain intrinsically crowded. Python force-layout Scene may place nodes near/outside its viewport; the smallest owner dependency is force-layout bounds/fit behavior, not a theme-generated substitute geometry. Scientific 3D labels can still occlude with camera position. This is not an exhaustive every-theme/every-family/every-device certification.

Grok owns final README/gallery regeneration. Regenerate from the final integrated commit; this change does not edit the product README or gallery generator. Current scientific integration includes Ternary, Vectors and SurfaceViews; no new constructor was added by this styling work.
