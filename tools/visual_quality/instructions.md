# Reproducing the visual-default comparison

These fixtures use public constructors and supplied deterministic data. They do not
style the charts. They are review tools, not the README/gallery publishing pipeline.

Install VI into an isolated R library and Python target first. Install the reference
AutoPlots source at `fd94ec27898eaadb01b1351044cb1fab1591bae3` into a separate R library.
Run from the VI repository root, replacing library paths with those installations:

```sh
Rscript tools/visual_quality/render.R /path/to/vi-library output/review/views/r-after vi
Rscript tools/visual_quality/render.R /path/to/ap-library output/review/views/autoplots autoplots
PYTHONPATH=/path/to/vi-target python tools/visual_quality/render.py output/review/views/python-after
python -m http.server 8875 --bind 127.0.0.1 --directory output/review
```

In an installed Playwright CLI session, open
`http://127.0.0.1:8875/?provider=r-after` and run
`run-code --filename=tools/visual_quality/capture.js`. Repeat for `python-after`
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
smoothing and navigator controls are retained. VI does not add smoothing or compute
new observations to imitate those effects.

R uses its existing time axis for Date; Python currently retains its existing
categorical Date presentation. The fixture does not change either family's domain
policy. Both render the same supplied observations. Default widget heights are also
retained (R fills its host; Python Cartesian charts are 460 pixels).
