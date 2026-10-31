# Scientific geometry

Create, customize, save, and reopen through the installed public packages. These are chart experiences. The tables are illustrative geometry fixtures. A mark prints the coordinates, endpoints, or grid value it was given.

`Vectors`, `Forest`, `Ternary`, and `SurfaceViews` are the public R charts. `vi_vector_field`, `vi_forest`, `vi_ternary`, and `vi_surface_views` remain the lower-level constructors. Python has `Forest`. There is no Python constructor for planar vectors, ternary coordinates, or this surface board. `Surface3D`, `Points3D`, `Path3D`, and `Vectors3D` are the later 3D families.

## Reproduce

From the repository root, with VisualizationIntelligence installed:

```sh
Rscript inst/examples/geometry-atlas/atlas.R output-r inst/examples/geometry-atlas
Rscript inst/examples/geometry-atlas/reopen.R output-r output-r
python inst/examples/geometry-atlas/atlas.py output-py
python inst/examples/geometry-atlas/reopen.py output-py output-py
```

`atlas.R` reads the CSV fixtures with data.table, draws with the four public constructors, applies one of the six designs, saves an `.rds` archive, reopens it, checks the supplied coordinates, and exports HTML. A second process opens the Studio interval chart and the Studio vector chart, applies Aurora and Nocturne, and saves those results. The saved R charts contain the package tooltip, so that theme change calls `vi_config(trust = TRUE)`. `atlas.py` reads the same interval tables with Polars, draws `Forest`, and writes `.vi` archives. A text table cannot store a signed zero, so both programs assign the beta estimate after the CSV is read.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The featured sparse vector and ternary charts ask for 720 pixels so the square can grow. The sparse and long interval charts ask for 520. Dense charts and the surface board stay at 560. A two-column surface board is one instrument: the heatmap spans the top row and the two sections share the row beneath it. The browser run reported no page errors. Compact records of series, domains, and interactions are in `browser-notes.json` beside the screenshots. The concept dashboard is the visual benchmark. These installed shots are the comparison. The square is not stretched to the viewport, and a four-cell grid stays a 240-pixel square, so open paper remains.

```r
obs <- data.table::fread("inst/examples/geometry-atlas/vectors-sparse.csv")
chart <- Vectors(
  obs, "x", "y", "xend", "yend", id = "name",
  title = "Supplied vectors", design = "studio", height = 560
)
vi_save(chart, "vectors.rds")
```

```python
import polars as pl
import visualization_intelligence as vi

intervals = pl.read_csv("inst/examples/geometry-atlas/forest-sparse.csv")
chart = vi.Forest(
    intervals, "label", "estimate", "lower", "upper",
    reference=0, title="Supplied intervals", theme="studio", height=560,
)
chart.save("forest.vi")
```

`design` in R and `theme` in Python name the same six identities. A native axis `min` or `max` merges after the theme. `Forest` has no group argument. The interval kind stays "supplied interval". A level is printed only when the caller supplies one.

## What the defaults do

Vector arrows use the supplied start and end. Magnitude is that endpoint difference. The arrow length in data units stays that difference. Arrowhead size and stroke width are pixel ink, and they step with the arrow count: up to 12 arrows use size 22 and width 3.2, up to 40 use 12 and 1.9, up to 120 use 7 and 1.25, and a denser field uses 4.5 and 1. A caller size or width replaces that rule. Below 420 pixels a sparse field steps the mark to size 14 and width 2.2. Up to 12 arrows also take one theme color each, draw an origin circle, and print the supplied endpoints beside the square. When both axes already match the endpoint range and the caller has not set a minimum or maximum, each axis is padded around its midpoint so the two display spans match, and the drawing box is square. A requested height of 560 keeps that square at 460 pixels. A taller request grows it, up to 640; the featured chart at 720 uses 620. Unequal caller limits stay rectangular. Hover prints the name, the start, and the end.

An interval is the supplied estimate and the supplied lower and upper. Up to eight rows use a point of size 16, a stroke of 3.25, one theme color per row, and a table of the supplied estimate and bounds. Up to 24 use 11 and 2.3. Up to 80 use 7 and 1.5. A denser chart uses a point of 5 and a stroke of 1.1. Both endpoints empty means the estimate is drawn and the segment is omitted. The subtitle reads "supplied interval; level unspecified" unless a level was supplied. A reference is drawn only when one is supplied. Its words are appended to that subtitle, and the dashed line has no in-plot label. Hover prints the estimate and both endpoints. Category labels stay the supplied strings. Below 420 pixels a long label breaks, and the stored label stays whole. Below 980 pixels the row table is omitted. The category axis minimum stays -1, so the names stay on the integer lattice and a short table keeps a blank band. When height is omitted, a table grows with the row count between 440 and 780 pixels. An explicit height wins.

