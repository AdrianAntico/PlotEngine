> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# States, scenes, and transitions

Create, customize, save, and reopen through the installed public packages. These are chart experiences. The tables are illustrative fixtures. A cell or an arc prints the supplied states and the supplied weight. The charts do not compute a transition probability, a conserved balance, a causal effect, or a graph metric.

R `Transitions` returns a board. The matrix keeps every supplied cell, including a self-transition and a zero. The directed graph draws the other supplied arcs. Optional holding and population views draw the supplied coordinates. Python `Transitions` is one directed state graph, including self-loops. R `Scene` draws a supplied process with groups and orthogonal routes. Python `Scene` remains the process graph that `Network` calls.

## Reproduce

From the repository root, with PlotEngine installed:

```sh
Rscript inst/examples/transitions-atlas/atlas.R output-r inst/examples/transitions-atlas
Rscript inst/examples/transitions-atlas/reopen.R output-r output-r
python inst/examples/transitions-atlas/atlas.py output-py
```

`atlas.R` reads the CSV fixtures with data.table, draws with `Transitions` and `Scene`, applies one of the six designs, saves an `.rds` archive, reopens it, checks the supplied weights, and exports HTML. A second process opens the Studio board, applies Aurora, and saves that result. The saved board contains the package's label and tooltip formatters, so that theme change calls `vi_config(trust = TRUE)`. `atlas.py` does the same with Polars and `.vi` archives.

Desktop captures use a 1440×900 viewport. Narrow captures use a 390-pixel-wide viewport. Each panel is 560 pixels tall. The browser run reported no page errors. Compact records of series, weights, and interactions are in `browser-notes.json` beside the screenshots.

```r
states <- data.table::fread("inst/examples/transitions-atlas/states.csv")
transitions <- data.table::fread("inst/examples/transitions-atlas/transitions.csv")
board <- Transitions(
  states, transitions, focus = "intake",
  design = "studio", columns = 1, height = 560
)
vi_save(board, "states.rds")
```

```python
import polars as pl
import plotengine as vi

states = pl.read_csv("inst/examples/transitions-atlas/states.csv")
transitions = pl.read_csv("inst/examples/transitions-atlas/transitions.csv").rename({"from": "source", "to": "target"})
chart = vi.Transitions(
    states, transitions, label="label", value="value", layout="circular",
    theme="studio", height=560, title="Supplied state changes",
)
chart.save("states.vi")
```

An explicit `native` list replaces the matching series fields. The Python native example keeps `symbol = "circle"` and `selectedMode = "multiple"`, and the zero stays 0.

## What the defaults do

The matrix prints each supplied pair. An absent pair stays absent. Color runs from the theme paper toward the theme color across the supplied finite range. It is a reading aid. It is not a probability. The focused state's outgoing cells keep a border. That border marks the supplied `focus`. It is not an importance score.

The directed graph keeps self-transitions off the arcs and in the matrix. Every other supplied weight is printed on its arc, including zero. With more than twelve arcs those numbers are omitted. Below 420 pixels the arc numbers hide and the heading wraps. The hover still names the supplied states and the weight. Focus draws that state larger and in the second theme color. Other states use the first theme color. Edges that leave the focused state use that first color. The remaining edges are quieter. Edge width stays constant, so width is not the weight. Selection is single. Emphasis keeps the adjacent states.

Python draws the same table as rounded state chips on a circle, one theme color, with self-loops included. A self-loop uses a larger curve than the other arcs. That curve is display geometry. A name of at most 16 characters stays horizontal. Supplied `x` and `y` use layout none and keep those coordinates. A long name on the right-hand extreme points left. R `Transitions` does not take coordinates. Its graph stays circular.

Holding and population lines draw the supplied points. A missing holding value stays a gap. `connectNulls` stays false. Scene positions come from the existing layered placement of the supplied relationships. An explicit relationship color is kept. Other relationship strokes follow the theme. Group boxes are presentation around the supplied membership.

## Supplied states

`transitions.csv` is Intake to Review 6, Review to Hold 0, Hold to Archive 4, Intake to Intake 2, and Archive to Review 1. Focus is Intake. Studio.

