# Reproducing the visual-default comparison

These fixtures use public constructors and supplied deterministic data. They do not
style the charts. They are review tools, not the README/gallery publishing pipeline.

Install VI into an isolated R library and Python target first. Install the reference
AutoPlots source at `fd94ec27898eaadb01b1351044cb1fab1591bae3` into a separate R library.
Run from the VI repository root, replacing library paths with those installations:

```sh
Rscript dev/tools/visual_quality/render.R /path/to/vi-library output/review/views/r-after vi
Rscript dev/tools/visual_quality/render.R /path/to/ap-library output/review/views/autoplots autoplots
PYTHONPATH=/path/to/vi-target python dev/tools/visual_quality/render.py output/review/views/python-after
python -m http.server 8875 --bind 127.0.0.1 --directory output/review
```

In an installed Playwright CLI session, open
`http://127.0.0.1:8875/?provider=r-after` and run
`run-code --filename=dev/tools/visual_quality/capture.js`. Repeat for `python-after`
and `autoplots`. The optional `families` query accepts comma-separated fixture
names, including `areas_journal`, `areas_nocturne`, `areas_blueprint` and
`areas_contrast-light` for VI, and `areas_chatgpt`, `areas_royal` for AutoPlots.
Run `interactions.js` in that session for hover and legend-state evidence.
Screenshots go to `output/playwright/visual-quality/`; capture output records
rendered scientific data, encodings, errors and horizontal overflow. Inspect pixels;
successful execution alone is not visual acceptance.

The benchmark authorities are AutoPlots' pinned
[modern implementation](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/PlotFunctions_NEW.R),
[theme helpers](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/theme_helpers.R),
and [published gallery](https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/README.md).
AutoPlots receives `PreAgg=FALSE` for equivalent supplied observations. Its default
smoothing and navigator controls are retained. VI now uses native presentation-only smoothing for Lines and Areas. It never
computes additional observations to imitate an effect.

R uses its existing time axis for Date; Python currently retains its existing
categorical Date presentation. The fixture does not change either family's domain
policy. Both render the same supplied observations. The excellence fixtures use the same explicit 560-pixel chart height in both hosts
and AutoPlots, without additional style arguments.


## Source-grounded first-call acceptance

Use `excellence-render.R` and `excellence-render.py` with the same arguments as
above for the current defaults, grouped/faceted/nested displays and all 32 theme
boards. `autoplots-contract.json` records upstream function/property provenance.
The default is Nocturne; `theme="studio"` retains the previous light identity.
Single-series Lines use a hidden native visualMap on supplied Y; explicit native
paint, palettes and grouped categorical identity retain precedence.
Complete live chart updates carrying a registered theme now remount the native
ECharts instance through the existing recovery path, preserving compatible zoom,
legend and selection state. Renderer/init-option changes still refuse; a bare
unregistered initialization-theme switch still requires explicit remount.

The integrated candidate preserves main d828b254's navigation defaults: X on
modest Lines/Areas, inside X/Y on Points, and adaptive bar sliders. The
`navigation_both` fixture uses the public `zoom="both"` switch to exercise
explicit X/Y sliders. No viewport policy is hidden in a theme.
