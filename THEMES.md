# PlotEngine themes

Thirty-two maintained themes, shown on identical supplied observations and the same native three-panel composition. Themes change presentation; values and geometry remain supplied.

[Visual atlas](README.md) / [Theme inheritance source: Python](inst/examples/plotengine/atlas/lifecycle/inheritance.py) / [R](inst/examples/plotengine/atlas/lifecycle/inheritance.R)

## Inspect, derive, save and reuse

| <a href="man/figures/plotengine-atlas/inheritance-minimal-python.png"><img src="man/figures/plotengine-atlas/thumbs/inheritance-minimal-python.png" alt="python: minimal" width="320"></a> | <a href="man/figures/plotengine-atlas/inheritance-customized-python.png"><img src="man/figures/plotengine-atlas/thumbs/inheritance-customized-python.png" alt="python: customized" width="320"></a> |
| :---: | :---: |
| <a href="man/figures/plotengine-atlas/inheritance-minimal-r.png"><img src="man/figures/plotengine-atlas/thumbs/inheritance-minimal-r.png" alt="r: minimal" width="320"></a> | <a href="man/figures/plotengine-atlas/inheritance-customized-r.png"><img src="man/figures/plotengine-atlas/thumbs/inheritance-customized-r.png" alt="r: customized" width="320"></a> |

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

| <a href="man/figures/plotengine-atlas/studio-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/studio-theme-python.png" alt="studio, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/studio-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/studio-theme-r.png" alt="studio, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/studio.py) / [R source](inst/examples/plotengine/atlas/themes/studio.R)

## nocturne

| <a href="man/figures/plotengine-atlas/nocturne-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/nocturne-theme-python.png" alt="nocturne, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/nocturne-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/nocturne-theme-r.png" alt="nocturne, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/nocturne.py) / [R source](inst/examples/plotengine/atlas/themes/nocturne.R)

## editorial

| <a href="man/figures/plotengine-atlas/editorial-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/editorial-theme-python.png" alt="editorial, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/editorial-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/editorial-theme-r.png" alt="editorial, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/editorial.py) / [R source](inst/examples/plotengine/atlas/themes/editorial.R)

## aurora

| <a href="man/figures/plotengine-atlas/aurora-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/aurora-theme-python.png" alt="aurora, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/aurora-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/aurora-theme-r.png" alt="aurora, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/aurora.py) / [R source](inst/examples/plotengine/atlas/themes/aurora.R)

## copper

| <a href="man/figures/plotengine-atlas/copper-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/copper-theme-python.png" alt="copper, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/copper-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/copper-theme-r.png" alt="copper, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/copper.py) / [R source](inst/examples/plotengine/atlas/themes/copper.R)

## ink

| <a href="man/figures/plotengine-atlas/ink-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/ink-theme-python.png" alt="ink, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/ink-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/ink-theme-r.png" alt="ink, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/ink.py) / [R source](inst/examples/plotengine/atlas/themes/ink.R)

## laboratory

| <a href="man/figures/plotengine-atlas/laboratory-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/laboratory-theme-python.png" alt="laboratory, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/laboratory-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/laboratory-theme-r.png" alt="laboratory, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/laboratory.py) / [R source](inst/examples/plotengine/atlas/themes/laboratory.R)

## fieldnotes

| <a href="man/figures/plotengine-atlas/fieldnotes-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/fieldnotes-theme-python.png" alt="fieldnotes, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/fieldnotes-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/fieldnotes-theme-r.png" alt="fieldnotes, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/fieldnotes.py) / [R source](inst/examples/plotengine/atlas/themes/fieldnotes.R)

## blueprint

| <a href="man/figures/plotengine-atlas/blueprint-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/blueprint-theme-python.png" alt="blueprint, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/blueprint-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/blueprint-theme-r.png" alt="blueprint, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/blueprint.py) / [R source](inst/examples/plotengine/atlas/themes/blueprint.R)

## observatory

| <a href="man/figures/plotengine-atlas/observatory-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/observatory-theme-python.png" alt="observatory, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/observatory-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/observatory-theme-r.png" alt="observatory, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/observatory.py) / [R source](inst/examples/plotengine/atlas/themes/observatory.R)

## clinical

| <a href="man/figures/plotengine-atlas/clinical-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/clinical-theme-python.png" alt="clinical, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/clinical-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/clinical-theme-r.png" alt="clinical, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/clinical.py) / [R source](inst/examples/plotengine/atlas/themes/clinical.R)

## journal

| <a href="man/figures/plotengine-atlas/journal-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/journal-theme-python.png" alt="journal, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/journal-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/journal-theme-r.png" alt="journal, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/journal.py) / [R source](inst/examples/plotengine/atlas/themes/journal.R)

## gazette

| <a href="man/figures/plotengine-atlas/gazette-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/gazette-theme-python.png" alt="gazette, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/gazette-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/gazette-theme-r.png" alt="gazette, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/gazette.py) / [R source](inst/examples/plotengine/atlas/themes/gazette.R)

## folio

| <a href="man/figures/plotengine-atlas/folio-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/folio-theme-python.png" alt="folio, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/folio-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/folio-theme-r.png" alt="folio, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/folio.py) / [R source](inst/examples/plotengine/atlas/themes/folio.R)

## atlas

