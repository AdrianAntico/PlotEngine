from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[2]
s=json.loads((root/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))
charts=[n for n in s['public_api']['charts'] if not n.endswith('Layer')]
api=f'''# PlotEngine API reference

The public model is **construct -> configure with typed values -> Update existing objects**. Constructors never inspect an existing chart and silently turn into updates.

## Constructors

{', '.join('`'+n+'`' for n in charts)}.

Each constructor exposes native-field configuration values as actual named arguments. Copy a typed parameter name and call the same name, recursively. Supplied columns describe observations, intervals, coordinates, graph relationships or other prepared geometry. Mathematical calculations remain upstream.

## Typed native configuration

There are {len(s['public_api']['constructors'])} generated configuration constructors. `title`, `lineStyle`, `axis`, `legend`, `tooltip`, `itemStyle` and `series` are ordinary callable objects with real formals. Native property spelling remains exact. Python keywords alone gain `_`; `global_` maps exactly to native `global`. R retains `global`.

Use R `names(formals(lineStyle))` / `?lineStyle`, or Python `inspect.signature(pe.lineStyle)` / `help(pe.lineStyle)`. Native declaration types and literal alternatives come from the pinned ECharts source. Nested objects are typed constructors, not arbitrary configuration dictionaries. Omission inherits existing values; explicit NULL/None clears.

Axis indexes are native zero-based indexes. `series(target=...)` chooses an exact authored id or unambiguous series name. A chart's direct Y vector constructs multiple independent series without extra layers.

## Layers and composition

`LineLayer`, `BarLayer`, `AreaLayer`, `ScatterLayer`, `EffectScatterLayer`, `CandlestickLayer` and `BoxplotLayer` carry supplied-column and native-axis roles. Candlestick Y columns are ordered open, close, lowest, highest; boxplot columns are minimum, Q1, median, Q3, maximum. All dimensions are supplied, never estimated. These layers preserve supplied dimensions and validate their native context. Expert native series use `NativeChart(series=series(type=...))`; generated signature coverage and actual runtime/browser evidence are reported separately.

`Display(charts, columns=2)` makes an automatic grid. `kind="tabs"` and `kind="sections"` preserve the existing alternate composition modes; grid placement is expressed by a nested board, never silently ignored. Named charts provide stable selectors; layout rows, spans, nesting and breakpoints reuse the existing composition implementation. `Update(board, view=...)` targets an explicit child/path. Shared retained styling omits the view selector. Grouped construction uses `group` and `display`.

## Retained and application updates

`Update(chart, lineStyle=...)` returns an edited retained chart. `Update(live, ...)` uses existing sparse native transport. Presentation updates preserve scientific datasets and unaffected components. R sends are asynchronous; `State(live)` reports native completion. Python receipts can be passed to the existing live handle's `wait_painted`.

`Output`, `Render`, `Live` and `State` provide the R Shiny host interface. Python `Live(chart)` serves the current retained chart or composition. Supplied-state `World`, `Play`, `Pause`, `Step`, `Rewind`, `Seek` and `Snapshot` reuse the existing lifecycle. Host-specific indexing and asynchronous boundaries are documented in the installed help; no atomic browser-camera capture is promised.

## Themes and persistence

`Theme(name, extends=..., lineStyle=..., title=...)` creates an immutable portable value through the existing theme registry. Pass it as `theme=`. `Save` and `Open` preserve editable chart/composition archives or portable theme values. R editable chart archives use `.rds`; HTML is a separate exported snapshot. `Export` writes interactive HTML with existing local assets. `DataOnlyOption` retains the callback-free supplied-interval/diagnostic representation.

## Native callbacks and security

Executable callbacks require explicit permission: R `Trust(TRUE)` then `JS(code)`, or Python `with pe.Trust(True): pe.JS(code)`. Ordinary strings are never silently executed. Trust is not stored in archives and no saved declaration grants permission. The existing renderer, scientific mapping guards, callback admission and genuine native paint acknowledgements remain authoritative.

## Coverage and qualification

[The single native authority](../../inst/schema/echarts-option-6.1.0.json), [coverage inventory](../../inst/config/plotengine-coverage-1.0.0.json), generated code and installed signatures are independently inspectable. Coverage and qualification remain explicitly incomplete where the native source/path, semantic documentation or runtime test is pending. Generated signatures alone are not product acceptance. See [migration status](MIGRATION.md).
'''
(root/'docs-site/source/API.md').write_text(api,encoding='utf-8',newline='\n')
setup_r='''library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140)
)
print(data)
'''
setup_py='''import plotengine as pe
import polars as pl
data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
})
print(data)
'''
r=setup_r+'''base <- Theme("nocturne")
research <- Theme(
  "research",
  extends = base,
  lineStyle = lineStyle(width = 4),
  title = title(fontSize = 22)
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
'''
py=setup_py+'''base = pe.Theme("nocturne")
research = pe.Theme(
    "research",
    extends=base,
    lineStyle=pe.lineStyle(width=4),
    title=pe.title(fontSize=22),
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
'''
text='# PlotEngine themes\n\nNocturne is the first-call default. Select another built-in by name, or derive an immutable portable value through `Theme`. The same typed Style vocabulary controls charts and theme values. Explicit chart configuration has higher priority. A derived value does not globally register or mutate its parent.\n\n## Inspect, derive, save and reuse\n\n```r\n'+r+'```\n\n```python\n'+py+'```\n\n## Maintained native-engine reference gallery\n\nThese 32 illustrations preserve the qualified predecessor theme engine\'s visual lineage. They are reference assets, not new-source API/browser acceptance. Native theme definitions remain the implementation basis.\n\n'
names='studio nocturne editorial aurora copper ink laboratory fieldnotes blueprint observatory clinical journal gazette folio atlas letterpress contrast-light contrast-dark signal vellum swiss graphite silence porcelain linen arctic slate velvet ember circuit bauhaus orchid'.split()
text+='| Theme | Reference |\n|---|---|\n'
for name in names:
 path=f'man/figures/readme-m6/theme-{name}.png'
 assert (root/path).is_file(),path
 text+=f'| `{name}` | ![{name}](../../../{path}) |\n'
(root/'docs-site/source/docs/THEME-NATIVE-REFERENCE.md').write_text(text,encoding='utf-8',newline='\n')
(root/'inst/examples/plotengine/theme.R').write_text(r,encoding='utf-8',newline='\n')
(root/'inst/examples/plotengine/theme.py').write_text(py,encoding='utf-8',newline='\n')
print('Synchronized API reference and 32 preserved theme references; generated two standalone typed-theme programs')
