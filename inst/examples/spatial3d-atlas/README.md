> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Scientific 3D

Create, customize, save, and reopen through the installed public packages. These are chart experiences. The tables are illustrative geometry fixtures. A mark prints the coordinates it was given.

R draws `Surface3D`, `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d`. Python draws `Surface3D`, `Points3D`, `Path3D`, and `Vectors3D`. There is no second renderer. Cartesian scenes use the vendored ECharts-GL surface, scatter3D, and line3D series. Globe, bar3D, graphGL, and a volume are not part of this family. `lines3D` lays out globe and geo3D only, so a Cartesian vector is one `line3D` per supplied segment.

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/spatial3d-atlas/atlas.R output-r
Rscript inst/examples/spatial3d-atlas/reopen.R output-r output-r
python inst/examples/spatial3d-atlas/atlas.py output-py
python inst/examples/spatial3d-atlas/reopen.py output-py output-py
```

`atlas.R` builds the fixtures with data.table, draws each family, applies one of the six designs, saves an `.rds` archive, reopens it, checks the supplied coordinates, and exports HTML. The saved charts contain the package tooltip, so the scripts call `vi_config(trust = TRUE)`. `atlas.py` builds the same numbers with Polars. A fresh process then reopens the Studio surface, applies Nocturne, and checks that an unrelated bars chart is unchanged.

Desktop captures use a 1440×980 viewport and save the widget rather than the page. An omitted stage is 720 pixels tall. The custom surface in this atlas still passes height 640. Narrow captures use a 390×900 viewport. Both use device scale 1. The pointer rests in the corner before the default shot. Every page waited for a `div.plotengine` canvas wider and taller than 80 pixels. Compact records are in `browser-notes.json` beside the screenshots. Paths in that file are relative to the repository. These PNGs are captured rendered views. They are not a native scientific image export.

The headless Chromium in this run reported SwiftShader (`ANGLE (Google, Vulkan 1.3.0 (SwiftShader Device (Subzero) (0x0000C0DE)), SwiftShader driver)`). The scenes rendered. That renderer is software GL, so the page times below include browser and GL startup on SwiftShader. They are not a discrete-GPU frame time.

## Same rows, three calls

The minimal call passes the required columns and nothing else. Public `Surface3D` applies nocturne in R and Python. Passing `design = "nocturne"` or `theme="nocturne"` is that same chart. Pass `studio` for the light paper. R `vi_points_3d`, `vi_path_3d`, and `vi_vectors_3d` still apply studio when `design` is omitted. Python `Points3D`, `Path3D`, and `Vectors3D` apply nocturne. A second call names a theme. A third call is the explicit camera, material, axis, and color control.

| Call | What it sets | What stays supplied |
|---|---|---|
| Minimal | Required mappings. Public `Surface3D` applies nocturne. The lower-level R point, path, and vector constructors apply studio. The omitted camera is perspective, alpha 24, beta 40, distance 180, plus a display box, mark size, realistic surface shading, and a 720-pixel stage. | Coordinates, order, missingness, and vector magnitudes. |
| Theme only | One of studio, nocturne, editorial, aurora, copper, and ink. | The same coordinates. Paper, light, axis ink, and the palette change. |
| Custom | A title, axis names, a camera, a series color, a width, or a color and size column. | The same coordinates. An authored color replaces the theme ink. An authored `viewControl` replaces the default camera. |

The camera, the box, the light, and the mark size come from the default resolver. The paper and the palette come from the theme tokens in `inst/designs/curated.json`. A native `grid3D.viewControl` merges after the theme, so an explicit alpha, beta, or distance wins. An unnamed native `series` list replaces the geometry series. Do not recolor a vector that way. Name the series id and patch `lineStyle` or `itemStyle`.

```r
minimal <- Surface3D(surface, "x", "y", "z")
studio <- Surface3D(surface, "x", "y", "z", design = "studio")
custom <- Surface3D(
  surface, "x", "y", "z", title = "Supplied elevation",
  x_label = "easting", y_label = "northing", z_label = "elevation, m",
  camera_distance = 260,
  native = list(grid3D = list(viewControl = list(alpha = 32, beta = 50, distance = 260)))
)
```

```python
import plotengine as vi