A ternary point uses the supplied components. The drawing position is `x = b + c/2` and `y = sqrt(3) * c/2`. A point whose components do not sum to 1 stays at that projection, and the fraction table says that those components do not sum to 1. The triangle grid is unchanged. The labels 0.25, 0.50, and 0.75 sit on the left edge of that grid. Cartesian tick marks stay off. Up to 12 points use size 18, and those supplied fractions are also printed beside the triangle. A requested height of 560 keeps the triangle width at 520. A taller request grows it on the same rule as the vector square; the featured chart at 720 uses width 620. Forty points keep size 11. Hover prints the three supplied components. When height is omitted and there are at most 12 points, the chart asks for 720 pixels.

A surface board is the supplied grid as a heatmap plus the two supplied cross-sections. The default two-column board is one frame: the heatmap spans the top, and the two sections share the row beneath it. At a requested height of 560 the cells are 437 and 235 pixels. A grid of at most six by six, and at most 36 cells, is drawn as a square from 240 to 420 pixels with the supplied cells listed beside it. The four-cell fixture is the 240-pixel square. It is not stretched across the hero. Below 700 pixels that table is omitted and the square is centered. Below 720 pixels the three views stack. Color runs from the theme paper to the theme accent. The color domain is the finite supplied range. A missing cell stays missing, and a section line does not bridge it. The heatmap axis order is the supplied category order. A descending numeric section axis is reversed. A section title is the slice, such as "y = 0". Renaming the surface chart leaves the section values unchanged.

## Supplied vectors

`vectors-sparse.csv` has six arrows. East runs from (0, 0) to (2, 0). North runs to (0, 1.5). West runs from (1, 1) to (−0.5, 1). Down runs from (2, 1.2) to (2, −0.4). Short runs from (0.4, 0.6) to (0.55, 0.7). Still starts and ends at (1, 0.2), so it has no shaft. Studio. The chart asks for 720 pixels, the display spans match, and the box is 620 by 620 pixels. Each arrow takes a Studio palette color. The endpoint table lists the supplied coordinates. The upper tick prints 1.9.

![Installed Studio vectors](../../../man/figures/geometry-atlas/observed-r/desktop/vectors-sparse-studio.png)

Hover on east reads `east`, then start (0, 0) and end (2, 0).

![East tooltip](../../../man/figures/geometry-atlas/observed-r/desktop/vectors-sparse-studio-tip.png)

The atlas dispatched a selection on the north arrow. In the captured frame the stroke and color stay the same, so that selection is not a visible emphasis.

![Selection dispatched on the north arrow](../../../man/figures/geometry-atlas/observed-r/desktop/vectors-sparse-studio-selected.png)

At 390 pixels the endpoint table is omitted, the square shrinks, and the arrow mark steps to size 14. The same six endpoints stay inside that square. The upper tick still reads 1.9, and the west and down arrowheads stay on the frame.

![Narrow Studio vectors](../../../man/figures/geometry-atlas/observed-r/narrow/vectors-sparse-studio.png)

A fresh process reopens the chart, applies Nocturne, and keeps the six endpoints, including the zero-length still arrow. The arrows and the endpoint table take the Nocturne palette. The display span stays the padded Studio span. North's shaft uses the second Nocturne color.

![Reopened vectors on Nocturne](../../../man/figures/geometry-atlas/observed-r/desktop/vectors-reopened.png)

## Dense field and caller limits

The dense chart is 140 supplied arrows on a 14 by 10 lattice. Each arrow ends 0.35 to the right of its start, and 0.15 up or down according to the column. Aurora. The last arrow still starts at x = 13 and ends at x = 13.35. Arrow size is 4.5 and the stroke width is 1.

![One hundred forty Aurora arrows](../../../man/figures/geometry-atlas/observed-r/desktop/vectors-dense-aurora.png)

![Narrow Aurora arrows](../../../man/figures/geometry-atlas/observed-r/narrow/vectors-dense-aurora.png)

`vectors-wide.csv` is three arrows. The caller sets x from −1 to 8 and y from −1 to 1. Ink. Those limits stay, the box stays rectangular, and the long arrow still ends at x = 6.

