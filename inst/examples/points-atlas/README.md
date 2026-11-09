> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Points, scatter, and bubble

Create, customize, save, and reopen through the installed public R and Python packages. Bubble size is a column on `Points`. These are chart experiences. The tables are illustrative display fixtures.

The picture labeled **concept** is a design reference. The pictures labeled **installed** are Chromium captures of HTML exported by this atlas.

![Points concept reference](../../../man/figures/points-atlas/points-supplied-concept.jpg)

## Reproduce

From the repository root, with PlotEngine installed:

```sh
python inst/examples/points-atlas/atlas.py output-python
Rscript inst/examples/points-atlas/atlas.R output-r inst/examples/points-atlas
python inst/examples/points-atlas/reopen.py output-python output-python
Rscript inst/examples/points-atlas/reopen.R output-r output-r
```

`atlas.py` and `atlas.R` build every pattern below, save an archive, reopen it, check the supplied columns, and export standalone HTML. Python reads with Polars and writes `.vi` archives. R reads with data.table and writes `.rds` archives. A second process then opens the cloud archive, changes the theme to Editorial, sets the symbol size to 18, and saves that result.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The chart client width is about 1400 or 370 in the Python export and the full viewport width in the R export. Every chart container in these captures is 460 pixels tall. The browser runs reported no page errors. Compact records of native series, axes, encodings, and interactions are in `browser-notes.json` beside the screenshots.

## What the defaults do

A pure `Points` chart draws circles at 12 pixels with a 1-pixel stroke in the theme paper, so the rim matches studio, nocturne, editorial, aurora, copper, and ink. Hover emphasis scales the mark to 1.45. Overlapping labels hide. Both value axes use scale, so a cloud is not forced through zero; an explicit minimum, maximum, or native scale still wins. The tooltip uses a crosshair. A scatter layer on a bar or line chart keeps its own symbol size and does not turn that chart's axis into a scatter scale.

Charts of at most 48 rows in a series set mark opacity to 1. ECharts otherwise paints an unset scatter opacity at 0.8, including a 12-point chart. A pure scatter whose series is longer than 48 rows uses opacity 0.8 and still draws every row. A native `itemStyle.opacity` wins. There is no sampling and no `large` mode unless a native option asks for it.

`color_by` builds a visible `vi-color` scale. A numeric column is a continuous ramp from the theme unless `color_scale` or an explicit palette is supplied. Categories keep appearance order. Eight or fewer categories sit on a horizontal bar; more than eight use a vertical rail. `size_by` builds a hidden `vi-size` scale and maps the supplied column linearly onto pixel diameters, 6 to 24 unless `size_range` is set. `color_limits` and `size_limits` are the displayed domains. The size column is used as given: a caller who wants area encoding supplies an already transformed column. `label_by` shows labels when the series has at most 24 rows, and a viewport under 420 pixels hides them when the series has more than 8 rows and `labels` was not forced on.

`group` with `color_by`, `size_by`, or `label_by` is refused. Grouped points keep one series per cohort, scatter scale, and the paper stroke. Python names those series `East / y`. R names them `East`, `West`, and `North`.

## Supplied cloud

`observations.csv` has 60 rows. One `y` is missing and stays missing. `connectNulls` stays false. Nocturne. `zoom=FALSE`, so this chart does not add the line-and-bar navigator.

| Installed Python, desktop | Installed Python, 390px |
|---|---|
| ![Supplied cloud](../../../man/figures/points-atlas/observed-python/desktop/point-cloud.png) | ![Supplied cloud, narrow](../../../man/figures/points-atlas/observed-python/narrow/point-cloud.png) |

R: [desktop](../../../man/figures/points-atlas/observed-r/desktop/point-cloud.png), [390px](../../../man/figures/points-atlas/observed-r/narrow/point-cloud.png).

## Cohorts

The same table grouped by `cohort`. Editorial. All three series start visible. A legend toggle hid `West / y` in Python and `West` in R; East and North stayed selected. The default picture is the chart before that toggle. The second picture is after it.

![Installed cohorts](../../../man/figures/points-atlas/observed-python/desktop/point-groups.png)

![Installed cohorts after hiding West](../../../man/figures/points-atlas/observed-python/desktop/point-groups-hidden.png)

R: [desktop](../../../man/figures/points-atlas/observed-r/desktop/point-groups.png), [West hidden](../../../man/figures/points-atlas/observed-r/desktop/point-groups-hidden.png). The R title also carries `Source: unspecified; currentness: unknown` because this fixture passes no source metadata.

