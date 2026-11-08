# Visual Excellence 2.0: Areas and Heatmaps

These are the first two detailed family atlases. Generated concepts are design targets; screenshots below are actual installed VI output. CSV fixtures are explicitly illustrative display data, not observations, forecasts, optimization, correlations, or interval coverage.

## Actual Area atlas
![Actual installed R/Python Areas](../../../man/figures/visual-excellence-2/area-atlas.png)

Gradient, overlapping, stacked, supplied percentage, signed, mixed-reference and compact-card examples reuse Areas and existing layers/native options. Missing observations remain gaps. The stacked examples use only the complete beta/gamma components; the unknown alpha value is not silently treated as a zero contribution. VI does not calculate normalization, thresholds, returns, or sentiment. The compact card's reference100, value98.44 and change−1.56% are supplied fixture values.

```python
chart = pe.Areas(
    data=observations,
    x="step",
    y=["alpha", "beta"],
    theme="nocturne",
    AreaStyleParams=pe.AreaStyleParams(opacity=0.55),
    TitleParams=pe.TitleParams(text="Supplied signals"),
)
pe.Save(chart, "signals.vi")
pe.Export(chart, "signals")
```

```r
chart <- Areas(
  data = observations,
  x = "step",
  y = c("alpha", "beta"),
  theme = "nocturne",
  AreaStyleParams = AreaStyleParams(opacity = 0.55),
  TitleParams = TitleParams(text = "Supplied signals")
)
Save(chart, "signals.rds")
Export(chart, "signals")
```

## Actual Heatmap atlas
![Actual installed R/Python Heatmaps](../../../man/figures/visual-excellence-2/heatmap-atlas.png)

Supplied category order stays explicit. A supplied domain and VisualMapParams color ramp control signed comparisons; the library does not infer correlation or clustering. Null/NA cells remain missing and are not painted as zero. Small matrices show values, large matrices stay quiet. The color scale identifies the matrix, so the series legend stays off.

```python
chart = pe.Heatmap(
    data=matrix,
    x="period",
    y="feature",
    value="intensity",
    domain=(-1, 1),
    theme="nocturne",
    VisualMapParams=pe.VisualMapParams(
        min=-1, max=1,
        InRangeParams=pe.InRangeParams(
            color=["#3182bd", "#F8FAFC", "#ef6a55"]
        ),
    ),
    ItemStyleParams=pe.ItemStyleParams(
        borderWidth=1, borderColor="#18283D"
    ),
    LegendParams=pe.LegendParams(show=False),
)
```

```r
chart <- Heatmap(
  data = matrix,
  x = "period",
  y = "feature",
  value = "intensity",
  domain = c(-1, 1),
  theme = "nocturne",
  VisualMapParams = VisualMapParams(
    min = -1, max = 1,
    InRangeParams = InRangeParams(
      color = list("#3182bd", "#F8FAFC", "#ef6a55")
    )
  ),
  ItemStyleParams = ItemStyleParams(
    borderWidth = 1, borderColor = "#18283D"
  ),
  LegendParams = LegendParams(show = FALSE)
)
```

## Actual interaction captures
![Discrete native-browser captures: initial, fill edit, theme edit, fresh reopen](../../../man/figures/visual-excellence-2/interaction-steps.gif)

This is a sequence of actual discrete browser captures, not interpolated animation. The live composition physically hovers/zooms and tests legend behavior. A named beta fill edit paints a new revision while its Heatmap companion stays unchanged. Explicit markers enable physical step30 selection. The selected identity survives a target-only Heatmap theme edit, public observed-state capture/save, and fresh browser reopen. Quiet marker-free Area click selection did not establish selection; do not transfer the explicit-marker result to it. The known hidden-series-next-update and lightweight zoom-retirement gaps are not repaired by this work.

## Concept targets — not implemented evidence
![Area design concepts only](../../../man/figures/visual-excellence-2/area-concept.png)
![Heatmap design concepts only](../../../man/figures/visual-excellence-2/heatmap-concept.png)

The concepts were generated with the built-in ImageGen tool: premium readable scientific Area/Matrix atlas, multiple themes, quiet controls, gradients and explicit missingness; illustrative shapes/cells only, no performance/scientific/readiness claim. Prompt briefs are retained in local engineering evidence. Generated labels/numbers have no scientific authority.

Not all concept cards are public capabilities. `Calendar`, `Radar`, `Tree`, and `Bar3D` have since become public constructors; this list records the concept-target exercise. General streamgraph baselines, normalized-area preparation, sign-split interval ribbons, supplied group separators, unified linked heatmap-cell identity, scalable2D matrix navigation, and scientific uncertainty workflows still need dedicated source-specific work or qualified supplied producer outputs. Explicit native options remain available; no separate constructor was added for every concept. No new scientific engine, renderer, registry or state machine.

## Run and compare
Use atlas.py / atlas.R with the installed package and these CSV fixtures. Python saves portable.vi archives and explicitly exports HTML; R saves.rds and HTML. The examples assert exact save/reopen options and supplied tables. Historical parent and new renders are shown in the main GALLERY. AutoPlots' maintained AreaPlot and Heatmap images informed visual review; no AutoPlots dependency or source modification and no calibrated superiority/effort claim.