![Caller limits on Ink](../../../man/figures/geometry-atlas/observed-r/desktop/vectors-wide-ink.png)

![Narrow caller limits](../../../man/figures/geometry-atlas/observed-r/narrow/vectors-wide-ink.png)

## Supplied intervals

`forest-sparse.csv` is six rows. Alpha is 1.25 on [0.8, 1.7]. Beta's estimate is assigned as signed zero after the CSV is read, on [−0.35, 0.2]. Gamma's estimate is 0.4 and both endpoints are empty, so gamma is a point. Delta, epsilon, and zeta keep their supplied bounds. The reference is 0. Studio. The axis name is "effect, supplied units".

![Installed Studio intervals](../../../man/figures/geometry-atlas/observed-r/desktop/forest-sparse-studio.png)

Hover on alpha reads the supplied interval, then estimate 1.25, lower 0.8, and upper 1.7.

![Alpha tooltip](../../../man/figures/geometry-atlas/observed-r/desktop/forest-sparse-studio-tip.png)

A fresh process reopens the chart, applies Aurora, and keeps the estimate, both endpoints, the signed zero, the empty gamma segment, and the reference at 0.

![Reopened intervals on Aurora](../../../man/figures/geometry-atlas/observed-r/desktop/forest-reopened.png)

`forest-long.csv` uses "North Atlantic winter station", "Coastal archive notebook", and "Quarterly holding desk". Editorial. On a wide frame the three names break within the label column. At 390 pixels they break onto more than one line, the axis title stays visible, and the stored names stay the supplied strings. The words "Reference 0" are in the subtitle. The dashed line has no text, so it does not cross the middle interval.

![Narrow long interval labels](../../../man/figures/geometry-atlas/observed-r/narrow/forest-long-editorial.png)

The dense chart is 100 supplied intervals. Row 00 has estimate 0. The last estimate is 9.9. Nocturne. Point size is 5 and the stroke width is 1.1.

![One hundred Nocturne intervals](../../../man/figures/geometry-atlas/observed-r/desktop/forest-dense-nocturne.png)

## Python intervals

Python `Forest` uses the same three CSV stories. Up to eight rows take one Studio color each and print the supplied rows beside the intervals. Gamma remains a point. The subtitle reads "supplied interval; level unspecified · Reference 0", and the dashed line has no in-plot label. Hover on alpha reads the name, estimate 1.25, lower 0.8, and upper 1.7.

![Installed Python Studio intervals](../../../man/figures/geometry-atlas/observed-py/desktop/forest-sparse-studio.png)

![Python alpha tooltip](../../../man/figures/geometry-atlas/observed-py/desktop/forest-sparse-studio-tip.png)

The long Editorial names break in the label column, and "Reference 0" stays in the subtitle. A fresh process applies Aurora, keeps every row including the signed zero, and repaints the intervals from the Aurora palette. The series accent is `#57F2CF`.

![Reopened Python intervals on Aurora](../../../man/figures/geometry-atlas/observed-py/desktop/forest-reopened.png)

![Narrow Python long labels](../../../man/figures/geometry-atlas/observed-py/narrow/forest-long-editorial.png)

## Supplied compositions

The Studio triangle places a only, b only, and c only on the corners, the center at one third, and the interior point at a = 0.6, b = 0.3, c = 0.1. That interior point is drawn at x = 0.35 and y = sqrt(3) / 2 × 0.1. Hover names the point and prints the three supplied fractions. The guide labels read 0.25, 0.50, and 0.75 on the left edge. The same supplied fractions are printed beside the triangle.

![Installed Studio compositions](../../../man/figures/geometry-atlas/observed-r/desktop/ternary-studio.png)

![Interior tooltip](../../../man/figures/geometry-atlas/observed-r/desktop/ternary-studio-tip.png)

The Copper chart supplies a = b = c = 0.2 beside the a corner. The stored components stay 0.2. The point is drawn at x = 0.3 and y = sqrt(3) / 2 × 0.2, in the lower-left of the triangle. The fraction table says these components do not sum to 1.

![Unscaled Copper composition](../../../man/figures/geometry-atlas/observed-r/desktop/ternary-raw-copper.png)

Forty Ink points are supplied fractions that each sum to 1. The first point's components still sum to 1, and the point size stays 11.

![Forty Ink compositions](../../../man/figures/geometry-atlas/observed-r/desktop/ternary-dense-ink.png)

At 390 pixels the triangle, the corner names, and the interior point stay inside the frame.

