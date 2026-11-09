> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Networks and flows

Create, customize, save, and reopen through the installed public packages. These are chart experiences. The tables are illustrative relationship fixtures. A link prints the supplied endpoints and the supplied weight. The charts do not compute centrality, a community, a path length, a flow total, a conserved balance, or a transition probability.

`Network` and `Sankey` exist in R and Python. Python `Network` calls `Scene`. R `vi_network` and `vi_sankey` are the lower-level constructors. State boards, self-transitions, and process scenes are in the [transitions atlas](../transitions-atlas).

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/relations-atlas/atlas.R output-r inst/examples/relations-atlas
Rscript inst/examples/relations-atlas/reopen.R output-r output-r
python inst/examples/relations-atlas/atlas.py output-py
```

`atlas.R` reads the CSV fixtures with data.table, draws with `Network` and `Sankey`, applies one of the six designs, saves an `.rds` archive, reopens it, checks the supplied weights, and exports HTML. A second process opens the Studio network, applies Aurora, and saves that result. `atlas.py` does the same with Polars and `.vi` archives. The Python atlas has no thirty-node ring and no second-process theme change.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. The chart is 560 pixels tall. The browser run reported no page errors. Compact records of series, weights, and interactions are in `browser-notes.json` beside the screenshots.

```r
nodes <- data.table::fread("inst/examples/relations-atlas/network-nodes.csv")
links <- data.table::fread("inst/examples/relations-atlas/network-links.csv")
chart <- Network(
  nodes, links,
  label = "label", weight = "flow", layout = "circular",
  design = "studio", height = 560, title = "Supplied directed links"
)
vi_save(chart, "network.rds")
```

```python
import polars as pl
import plotengine as vi

