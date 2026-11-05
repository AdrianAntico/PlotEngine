# PlotEngine themes

Thirty-two maintained themes, shown on identical supplied observations and the same native three-panel composition. Themes change presentation; values and geometry remain supplied.

[Visual atlas](README.md) Ãƒâ€šÃ‚Â· [Theme inheritance source: Python](inst/examples/plotengine/atlas/lifecycle/inheritance.py) Ãƒâ€šÃ‚Â· [R](inst/examples/plotengine/atlas/lifecycle/inheritance.R)

## Inspect, derive, save and reuse

|   |   |
| --- | --- |
| ![python: minimal](man/figures/plotengine-atlas/inheritance-minimal-python.png) | ![python: customized](man/figures/plotengine-atlas/inheritance-customized-python.png) |
| ![r: minimal](man/figures/plotengine-atlas/inheritance-minimal-r.png) | ![r: customized](man/figures/plotengine-atlas/inheritance-customized-r.png) |

```python
import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({'Month': ['Jan','Feb','Mar','Apr','May','Jun'], 'Observed': [24.,32.,29.,45.,48.,58.], 'Comparison': [27.,29.,36.,39.,47.,52.]})
print(data)
base = pe.Theme(
    'studio',
)
research = pe.Theme(
    'research',
    extends=base,
    lineStyle=pe.lineStyle(width=4),
    title=pe.title(
        fontSize=24,
        fontFamily='Georgia, serif',
    ),
)
print(research.inspect())
with TemporaryDirectory() as directory:
    path = Path(directory) / 'research.json'
    pe.Save(research, path)
    restored = pe.Open(path)
chart = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=base,
)
customized = pe.Lines(
    data,
    x='Month',
    y=['Observed', 'Comparison'],
    theme=restored,
)
customized = pe.Update(
    customized,
    series=pe.series(target='Comparison',
        lineStyle=pe.lineStyle(
            type='dashed',
            width=2,
        ),
    ),
)
```

```r
library(PlotEngine)
library(data.table)
data <- data.table(
  Month=c("Jan","Feb","Mar","Apr","May","Jun"),
  Observed=c(24,32,29,45,48,58),
  Comparison=c(27,29,36,39,47,52)
)
print(data)
base <- Theme(
  "studio"
)
research <- Theme(
  "research",
  extends=base,
  lineStyle=lineStyle(width=4),
  title=title(
    fontSize=24,
    fontFamily="Georgia, serif"
  )
)
print(research)
path <- tempfile(fileext=".json")
Save(research,path)
restored <- Open(
  path
)
chart <- Lines(
  data,
  x="Month",
  y=c("Observed","Comparison"),
  theme=base
)
customized <- Lines(
  data,
  x="Month",
  y=c("Observed","Comparison"),
  theme=restored
)
customized <- Update(
  customized,
  series=series(target="Comparison",
    lineStyle=lineStyle(
      type="dashed",
      width=2
    )
  )
)
```

## studio

|   |   |
| --- | --- |
| ![studio, installed Python](man/figures/plotengine-atlas/studio-theme-python.png) | ![studio, installed R](man/figures/plotengine-atlas/studio-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/studio.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/studio.R)

## nocturne

|   |   |
| --- | --- |
| ![nocturne, installed Python](man/figures/plotengine-atlas/nocturne-theme-python.png) | ![nocturne, installed R](man/figures/plotengine-atlas/nocturne-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/nocturne.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/nocturne.R)

## editorial

|   |   |
| --- | --- |
| ![editorial, installed Python](man/figures/plotengine-atlas/editorial-theme-python.png) | ![editorial, installed R](man/figures/plotengine-atlas/editorial-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/editorial.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/editorial.R)

## aurora

|   |   |
| --- | --- |
| ![aurora, installed Python](man/figures/plotengine-atlas/aurora-theme-python.png) | ![aurora, installed R](man/figures/plotengine-atlas/aurora-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/aurora.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/aurora.R)

## copper

|   |   |
| --- | --- |
| ![copper, installed Python](man/figures/plotengine-atlas/copper-theme-python.png) | ![copper, installed R](man/figures/plotengine-atlas/copper-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/copper.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/copper.R)

## ink

|   |   |
| --- | --- |
| ![ink, installed Python](man/figures/plotengine-atlas/ink-theme-python.png) | ![ink, installed R](man/figures/plotengine-atlas/ink-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/ink.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/ink.R)

## laboratory

|   |   |
| --- | --- |
| ![laboratory, installed Python](man/figures/plotengine-atlas/laboratory-theme-python.png) | ![laboratory, installed R](man/figures/plotengine-atlas/laboratory-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/laboratory.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/laboratory.R)

## fieldnotes

|   |   |
| --- | --- |
| ![fieldnotes, installed Python](man/figures/plotengine-atlas/fieldnotes-theme-python.png) | ![fieldnotes, installed R](man/figures/plotengine-atlas/fieldnotes-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/fieldnotes.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/fieldnotes.R)

## blueprint

|   |   |
| --- | --- |
| ![blueprint, installed Python](man/figures/plotengine-atlas/blueprint-theme-python.png) | ![blueprint, installed R](man/figures/plotengine-atlas/blueprint-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/blueprint.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/blueprint.R)

## observatory

|   |   |
| --- | --- |
| ![observatory, installed Python](man/figures/plotengine-atlas/observatory-theme-python.png) | ![observatory, installed R](man/figures/plotengine-atlas/observatory-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/observatory.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/observatory.R)

## clinical