| Installed matrix | Installed directed graph |
|---|---|
| ![Intake to Review is 6, and the self-transition is 2](../../../man/figures/transitions-atlas/observed-r/desktop/states-studio/matrix.png) | ![The zero stays on Review to Hold](../../../man/figures/transitions-atlas/observed-r/desktop/states-studio/network.png) |

The matrix cell hover reads `Intake -> Review: 6`. The arc hover reads `Review -> Hold: 0`. Selecting Intake keeps its neighbors. [Matrix hover](../../../man/figures/transitions-atlas/observed-r/desktop/states-studio/matrix-tip.png). [Arc](../../../man/figures/transitions-atlas/observed-r/desktop/states-studio/network-edge-tip.png). [Selection](../../../man/figures/transitions-atlas/observed-r/desktop/states-studio/network-select.png).

At 390 pixels the four states stay on the ring and the arc numbers hide.

![Narrow directed transitions](../../../man/figures/transitions-atlas/observed-r/narrow/states-studio/network.png)

Python draws the same weights, including the Intake loop labeled 2.

![Installed Python state changes](../../../man/figures/transitions-atlas/observed-python/desktop/states-circular/states.png)

A fresh process reopens the board, applies Aurora, and keeps 6, 0, 4, 2, and 1. Intake stays the focused state. The paper and the arc-label chip follow the new theme.

![Reopened directed transitions on Aurora](../../../man/figures/transitions-atlas/observed-r/desktop/states-reopened/network.png)

## Long names, more states, and supplied curves

`long-states.csv` stores four station names. Copper. The matrix widens and the names wrap. The weights are 6, 0, 3, and a self-transition of 2.

![Long state names](../../../man/figures/transitions-atlas/observed-r/desktop/states-long/matrix.png)

Python places those names at the supplied coordinates. The right-hand names point back into the frame. The stored coordinates stay 12, 88, 18, and 84.

![Placed state names](../../../man/figures/transitions-atlas/observed-python/desktop/states-long/states.png)

`many-transitions.csv` is six states, including Review to Approve 0 and an Intake self-transition of 6. Ink. Intake is focused.

![Six supplied states](../../../man/figures/transitions-atlas/observed-r/desktop/states-many/network.png)

`holding.csv` includes a missing Review value at duration 2. `populations.csv` is Intake 12, 9, 7 and the other supplied series. Editorial. The gap stays open.

| Supplied holding times | Supplied populations |
|---|---|
| ![Review breaks at the missing duration](../../../man/figures/transitions-atlas/observed-r/desktop/states-curves/holding.png) | ![Intake is 12, 9, and 7](../../../man/figures/transitions-atlas/observed-r/desktop/states-curves/population.png) |

## Supplied process

`scene-edges.csv` is Request, Screen, Revise, Approve, and Archive, with groups Intake and Review. The route from Revise back to Screen is labeled `returns`. Aurora uses the theme stroke for every relationship.

![Layered process](../../../man/figures/transitions-atlas/observed-r/desktop/scene-layered/scene.png)

The same relationships on Nocturne keep the supplied `returns` color `#aa3377`.

![Marked returns route](../../../man/figures/transitions-atlas/observed-r/desktop/scene-marked/scene.png)

At 390 pixels the groups stack their nodes and the node text truncates. The relationship labels stay.

![Narrow process](../../../man/figures/transitions-atlas/observed-r/narrow/scene-layered/scene.png)

## Limits

- A wide circular chart leaves open space beside the ring because the ring is limited by the height.
- Below 420 pixels the arc numbers hide. The matrix still prints the supplied cells.
- At 390 pixels, process node text truncates inside the bars.
- Arc numbers can sit close together near the middle of a four-state ring. The hover still reports the supplied weight.
- The Python self-loop is a small loop beside the state. Its label is the supplied weight.
- Python has no matrix, holding view, population view, or focus argument.
- R does not place transition nodes from supplied coordinates.
- A saved R board contains the package formatters. Changing its theme later calls `vi_config(trust = TRUE)`.
- Force layout is available on the Python graph. Its positions are not in these screenshots.
- Layered scene coordinates are the existing placement of the supplied relationships. They are display geometry.