| <a href="man/figures/plotengine-atlas/atlas-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/atlas-theme-python.png" alt="atlas, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/atlas-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/atlas-theme-r.png" alt="atlas, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/atlas.py) / [R source](inst/examples/plotengine/atlas/themes/atlas.R)

## letterpress

| <a href="man/figures/plotengine-atlas/letterpress-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/letterpress-theme-python.png" alt="letterpress, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/letterpress-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/letterpress-theme-r.png" alt="letterpress, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/letterpress.py) / [R source](inst/examples/plotengine/atlas/themes/letterpress.R)

## contrast-light

| <a href="man/figures/plotengine-atlas/contrast-light-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/contrast-light-theme-python.png" alt="contrast-light, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/contrast-light-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/contrast-light-theme-r.png" alt="contrast-light, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/contrast-light.py) / [R source](inst/examples/plotengine/atlas/themes/contrast-light.R)

## contrast-dark

| <a href="man/figures/plotengine-atlas/contrast-dark-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/contrast-dark-theme-python.png" alt="contrast-dark, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/contrast-dark-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/contrast-dark-theme-r.png" alt="contrast-dark, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/contrast-dark.py) / [R source](inst/examples/plotengine/atlas/themes/contrast-dark.R)

## signal

| <a href="man/figures/plotengine-atlas/signal-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/signal-theme-python.png" alt="signal, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/signal-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/signal-theme-r.png" alt="signal, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/signal.py) / [R source](inst/examples/plotengine/atlas/themes/signal.R)

## vellum

| <a href="man/figures/plotengine-atlas/vellum-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/vellum-theme-python.png" alt="vellum, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/vellum-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/vellum-theme-r.png" alt="vellum, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/vellum.py) / [R source](inst/examples/plotengine/atlas/themes/vellum.R)

## swiss

| <a href="man/figures/plotengine-atlas/swiss-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/swiss-theme-python.png" alt="swiss, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/swiss-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/swiss-theme-r.png" alt="swiss, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/swiss.py) / [R source](inst/examples/plotengine/atlas/themes/swiss.R)

## graphite

| <a href="man/figures/plotengine-atlas/graphite-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/graphite-theme-python.png" alt="graphite, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/graphite-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/graphite-theme-r.png" alt="graphite, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/graphite.py) / [R source](inst/examples/plotengine/atlas/themes/graphite.R)

## silence

| <a href="man/figures/plotengine-atlas/silence-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/silence-theme-python.png" alt="silence, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/silence-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/silence-theme-r.png" alt="silence, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/silence.py) / [R source](inst/examples/plotengine/atlas/themes/silence.R)

## porcelain

| <a href="man/figures/plotengine-atlas/porcelain-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/porcelain-theme-python.png" alt="porcelain, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/porcelain-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/porcelain-theme-r.png" alt="porcelain, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/porcelain.py) / [R source](inst/examples/plotengine/atlas/themes/porcelain.R)

## linen

| <a href="man/figures/plotengine-atlas/linen-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/linen-theme-python.png" alt="linen, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/linen-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/linen-theme-r.png" alt="linen, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/linen.py) / [R source](inst/examples/plotengine/atlas/themes/linen.R)

## arctic

| <a href="man/figures/plotengine-atlas/arctic-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/arctic-theme-python.png" alt="arctic, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/arctic-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/arctic-theme-r.png" alt="arctic, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/arctic.py) / [R source](inst/examples/plotengine/atlas/themes/arctic.R)

## slate

| <a href="man/figures/plotengine-atlas/slate-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/slate-theme-python.png" alt="slate, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/slate-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/slate-theme-r.png" alt="slate, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/slate.py) / [R source](inst/examples/plotengine/atlas/themes/slate.R)

## velvet

| <a href="man/figures/plotengine-atlas/velvet-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/velvet-theme-python.png" alt="velvet, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/velvet-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/velvet-theme-r.png" alt="velvet, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/velvet.py) / [R source](inst/examples/plotengine/atlas/themes/velvet.R)

## ember

| <a href="man/figures/plotengine-atlas/ember-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/ember-theme-python.png" alt="ember, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/ember-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/ember-theme-r.png" alt="ember, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/ember.py) / [R source](inst/examples/plotengine/atlas/themes/ember.R)

## circuit

| <a href="man/figures/plotengine-atlas/circuit-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/circuit-theme-python.png" alt="circuit, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/circuit-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/circuit-theme-r.png" alt="circuit, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/circuit.py) / [R source](inst/examples/plotengine/atlas/themes/circuit.R)

## bauhaus

| <a href="man/figures/plotengine-atlas/bauhaus-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/bauhaus-theme-python.png" alt="bauhaus, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/bauhaus-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/bauhaus-theme-r.png" alt="bauhaus, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/bauhaus.py) / [R source](inst/examples/plotengine/atlas/themes/bauhaus.R)

## orchid

| <a href="man/figures/plotengine-atlas/orchid-theme-python.png"><img src="man/figures/plotengine-atlas/thumbs/orchid-theme-python.png" alt="orchid, installed Python" width="320"></a> | <a href="man/figures/plotengine-atlas/orchid-theme-r.png"><img src="man/figures/plotengine-atlas/thumbs/orchid-theme-r.png" alt="orchid, installed R" width="320"></a> |
| :---: | :---: |

[Python source](inst/examples/plotengine/atlas/themes/orchid.py) / [R source](inst/examples/plotengine/atlas/themes/orchid.R)