|   |   |
| --- | --- |
| ![clinical, installed Python](man/figures/plotengine-atlas/clinical-theme-python.png) | ![clinical, installed R](man/figures/plotengine-atlas/clinical-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/clinical.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/clinical.R)

## journal

|   |   |
| --- | --- |
| ![journal, installed Python](man/figures/plotengine-atlas/journal-theme-python.png) | ![journal, installed R](man/figures/plotengine-atlas/journal-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/journal.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/journal.R)

## gazette

|   |   |
| --- | --- |
| ![gazette, installed Python](man/figures/plotengine-atlas/gazette-theme-python.png) | ![gazette, installed R](man/figures/plotengine-atlas/gazette-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/gazette.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/gazette.R)

## folio

|   |   |
| --- | --- |
| ![folio, installed Python](man/figures/plotengine-atlas/folio-theme-python.png) | ![folio, installed R](man/figures/plotengine-atlas/folio-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/folio.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/folio.R)

## atlas

|   |   |
| --- | --- |
| ![atlas, installed Python](man/figures/plotengine-atlas/atlas-theme-python.png) | ![atlas, installed R](man/figures/plotengine-atlas/atlas-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/atlas.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/atlas.R)

## letterpress

|   |   |
| --- | --- |
| ![letterpress, installed Python](man/figures/plotengine-atlas/letterpress-theme-python.png) | ![letterpress, installed R](man/figures/plotengine-atlas/letterpress-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/letterpress.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/letterpress.R)

## contrast-light

|   |   |
| --- | --- |
| ![contrast-light, installed Python](man/figures/plotengine-atlas/contrast-light-theme-python.png) | ![contrast-light, installed R](man/figures/plotengine-atlas/contrast-light-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/contrast-light.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/contrast-light.R)

## contrast-dark

|   |   |
| --- | --- |
| ![contrast-dark, installed Python](man/figures/plotengine-atlas/contrast-dark-theme-python.png) | ![contrast-dark, installed R](man/figures/plotengine-atlas/contrast-dark-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/contrast-dark.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/contrast-dark.R)

## signal

|   |   |
| --- | --- |
| ![signal, installed Python](man/figures/plotengine-atlas/signal-theme-python.png) | ![signal, installed R](man/figures/plotengine-atlas/signal-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/signal.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/signal.R)

## vellum

|   |   |
| --- | --- |
| ![vellum, installed Python](man/figures/plotengine-atlas/vellum-theme-python.png) | ![vellum, installed R](man/figures/plotengine-atlas/vellum-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/vellum.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/vellum.R)

## swiss

|   |   |
| --- | --- |
| ![swiss, installed Python](man/figures/plotengine-atlas/swiss-theme-python.png) | ![swiss, installed R](man/figures/plotengine-atlas/swiss-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/swiss.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/swiss.R)

## graphite

|   |   |
| --- | --- |
| ![graphite, installed Python](man/figures/plotengine-atlas/graphite-theme-python.png) | ![graphite, installed R](man/figures/plotengine-atlas/graphite-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/graphite.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/graphite.R)

## silence

|   |   |
| --- | --- |
| ![silence, installed Python](man/figures/plotengine-atlas/silence-theme-python.png) | ![silence, installed R](man/figures/plotengine-atlas/silence-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/silence.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/silence.R)

## porcelain

|   |   |
| --- | --- |
| ![porcelain, installed Python](man/figures/plotengine-atlas/porcelain-theme-python.png) | ![porcelain, installed R](man/figures/plotengine-atlas/porcelain-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/porcelain.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/porcelain.R)

## linen

|   |   |
| --- | --- |
| ![linen, installed Python](man/figures/plotengine-atlas/linen-theme-python.png) | ![linen, installed R](man/figures/plotengine-atlas/linen-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/linen.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/linen.R)

## arctic

|   |   |
| --- | --- |
| ![arctic, installed Python](man/figures/plotengine-atlas/arctic-theme-python.png) | ![arctic, installed R](man/figures/plotengine-atlas/arctic-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/arctic.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/arctic.R)

## slate

|   |   |
| --- | --- |
| ![slate, installed Python](man/figures/plotengine-atlas/slate-theme-python.png) | ![slate, installed R](man/figures/plotengine-atlas/slate-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/slate.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/slate.R)

## velvet

|   |   |
| --- | --- |
| ![velvet, installed Python](man/figures/plotengine-atlas/velvet-theme-python.png) | ![velvet, installed R](man/figures/plotengine-atlas/velvet-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/velvet.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/velvet.R)

## ember

|   |   |
| --- | --- |
| ![ember, installed Python](man/figures/plotengine-atlas/ember-theme-python.png) | ![ember, installed R](man/figures/plotengine-atlas/ember-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/ember.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/ember.R)

## circuit

|   |   |
| --- | --- |
| ![circuit, installed Python](man/figures/plotengine-atlas/circuit-theme-python.png) | ![circuit, installed R](man/figures/plotengine-atlas/circuit-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/circuit.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/circuit.R)

## bauhaus

|   |   |
| --- | --- |
| ![bauhaus, installed Python](man/figures/plotengine-atlas/bauhaus-theme-python.png) | ![bauhaus, installed R](man/figures/plotengine-atlas/bauhaus-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/bauhaus.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/bauhaus.R)

## orchid

|   |   |
| --- | --- |
| ![orchid, installed Python](man/figures/plotengine-atlas/orchid-theme-python.png) | ![orchid, installed R](man/figures/plotengine-atlas/orchid-theme-r.png) |

[Python source](inst/examples/plotengine/atlas/themes/orchid.py) Ãƒâ€šÃ‚Â· [R source](inst/examples/plotengine/atlas/themes/orchid.R)