nodes = pl.read_csv("inst/examples/relations-atlas/network-nodes.csv")
links = pl.read_csv("inst/examples/relations-atlas/network-links.csv")
chart = vi.Network(
    nodes, links, label="label", value="flow", layout="circular",
    theme="studio", height=560, title="Supplied directed links",
)
chart.save("network.vi")
```

An explicit `series_options` list, or Python `native`, replaces the matching series fields. A caller label position is kept. The inward placement below is only the default for a long name on the right-hand extreme of a layout-none chart.

## What the defaults do

Node color distinguishes supplied identities. It is paint in the order the nodes were supplied. It is not a community or a flow total. R uses the theme palette for the first 24 nodes and one color after that. Python graph nodes stay the theme series color. An explicit series color is kept, and the per-node colors are then left unset.

Arrows mark direction. Edges that share a target fan apart. A single edge keeps the series curve, and its link style stays empty. With a weight column and at most twelve links, the supplied number prints on the edge. Further links omit that label. Overlapping numbers hide. The hover still names the endpoints and the weight, including zero. A node hover names the supplied identity. A Sankey node total is not printed.

Force repulsion, edge length, gravity, and friction are display spacing. They are not path length. Those positions move between renders, so this atlas uses `circular` and layout `none`. Layout none stores the supplied coordinates. The drawing engine maps that extent onto the series box. That mapping is presentation geometry. The stored numbers stay the supplied numbers.

A circular layout rotates a name of at most 16 characters around the ring and leaves a margin for that rotation. A longer name stays horizontal. On layout none, a long name on the right-hand extreme points left, into the frame, and wraps near 168 pixels.

Symbol size, when left at the default 32, is 34 nodes through 12, 26 through 28, 20 through 60, and 14 after that. An explicit size stays. Python symbol size stays 35. R selection is single. Python selection is multiple. Emphasis focuses adjacent nodes. Hatching is off. Below 420 pixels the heading and subtitle wrap, edge numbers hide, and the ring keeps margin for the rotated names.

Sankey reads left to right. `nodeAlign = "left"` is that reading order. Node order is the first time each name appears in the source column, then a new target. It is not a sort. Ribbon width is the supplied weight. A zero link is kept and draws as a hairline. Node height follows the drawing engine's ribbons. It is not a supplied node weight and it is not a balanced total. A missing weight, a negative weight, and a cycle are refused.

## Supplied directed links

`network-links.csv` is alpha to shared 7.25, beta to shared 2, alpha to beta 0, shared to quiet 4, north to shared 3, and south to quiet 1. Studio in R. The same table in Python.

| Installed R | Installed Python |
|---|---|
| ![Supplied directed links](../../../man/figures/relations-atlas/observed-r/desktop/network-circular.png) | ![Supplied directed links](../../../man/figures/relations-atlas/observed-python/desktop/network-circular.png) |

Hovering the alpha-to-shared curve reads `alpha -> shared: 7.25`. Selecting Shared keeps its neighbors and fades South. [Edge](../../../man/figures/relations-atlas/observed-r/desktop/network-circular-edge-tip.png). [Selection](../../../man/figures/relations-atlas/observed-r/desktop/network-circular-select.png). The node hover reads Alpha, with no computed total.

At 390 pixels the six names stay on the ring. [Narrow](../../../man/figures/relations-atlas/observed-r/narrow/network-circular.png).

A fresh process reopens the network, applies Aurora, and keeps 7.25, 2, 0, 4, 3, and 1. The paper and the label halo follow the new theme.

![Reopened network on Aurora](../../../man/figures/relations-atlas/observed-r/desktop/network-reopened.png)

## Supplied coordinates and long names

`placed-nodes.csv` stores Alpha, Beta, Shared, and Quiet at the supplied coordinates, including a link of 0. Nocturne. The option keeps Quiet at x 1040. The picture maps that extent across the frame.

![Supplied coordinates](../../../man/figures/relations-atlas/observed-r/desktop/network-placed.png)

`long-nodes.csv` stores four station names and the weights 6, 3, 4, and 1. Copper. The long names wrap inside the frame. On a 390-pixel frame those same names wrap against the corner nodes.

| Desktop | 390 pixels |
|---|---|
| ![Supplied long labels](../../../man/figures/relations-atlas/observed-r/desktop/network-long.png) | ![Narrow long labels](../../../man/figures/relations-atlas/observed-r/narrow/network-long.png) |

## Thirty nodes

R draws n01 through n30 as one directed ring. Ink. One color, symbol size 20, and no edge-value labels, because the links have no weight column.

![Supplied ring of thirty nodes](../../../man/figures/relations-atlas/observed-r/desktop/network-dense.png)

## Supplied flows

`flows.csv` is Methods to Field 12, Methods to Archive 9, Field to Report 7, Archive to Report 4, and Hold to Report 0. The node order is Methods, Field, Archive, Hold, Report. Editorial. Hold is a hairline. The node hover reads Methods. The Methods-to-Field hover reads `Methods -> Field: 12`.

| Installed flows | Native series color |
|---|---|
| ![Supplied flows, including a zero](../../../man/figures/relations-atlas/observed-r/desktop/sankey-flows.png) | ![Ink series color #112233, zero kept](../../../man/figures/relations-atlas/observed-r/desktop/sankey-native.png) |

`stages.csv` is an unbalanced set of stage flows, including Hold to Report 0. Aurora. The ribbons are the supplied weights. They are not forced to match.

![Supplied flows across stages](../../../man/figures/relations-atlas/observed-r/desktop/sankey-stages.png)

At 390 pixels the heading and the scientific subtitle wrap, and Report stays in the frame. [Narrow flows](../../../man/figures/relations-atlas/observed-r/narrow/sankey-flows.png).

## Limits

- Force layout is available. Its pixel positions are not stable, so they are not in these screenshots.
- Some edge numbers hide when they overlap. The hover still reports the supplied weight.
- A zero Sankey ribbon is a hairline. The value stays 0.
- Layout none maps the supplied extent to the series box. The stored coordinates are unchanged.
- A 390-pixel frame wraps long placed names against the nodes.
- Python graph nodes use one theme color. R cycles the palette through 24 nodes.
- Python symbol size stays 35. R steps the default size with the node count.
- State boards and process scenes are in the transitions atlas.
