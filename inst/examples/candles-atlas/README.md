> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Candlesticks

A minimal `Candles` call draws the supplied open, close, low, and high. Rise is a close at or above the open. That comparison is the supplied pair. The chart does not compute a return, a volume bar, a moving average, or a missing period.

Body width follows the candle count: 48 percent through 8 candles, 58 percent through 24, 72 percent through 80, and 86 percent after that. Twelve or fewer candles use a 520-pixel height. A longer series uses 580. Dates rotate once the series passes 16 candles, and the category name sits under them. Ink draws a hollow rise and a solid fall. The other five themes use a rise and fall pair taken from that theme's palette. An explicit item color replaces the pair.

Horizontal navigation uses the shared `dataZoom` rule with candle spacing 18. The navigator appears when the frame is narrower than `rows * 18 + 140` and that threshold is above 298. Ninety-six candles show the slider on a 1440-pixel desktop. Eighteen candles show it below 464 pixels and hide it on the desktop. Eight candles stay quiet. A same-sign thin band opens the vertical navigator and scales the value axis. `zoom`, `vi_navigate()` / `chart.navigate()`, and Reset view are the same controls as the other Cartesian charts. Filter mode stays `none`.

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/candles-atlas/atlas.R output-r
python inst/examples/candles-atlas/atlas.py output-py
```

The R script uses data.table. The Python script uses Polars. Both check that the prepared OHLC matches the supplied columns, then save HTML. The authored chart is reopened from `.rds` or `.vi`.

Installed Chromium captures of the same constructors are in `man/figures/candles-atlas`. Desktop used a 1440×980 viewport. Narrow used 390×900. Device scale was 1. The widget was captured, not the page. R `vi_save` HTML fills that viewport and is 580 pixels tall for the 18-candle chart. Python constructor charts are 1400×580 at desktop and 370 pixels wide at 390.

A pointer over the first candle read 2026-03-02, open 45.41744999010895, close 48.26144244147453, low 44.48086159618579, and high 49.20023372241972. A click selected that candle. Dragging the dense slider moved the category extent from 0–95 to 0–85 and left 96 rows. Reset view restored 0–95. The thin vertical slider moved 100–100.6 to 100.134–100.6 and restored it. The authored 30–70 window moved and then returned to category extent 29–67. The gap fixture keeps an empty 2026-03-07 and the supplied jump from 2026-03-10 to 2026-03-14.

## What remains

An 18-candle phone frame still draws the full series first, so neighboring dates overlap until the slider is used. R prints one provenance line when no source is supplied. Python does not. A row with any missing OHLC becomes an empty candle, so the tooltip does not print the cells that were supplied. The prepared table still keeps those cells. R stores each candle as category index, open, close, low, high. Python stores open, close, low, high and puts the labels on the axis. R names the value axis `close (USD)` when that unit was prepared. Python names it with the close column. R `Candles` sets limits through `native` or `vi_customize`. Python accepts `ylim`. Python refuses an x column that is also an OHLC column. On this machine a repeated public R chart of 2000 candles constructs in about 0.03 seconds. The first construction after the previous chart is dropped is about 0.18 seconds. A title, axis, series-color, tooltip-digit, theme, or navigator edit is about 0.02 to 0.03 seconds. The same Python construction plus an option copy spends about 0.021 seconds. HTML export of 2000 candles is about 1.0 seconds in R and about 0.04 seconds in Python, and is separate from construction. A repeated 10,000-candle chart is about 0.16 seconds because the table is copied.