![Narrow Studio compositions](../../../man/figures/geometry-atlas/observed-r/narrow/ternary-studio.png)

## Supplied grid and cross-sections

The Aurora board is four cells. (0, 0) is missing. (1, 0) is 1 + 2^−52. (0, 1) is 0. (1, 1) is signed zero. Those four cells are a 240-pixel square, with the supplied values listed beside it. The missing cell stays a hole. The high cell is the bright end of the Aurora ramp. The two zeros share the low end. The color bar prints 0 and 1 while the stored maximum stays 1 + 2^−52. The x section at y = 0 has a gap at the missing cell and the high value at x = 1, so the section is one point. The y section at x = 0 has a gap at the missing cell and the zero at y = 1. Borders mark the selected row and column. The heatmap spans the top of one frame, and the two sections share the row beneath it. The hero is still the full board width, so open paper remains beside the square.

![Installed Aurora surface board](../../../man/figures/geometry-atlas/observed-r/desktop/surface-aurora.png)

At 390 pixels the three views stack, and the rule between the two sections drops its left edge. The narrow section ticks in this capture read as short numbers. The cell value remains 1 + 2^−52.

![Narrow Aurora surface board](../../../man/figures/geometry-atlas/observed-r/narrow/surface-aurora.png)

The Editorial board supplies x in the order 2, 1, 0. The heatmap categories stay "2", "1", "0". The x section axis is reversed. The first heatmap cell stays 0. A title edit on the surface chart leaves the section series unchanged.

![Editorial descending grid](../../../man/figures/geometry-atlas/observed-r/desktop/surface-editorial.png)

## Limits

- Planar vectors, ternary coordinates, and surface boards are R constructors. Python in this atlas is `Forest` only.
- A vector magnitude is the supplied endpoint difference. Arrow size and stroke width are pixel ink. Equal aspect pads the display domain and uses a square box when the spans match. Caller axis limits stay rectangular, and the endpoints stay the supplied numbers.
- A zero-length vector has identical endpoints and no shaft. The drawing engine can still place an arrow mark on that shared point. A dispatched selection on the north arrow does not change the captured stroke or color.
- Padded vector ticks print through a display formatter, so the upper Studio tick reads 1.9. The stored axis maximum keeps the padded value.
- An interval is the supplied estimate and the supplied bounds. The chart does not choose a confidence level. The subtitle says "level unspecified" unless a level was supplied. Both endpoints empty omits the segment. A reference appears only when one is supplied.
- The R and Python interval hovers print the estimate and both endpoints. On the Studio alpha row those numbers are 1.25, 0.8, and 1.7.
- The reference words are appended to the subtitle. The dashed line has no in-plot label, in R and in Python.
- Below 420 pixels a long interval label breaks. The stored label stays the supplied string.
- Ternary placement is `x = b + c/2` and `y = sqrt(3) * c/2`. Components that do not sum to 1 stay at that projection. Guide labels annotate 0.25, 0.50, and 0.75 on the left edge. Cartesian tick marks stay off.
- A surface board is a heatmap plus the supplied cross-sections. It is not a 3D mesh. A missing cell stays missing. The section line does not bridge it. The color domain is the finite supplied range, and the color bar can print 0 and 1 while the stored maximum is 1 + 2^−52.
- `SurfaceViews(height = 560)` with the default two columns uses one instrument frame. The heatmap cell is 437 pixels tall and each section cell is 235 pixels tall. Another column count keeps the ordinary flowing board. Below 720 pixels the instrument stacks to one column.
- An equal-aspect square is not stretched to the viewport, so a wide frame still leaves open paper beside it. At height 560 the vector square stays 460 pixels and the ternary width stays 520. The featured charts at height 720 use 620. A sparse chart prints the supplied values beside that square, and below 980 pixels the table is omitted. A four-cell grid stays 240 pixels inside a full-width hero. Packing that cluster into a dashboard card depends on the later layout engine. The family is not claimed to match the concept dashboard.
- On a wide frame the origin circle and the arrowhead share one pixel size. Below 420 pixels that size steps to 14. A dispatched selection still does not change the captured stroke.
- Studio theme chrome can hide axis ticks and can restore a faint horizontal grid after the interval patch. The geometry and the labels remain readable.
- A saved R chart contains the package tooltip. Changing its theme later calls `vi_config(trust = TRUE)`.
- Renaming one surface chart does not rewrite the other view's values. A board-level customize still visits every panel.
