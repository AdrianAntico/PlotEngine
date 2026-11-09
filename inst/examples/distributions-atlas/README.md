> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Distributions and statistical views

Create, customize, save, and reopen through the installed public R and Python packages. These are chart experiences. The tables are illustrative display fixtures. Nothing in this atlas estimates a density, a quantile, a fit, a tail probability, or an area under a curve.

The picture labeled **concept** is a design reference. The pictures labeled **installed** are Chromium captures of HTML exported by this atlas.

![Distributions concept reference](../../../man/figures/distributions-atlas/distributions-supplied-concept.jpg)

## Reproduce

From the repository root, with PlotEngine installed:

```sh
python inst/examples/distributions-atlas/atlas.py output-python
Rscript inst/examples/distributions-atlas/atlas.R output-r inst/examples/distributions-atlas
python inst/examples/distributions-atlas/reopen.py output-python output-python
Rscript inst/examples/distributions-atlas/reopen.R output-r output-r
```

`atlas.py` and `atlas.R` build every pattern below, save an archive, reopen it, check the supplied columns, and export standalone HTML. Python reads with Polars and writes `.vi` archives. R reads with data.table and writes `.rds` archives. A second process then opens one archive, changes its theme, and saves that result without changing the other chart.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The chart client width is about 1400 or 370 in the Python export and the full viewport width in the R export. Full charts are 460 pixels tall. Compact summaries are 240. The browser runs reported no page errors. Compact records of series, axes, and interactions are in `browser-notes.json` beside the screenshots.

## What the defaults do

Histograms, boxes, densities, and diagnostics do not share one coat of paint.

A Python histogram of supplied category counts draws touching bars, drops the ordinary bar cap, and uses a flat top edge. One missing count stays missing. An R histogram draws each supplied lower, upper, count, and closure at its own numeric width, with the count axis starting at 0. The fill is lighter toward the top of each bar and solid at the baseline. A native color replaces that fill.

A density is a quiet filled curve: no point markers, line width 2.5, and a translucent solid fill. Python area opacity is 0.30. R area opacity is 0.28. Python `Distribution(group=)` overlays one supplied curve per cohort. R `vi_distribution` refuses a group column, so a second curve is a separate chart. `vi_distribution` does not apply a theme by itself; the R atlas calls `vi_design_apply` afterward.

Boxes draw the five supplied numbers as a translucent quartile (alpha 0.48) with an opaque theme border. The series name is `Supplied summary`. R can add a second series, `Supplied outliers`, for supplied outlier rows. Python `Boxes` has no outlier argument. A compact chart is 240 pixels tall, with value labels and the toolbox turned off in this atlas.

Residual coordinates stay points. A dashed line at 0 is the residual origin, the constant zero, so the cloud is read against that origin. The axis is padded just enough to include 0 and every finite residual, then snapped outward to two significant figures so the label is a short decimal. That pad is display space. It is not an interval. A caller `min` or `max` wins and is not snapped. Calibration and ROC are lines of width 2.25. The unit square is used only when every finite supplied coordinate is already inside it. No area is drawn under a ROC, and no identity line is added unless the caller passes one.

Quantile pairs stay points at 12 pixels with a paper stroke. A native `symbolSize` passed through `vi_customize` replaces 12.

## Supplied category counts

`counts.csv` has six bins. The count at `6-8` is missing and stays missing. Nocturne. The desktop tooltip at data index 2 reads the `4-6` count, 18. The default picture is the chart before that tooltip.

| Installed Python, desktop | Installed Python, tooltip |
|---|---|
| ![Supplied category counts](../../../man/figures/distributions-atlas/observed-python/desktop/hist-counts.png) | ![Count tooltip](../../../man/figures/distributions-atlas/observed-python/desktop/hist-counts-tip.png) |

At 390 pixels some category names are omitted. The bars and the in-bar counts remain. [Narrow](../../../man/figures/distributions-atlas/observed-python/narrow/hist-counts.png).

## Supplied bin widths

R only. `bins.csv` supplies lower, upper, count, and closure. Studio. Adjacent bins touch, including a wide short last bin. The count axis starts at 0. The same tooltip action, data index 2, is the second picture.

| Installed R, desktop | Installed R, tooltip |
|---|---|
| ![Supplied bin widths](../../../man/figures/distributions-atlas/observed-r/desktop/hist-width.png) | ![Width tooltip](../../../man/figures/distributions-atlas/observed-r/desktop/hist-width-tip.png) |

[390px](../../../man/figures/distributions-atlas/observed-r/narrow/hist-width.png). Ink with a native color `#B4532A`: [Python](../../../man/figures/distributions-atlas/observed-python/desktop/hist-native.png), [R](../../../man/figures/distributions-atlas/observed-r/desktop/hist-native.png). The R native border `#1C1917` wins over the paper stroke.

## Two supplied curves

Python. `densities.csv` has North and then South, 22 rows, all ordinates at least 0. Aurora. Both fills stay at opacity 0.30. A legend toggle hid `South / y`. North stayed selected. The first picture is before that toggle.

