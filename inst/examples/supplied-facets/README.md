> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Comparable supplied-data panels

Run `source(system.file("examples/supplied-facets.R",package="PlotEngine"))` or `Rscript supplied-facets.R NEW_DIRECTORY` for a portable offline board.

The script partitions the supplied regional table with `vi_partition_series()` and composes one ordinary stacked bar per observed region with `Display()`. Panel ids are the region names. Each chart keeps its own scale, selection, and the signed values in its rows. A group column inside a panel, here `channel`, stays a series on that chart.

Only observed regions become panels. A missing region key is refused by the partition helper. This example does not share one axis across panels. Set explicit bounds on the builder when a comparison needs the same scale.

