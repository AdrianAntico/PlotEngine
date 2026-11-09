> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Exploratory navigation

Horizontal and vertical navigation use ECharts `dataZoom`. There is no second navigator. The window is display-only: `filterMode` is `none`, including the range brush. Supplied rows, identities, units, intervals, and explicit axis limits stay as they were given.

`zoom` is the public switch.

| Value | What it draws |
|---|---|
| omitted / `NULL` / `None` | The adaptive rules below. |
| `TRUE` / `True` / `"x"` | Inside zoom and a slider on the horizontal axis. In R, `TRUE` on a horizontal bar chart follows the category axis. `"x"` stays on the displayed horizontal axis in both languages. |
| `"y"` | Inside zoom and a slider on the vertical axis. |
| `"both"` or `c("x", "y")` / `["x", "y"]` | Both directions. An explicit direction replaces the adaptive set. |
| `FALSE` / `False` / `"none"` | No navigator. |

`vi_navigate()` / `chart.navigate()` stores an authored percent window. `vi_viewport()` / `chart.viewport()` reads that window. A browser drag is not part of the saved chart. Reset view, the last toolbox icon, restores the authored window in the page.

## Adaptive defaults

A Cartesian line or bar gets a horizontal inside navigator and a slider when the frame is narrower than `rows * spacing + 140`. Spacing is 24 when any series is a bar and 4 otherwise. The navigator stays off when that threshold is at or below `280 + spacing`. At a width past the threshold the full series is shown and the slider is hidden. A 400-row line still shows the slider at 1400 pixels. A 300-row line does not, because its threshold is 1340.

A vertical navigator is also opened for a line, area, or scatter value axis when the caller did not set that axis limit and the values are a thin band, or one sign is a thin tail of a wide range. A same-sign thin band uses a scaled value axis so the supplied range is readable. A thin tail keeps the zero crossing. Bars keep a zero baseline unless vertical navigation is requested. A short series with a wide range does not grow a vertical slider on its own. `zoom = "y"` or `"both"` opens it anyway.

Narrow frames keep at least 56 pixels beside a shown vertical slider and 96 pixels under a shown horizontal slider.

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/navigation-atlas/atlas.R output-r
python inst/examples/navigation-atlas/atlas.py output-py
```

The R script uses data.table. The Python script uses Polars. Both check that the prepared rows match the supplied columns, then save HTML. The authored chart is reopened from `.rds` or `.vi`.

Installed Chromium captures of the same constructors are in `man/figures/navigation-atlas`. Desktop used a 1440×980 viewport. Narrow used 390×900. Device scale was 1. The widget was captured, not the page. R `vi_save` HTML fills that viewport. Python charts use the constructor height, 460 pixels in this run, so a 1440-wide page shows a 1400×460 chart and a 390-wide page shows 370×460.

Handle drags, inside wheel zoom, Reset view, resize, theme changes, and save/reopen were exercised on the installed charts. Reset view returned the long series, the two-axis series, the thin bands, the short explicit horizontal chart, and the authored 10–40 / 20–70 window. Column fingerprints did not change.

## What remains

On a 390-pixel R chart with two series, the axis name can sit against the bottom legend. The vertical slider itself stays in the margin. Python horizontal `zoom=True` targets the displayed X axis. R horizontal `zoom=TRUE` targets the category axis. Those two contracts are intentional. `chart.viewport()` reports the window and not the adaptive reason. `vi_viewport()` includes the reason.
