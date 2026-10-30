# Part to whole and progress

Create, customize, save, and reopen through the installed public R and Python packages. These are chart experiences. The tables are illustrative display fixtures. A slice label prints the supplied name and the supplied value. The charts do not compute a share, a total, a conversion rate, or a gauge target.

## Reproduce

From the repository root, with VisualizationIntelligence installed:

```sh
python inst/examples/part-whole-atlas/atlas.py output-python
Rscript inst/examples/part-whole-atlas/atlas.R output-r inst/examples/part-whole-atlas
python inst/examples/part-whole-atlas/reopen.py output-python output-python
Rscript inst/examples/part-whole-atlas/reopen.R output-r output-r
```

`atlas.py` and `atlas.R` build the patterns below, save an archive, reopen it, check the supplied values, and export standalone HTML. Python reads with Polars and writes `.vi` archives. R reads with data.table and writes `.rds` archives. A second process then opens the donut, changes its theme to Editorial, and saves that result. The rose in Python, and the ordered funnel in R, stay on their original themes.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The chart client width is about 1400 or 370 in the Python export and the full viewport width in the R export. Full charts are 460 pixels tall. The compact level gauge is 300. The browser runs reported no page errors. Compact records of series, labels, and interactions are in `browser-notes.json` beside the screenshots.

## What the defaults do

Pie, donut, rose, funnel, and gauge do not share one coat of paint. Slice and stage colors are the theme palette as solid colors, with a gap in the theme paper. Gradient fills are not used on these charts, because a vertical blend washes out neighboring categories. Hatching is off on these charts. An explicit native `aria.decal.show` still wins, and Cartesian bars keep their own default.

Up to six slices hide the legend and label each slice outside with `{b}` and `{c}`. More than six slices keep a scroll legend and let overlapping outside labels hide. A hole from 0 to 90 is the inner radius; 58 is the donut in this atlas. The outer radius stays 72%. A rose is `radius` or `area` and keeps that outer radius. There is no center total.

Below 420 pixels, pie and donut labels move inside and show the supplied value, and the scroll legend stays on so the names remain. A rose keeps outside name-and-value labels at that width, because inside labels on short petals pile up at the center, and turns the legend on as well. The heading and the scientific subtitle wrap to 240 pixels so they clear the save icon.

Funnel and gauge are R constructors. Python has `Pie` and no funnel or gauge constructor. Funnel `sort = "none"` keeps the supplied stage order, including a stage that is larger than the one above it. `sort = "descending"` is a display order; the data array stays in the supplied order. Stage labels sit to the right of the funnel and print the supplied name and value. A narrow funnel keeps those outside labels, because the theme ink is for the paper beside the slices, and lowers the first stage so the wrapped subtitle stays clear. A minimum display size of 8% keeps a tiny stage visible. The labeled value stays the supplied number.

A gauge draws one supplied indicator on the caller's `min` and `max`. The value has to sit inside that domain. The detail prints `{value}` with no percent sign and no entrance animation, so the number on screen is the supplied value immediately. Tick labels are display marks of that same domain. Several rows are a board of independent gauges. The atlas draws one gauge per row.

R `Pie` refuses a missing slice value. Python keeps a missing value on the slice. A zero slice is a supplied empty share: it has no arc, and the legend or the tooltip still carries the name and the 0.

## Supplied channel values

`shares.csv` is TV 42, Video 28, Search 18, Social 9, Direct 6. Studio. Five slices, so the legend stays hidden. The desktop tooltip at data index 1 reads Video, 28. The default picture is the chart before that tooltip.

| Installed Python, desktop | Installed Python, tooltip |
|---|---|
| ![Supplied channel values](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-shares.png) | ![Video tooltip](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-shares-tip.png) |

At 390 pixels the values move inside the slices and the legend names them. [Narrow](../../../man/figures/part-whole-atlas/observed-python/narrow/pie-shares.png). R is the same fixture: [desktop](../../../man/figures/part-whole-atlas/observed-r/desktop/pie-shares.png), [390px](../../../man/figures/part-whole-atlas/observed-r/narrow/pie-shares.png).

## Donut

`donut.csv` is North America 48, Europe 31, Asia Pacific 22, Other 7. Nocturne. The hole is 58 and the outer radius is 72%.

![Installed Nocturne donut](../../../man/figures/part-whole-atlas/observed-python/desktop/donut.png)