minimal = vi.Surface3D(surface, "x", "y", "z")
studio = vi.Surface3D(surface, "x", "y", "z", theme="studio")
custom = vi.Surface3D(
    surface, "x", "y", "z", title="Supplied elevation",
    x_label="easting", y_label="northing", z_label="elevation, m",
    native={"grid3D": {"viewControl": {"alpha": 32, "beta": 50, "distance": 260}}},
)
```

`design` in R and `theme` in Python name the same six identities. Ink is a restrained low-contrast palette by its tokens. The saddle stays the supplied grid on every theme.

### Defaults that are display, not data

Perspective, alpha 24, and beta 40 are the omitted camera. Auto-rotate stays off. Rotate, zoom, and pan sensitivities stay 1. Damping is 0.82. The distance limits are 40 and 480. ECharts-GL distance is view space, not data units, so it is not scaled by the coordinate magnitude.

R and Python first calls use distance 180. Public `Surface3D` merges `camera_distance`, whose formal default is 180, and an explicit value wins. The look target shifts by about a third of the display depth so the box sits in the frame. That shift is display only. The serialized media queries still carry distance 230 through width 1100, 280 through 700, and 220 through 420. While the page is inside one of those widths, that distance is what the chart uses. Above 1100 the authored distance is put back, including after a round trip through a phone width. An explicit distance replaces the default. It is not replaced by a distance chosen from the data.

The claygl camera uses a vertical field of 50 degrees. That field is not a `viewControl` property, so the chart does not change it: a private field would not survive save or reset. Visible world height is that field mapped onto the viewport height. At distance 180 a normal display box already fills it. A closer default clips the ticks. A wider field shrinks the subject and bends the box. Side paper on a wide stage is the matte around that fixed vertical field. Filling both the width and the height would stretch the display box or move the coordinates.

The display box maps the longest finite span toward 120 and keeps the other axes proportional, with a floor of 48 and a cap of 140. Equal spans are a cube. A quiet z span stays visible. The metadata rule is: display box and camera only; supplied coordinates are not rescaled, interpolated, or normalized. Animation stays off when `grid3D` is present. The toolbox image action stays off, because a native GL PNG was observed to omit the scene.

Omitted R point size is 16, 11, 7, or 4 as the row count passes 16, 80, and 500. An explicit `point_size`, including 10, stays. Python `symbol_size` defaults to 18 and is not shrunk, because an explicit 18 cannot be told from the default. Dense Python clouds lower opacity only when the caller did not set one. Omitted path width and vector width follow the same count steps. Explicit width and color stay, including on a later theme.

### Surface

![First call: supplied saddle on Studio. The corner (4, 3) is elevation 1.](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-minimal.png)

The minimal surface is the supplied 5 by 4 grid. Elevation is `((x - 2) * (y - 1.5)) / 3`, already in the table. The color bar is the theme ramp from the supplied minimum to the supplied maximum, placed to the right. Shading on a generated surface is realistic. An explicit Lambert material or an explicit series color stays. ECharts-GL keeps one normal per triangle, so the fold of this coarse saddle reads as a dark crease. The grid is not subdivided to hide that crease, and the default light does not cast a self-shadow. Missing cells are not filled. R `vi_surface_3d` refuses an incomplete grid and any non-finite coordinate. Python accepts an incomplete frame, sets `dataShape` only when every unique pair is present once, and does not add cells. Two Python rows produce axes and a scale and no mesh.

| Studio | Nocturne | Editorial |
|---|---|---|
| ![Studio surface](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-studio.png) | ![Nocturne surface](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-nocturne.png) | ![Editorial surface](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-editorial.png) |

| Aurora | Copper | Ink |
|---|---|---|
| ![Aurora surface](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-aurora.png) | ![Copper surface](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-copper.png) | ![Ink surface](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-ink.png) |

The custom call names the axes, asks for camera distance 260, and sets alpha 32 and beta 50. The grid values stay the supplied numbers.

![Named axes and an explicit camera](../../../man/figures/spatial3d-atlas/observed-r/desktop/surface-custom.png)

At 390 pixels the color bar moves to the top and the scene uses display distance 220. The omitted widget height stays 720. The narrow layout writes a numeric viewport width and height, so the surface sits inside the GL view. Paper can remain below the box because distance 220 and the 50-degree field are the locked narrow camera. The axis-name graphics stay at the positions already locked for this media query.

![Stored narrow surface capture](../../../man/figures/spatial3d-atlas/observed-r/narrow/surface-minimal.png)

Python's first call is the same grid. Its omitted camera distance is 180.

![Stored Python surface minimal capture](../../../man/figures/spatial3d-atlas/observed-py/desktop/surface-minimal.png)

### Points

![Twelve supplied observations. The first x is signed zero.](../../../man/figures/spatial3d-atlas/observed-r/desktop/points-minimal.png)

Twelve points stay twelve points. Nothing is sampled or clustered. The first x is signed zero, and the reopened series still reports `-0`. Hover on one mark read `x 3`, `y 1.8`, `z 2.8`, which is the sixth supplied row. `dispatchAction({type: "showTip"})` did not paint a DOM tooltip in this browser. A pointer over the mark did.

The custom call colors and sizes by the supplied `mass` column, on Editorial, with alpha 28, beta 46, and distance 210.

![Mass colors and sizes the marks. The scale runs from 1 to 5.](../../../man/figures/spatial3d-atlas/observed-r/desktop/points-custom.png)

Sixteen hundred points stay sixteen hundred points. Constructor time on this machine was about 0.22 seconds in R and about 0.04 seconds in Python, before the browser. The page then took about 1.1 seconds to a canvas on SwiftShader.

![Sixteen hundred supplied points](../../../man/figures/spatial3d-atlas/observed-r/desktop/points-dense.png)

### Paths

![East and north, in the supplied vertex order, with starts and ends marked.](../../../man/figures/spatial3d-atlas/observed-r/desktop/path-minimal.png)

R requires a path column and keeps first-appearance order and vertex order. The east and north trajectories are the supplied vertices. Circles mark the first vertex of each path and diamonds mark the last. Those marks repeat supplied coordinates. They are not interpolated points. Hover on the north path read `x 0.2`, `y 2.8`, `z 2`, the last north vertex. Python `Path3D` draws one trajectory in input order. It has no path-id column. The Python chart is the east vertices only, plus the same start and end marks.

A left drag rotates and the wheel zooms. Reset view restores the authored camera and, when the page size still matches, the framed viewport. Reopening the saved chart restores the authored camera. The drag is not what the archive stores. On the installed R minimal surface, the authored view was alpha 24, beta 40, distance 180, with the GL viewport at x 12 and 1260 by 706. After a left drag the angles changed and that rectangle stayed. After Reset view the angles were 24 and 40 again and the rectangle was back. A wheel zoom changed the distance and the rectangle; Reset view returned both. A reading taken while damping is still settling can sit a fraction under 180.

### Vectors

![Six supplied segments. Diamonds mark the supplied endpoints.](../../../man/figures/spatial3d-atlas/observed-r/desktop/vectors-minimal.png)

Each vector is the two supplied endpoints. Magnitude is the difference of those endpoints and is not normalized. The direction cue is a small origin circle and a larger endpoint diamond at those same coordinates. ECharts-GL has no rotated 3D arrowhead on Cartesian `line3D`, and this chart does not invent extra shaft vertices. Hover on the fourth segment's endpoint read `x 4.2`, `y 1.8`, `z 1.6`, the supplied end of that segment.

The custom call sets color `#7c3aed` and width 3 on Aurora, with an explicit camera. The purple ink is the authored color. The dark paper is the theme.

