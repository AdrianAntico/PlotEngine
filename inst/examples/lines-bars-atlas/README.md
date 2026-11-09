> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Lines and bars

Create, customize, save, and reopen through the installed public R and Python packages. These are chart experiences. The tables are illustrative display fixtures.

The pictures labeled **concept** are design references. The pictures labeled **installed** are Chromium captures of HTML exported by this atlas.

![Lines concept reference](../../../man/figures/lines-bars-atlas/lines-supplied-concept.png)

![Bars concept reference](../../../man/figures/lines-bars-atlas/bars-supplied-concept.png)

Earlier generated references, also concepts: [lines-concept.jpg](../../../man/figures/lines-bars-atlas/lines-concept.jpg), [bars-concept.jpg](../../../man/figures/lines-bars-atlas/bars-concept.jpg), [prompt set](concept-prompts.json).

## Reproduce

From the repository root, with PlotEngine installed:

```sh
python inst/examples/lines-bars-atlas/atlas.py output-python
Rscript inst/examples/lines-bars-atlas/atlas.R output-r inst/examples/lines-bars-atlas
python inst/examples/lines-bars-atlas/linked.py linked-python
Rscript inst/examples/lines-bars-atlas/linked.R linked-r inst/examples/lines-bars-atlas
```

`atlas.py` and `atlas.R` build every pattern below, save an archive, reopen it, check the supplied columns, and export standalone HTML. Python reads with Polars and writes `.vi` archives. R reads with data.table and writes `.rds` archives. `linked.py` and `linked.R` keep two views on one identity and apply a named line edit to one view.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The chart client width is about 1400 or 370 in the Python export and the full viewport width in the R export. The browser runs reported no page errors. A corner sample of the dark R two-axis canvas is uniform because that sample sits in the margin; the screenshot shows the line, the bars, and both axes. Compact records of native series, axes, and supplied columns are in `browser-notes.json` beside the screenshots.

## What the defaults do

Two to six non-area lines label their series at the last supplied point. A viewport under 420 pixels hides those names and keeps the legend. One series stays quiet. `labels=FALSE` stays quiet. An explicit native `endLabel` of the same series length wins. Dense unkeyed lines omit permanent markers. Keyed selection targets and short series can keep them. Pure bar charts of at most 24 rows label values outside the bar. A bar chart that also has a line or scatter layer leaves automatic bar labels off. Explicit label settings win.

Missing line observations stay missing. `connectNulls` remains false. No sample is dropped, smoothed, or imputed. Uncertainty, ranks, totals, and scenario frames are whatever the table already contains.

## Lines

### Several series, names at the end

`Lines` of `alpha`, `beta`, and `gamma` on `signals.csv`. Nocturne. The missing alpha observation stays a gap. Desktop names sit at the line ends. At 390 pixels the names are hidden, the gap remains, and the range slider is available. A legend toggle for `beta` left alpha and gamma selected.

| Installed Python, desktop | Installed Python, 390px |
|---|---|
| ![Multiseries lines](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-comparison.png) | ![Multiseries lines, narrow](../../../man/figures/lines-bars-atlas/observed-python/narrow/line-comparison.png) |

R: [desktop](../../../man/figures/lines-bars-atlas/observed-r/desktop/line-comparison.png), [390px](../../../man/figures/lines-bars-atlas/observed-r/narrow/line-comparison.png).

### Compact sparkline cards

Three `Areas` in a `Display`, axes and toolbox hidden, `zoom=FALSE`, gradient fill. The alpha gap remains. These cards do not allocate a navigator.

![Installed sparkline cards](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-sparks.png)

R: [desktop](../../../man/figures/lines-bars-atlas/observed-r/desktop/line-sparks.png). At 390 pixels the board stacks to one column.

### Supplied interval band

`Areas` stacks the supplied `lower_edge` and `band_width`. A line layer draws the supplied `estimate`. The chart does not subtract or estimate the band. The legend names the estimate. Area edges stay unmarked.

![Installed supplied band](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-band.png)

The qualified interval painters remain `vi_compose` with `vi_interval` and `vi_uncertainty` in R. Python has no `vi_compose` equivalent in this atlas.

