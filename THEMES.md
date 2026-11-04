# PlotEngine themes

Nocturne is the first-call default. Select another built-in by name, or derive an immutable portable value through `Theme`. The same typed Style vocabulary controls charts and theme values. Explicit chart configuration has higher priority. A derived value does not globally register or mutate its parent.

## Inspect, derive, save and reuse

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140)
)
print(data)
base <- Theme("nocturne")
research <- Theme(
  "research",
  extends = base,
  LineStyle = LineStyle(width = 4),
  TitleStyle = TitleStyle(fontSize = 22)
)
chart <- Lines(
  data,
  x = "Month",
  y = "Revenue",
  theme = research
)
print(research)
file <- tempfile(fileext = ".json")
Save(research, file)
reopened <- Open(file)
```

```python
import plotengine as pe
import polars as pl
data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
})
print(data)
base = pe.Theme("nocturne")
research = pe.Theme(
    "research",
    extends=base,
    LineStyle=pe.LineStyle(width=4),
    TitleStyle=pe.TitleStyle(fontSize=22),
)
chart = pe.Lines(
    data,
    x="Month",
    y="Revenue",
    theme=research,
)
print(research.inspect())
from tempfile import TemporaryDirectory
from pathlib import Path
with TemporaryDirectory() as directory:
    path = Path(directory) / "research.json"
    pe.Save(research, path)
    reopened = pe.Open(path)
```

## Maintained native-engine reference gallery

These 32 illustrations preserve the qualified predecessor theme engine's visual lineage. They are reference assets, not new-source API/browser acceptance. Native theme definitions remain the implementation basis.

| Theme | Reference |
|---|---|
| `studio` | ![studio](man/figures/readme-m6/theme-studio.png) |
| `nocturne` | ![nocturne](man/figures/readme-m6/theme-nocturne.png) |
| `editorial` | ![editorial](man/figures/readme-m6/theme-editorial.png) |
| `aurora` | ![aurora](man/figures/readme-m6/theme-aurora.png) |
| `copper` | ![copper](man/figures/readme-m6/theme-copper.png) |
| `ink` | ![ink](man/figures/readme-m6/theme-ink.png) |
| `laboratory` | ![laboratory](man/figures/readme-m6/theme-laboratory.png) |
| `fieldnotes` | ![fieldnotes](man/figures/readme-m6/theme-fieldnotes.png) |
| `blueprint` | ![blueprint](man/figures/readme-m6/theme-blueprint.png) |
| `observatory` | ![observatory](man/figures/readme-m6/theme-observatory.png) |
| `clinical` | ![clinical](man/figures/readme-m6/theme-clinical.png) |
| `journal` | ![journal](man/figures/readme-m6/theme-journal.png) |
| `gazette` | ![gazette](man/figures/readme-m6/theme-gazette.png) |
| `folio` | ![folio](man/figures/readme-m6/theme-folio.png) |
| `atlas` | ![atlas](man/figures/readme-m6/theme-atlas.png) |
| `letterpress` | ![letterpress](man/figures/readme-m6/theme-letterpress.png) |
| `contrast-light` | ![contrast-light](man/figures/readme-m6/theme-contrast-light.png) |
| `contrast-dark` | ![contrast-dark](man/figures/readme-m6/theme-contrast-dark.png) |
| `signal` | ![signal](man/figures/readme-m6/theme-signal.png) |
| `vellum` | ![vellum](man/figures/readme-m6/theme-vellum.png) |
| `swiss` | ![swiss](man/figures/readme-m6/theme-swiss.png) |
| `graphite` | ![graphite](man/figures/readme-m6/theme-graphite.png) |
| `silence` | ![silence](man/figures/readme-m6/theme-silence.png) |
| `porcelain` | ![porcelain](man/figures/readme-m6/theme-porcelain.png) |
| `linen` | ![linen](man/figures/readme-m6/theme-linen.png) |
| `arctic` | ![arctic](man/figures/readme-m6/theme-arctic.png) |
| `slate` | ![slate](man/figures/readme-m6/theme-slate.png) |
| `velvet` | ![velvet](man/figures/readme-m6/theme-velvet.png) |
| `ember` | ![ember](man/figures/readme-m6/theme-ember.png) |
| `circuit` | ![circuit](man/figures/readme-m6/theme-circuit.png) |
| `bauhaus` | ![bauhaus](man/figures/readme-m6/theme-bauhaus.png) |
| `orchid` | ![orchid](man/figures/readme-m6/theme-orchid.png) |