R: [desktop](../../../man/figures/part-whole-atlas/observed-r/desktop/donut.png). [390px](../../../man/figures/part-whole-atlas/observed-python/narrow/donut.png).

A fresh process reopens the donut, applies Editorial, and keeps the four supplied values and the 58% hole. The paper gap follows the new theme.

![Reopened donut on Editorial](../../../man/figures/part-whole-atlas/observed-python/desktop/donut-reopened.png)

## Many slices, including a zero

`many.csv` has nine supplied values. Hold is 0. Editorial. The scroll legend names every slice, including Hold. The desktop tooltip at data index 8 reads Hold, 0. Hiding Hold in the legend removes that slice from the drawing and leaves the other supplied values in place.

| Installed, desktop | Hold tooltip | Hold hidden |
|---|---|---|
| ![Nine slices, Hold is zero](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-many.png) | ![Hold tooltip](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-many-tip.png) | ![Hold hidden](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-many-hidden.png) |

At 390 pixels the visible slices show their values inside, and the legend pages. Neighboring thin slices can crowd those numbers. [Narrow](../../../man/figures/part-whole-atlas/observed-python/narrow/pie-many.png).

## Rose

`rose.csv` is Q1 12, Q2 28, Q3 19, Q4 35, Q5 8. Copper. Radius rose, outer radius 72%.

![Installed quarter rose](../../../man/figures/part-whole-atlas/observed-python/desktop/rose.png)

At 390 pixels the name and value stay outside and the legend is on. [Narrow](../../../man/figures/part-whole-atlas/observed-python/narrow/rose.png). R: [desktop](../../../man/figures/part-whole-atlas/observed-r/desktop/rose.png).

## Native colors

Ink, with an explicit color list and a border of `#1C1917`. The native colors and the native border win over the theme palette and the paper gap.

![Native slice colors](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-native.png)

## Aurora slices

`aurora.csv` is Owned 36, Partner referral 21, Field 14.

![Installed Aurora pie](../../../man/figures/part-whole-atlas/observed-python/desktop/pie-aurora.png)

## Supplied stage order

R only. `stages.csv` is Inquire 40, Qualify 70, Propose 25, Commit 55. Aurora, `sort = "none"`. Qualify stays under Inquire even though 70 is larger than 40. The desktop tooltip at data index 1 reads Qualify, 70.

| Installed, supplied order | 390px |
|---|---|
| ![Supplied stage order](../../../man/figures/part-whole-atlas/observed-r/desktop/funnel-order.png) | ![Narrow supplied stage order](../../../man/figures/part-whole-atlas/observed-r/narrow/funnel-order.png) |

The same values with `sort = "descending"` draw Qualify, Commit, Inquire, Propose. Ink. The stored row order is still Inquire, Qualify, Propose, Commit.

![Descending display order](../../../man/figures/part-whole-atlas/observed-r/desktop/funnel-sort.png)

## Supplied gauge domain

R only. `gauges.csv` supplies the indicator and the domain. Temperature is -12 on -40 to 60. Editorial. The detail is -12. The desktop tooltip reads Temperature, -12.

| Installed temperature | Tooltip |
|---|---|
| ![Supplied temperature](../../../man/figures/part-whole-atlas/observed-r/desktop/gauge-temperature.png) | ![Temperature tooltip](../../../man/figures/part-whole-atlas/observed-r/desktop/gauge-temperature-tip.png) |

[390px](../../../man/figures/part-whole-atlas/observed-r/narrow/gauge-temperature.png). Load is 62 on 0 to 80, Copper: [desktop](../../../man/figures/part-whole-atlas/observed-r/desktop/gauge-load.png). Level is 18 on 0 to 40, Aurora, height 300, toolbox hidden: [desktop](../../../man/figures/part-whole-atlas/observed-r/desktop/gauge-level.png).

## Limits that remain

- A zero-angle slice has no arc. The legend and the tooltip carry it.
- More than six slices rely on the legend for names. Outside labels hide when they overlap.
- At 390 pixels, neighboring thin slices can crowd the inside numbers.
- R `Pie` refuses a missing value. Python preserves it.
- Python has no `Funnel` or `Gauge` constructor.
- Cartesian bars still use the library hatching default. These charts turn hatching off for themselves.
- Gauge tick count is a display of the supplied domain. It is not an estimated statistic.
- Box medians, histogram label intervals, and single-series legends on other families are outside this atlas.