### Reference threshold and a literal event

A dashed `reference` layer is a supplied column, constant 50 in this fixture. The event chart places one `markPoint` on the supplied coordinate at row 30.

![Installed reference](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-reference.png)

![Installed event](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-event.png)

### Long series with overview navigation

`zoom=TRUE` on `beta`. Dispatching a range of 30–70 updated both the inside zoom and the slider.

![Installed navigation](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-navigation.png)

### Stepped supplied states and scenario controls

`state` is drawn with `step: 'end'` from the supplied column. It is a declared sequence, not a fitted time process.

`Evolution` on `scenarios.csv` uses `edition` as the time key and `scenario` as the scenario key. The control offers Steady and Shift. Before the change the visible states were 1, 1, 2, 2, 4. After selecting Shift they were 1, 2, 2, 4, 3, matching the Shift rows.

![Installed stepped states](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-step.png)

![Installed scenario player](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-scenarios.png)

### Linked small multiples

Three `Lines` share `ylim` 0–90, `keys='step'`, and one selection group. `triggerLineEvent` keeps the lines selectable without a marker on every point. Calling the same selection handler a canvas click uses selected step 0 on all three panels. A physical click on the scenario bars below is the pointer check.

![Installed linked lines](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-multiples.png)

### Mixed marks and two value axes

`line-mixed` draws alpha as a line and beta as bars on one axis, with zoom left off so the comparison is not a navigator demo. `line-axes` draws alpha as a line and the supplied `net` column as bars on a second axis labeled Net. Python uses `Lines(..., axis=1, theme='ink')`. R uses `vi_line(..., axis='right', theme='midnight')` because the high-level `Lines` / `Bars` call with a second axis fails the mapping check, and `vi_line` accepts `midnight` rather than `ink`.

![Installed Python, two axes](../../../man/figures/lines-bars-atlas/observed-python/desktop/line-axes.png)

![Installed R, two axes](../../../man/figures/lines-bars-atlas/observed-r/desktop/line-axes.png)

Alpha still has one missing observation. Net keeps its supplied range, about −20 to 16.

## Bars

Supplied category order is Orion, Helios, Cascade, Nova, Terrace, Aster, Lumen, Aquila. The package does not rank or rescale these columns.

### Horizontal ranked comparison

![Installed ranked bars](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-ranked.png)

Values read 92, 78, 64, 49, 38, 28, 17, 12. `yAxis.inverse` puts the first supplied row at the top.

### Grouped and stacked components

![Installed grouped bars](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-grouped.png)

![Installed stacked bars](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-stacked.png)

`a` and `b` are both supplied. The stack is their sum only because both components are drawn. The chart does not audit that sum.

### Signed values

![Installed diverging bars](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-diverging.png)

The `change` column is 45, 28, −38, −22, 36, −12, 19, −6. A silent mark line sits on zero.

### Waterfall from supplied endpoints

Columns `anchor`, `gain`, `drop`, and `total` are stacked as supplied. Empty cells stay empty. Start is a total of 40 from anchor 0. Gain floats at anchor 40 with magnitude 18. Drop floats at anchor 46 with magnitude 12, drawn as a positive segment of that supplied magnitude. Close is a total of 46.

![Installed waterfall](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-waterfall.png)

Python can rename those series in native options. R refuses a native series `name` on this chart because name is structural there, so the R legend keeps `gain`, `drop`, and `total`.

### Lollipop and supplied ranges

Python encodes column `a` as a thin bar and again as a scatter at the same values. R requires distinct output names, so the example copies `a` into `supplied_mark` and scatters that alias. The numbers match `a`.

![Installed lollipop](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-lollipop.png)

`ranges.csv` supplies `origin`, `reach`, and `end` as literals. Python draws a transparent origin, a reach segment, and dots at both origin and end. R scatters `end` only, because a second layer on `origin` repeats an output name.

![Installed Python range](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-range.png)

![Installed R range](../../../man/figures/lines-bars-atlas/observed-r/desktop/bar-range.png)

