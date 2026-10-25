# Comparable supplied-data panels in one public call

Run `source(system.file("examples/supplied-facets.R",package="VisualizationIntelligence"))` or `Rscript supplied-facets.R NEW_DIRECTORY` for a portable offline board.

```r
vi_facet(function(part) vi_bar(part,"month","value",group="channel",stack=TRUE),
         by="region", data=prepared_table, columns=3, scales="fixed")
```

An existing retained chart can also use `vi_facet(chart,"region")`. The builder form partitions first, so users do not need an ambiguous global grouped chart or a preparation envelope. Multiple facet keys are supported. Typed keys, first-occurrence panel order, original rows, uncertainty records and known supplied-frame identity/source indexes come from the existing data-owner partition helper.

Fixed/free/free_x/free_y display scales preserve explicit native and typed bounds. Fixed ranges include supplied interval endpoints and signed-stack extents. Category coordinates are remapped to their correct shared labels; missing categories do not become zero. Group colors remain consistent when group order changes. Adjacent numeric panel keys get distinguishable default labels when ordinary short formatting collides. Native chart builders are accepted with `scales="free"`; supply shared native bounds in the builder when desired.

The result is an ordinary board. `$facets$keys` and `$facets$ids` identify its panels; `$facets$charts` contains ordinary native VI charts with current metadata for `vi_update_many()`. Match by typed IDs when panel order changes. Customize the retained source/builder before faceting. Only observed panels are created; unsupported relational/row-indexed geometry and missing facet keys refuse explicitly.

44focused installed facet expectations and23owner partition expectations pass. Seven actual browser checks cover categories/scales/colors, physical linked selection, nextafter/negative-zero/source rows and responsive same-instance resizing. Initial bar animations must finish before a physical hit is tested; no R-object update is counted as browser success.
