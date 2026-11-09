> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Hierarchies

Create, customize, save, and reopen through the installed public R package. These are chart experiences. The tables are illustrative display fixtures. A label prints the supplied name and the supplied value. The charts do not compute a share, a total, a remainder, or a probability.

This atlas captures the lower-level R constructors `vi_treemap` and `vi_sunburst`. Public `Treemap` and `Sunburst` exist in both languages; the README executes those calls. The older native-option pictures in the product gallery are not this atlas.

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/hierarchy-atlas/atlas.R output-r inst/examples/hierarchy-atlas
Rscript inst/examples/hierarchy-atlas/reopen.R output-r output-r
```

`atlas.R` reads the CSV fixtures with data.table, prepares each table with `vi_prepare_hierarchy`, draws with `vi_treemap` or `vi_sunburst`, applies one of the six designs, saves an `.rds` archive, reopens it, checks the supplied values, and exports standalone HTML. A second process opens the Studio treemap, applies Editorial, and saves that result. The sunburst archive stays on Nocturne.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The chart is 560 pixels tall. The browser run reported no page errors. Compact records of series, labels, and interactions are in `browser-notes.json` beside the screenshots.

```r
nodes <- data.table::fread("inst/examples/hierarchy-atlas/shallow.csv")
nodes$parent[!nzchar(nodes$parent)] <- NA_character_
prepared <- vi_prepare_hierarchy(
  nodes,
  roots = "portfolio",
  additive = TRUE,
  metadata = list(source = list(id = "hierarchy-atlas"))
)
chart <- vi_treemap(prepared, label = "label", title = "Supplied portfolio values", theme = NULL)
chart <- vi_design_apply(chart, "studio")
vi_save(chart, "portfolio.rds")
```

`theme = NULL` leaves the design step free to paint the paper and the branch colors. The constructor default `theme = vi_theme()` is the report preset. An explicit `series_options` list replaces the matching series fields. A caller-authored `options$media` list is kept and the narrow rule is not appended.

## What the defaults do

Treemap and sunburst do not share one coat of paint. Area is the supplied value. Containment and ring radius are depth. Sibling color distinguishes branches. That color shift is paint, not a second measurement.

Both charts keep the supplied sibling order (`sort` is null). Labels use `{b}` and `{c}`. There is no `{d}` share. Tooltips use `{b}: {c}` and stay inside the frame. Overlapping labels hide. Hatching is off on these charts. An explicit native `aria.decal.show` still wins, and Cartesian bars keep their own default. A zero stays zero area (`visibleMin` and `childrenVisibleMin` are 0). A missing value is refused by `vi_prepare_hierarchy` before a chart is drawn. A child sum above the supplied parent is refused. The parent is not expanded and the table is not rebalanced.

A treemap parent is a named header. The header prints the name only, so the parent value is not drawn twice. The parent value stays on the node and in the tooltip. Leaf labels print the name and the value. Borders and gaps use the theme paper. The first three generated levels carry the theme palette, so siblings at those depths can take different colors. Deeper levels keep a saturation range for display. Clicking a node zooms to it. The breadcrumb records that path. Emphasis focuses descendants. Selection is single.

A sunburst draws rings from the table depth. Depth of three or less uses an inner radius of 12% and an outer radius of 78%. Depth of four or five uses 8% to 82%. Depth of six or more uses 4% to 86%. The inner hole is paper. One root is a quiet disk, mostly paper with a little of the first palette color, and its children take palette colors. Further rings keep the parent hue and shift it slightly by sibling index. Several roots each take a palette color, and their children keep that hue. Clicking a node makes it the root. Emphasis focuses ancestors. ECharts does not paint a sunburst from a level color array, so the pixels come from each node's own color. An explicit series color, or a levels list the caller wrote, is left alone. The generated level list, including its saturation range, stays in the option for inspection.

More than 24 nodes step the label size to 11 and, on a sunburst, hide labels under 10 degrees. More than 60 nodes step the size to 10, hide sunburst labels under 14 degrees, and print the name only on the ring. The value stays in the tooltip. Below 420 pixels the heading and the scientific subtitle wrap to 240 pixels. A narrow treemap uses 10-pixel labels and a shorter breadcrumb. A narrow sunburst uses an 8% to 70% radius, a 10-pixel label, and a 12-degree minimum.

## Supplied shallow portfolio

`shallow.csv` is Portfolio 100, Methods 46, Field 28, Archive 18, Hold 8. Studio treemap. Nocturne sunburst. The desktop tooltip on Methods reads Methods: 46. Selecting Field keeps Field 28 and fades the other cells. The stored values stay 46, 28, 18, and 8.

| Installed treemap | Installed sunburst |
|---|---|
| ![Supplied portfolio values](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-shallow.png) | ![Supplied portfolio rings](../../../man/figures/hierarchy-atlas/observed-r/desktop/sunburst-shallow.png) |

| Methods tooltip | Field selected |
|---|---|
| ![Methods tooltip](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-shallow-tip.png) | ![Field selected](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-shallow-select.png) |

Zooming the treemap to Methods fills the view with Methods 46. The breadcrumb reads Portfolio, Methods. [Drill](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-shallow-drill.png). The same node on the sunburst becomes the outer ring and still reads Methods 46. The inner disk shows the ancestor value 100 and does not print the name Portfolio. [Sunburst drill](../../../man/figures/hierarchy-atlas/observed-r/desktop/sunburst-shallow-drill.png).

The default treemap picture can show a breadcrumb into Field while Methods, Field, Archive, and Hold are all still drawn. That is the native breadcrumb state. The series data is unchanged.

At 390 pixels the same four values remain. [Narrow treemap](../../../man/figures/hierarchy-atlas/observed-r/narrow/treemap-shallow.png). [Narrow sunburst](../../../man/figures/hierarchy-atlas/observed-r/narrow/sunburst-shallow.png). Hold is a short sunburst arc, and its rotated label is the hardest to read.

A fresh process reopens the treemap, applies Editorial, and keeps Methods 46, Field 28, Archive 18, and Hold 8. The paper and the cell borders follow the new theme.

![Reopened treemap on Editorial](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-reopened.png)

## Four levels

`deep.csv` is Portfolio 100. Research 60 contains Design 24, Measure 22, and Notes 14. Design contains Protocol 14 and Sample 10. Delivery 40 contains Draft 25 and Review 15. Draft contains Visit 16 and Report 9. Editorial treemap. Aurora sunburst. Research descendants stay in one hue family. Delivery descendants stay in another. The angle of a ring is the supplied value. The radius is the depth.

| Installed treemap | Installed sunburst |
|---|---|
| ![Four levels, nested headers](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-deep.png) | ![Four levels, hue families](../../../man/figures/hierarchy-atlas/observed-r/desktop/sunburst-deep.png) |

Zooming the treemap to Design leaves Protocol 14 and Sample 10. The breadcrumb reads Portfolio, Research, Design. [Drill](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-deep-drill.png). Making Research the sunburst root hides Delivery. The inner disk shows 100 without the name Portfolio. Research 60, Design 24, Protocol 14, Sample 10, Measure 22, and Notes 14 stay on the rings. [Sunburst drill](../../../man/figures/hierarchy-atlas/observed-r/desktop/sunburst-deep-drill.png).

[Narrow treemap](../../../man/figures/hierarchy-atlas/observed-r/narrow/treemap-deep.png). [Narrow sunburst](../../../man/figures/hierarchy-atlas/observed-r/narrow/sunburst-deep.png).

## Unbalanced values, including a zero

`unbalanced.csv` is Portfolio 80. Primary 62 contains Alpha 40, Beta 22, and Spare 0. Other 18 contains Tiny 3 and Rest 15. Copper. Spare has no area. Alpha, Beta, Tiny, and Rest keep the supplied numbers. The desktop tooltip on Alpha reads Alpha: 40.

![Supplied unbalanced values](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-unbalanced.png)

[Alpha tooltip](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-unbalanced-tip.png). [390px](../../../man/figures/hierarchy-atlas/observed-r/narrow/treemap-unbalanced.png).

## Many small nodes

Fifty-seven supplied nodes. Portfolio 48, eight groups of 6, and six leaves of 1 under each group. Ink. Group labels print the name and the 6. Leaves under the minimum angle hide their labels. The values stay on the nodes and in the tooltip. The center is a quiet Portfolio 48.

![Supplied groups of one](../../../man/figures/hierarchy-atlas/observed-r/desktop/sunburst-dense.png)

[390px](../../../man/figures/hierarchy-atlas/observed-r/narrow/sunburst-dense.png).

## Long labels

`long.csv` is Portfolio record 90, North Atlantic winter field station 34, High-desert instrument shelter 26, River delta archive, box 14 18, and Coastal pilot notebook, 2019 season 12. Studio. At 390 pixels the long names truncate with an ellipsis and the values stay. The stored names stay full.

![Narrow long labels](../../../man/figures/hierarchy-atlas/observed-r/narrow/treemap-long.png)

[Desktop](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-long.png).

## Parent above the child sum

`remainder.csv` is Portfolio 40, Methods 12, and Field 9. Editorial. The unused 19 is not a node. The two children fill the parent rectangle, because the renderer scales children to the parent content box. The header is the name Portfolio. The parent value 40 stays on the node and in the tooltip. It is not printed again in the header.

![Children fill the parent](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-remainder.png)

## Two roots

`roots.csv` is East 30, Harbor 18, Ridge 12, West 18, and Plain 18. Copper. East and West take different palette colors. Harbor and Ridge stay with East. Plain stays with West.

![Supplied east and west roots](../../../man/figures/hierarchy-atlas/observed-r/desktop/sunburst-roots.png)

[390px](../../../man/figures/hierarchy-atlas/observed-r/narrow/sunburst-roots.png).

## Native branch colors

Ink, with the same four colors on the root level and the child level: `#B4532A`, `#1C1917`, `#78716C`, `#44403C`. Methods, Field, Archive, and Hold take those colors. The supplied values stay 46, 28, 18, and 8.

![Native branch colors](../../../man/figures/hierarchy-atlas/observed-r/desktop/treemap-native.png)

## Limits that remain

- Children fill the parent rectangle. Unused parent mass is not a visible hole, and it is not turned into a remainder node.
- A sunburst drill keeps the ancestor value in the inner disk and does not print the ancestor name there.
- A default treemap breadcrumb can name a child while the full tree is still drawn.
- A short sunburst arc rotates its label. Some of those labels are hard to read.
- More than 24 nodes hide sunburst labels under a wider angle. More than 60 nodes print the name only on the ring.
- A missing value is refused. A child sum above the supplied parent is refused.
- Python has no `vi_treemap` or `vi_sunburst` constructor.
- Cartesian bars still use the library hatching default. These charts turn hatching off for themselves.
- The product-gallery native treemap and sunburst pictures are a separate, earlier route.
