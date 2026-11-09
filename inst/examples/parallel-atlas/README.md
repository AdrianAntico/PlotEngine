> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Parallel coordinates

Create, customize, save, and reopen through the installed public R package. These are chart experiences. The tables are illustrative coordinate fixtures. Each axis prints one supplied variable on that variable's own range. The charts do not compute a shared scale, a normalization, a mean, a correlation, or a probability.

`Parallel()` is the public chart. `vi_parallel()` remains the lower-level constructor. There is no matching Python constructor.

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/parallel-atlas/atlas.R output-r inst/examples/parallel-atlas
Rscript inst/examples/parallel-atlas/reopen.R output-r output-r
```

`atlas.R` reads the CSV fixtures with data.table, draws with `Parallel`, applies one of the six designs, saves an `.rds` archive, reopens it, checks the supplied coordinates, and exports HTML. A second process opens the Studio chart, applies Aurora, and saves that result. The saved chart contains the package tooltip, so that theme change calls `vi_config(trust = TRUE)`.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. Each panel is 560 pixels tall. The browser run reported no page errors. Compact records of axes, coordinates, and interactions are in `browser-notes.json` beside the screenshots.

```r
obs <- data.table::fread("inst/examples/parallel-atlas/small.csv")
chart <- Parallel(
  obs, c("alpha", "beta", "gamma"), id = "id",
  title = "Supplied coordinates", design = "studio", height = 560
)
vi_save(chart, "coordinates.rds")
```

`labels` names the axes. It is not the series-label switch. `line_width` and `opacity` stay at the caller's values. A native axis `min`, `max`, or `scale` merges after the theme and keeps the generated axis name. `vi_parallel(native = list(parallelAxis = ...))` still replaces the whole axis array.

## What the defaults do

Each axis uses the supplied column and its own display range. `scale` is on for a designed axis, so a positive column is not forced through zero. That setting is display geometry. It is not an analytical bound, and the constructor does not write a numeric minimum or maximum from the data. An explicit native minimum, maximum, or `scale = FALSE` wins.

Line weight follows how many lines share that series: up to 8 lines use width 2.25 and opacity 0.9, up to 24 use 1.7 and 0.62, up to 80 use 1.2 and 0.4, and denser series use 1 and 0.22. A grouped series uses its own row count. The caller's `line_width` and `opacity` replace that rule. Emphasis thickens a line only when the series has no emphasis of its own. Lines stay straight. Series color follows the theme palette, so a per-series color is left unset.

The subtitle reads "Each axis keeps its supplied range." Hover prints the series, the row identity, and each supplied coordinate. A zero is printed. A missing coordinate is refused before a line can bridge it. Below 420 pixels the heading wraps, a single series keeps its legend hidden, and a long axis name breaks onto more than one line under the axis. The stored axis name stays the supplied label. The narrow string is only the media label.

## Supplied coordinates

`small.csv` is four rows. Alpha is 0, 0.25, 0.5, 1. Beta is 2.5, 1.5, 3, 0. Gamma is 12, 40, 8, 20. Studio.

![Installed Studio coordinates](../../../man/figures/parallel-atlas/observed-r/desktop/small-studio.png)

Hover on row C reads `Supplied ensemble · C`, then alpha 0.5, beta 3, and gamma 8.

![Row C tooltip](../../../man/figures/parallel-atlas/observed-r/desktop/small-studio-tip.png)

Dragging the alpha axis emphasizes the line inside that band and fades the other three. The band is the native one-axis brush. It is not stored, and it is not linked to another chart.

![Alpha brush](../../../man/figures/parallel-atlas/observed-r/desktop/small-studio-brush.png)

At 390 pixels the three short names and the zero ticks stay visible. Gamma's smallest supplied value is 8, and the axis is not pinned to zero.

![Narrow Studio coordinates](../../../man/figures/parallel-atlas/observed-r/narrow/small-studio.png)

A fresh process reopens the chart, applies Aurora, and keeps alpha, beta, and gamma, including both zeros. The axis minimum stays unset.

![Reopened coordinates on Aurora](../../../man/figures/parallel-atlas/observed-r/desktop/small-reopened.png)

## Cohorts

`cohorts.csv` is North (three rows) and South (five rows). South's second cost is 0. Copper. The two series keep their names. Neither series paints its own line color, so the theme colors them.

![Installed Copper cohorts, including cost 0](../../../man/figures/parallel-atlas/observed-r/desktop/cohorts-copper.png)

Hiding South leaves the three North lines. The axes refit to the visible lines. The saved table still contains South, including the cost of 0.

![North lines after hiding South](../../../man/figures/parallel-atlas/observed-r/desktop/cohorts-copper-north.png)

At 390 pixels the mass, speed, and cost names stay readable, and the zero cost stays on its axis.

![Narrow Copper cohorts](../../../man/figures/parallel-atlas/observed-r/narrow/cohorts-copper.png)

## Long axis names

`long.csv` uses the labels "North Atlantic winter station," "Coastal archive notebook," and "Quarterly holding desk." The second notes value is 0. Editorial. On a wide frame the three names sit above the axes in full.

![Wide long axis names](../../../man/figures/parallel-atlas/observed-r/desktop/long-editorial.png)

Below 420 pixels the same words break under the axes. The stored name remains the full supplied label.

![Narrow long axis names](../../../man/figures/parallel-atlas/observed-r/narrow/long-editorial.png)

## Independent ranges and a repeated coordinate

`ranges.csv` is share 0 to 1, count 10 to 2500, and delta -2 to 4.5. Aurora. Share's 0 and delta's 0 sit on their own axes. Count's smallest supplied value is 10. The drawing engine can still print a 0 tick while padding a wide positive axis. The line for 10 stays above that tick.

![Installed Aurora ranges](../../../man/figures/parallel-atlas/observed-r/desktop/ranges-aurora.png)

![Narrow Aurora ranges](../../../man/figures/parallel-atlas/observed-r/narrow/ranges-aurora.png)

`flat.csv` repeats level 2 on every row. Score is 1, 4, 0, 3. Nocturne. The four lines meet at 2. The display spreads that repeated coordinate across a small interval, about 1 to 3, so the meeting point stays visible. The stored level values stay 2.

![Repeated level on Nocturne](../../../man/figures/parallel-atlas/observed-r/desktop/flat-nocturne.png)

## Dense coordinates

`many.csv` is 40 rows and five axes. Column `c` is 0 when the row number is a multiple of 4. Ink. Forty lines use width 1.2 and opacity 0.4.

![Forty supplied lines](../../../man/figures/parallel-atlas/observed-r/desktop/many-ink.png)

At 390 pixels the five short names stay visible, including the zeros on `c` and the negative values on `e`.

![Narrow dense coordinates](../../../man/figures/parallel-atlas/observed-r/narrow/many-ink.png)

## Limits

- Python `Parallel` is the same supplied-axis call as R `Parallel`.
- A missing coordinate is refused. The native lines would otherwise bridge the gap.
- No shared scale, normalization, mean, correlation, or probability is computed.
- A zero is drawn and can be printed only when that zero was supplied.
- Designed axes turn `scale` on so a positive column is not forced through zero. A wide positive axis can still show a padding 0 tick. Count's supplied minimum stays 10.
- A repeated coordinate is drawn inside a small display expansion. Level stays 2 in the table while the ticks spread around it.
- Hiding a legend series refits the axes to the lines that remain. The hidden rows stay in the table.
- The axis drag is the native one-axis brush. It is not persisted, and it is not linked across charts. Axis reorder is not persisted.
- Below 420 pixels a long axis name breaks under the axis. The lowest tick can sit close to that name. The stored axis name stays the supplied label.
- On a 390-pixel frame the cohort legend shares the subtitle row. Both stay readable.
- Hover on this dataset series uses the canvas. The native tip action does not resolve a point.
- A saved chart contains the package tooltip. Changing its theme later calls `vi_config(trust = TRUE)`.
- `vi_parallel(native = list(parallelAxis = ...))` replaces the axis array. `Parallel(native = ...)` merges fields and keeps the generated name unless the native axis sets one.
