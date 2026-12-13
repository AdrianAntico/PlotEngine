# Findings

## PE-END-01 — Grouped line endpoint labels overlap

**Severity:** Important. Both languages. Reproduces the earlier PE-002a observation with new pixels.

**Expected.** Two series that finish 0.25 apart show two readable endpoint names.

**Actual.** The names occupy the same text box. In R they also leave the plot.

Python fixture:

```python
import polars as pl, plotengine as pe
df = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr"] * 2,
    "region": ["Harbor"] * 4 + ["Market"] * 4,
    "amount": [10.0, 12.0, 11.0, 18.0, 9.0, 14.0, 13.0, 18.25],
})
chart = pe.Lines(df, x="month", y="amount", group="region", theme="journal",
                 TitleParams=pe.TitleParams(text="Harbor and Market"))
```

R fixture: the same columns in a `data.table`, `Lines(...)`, `theme = "journal"`.

Both options set `endLabel = {show: true, formatter: "{a}", distance: 8}` and `labelLayout = {moveOverlap: "shiftY", hideOverlap: false}`. Python sets `grid.right` to 120 (`python/src/plotengine/charts.py`). The R option’s `grid.right` was 44 (`R/highlevel_configure.R` adds the end label and does not reserve that gutter).

Chrome measured two “Harbor” and two “Market” text boxes. Each pair shares an origin: `(0, -7)` and `(23, -3)`.

Evidence: `evidence/probe-grouped-lines-close.png`, `evidence/r-probe-grouped.png`, `evidence/interact.json` key `grouped`.

**Resolution.** Keep one endpoint label per series, separate their boxes, and use the same reserved gutter in both languages. `moveOverlap: "shiftY"` is already requested and is not sufficient for this fixture.

## PE-DATE-01 — Date columns use different axis types

**Severity:** Important. Parity and the meaning of irregular time.

Python:

```python
import datetime, polars as pl, plotengine as pe
df = pl.DataFrame({"t": [datetime.date(2026,1,1), datetime.date(2026,1,2), datetime.date(2026,1,20)], "y": [1.0, 2.0, 3.0]})
pe.Lines(df, x="t", y="y").option["xAxis"]["type"]  # "category"
```

A timezone-aware `Datetime` becomes `"time"`. `XAxisParams(type="time")` also forces `"time"` on a `Date` column, so the escape hatch exists. The default does not use it. The source comment says the category domain is intentional (`charts.py`).

R:

```r
dt <- data.table::data.table(t = as.Date(c("2026-01-01","2026-01-02","2026-01-20")), y = c(1,2,3))
PlotOption(Lines(dt, x = "t", y = "y"))$xAxis$type  # "time"
```

`R/highlevel_create.R` sets `x_type` to `"time"` for `Date` and `POSIXct`.

**Resolution.** Pick one default and implement it in both hosts. State it in the README language-differences section.

## PE-CAL-01 — Calendar cellSize does not change the painted grid

**Severity:** Important. Supported `CalendarParams` field.

Python, identical input dates:

| cellSize | SHA-256 of the 1280×900 screenshot |
| --- | --- |
| default `["auto","auto"]` | `0b338f1bbaca49f8a0d4a2da6f15734b16c55857c0f997c52aa9d2f9efde2066` |
| `["auto", 28]` | same as default |
| `12` | `6bf1804f79fec67d8a213c164e05e2b327f9d2e570fbb9b02478c50984e17a09` |
| `80` | same as 12 |
| `["auto", 80]` | same as 12 |

The 12-versus-80 pair differs from the default pair because those charts also set `width=900`. Within each pair the pixels match. `chart.option["calendar"]["cellSize"]` does store 12 or 80. The product’s calendar also sets `left`, `right`, `top`, and `bottom`, and nothing in `plotengine.js` mentions `cellSize`. The box wins and the field is silent.

R stores `list("auto", 28)`, `28`, and `c(22, 28)`. `c("auto", 28)` errors with “calendar.cellSize violates native union/array/tuple element types” because `c()` turns 28 into `"28"`.

Evidence: `evidence/probe-cal-12.png`, `evidence/probe-cal-80.png`.

**Resolution.** Honor `cellSize` in the painted calendar, or refuse it when the box owns the geometry, with a message that says so.

## PE-AGENT-01 — Installed agent guides call an unexported function

**Severity:** Important for the agent user. The README path is healthy.

```r
library(PlotEngine)
"vi_discover" %in% getNamespaceExports("PlotEngine")  # FALSE
system.file("AGENT_USABILITY.md", package = "PlotEngine")
# /tmp/r-lib/PlotEngine/AGENT_USABILITY.md
vi_discover("lines")  # could not find function "vi_discover"
```

`inst/AGENT_EFFECTIVENESS.md` gives the same instruction. The README section “Ask what the library can draw” prints exports and signatures and says the natural-language catalog is not exported.

**Resolution.** Rewrite those installed files to the signature contract, or stop installing them.

## Minor

### PE-KEY-01

After focusing `.vi-resize-se`, ArrowRight left the host width at 740. The handle has `tabIndex=0`, `role=separator`, and an accessible name, and `vi-resize.js` has no keydown listener. Tab lists do respond to arrows (`interact.json` `tabs.selected` moved to the second tab).

### PE-ERR-01

`Lines` with `y="missing"` raises `VIError: VI_MAPPING: missing columns ['missing']` in Python and `mapping: missing` in R. `theme="not-a-theme"` names the legal themes in R and says `VI_DESIGN: unknown registered name 'not-a-theme'` in Python.

### PE-HEAT-01

`evidence/py-family-heatmap.png` shows all 28 supplied cells and a save icon in the top-right corner, outside the grid. `evidence/probe-heatmap-dense.png` and `evidence/r-probe-heatmap-dense.png` open a window onto a 40 by 40 matrix. The icons stay outside the cells. R labels inside the window overlap. This is the earlier PE-005, and the save-icon-in-cell part did not recur.

### PE-LABEL-01

`evidence/probe-long-labels.png`. Six long category names on a bar chart. The default window keeps the bars readable and splits one label so the token “lab” sits alone.

### PE-FOREST-01

`evidence/probe-forest-exact.png` and `evidence/r-probe-forest.png`. Intervals match the supplied lower and upper. The side table prints pi as 3.14159 (Python) or 3.142 (R). Python’s option JSON still contains `3.141592653589793` and `-0.0`.

### PE-TEST-01

Recorded in `appendix/tests.md`. The public constructors used in this review ran. The failures sampled are tests that still reference `vi_evolution`, unqualified `TitleParams` / `GuideParams` / `ComponentsParams`, or expectations the current Params contract does not throw.

## Line style, retested

Not a finding.

```python
df = pl.DataFrame({"x": ["a","b","c"], "a": [1.0,2.0,3.0], "b": [3.0,2.0,1.0]})
both = pe.Lines(df, x="x", y=["a","b"], LineStyleParams=pe.LineStyleParams(width=6, type="dashed"))
one = pe.Lines(df, x="x", y=["a","b"], SeriesParams=pe.SeriesParams(target="a", LineStyleParams=pe.LineStyleParams(width=6, type="dashed")))
pe.Update(both, LineStyleParams=pe.LineStyleParams(width=2, type="solid"))
pe.Update(one, SeriesParams=pe.SeriesParams(target="b", LineStyleParams=pe.LineStyleParams(width=1, type="dotted")))
```

Top-level parameters styled both series. A series target styled one series. `Update` followed the same rule. The R probe matched (`evidence/probes-r.json` key `linestyle`).
