> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Ordinary mixed analytical layers

Run `source(system.file("examples/layered-workbench.R",package="PlotEngine"))` to view the board, or `Rscript layered-workbench.R NEW_EXPORT_DIRECTORY` to save a portable offline copy.

The first chart combines directly supplied observed bars, a forecast line, a conversion line on a second axis, an explicitly supplied prediction interval and a reference target. The other charts demonstrate `vi_bar(...,group="channel",stack=TRUE)` and an ordinary constructor with one extra layer. Colors, dashes, widths, labels, axis bounds, typography, tooltip precision and supplied intervals are named arguments. Native options and JavaScript callbacks remain available.

Connected interval glyphs require value/time coordinates. Bands join adjacent supplied rows visually; no statistical estimate, quantile, probability or missing state is calculated. Endpoint tooltips identify the interval, kind and level and show the supplied lower, upper and estimate values. Bands no longer appear as misleading scalar values in an axis tooltip.

`grouped-performance.json` retains seven alternating before/after measurements for20,000 rows and1,000 factor groups, with identical native options: median.35s to.10s; R allocation322,096,152 to2,333,216bytes. This measures grouped-option construction on one Windows R4.5.2 process, excluding widget serialization and browser time. It is not a general production or cross-package comparison.

`browser-results.json` records seven actual browser checks and204 focused installed expectations. Independent acceptance is separate.