### Progress against an explicit domain

Horizontal bars use a value domain of 0 to 100. In R that domain is `x_min` / `x_max`, the physical value axis after orientation. `y_min` / `y_max` on a horizontal `Bars` chart land on the category axis. The background track and labels show the supplied percentages: 78, 62, 45, 88, 30, 71, 55, 42.

![Installed Python progress](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-progress.png)

![Installed R progress](../../../man/figures/lines-bars-atlas/observed-r/desktop/bar-progress.png)

### Nested scenario comparison

Steady amounts are 20, 24, 24, 31, 28. Shift amounts are 12, 18, 30, 22, 26. Both panels share a selection group on `step`. A pointer click on Steady step 3 selected that same identity on both panels.

![Installed scenario bars](../../../man/figures/lines-bars-atlas/observed-python/desktop/bar-scenarios.png)

## Save, reopen, and a later edit

The atlas save loop reopened every archive in the same process and compared the supplied tables. A separate fresh process then opened the multiseries line archive, changed the theme to Aurora, set the alpha line width to 4, saved, and opened that archive again. The reopened chart had 96 rows, one missing alpha, first alpha 30, theme Aurora, and alpha width 4. The chart that was opened and not assigned the edit kept its previous line width. R reported the same row count, the same missing alpha, width 4, and theme `aurora@1.0`.

```python
chart = vi.Lines(data=observations, x="step", y=["alpha", "beta"], theme="nocturne")
chart = chart.customize(series="alpha", line_width=4, show_symbol=True)
chart.save("signals.vi")
```

```r
chart <- Lines(data=observations, x="step", y=c("alpha", "beta"), theme="nocturne")
chart <- vi_customize(chart, series="alpha", line_width=4, show_symbol=TRUE)
vi_save(chart, "signals.rds")
```

## Concept and installed output

The line concept is a dark operations board: many glowing series, sparkline cards, a bar-and-line panel, and also gauges and particles. The installed atlas covers the line, band, sparkline, event, overview, and mixed-axis patterns with the existing constructors. It does not reproduce gauges, donuts, or particle decoration.

The bar concept is a four-up of vertical, horizontal, stacked, and grouped bars, including a hover tooltip. The installed atlas adds signed bars, a supplied waterfall, lollipops, ranges, progress domains, and scenario panels. Tooltips are the native axis tooltip. The static captures do not show a hover card.

R chart titles include `Source: unspecified; currentness: unknown` when the fixture has no source metadata. Python titles in this atlas do not add that line. R ink progress bars are darker and carry the theme texture. Python ink progress bars are flat.

Adaptive range navigation still appears when a long series is narrow, and when a bar layer makes the spacing rule treat a wide mixed chart as crowded. Sparklines, the two-axis example, the mixed example, and the small multiples pass `zoom=FALSE` so those patterns stay compact. `line-navigation` is the chart that asks for the slider.

## Composition notes for a later layout pass

`Display` already places charts in equal columns and stacks `.vi-board` to one column at a max width of 650 pixels. Tabs and World already nest views. Native media can tighten a grid and a legend for one chart. This atlas does not add an asymmetric grid grammar, a second renderer, or a new theme registry.

What these concepts ask for next, and what is not built here:

- A board cell that spans more than one equal column, so a main series and a column of sparklines share one surface without hand-sized HTML.
- Header fitting when a title, a provenance line, and several series names compete. The narrow multiseries chart wraps its title and hides end labels. That is the current behavior, and it does not solve an explicit multi-line title.
- A reserved right margin in R for end labels. Python sets `grid.right` to 120 for a short comparison and 28 under 420 pixels. R keeps the theme outer bounds and only hides the names on the existing 420-pixel rule.
- Horizontal R domains belong on `x_min` / `x_max`. High-level `Lines` and `Bars` still cannot host a second value axis. `vi_line` and `vi_bar` can, on the named-constructor theme set.
- A physical click on a quiet line is a thin target even with `triggerLineEvent`. The linked bar panels are the reliable pointer target in this atlas.

Points, scatter, and bubble now have the same kind of atlas: [points](../points-atlas).