## Score and mass

Aurora. Color is the supplied `score` on a horizontal scale from 0 to 10. Size is the supplied `mass` on a hidden scale from 0 to 16. One missing `y` and one missing `mass` remain in the table. The series has no flat `itemStyle.color`; the color scale paints the marks.

![Installed score and mass](../../../man/figures/points-atlas/observed-python/desktop/point-bubble.png)

R: [desktop](../../../man/figures/points-atlas/observed-r/desktop/point-bubble.png), [390px](../../../man/figures/points-atlas/observed-r/narrow/point-bubble.png). At 390 pixels the horizontal color bar stays horizontal and shortens.

## Twelve labels

`labels.csv` has the ids `n1` through `n12`. Copper. Desktop shows every id. At 390 pixels the ids are hidden and the twelve points remain. Mark opacity in the saved option is 1.

| Installed Python, desktop | Installed Python, 390px |
|---|---|
| ![Twelve labels](../../../man/figures/points-atlas/observed-python/desktop/point-labels.png) | ![Twelve labels, narrow](../../../man/figures/points-atlas/observed-python/narrow/point-labels.png) |

R: [desktop](../../../man/figures/points-atlas/observed-r/desktop/point-labels.png), [390px](../../../man/figures/points-atlas/observed-r/narrow/point-labels.png).

## Cohort colors

Studio. `color_by='cohort'` uses the categories East, West, North in that appearance order, on a horizontal bar. The browser also reports a numeric visual-map range of 0 to 200 beside those categories. That range is the component default. The category list is the encoding.

![Installed cohort colors](../../../man/figures/points-atlas/observed-python/desktop/point-cohort.png)

## A supplied level

The dashed line is `yAxis` 24, the `level` cell in `reference.csv`, with the name `Supplied level`. It is a native `markLine` on the cloud. The missing `y` stays missing.

![Installed supplied level](../../../man/figures/points-atlas/observed-python/desktop/point-reference.png)

## Selection

Studio, labels off, keys from `id`, single selection. The first picture is the chart before a click. The handler then selected only data index 2. The key returned to the page is an internal encoding, not the raw id string. The second picture is the chart after that click.

![Installed selection, before the click](../../../man/figures/points-atlas/observed-python/desktop/point-select.png)

![Installed selection, after the click](../../../man/figures/points-atlas/observed-python/desktop/point-select-active.png)

R: [before](../../../man/figures/points-atlas/observed-r/desktop/point-select.png), [after](../../../man/figures/points-atlas/observed-r/desktop/point-select-active.png).

## Native symbol

Ink. Native series options set `symbol` to `diamond` and `symbolSize` to 16. Those win over the 12-pixel circle.

![Installed native diamond](../../../man/figures/points-atlas/observed-python/desktop/point-symbol.png)

## Save, reopen, and a later edit

The atlas save loop reopened every archive in the same process and compared the supplied tables. A separate fresh process then opened the cloud, changed the theme to Editorial, set the symbol size to 18, saved, and opened that archive again. The edited chart has 60 rows, one missing `y`, symbol size 18, and a stroke that matches the Editorial paper. The chart that was opened and not assigned the edit kept symbol size 12.

![Installed reopened cloud](../../../man/figures/points-atlas/observed-python/desktop/point-reopened.png)

```python
chart = vi.Points(data=observations, x="x", y="y", theme="nocturne")
chart = chart.customize(theme="editorial", symbol_size=18)
chart.save("points.vi")
```

```r
chart <- Points(data=observations, x="x", y="y", theme="nocturne")
chart <- vi_customize(chart, theme="editorial", symbol_size=18)
vi_save(chart, "points.rds")
```

## Limits that remain

A dense cloud is still every supplied row. Callers who want ECharts large-mode rendering set it in native options. Pure scatter does not turn on the adaptive line-and-bar navigator; `zoom=TRUE` still asks for one. Size is linear in the supplied column, in pixels. A single-series `legend='bottom'` on Python `Points` can still resolve to a hidden legend; that expectation is unchanged and was not weakened. R titles include the provenance line when the fixture has no source metadata. Python titles in this atlas do not. Grouped Python series names include the y column. The piecewise color component can report a numeric minimum and maximum beside its categories. Selection state is exact in the chart; the static picture does not add a separate callout. The toolbox stays in the corner on a 390-pixel canvas.

`Points3D` is a separate family and is not part of this atlas. The layout and grid sprint is not started.

[Family coverage](../visual-excellence/FAMILY-COVERAGE.md)