![Authored purple on Aurora](../../../man/figures/spatial3d-atlas/observed-r/desktop/vectors-custom.png)

Two hundred forty vectors are two hundred forty segments. R builds one `line3D` series per segment, so that constructor took about 1.7 seconds here. Python built the same field in about 0.02 seconds. The browser then took about 1.2 to 1.6 seconds to a canvas on SwiftShader. Fidelity is unchanged: every segment is still its two endpoints.

![Two hundred forty supplied vectors on Nocturne](../../../man/figures/spatial3d-atlas/observed-r/desktop/vectors-dense.png)

## What was checked

- Renderer state for each theme kept the same series counts and the same first and last vertices as the minimal chart. Studio paper on these calls was `#F5F8FC`.
- A fresh process reopened the R surface at distance 180 and alpha 24, and the Python surface at distance 180 and alpha 24. Nocturne kept those cameras and the vertices and changed the environment. A second open kept the camera. Editing the surface left an already-open points chart and a bars dataset unchanged.
- Left drag rotates and the wheel zooms. `panSensitivity` is 1. This run does not quote a separate pan offset. Reset view restores the authored camera in the page. Reopen restores that camera from the archive. The dragged camera is not what the archive stores.
- A live drag updates `getOption` in the page. The saved HTML and the `.rds` or `.vi` archive keep the authored camera, not the dragged one.
- HTML export includes `echarts-gl` and the interactive `viewControl`. Native image export stays withheld. A PNG in `man/figures/spatial3d-atlas` is a captured rendered view.

## Limits that remain

This atlas is not a claim that the family is finished. The omitted stage is 720 pixels tall. A wide desktop frame still has side paper beside the proportional box, because the vertical field stays 50 degrees and the box is not stretched. A 390-pixel-wide frame keeps the surface in the GL viewport: the color bar sits across the top and the display distance is 220, with paper under the box from that camera. An explicit `grid3D` left, width, or height turns the generated plate off. Those caller sizes come back when the page is wider than 1100. While a media query matches, that query can still change the insets and the distance; the caller's width and height stay. A 3D axis name uses `nameLocation` middle and `nameGap` 18, because a larger gap is in the same units as the box and can leave the view. From the default camera that name can still sit near a tick. Vector heads are diamonds, not cones. Python has no path id. Python does not refuse an incomplete surface, and two points do not become a mesh. R does refuse that grid. Signed zero collapses if it is used as a Python set key, so the signed-zero check uses x, not a grid key. Selection was not shown to change a captured stroke. The planar geometry limits in the geometry atlas are unchanged and are not repaired here.