![Installed grouped curves](../../../man/figures/distributions-atlas/observed-python/desktop/density-groups.png)

![Installed grouped curves after hiding South](../../../man/figures/distributions-atlas/observed-python/desktop/density-groups-hidden.png)

R draws one curve per chart. Editorial North, with the supplied threshold at 4.2 and the supplied tail band from 4.8 to 6, both from `marks.csv`:

![Installed supplied tail](../../../man/figures/distributions-atlas/observed-r/desktop/density-tail.png)

Aurora South is a second chart: [desktop](../../../man/figures/distributions-atlas/observed-r/desktop/density-south.png).

## Five-number summaries

`boxes.csv` has North, South, East, and West. The five numbers are the plotted geometry. Python is Ink and has no outlier series.

![Installed Python summaries](../../../man/figures/distributions-atlas/observed-python/desktop/boxes.png)

R is Copper and adds `outliers.csv`: North 52 and West -2. A legend toggle hid `Supplied outliers`. The summaries stayed. The second picture is after that toggle.

![Installed R summaries and outliers](../../../man/figures/distributions-atlas/observed-r/desktop/boxes.png)

![Installed R summaries after hiding outliers](../../../man/figures/distributions-atlas/observed-r/desktop/boxes-outliers-hidden.png)

Compact Nocturne, height 240: [Python](../../../man/figures/distributions-atlas/observed-python/desktop/boxes-compact.png), [R](../../../man/figures/distributions-atlas/observed-r/desktop/boxes-compact.png).

## Residuals, calibration, ROC, and quantile pairs

Residuals come from `residuals.csv`. One residual, at fitted 2.2, is missing. The dashed line is y = 0. The displayed lower label is `-0.48`. The stored pad is `-0.48` to `0.61`, which still contains 0 and every finite residual. Studio in Python, Nocturne in R.

![Installed Python residuals](../../../man/figures/distributions-atlas/observed-python/desktop/residuals.png)

R: [desktop](../../../man/figures/distributions-atlas/observed-r/desktop/residuals.png). The R subtitle from the diagnostic constructor still says that no reference line was estimated. The atlas title states that the dashed line is the origin.

Calibration and ROC coordinates in the CSVs already lie on the unit square, so both axes run from 0 to 1. The dashed segment is the row `Supplied diagonal` in `marks.csv`, from (0, 0) to (1, 1). The visible label is `Diagonal`, placed on the segment. Copper calibration and Editorial ROC in Python:

![Installed calibration](../../../man/figures/distributions-atlas/observed-python/desktop/calibration.png)

![Installed ROC](../../../man/figures/distributions-atlas/observed-python/desktop/roc.png)

R: [calibration](../../../man/figures/distributions-atlas/observed-r/desktop/calibration.png), [ROC](../../../man/figures/distributions-atlas/observed-r/desktop/roc.png).

Quantile pairs are supplied. Python `qq-gap.csv` leaves one observed value missing at position 0.8. Copper. R `qq.csv` is complete. Studio.

![Installed Python quantile pairs](../../../man/figures/distributions-atlas/observed-python/desktop/qq.png)

R: [desktop](../../../man/figures/distributions-atlas/observed-r/desktop/qq.png).

## Save, reopen, and a later edit

The atlas save loop reopened every archive in the same process and compared the supplied tables. A separate fresh process then opened the Python grouped curves, changed the theme to Editorial, and saved that archive again. Both fills stayed at opacity 0.30. The unedited boxes kept their five numbers. The R process opened the variable-width histogram, changed the theme to Aurora, and left the bin geometry and the unrelated boxes unchanged.

![Installed reopened curves](../../../man/figures/distributions-atlas/observed-python/desktop/density-reopened.png)

R: [reopened histogram](../../../man/figures/distributions-atlas/observed-r/desktop/hist-reopened.png).

```python
chart = vi.Distribution(counts, "bin", "count", kind="histogram", theme="nocturne")
chart = chart.customize(theme="editorial")
chart.save("counts.vi")
```

```r
chart <- Histogram(bins, "lower", "upper", "count", ClosureVar="closure", design="studio")
chart <- vi_customize(chart, theme="aurora")
vi_save(chart, "bins.rds")
```

## Limits that remain

Python histograms are category bars of supplied counts. They do not draw numeric widths. R histograms do. Python `Boxes` does not take outliers. Density opacity differs by language, 0.30 and 0.28. R `vi_distribution` refuses multiple groups and does not select a theme on its own. A narrow category axis can hide some bin names while the bars remain. Histogram fills are lighter at the top of each bar. The residual origin and its short axis pad are presentation; they are not a fit and not an interval. The diagnostic constructor subtitle is unchanged and still says that no reference line was estimated. The unit square appears only for coordinates that already lie inside it. No density, quantile, test, tail probability, or curve area is computed.

The layout and grid sprint is not started.

[Family coverage](../visual-excellence/FAMILY-COVERAGE.md)
