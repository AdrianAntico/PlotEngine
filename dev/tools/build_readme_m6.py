"""Comprehensive README: original VI m6 teaching model, current PlotEngine examples.

Authoring inputs: inst/examples/plotengine/readme/{CONTENT.json,*.py,*.R}.
Runtime construction is deliberately separate from deterministic document emission.
The example manifest binds each full-size picture to its exact installed program.
"""
from pathlib import Path
import argparse,hashlib,json,re,ast,inspect,subprocess,os
ROOT=Path(__file__).resolve().parents[2]
EX=ROOT/'inst/examples/plotengine/readme'
FIG=ROOT/'man/figures/readme-14'
REFERENCE='bb42b5f25b908d25706591798ade181985b570a1'
R_LIVE='library(PlotEngine)\nlibrary(data.table)\nlibrary(shiny)\n\ndata <- data.table(\n  id=c("a", "b"),\n  value=c(1, 2)\n)\nprint(data)\nui <- fluidPage(\n  actionButton("rename", "Change title"),\n  Output("chart", height="400px")\n)\nserver <- function(input, output, session) {\n  chart <- Bars(\n    data,\n    x="id",\n    y="value",\n    keys="id"\n  )\n  output$chart <- Render(chart)\n  live <- Live(\n    "chart",\n    session,\n    chart=chart\n  )\n  observeEvent(input$rename, {\n    Update(\n      live,\n      TitleParams=TitleParams(\n        text="Live supplied bars"\n      )\n    )\n  })\n}\napp <- shinyApp(ui, server)\n# Start explicitly when a browser session is wanted:\n# shiny::runApp(app)\n'
NAV=' / '.join('['+title+'](#'+slug+')'for title,slug in [('Visual gallery','visual-gallery'),('Quick start','quick-start'),('Core concepts','core-concepts'),('Chart types','chart-types'),('Display types','display-types'),('Customization','customization'),('Themes','themes'),('Interaction','interaction-and-lifecycle'),('Composition','advanced-composition'),('API reference','public-api-index'),('Parity','language-differences'),('Limitations','limitations')])
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def all_families():
 families=json.loads((EX/'CONTENT.json').read_text(encoding='utf-8'))['families']
 for f in families:
  for e in f['examples']:
   e['python']=(EX/(e['id']+'.py')).read_text(encoding='utf-8');e['r']=(EX/(e['id']+'.R')).read_text(encoding='utf-8')
 return families

def image(id,language):return 'man/figures/readme-14/'+id+'-'+language+'.png'
def block(code,language):return '```'+language+'\n'+code.strip()+'\n```\n'
def example(e):
 s=['<details>','<summary><a id="example-'+e['id']+'"></a>'+e['title']+'</summary>','']
 if e.get('note'):s +=[e['note'],'']
 for language,label,ext in [('python','Python / Polars','py'),('r','R / data.table','R')]:
  s +=['<details>','<summary>'+label+'</summary>','',block(e[language],language)]
  if e['shot']:s+=['!['+e['title']+' - '+label+']('+image(e['id'],language)+')','']
  s+=['[Complete executable '+label+'](inst/examples/plotengine/readme/'+e['id']+'.'+ext+')','','</details>','']
 return '\n'.join(s+['</details>',''])
THEME_GROUPS = [
 ('signature', 'Signature collection', ['studio','nocturne','editorial','aurora','copper','ink']),
 ('scientific', 'Scientific and field notebooks', ['laboratory','fieldnotes','blueprint','observatory','clinical','atlas']),
 ('publication', 'Publication and print', ['journal','gazette','folio','letterpress','vellum']),
 ('light', 'Quiet and light', ['silence','porcelain','linen','arctic','contrast-light']),
 ('dark', 'Dark and high contrast', ['graphite','slate','velvet','ember','circuit','contrast-dark']),
 ('expressive', 'Expressive and graphic', ['signal','swiss','bauhaus','orchid']),
]

def host_example(code,language,label,tail=()):
 return ['<details>','<summary>'+label+'</summary>','',block(code,language),*tail,'','</details>','']

def family_anchor(name):
 return {'lifecycle':'lifecycle-examples','Treemap':'hierarchy','Sunburst':'hierarchy','Sankey':'network',
         'Surface3D':'surface','Points3D':'surface','Path3D':'surface',
         'Vectors3D':'surface','SurfaceViews':'surface'}.get(name,name.lower())

MOVED={
 'lines-facet-minimal','lines-facet-common','lines-display-tabs','lines-display-sections','display-minimal',
 'lines-facet-advanced','lines-display-layout','display-common','display-relayout','tabs-advanced',
 'lifecycle','update-continue','data-only-interval','agent-discover','parameters','theme-installed',
}

def category_order(model):
 want=['foundational','statistical','scientific','temporal','relationships','composition','advanced']
 found={item[0]:item for item in model['categories']}
 if set(found)!=set(want):raise ValueError('README category order drift')
 return [found[name] for name in want]

def linked_shot(src,alt,href,width):
 return '<a href="'+href+'"><img src="'+src+'" width="'+str(width)+'" alt="'+alt+'"></a>'


PROVENANCE=['<details>','<summary>How PlotEngine treats supplied values, scientific context and provenance</summary>','','PlotEngine draws a chart from a table you have already prepared. It is for R and Python analysts who want the scientific numbers to stay the numbers they supplied, and who still want a chart they can title, zoom, group, save, and reopen.','','A forest interval, histogram count, survival curve, and node annotation are supplied columns. PlotEngine does not estimate, bin, smooth analytical data, or roll a hierarchy up. Computing those values stays with you or the analytical package that produced them. Native line smoothing is a drawing choice, not new observations.','','The same idea is available in R with data.table and Python with Polars. Name your table and columns, apply typed native configuration, and edit with `Update`. `Display` composes independently constructed charts. Within grouped constructors, use `DisplayParams=DisplayParams(...)`; [typed display settings](docs-site/source/docs/DISPLAY-PARAMS.md) expose grids, tabs, sections and responsive layouts. `World` walks supplied states. `Save` and `Open` preserve an editable object; `Export` creates browser HTML. `Assets(path)` copies the runtime scripts, and `Mount(chart)` returns the record a host page passes to `VIR.mount` in R or `VIPython.mount` in Python. The chart stays in the host document, with its toolbox, zoom, selection, theme, and resize frame. Nocturne is the first-call default, with 32 installed themes.','','This comprehensive learning interface restores the original [PlotEngine README](https://github.com/AdrianAntico/PlotEngine/blob/'+REFERENCE+'/README.md). Every migrated program constructs and prints its own inputs. Full-size current-package images sit beside the corresponding R/Python code. [Coverage and provenance](inst/examples/plotengine/readme/COVERAGE.json) record every original example, including changed or unsupported interfaces.','','</details>']

def render():
 from build_domain_gallery import index as domain_index
 families=all_families();model=json.loads((EX/'CONTENT.json').read_text(encoding='utf-8'));by={f['family']:f for f in families};a=[];add=a.extend
 add(['# PlotEngine','','[![PlotEngine architecture: prepared values to living visualizations](man/figures/plotengine-architecture.png)](docs-site/source/docs/architecture/plotengine.svg)','','**Prepared values. Intelligent presentation. Native ECharts power.**','','PlotEngine turns a prepared table into an interactive chart in R and Python. Name the columns. The values on the chart are the values you supplied.\n\n- 33 chart families, 12 geographic and native variants, and 32 themes.\n- R uses data.table. Python uses Polars.\n- Lines, Bars, Forest, Choropleth, Surface3D, and the other family constructors draw the chart.\n- TitleParams, AxisParams, SeriesParams, LegendParams, TooltipParams, and VisualMapParams customize it. The parameter name is the constructor name. Update edits the chart you hold.\n- Display and DisplayParams place charts and grouped panels. Save and Open keep an editable object. Export writes a browser page. Assets and Mount place that same chart in a host page. Nocturne is the default theme.','',NAV + ' / [Plot Studio](docs-site/source/docs/PLOT-STUDIO.md)','','Regenerate with `python dev/tools/build_readme_m6.py`. [Build and verification instructions](docs-site/source/docs/BUILD-VISUAL-ATLAS.md).','','## Chart types','','<a id="chart-gallery"></a>','','Each full-sized picture introduces a family. Follow its link to minimal, labeled, grouped, themed and advanced examples in this README. These are actual installed outputs, not decorative concepts.',''])
 chart_names=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))['public_api']['charts']
 add(['Find a family below, or expand one category for visual previews. Every preview links to its full-size image. Family links land on a labeled disclosure; individual examples and themes also have direct anchors. Browser Find can reveal text inside disclosures.','','| See the result | Find your task and chart family |','| --- | --- |'])
 for slug,title,description,members in category_order(model):
  links=['['+n+'](#'+family_anchor(n)+')' for n in chart_names if not n.endswith('Layer') and family_anchor(n) in members]
  links += ['['+by[n]['title']+'](#'+family_anchor(n)+')' for n in members if n in ['composition','lifecycle','world','evolution']]
  hero=next((by[n].get('hero') for n in members if by[n].get('hero')),None)
  preview=('<a href="'+image(hero,'python')+'"><img src="'+image(hero,'python')+'" width="176" alt="'+title+' - full-size native chart"></a>') if hero else ''
  add(['| '+preview+' | **['+title+'](#gallery-'+slug+')**<br>'+description+'<br>'+' / '.join(links)+' |'])
  if slug=='scientific':
   add(['| <a href="#geographic-and-native-charts"><img src="man/figures/domains/Choropleth-python.png" width="176" alt="Geographic and native charts"></a> | **[Geographic and native charts](#geographic-and-native-charts)**<br>Maps, streams, polar geometry, matrix cells, and grouped, stacked, stepped, and smoothed drawings on the shared engines.<br>[Choropleth](docs-site/source/docs/NATIVE-DOMAINS.md#choropleth) / [GeoPoints](docs-site/source/docs/NATIVE-DOMAINS.md#geopoints) / [GeoBubbles](docs-site/source/docs/NATIVE-DOMAINS.md#geobubbles) / [GeoRoutes](docs-site/source/docs/NATIVE-DOMAINS.md#georoutes) / [Open the set](#geographic-and-native-charts) |'])
 add([''])
 for slug,title,description,members in category_order(model):
  add(['<a id="gallery-'+slug+'"></a>','<details>','<summary>'+title+' - visual previews</summary>','',description,'','| Preview | Preview |','| --- | --- |'])
  cells=[]
  for name in members:
   f=by[name]
   if f.get('gallery')is False or not f.get('hero'):continue
   e=next(e for e in f['examples']if e['id']==f['hero'])
   if not e['shot']:continue
   src=image(e['id'],'python')
   cells.append('**['+f['title']+'](#'+f['family']+')**<br>[!['+f['title']+']('+src+')]('+src+')<br>'+f['blurb'])
  for i in range(0,len(cells),2):add(['| '+' | '.join((cells[i:i+2]+['[Explore '+title+'](#'+slug+')'])[:2])+' |'])
  add(['','</details>',''])
 for slug,title,description,members in category_order(model):
  if slug in ('composition','advanced'):continue
  if slug=='temporal':add([domain_index(heading='## Geographic and native charts'),''])
  add(['## '+title,'','<a id="'+slug+'"></a>','',description.replace('Display, tabs, and sections','Display boards, tabs, and sections'),'', ' / '.join('['+by[n]['title']+'](#'+family_anchor(n)+')'for n in members),''])
  for name in members:
   f=by[name]
   shown=[e for e in f['examples'] if e['id'] not in MOVED]
   if not shown:continue
   if name!=slug:add(['<a id="'+family_anchor(name)+'"></a>',''])
   thumb=('<a href="'+image(f['hero'],'python')+'"><img src="'+image(f['hero'],'python')+'" align="right" width="160" alt="'+f['title']+' - open full-size rendered example"></a>') if f.get('hero') else ''
   add(['### '+f['title']+' '+thumb,'',f['blurb'],'','<details>','<summary>Explore '+f['title']+' - '+str(len(shown))+' examples, from minimal to advanced</summary>',''])
   if name=='evolution':add(['The retired `Evolution` constructor is represented by a single-view `World`. Supplied state, cadence and scenario roles remain explicit. No calendar or interpolation meaning is inferred.',''])
   for e in shown:add([example(e)])
   add(['</details>','<br clear="all">',''])
  add([NAV,''])
 add(['## Parameter discovery','','<a id="parameter-discovery"></a>','','Use ordinary IDE completion and explicit installed signatures: `inspect.signature(pe.Lines)`, `inspect.signature(pe.TitleParams)`, R `formals(Lines)` and `formals(TitleParams)`. Constructor help describes native applicability. The retired natural-language catalog and permissive unknown-field probe are not exported by PlotEngine. Their original demonstration is explicitly replaced with signature/export inspection.','','[Typed parameter/native-path inventory](docs-site/source/docs/NATIVE-NAME-CONFIGURATION.md) / [Full API guide](docs-site/source/API.md). The naming inventory is a source/signature check, not proof of every native option combination.','','### Configure one series or dozens',''])
 for row in json.loads((ROOT/'inst/examples/plotengine/vectorized/MANIFEST.json').read_text(encoding='utf-8')):
  add(['<details>','<summary>'+row.get('title',row.get('slug',row['Python']))+'</summary>',''])
  for lang,key in [('python','Python'),('r','R')]:add(host_example((EX/('vector-'+row[key])).read_text(encoding='utf-8'),lang,key+' - complete vectorized configuration'))
  add(['</details>',''])
 add(['## Themes','','<a id="themes"></a>','','All 32 themes use the same supplied measurements and composition below. Each complete program demonstrates the theme on an area chart, bars and points. Themes change paper, type, palette and native presentation; they do not change data. Expand either host example to reproduce its image.',''])
 themes=json.loads((ROOT/'inst/designs/theme-catalog.json').read_text(encoding='utf-8'))
 add(['| Installed preview | Visual collection and themes |','| --- | --- |'])
 for slug,label,names in THEME_GROUPS:
  add(['| <a href="#theme-collection-'+slug+'"><img src="'+image('theme-'+names[0],'python')+'" width="176" alt="'+label+' installed preview"></a> | **['+label+'](#theme-collection-'+slug+')**<br>'+' / '.join('['+name+'](#theme-'+name+')' for name in names)+' |'])
 add([''])
 for slug,label,names in THEME_GROUPS:
  add(['<a id="theme-collection-'+slug+'"></a>','<details>','<summary>'+label+' - '+', '.join(n.title() for n in names)+'</summary>',''])
  for theme in names:
   add(['<details>','<summary><a id="theme-'+theme+'"></a>'+theme.title()+' - full-size preview and R/Python programs</summary>','','### '+theme.title(),'', '![Installed '+theme+' theme - Python]('+image('theme-'+theme,'python')+')',''])
   for language,ext in [('python','py'),('r','R')]:
    code=(EX/('theme-'+theme+'.'+ext)).read_text(encoding='utf-8')
    add(host_example(code,language,'Python / Polars' if language=='python' else 'R / data.table',['![Theme '+theme+' - '+language+']('+image('theme-'+theme,language)+')']))
   add(['</details>',''])
  add(['</details>',''])
 add(['### Theme inheritance and targeted overrides','','Derive a value with `Theme("research", extends=Theme("studio"), ...)`, save it, reopen it, and reuse that value. Custom themes do not create global registrations. Exact named targets change one series while preserving supplied observations.',''])
 for lang,ext in [('python','py'),('r','R')]:add(host_example((EX/('theme-inheritance.'+ext)).read_text(encoding='utf-8'),lang,('Python / Polars' if lang=='python' else 'R / data.table')+' - inherit, override, save and reuse',['![Inheritance and targeted override - '+lang+']('+image('theme-inheritance',lang)+')']))
 add(['## Interaction and lifecycle','','<a id="lifecycle"></a>','<a id="save-reopen"></a>','','`Save` writes an editable archive; `Open` restores it. `Export` writes HTML. The lifecycle examples above include native configuration and edits after reopening. An archive is the retained scientific/presentation object; it is not an atomic browser camera, zoom, active tab or focus capture. A drag resize stays in the browser until Python `chart.capture_size(record)` or R `CaptureSize(chart, record)` stores that box; Save and Open then restore it.','','For a running Python view, `Live(chart)` opens the existing local session; `Update(live, view=..., ...)` edits a targeted panel and `Snapshot(live)` reads the last observed native-painted state. R uses `Output`, `Render` and `Live` within Shiny. Those session operations need a connected browser; a noninteractive script cannot manufacture a paint acknowledgment.','','<details>','<summary>Python - live session, targeted update and observed snapshot</summary>','',"```python\n# Interactive session: keep this context open while the browser is connected.\n\nimport plotengine as pe\n\nimport polars as pl\n\ndata = pl.DataFrame(\n    {'id': ['a', 'b'], 'value': [1.0, 2.0]},\n)\n\nprint(data)\n\nchart = pe.Bars(\n    data,\n    x='id',\n    y='value',\n    keys='id',\n)\n\nwith pe.Live(chart) as live:\n    print(live.url)\n    live.wait_ready()\n    receipt = pe.Update(\n        live,\n        TitleParams=pe.TitleParams(text='Live supplied bars'),\n    )\n    live.wait_painted(receipt)\n    observed = pe.Snapshot(live)\n```",'','</details>','','The interactive snippet is intentionally not auto-started during documentation regeneration. Its installed lifecycle is covered by the source-specific live acceptance record; the static programs are independently executed.','','The corresponding R session uses the existing Shiny host. This block builds an app; start it explicitly to exercise browser updates.','',*host_example(R_LIVE,'r','R - build a Shiny app with a live title update'),'## Default presentation contracts','','Automatic Cartesian reading space measures native tick glyphs, axis names and adjacent controls in the current viewport. Explicit native geometry and dedicated scientific layouts remain caller-owned. [Scope and limits](docs-site/source/docs/AXIS-LAYOUT.md).','','Ordinary Lines and Areas use straight connections between supplied observations in both languages. Explicit `smooth=True` / `smooth=TRUE` requests native curved drawing. Supplied density uses its existing shape-preserving policy; empirical steps, events and scientific trajectories retain their own contracts. None of these choices estimate observations.','','A sole grouped measure uses the supplied group name for its legend and endpoint label. Additional measures/layers include their measure name. Missing source/currentness metadata remains retained without a repetitive placeholder caption; supplied provenance and family-specific scientific qualifications stay visible.','','## Language differences','','<a id="language-differences"></a>','','Both hosts provide the 33 family constructors, typed native components, immutable retained edits, composition, supplied-state Worlds and editable persistence. Deliberate host boundaries remain:','','- R and Python use matching Params constructor names. R examples attach `PlotEngine` and `data.table`, then call exported constructors directly. Namespace qualification is reserved for real name collisions.','- Python uses Polars and `None`; R uses data.table and `NULL`. A reserved Python keyword alone receives an underscore; R/native property spelling is preserved.','- R `Export(chart, path)` has no `overwrite` argument. Python Export accepts it. `Save` has an explicit overwrite choice in both hosts. For editable R charts, use a `.rds` path; other R suffixes select browser HTML.','- `Assets(path)` and `Mount(chart)` are the host-page contract in both languages. R calls `VIR.mount(element, chart)` after loading `r-mount.js`. Python calls `VIPython.mount(element, chart)` after loading `python-mount.js`. `Export` remains the standalone page. A host that owns the box with `data-vi-sizing="host"` or `data-vi-resize="off"` fills that box; otherwise the resize frame stays available, including inside a report.','- Live R rendering belongs to Shiny; Python exposes a local context-managed session. Genuine native completion is required in both.','- Safe data-only export is distinct from interactive rendering and downstream report import/publication. No arbitrary executable JavaScript is made safe by exporting it.','- Removed legacy recipe, discovery and column-style roles are recorded per demonstration in the coverage inventory rather than exposed through compatibility aliases.','- A Date column and a timezone-aware datetime use a time axis in both languages, so irregular dates are spaced by elapsed time. A timezone-naive Python datetime stays categorical. Character date strings stay categorical. XAxisParams(type="category") or type="time" selects the other axis. Python bar charts keep one category slot per supplied row. An R bar whose x column is Date uses a time axis.','','## Public API index','','<a id="public-api-index"></a>','','| Family / operation | Purpose |','| --- | --- |'])
 chart_names=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))['public_api']['charts']
 # Purposeful operation groups; the full technical vocabulary stays in help.
 api_groups=[('Foundational plots',['Lines','Bars','Areas','Points','Pie','Funnel','Gauge']),('Statistical and supplied distributions',['Histogram','Distribution','Boxes','Forest','Diagnostics']),('Scientific and multivariate plots',['Heatmap','Parallel','Candles','Radar','Ternary','Vectors','Vectors3D','Surface3D','SurfaceViews','Bar3D','Points3D','Path3D']),('Relationships and hierarchies',['Network','Chord','Sankey','Treemap','Sunburst','Tree','Scene']),('Temporal plots',['Calendar','Transitions'])]
 if {n for _,names in api_groups for n in names}!={n for n in chart_names if not n.endswith('Layer')}:raise ValueError('API index family coverage drift')
 # Replace the undifferentiated table header emitted above.
 del a[-2:]
 add(['### Plot types','','Expand a related family group; every constructor links to its independent examples.',''])
 for label,names in api_groups:
  add(['<details>','<summary>'+label+' - '+', '.join(names)+'</summary>','','| Family | Purpose |','| --- | --- |'])
  for name in names:add(['| [`'+name+'`](#'+family_anchor(name)+') | Supplied '+name+' observations and typed native configuration |'])
  add(['','</details>',''])
 for label,rows in [
  ('Layers and composition',[('LineLayer / BarLayer / AreaLayer / ScatterLayer / EffectScatterLayer / CandlestickLayer / BoxplotLayer','Independent supplied layers and secondary-axis routing'),('Display','Boards, tabs, sections, spans and responsive composition'),('World','Supplied-state playback and explanation')]),
  ('Themes and visual customization',[('Theme','Built-in or inherited reusable theme values')]),
  ('Typed configuration constructors',[('ComponentsParams / NamedComponentsParams','Typed ordered components and named native records; no anonymous configuration containers'),('DataZoomParams / InsideZoomParams / SliderZoomParams / ToolboxZoomParams','Named native zoom modes and toolbox feature'),('GuideParams','Explicit supplied-state presentation columns'),('TitleParams / TextStyleParams / SubtextStyleParams','Titles and typography'),('LegendParams / ToolboxParams / TooltipParams','Legends, native actions and readouts'),('AxisParams / GridParams / DataZoomParams / BrushParams','Axes, framing and exploration'),('SeriesParams / LineStyleParams / AreaStyleParams / ItemStyleParams / LabelParams','Exact series targets and native presentation'),('MarkLineParams / MarkPointParams / MarkAreaParams','Supplied annotations'),('VisualMapParams / InRangeParams / OutOfRangeParams','Conditional native color and marker size'),('Grid3DParams / ViewControlParams / LightParams / RealisticMaterialParams','3D camera, lighting and material configuration')]),
  ('Expanded native plot types',[('Choropleth / GeoPoints / GeoBubbles / GeoRoutes','Local geographic regions, locations and directed supplied routes'),('ThemeRiver / PictorialBar / EffectScatter','Native stream layout, repeated symbols and ripple emphasis'),('MatrixHeatmap / PolarLines / PolarBars / PolarScatter','Supplied matrix cells and angle/radius geometry'),('FlowGL','Native continuous particles over supplied vectors; no final paint or snapshot guarantee'),('Bars(group, barGap) / Bars(stacked) / Areas(stacked) / Lines(step, smooth)','Grouped, stacked, stepped and smoothed charts use the canonical constructors')]),
  ('Advanced native construction',[('NativeChart','Typed native expert construction')]),
  ('Updates, interaction, and persistence',[('Update','Incremental targeted configuration, replacement, data and layout edits'),('Save / Open / Export','Editable archive and browser output'),('Assets','Copy the browser runtime into a host directory'),('Mount','Host-page record for `VIR.mount` / `VIPython.mount`'),('PlotOption','Caller-isolated native option inspection'),('Live / State / Snapshot','Mounted sessions and observed native state'),('Play / Pause / Step / Rewind / Seek','Existing supplied playback controls'),('DataOnlyOption','Explicit safe supplied-data representation')]),
 ]:
  add(['### '+label,'','| Operation / configuration | Purpose |','| --- | --- |'])
  for name,meaning in rows:add(['| `'+name+'` | '+meaning+' |'])
  add([''])
 add(['','[Typed component collections and named zoom modes](docs-site/source/docs/CONFIGURATION-COLLECTIONS.md) compose advanced configuration without anonymous containers. All nested configuration constructors are documented in the [Params vocabulary and installed help](docs-site/source/docs/PARAMS-REFERENCE.md). Exact installed signatures and IDE completion remain authoritative.','','## Limitations','','<a id="limitations"></a>','','- PlotEngine draws supplied values. It does not calculate a forecast, density, confidence interval, optimized allocation or scientific estimator. Illustrative examples are not producer qualifications.','- Conditional color and marker size use native `VisualMapParams` and `InRangeParams`, not legacy column-style aliases. A numeric dimension refers to the transported schema; construction with an explicit numeric mapping preserves the supplied column order. A lightweight update cannot introduce an untransported dimension: use an explicit chart replacement. Native color-key, legend and grid positions must be coordinated when authored together.','- Default outside point labels wrap and stay inside the chart canvas; the native tooltip exposes the full supplied label text. Native overlap hiding remains active for dense labels. Explicit rich, rotated, inside, custom-position or custom-layout labels remain caller-owned.','- Planar Vectors defaults to equal physical x/y units on linear axes in R and Python. Use `aspect="auto"` for independent scaling. Resizing and domain updates fit the existing native plot rectangle without changing supplied endpoints or domains; explicit native styling remains authoritative.','- Native responsive camera-distance rules may reapply zoom at a breakpoint. Camera pose is not archived; 3D supplied-key linking is not currently implemented. Multi-grid native layouts remain caller-owned.','- Save/Open preserves authored native zoom windows. Snapshot records the last observed state; transient pointer pan, atomic camera/zoom changes and active-tab/focus state are not promised archive inputs.','- Native array clearing and field retirement must follow the typed public contract. A native finish is not proof of every compositor frame; queued updates may coalesce paints.','- The original 200 full-replacement R/Shiny workload retained all 200 ordered revisions, exact supplied values and one chart instance. Three final-source Windows samples reached genuine final native completion in 6.5979, 5.9408 and 6.0902s; an unmodified repeat measured 4.7103, 4.7011 and 4.6976s. The repeat met the five-second target, but the earlier samples did not. Rprof was enabled; host/run variation is not a demonstrated product optimization. Native paints may coalesce, so this is not 200 separately painted frames or a general frame-rate guarantee.',
'- Default single plain 3D titles wrap beside Reset and reserve scene space at narrow widths. Physical camera drag/Reset is verified across Points3D, Path3D and Surface3D. Explicit multi-title, rich and custom layouts remain caller-owned; extremely short or dense scenes are not generally qualified.','- Documentation execution does not replace independent product qualification. Runtime and scientific contracts are unchanged by this migration. [Current scope and limits](docs-site/docs/guides/limits.md).','- On a grouped scatter, R sends each point as the x and y pair. Python sends the full supplied table when a numeric VisualMap dimension is present at construction, which sizes the income bubbles in the visual gallery by population. The R export of that chart colors each region and uses one bubble size.','',''+NAV,''])

 start=by['lines']['examples'][0]
 def pack(eid):
  return example(next(item for fam in families for item in fam['examples'] if item['id']==eid))
 def insert_before(marker, block):
  i=a.index(marker);a[i:i]=block
 shots='man/figures/readme-14/'
 gallery=[
  ('earthquakes','Earthquakes of magnitude 5 and larger','A year of magnitude 5 and larger earthquakes traces the plate boundaries, with the deepest events concentrated along the subduction zones of the western Pacific.','USGS, 1 Nov 2025 through 31 Oct 2026. Public domain.'),
  ('storms','North Atlantic named storms, 2025','The 2025 named storms arc from the eastern Atlantic into the Caribbean, the Gulf, and the higher latitudes. Color identifies the storm.','NOAA IBTrACS. Public domain.'),
  ('yields','US Treasury yields, month by month','The curve month-end shape from 1990 through October 2026, including the long stretch of near-zero short rates and the 2022-2023 rise.','FRED constant maturity.'),
  ('temperature','Global temperature anomaly, month by month','Monthly global temperature anomalies shift from the cool blues of the early record to a nearly unbroken run of warm months after the 1990s.','NASA GISTEMP. Public domain.'),
  ('carbon','Mauna Loa carbon dioxide','The monthly record keeps its seasonal breath while the published trend climbs past 400 ppm and on toward 430.','NOAA Global Monitoring Laboratory. Public domain.'),
  ('electricity','World electricity by source','Generation grows by orders of magnitude after 1950. Coal is still the thick base, and wind and solar become visible wedges only in the last two decades.','Our World in Data and Ember. CC BY.'),
  ('planets','Confirmed planets','Confirmed planets pile up at short periods and a few Earth radii. Color shows when each world was reported.','NASA Exoplanet Archive. Public domain.'),
  ('wellbeing','Income and length of life, 2023','In 2023, higher income still accompanies longer lives, and the largest populations sit in Asia. Python sizes each bubble from the square root of population. The R export colors each region and uses one bubble size.','World Bank. CC BY 4.0.'),
  ('longevity','Life expectancy, 2023','National life expectancy in 2023 still differs by more than twenty years, with the longest lives concentrated in Europe, East Asia, and Australia.','World Bank. CC BY 4.0.'),
  ('population','Where the world lived, 2023','Most of the people counted by the World Bank in 2023 live in Asia. Click a region to open it.','World Bank. CC BY 4.0.'),
 ]
 front=['## Visual gallery','','Ten interactive charts drawn from public measurements retrieved 8 November 2026. Each picture links to its interactive HTML. GitHub shows that file. A clone opens `docs-site/real-world-gallery/index.html`, where zoom, hover, and filtering run in the browser. Licenses, filters, and display encodings are in [SOURCES.md](docs-site/real-world-gallery/SOURCES.md). The programs are `docs-site/real-world-gallery/gallery.py` and `docs-site/real-world-gallery/gallery.R`.','','| Chart | What it shows |','| --- | --- |']
 for slug,title,sentence,source in gallery:
  href='docs-site/real-world-gallery/html/'+slug+'/index.html'
  front.append('| '+linked_shot('docs-site/real-world-gallery/screenshots/'+slug+'.png',title,href,520)+' | **['+title+']('+href+')**<br>'+sentence+'<br>'+source+' |')
 front+=['',
  '## Quick start','','<a id="start-here"></a>','',
  'Install R with `remotes::install_github("AdrianAntico/PlotEngine")`. Install the Python package with `pip install plotengine` from PyPI or `python -m pip install ./python` from a source checkout. [Apache License 2.0](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES). The R examples also attach data.table. htmltools is the widget dependency. Omit `theme` to use Nocturne.','',
  'A line needs a prepared table, an x column and a y column. This example constructs and prints its own year of counter takings.','',
  '![Start here - Python]('+image(start['id'],'python')+')','']
 front+=host_example(start['python'],'python','Start here - Python / Polars')
 front+=host_example(start['r'],'r','Start here - R / data.table',['![Start here - R]('+image(start['id'],'r')+')'])
 front+=['## Core concepts','','<a id="three-levels"></a>','',
  '1. **Construct** a supplied-data chart with `Lines`, `Bars`, `Forest`, or another family. `group` and `display` arrange supplied series or independent panels; they do not aggregate.',
  '2. **Customize and continue** with typed parameters such as `TitleParams=TitleParams(...)`, `LineStyleParams=LineStyleParams(...)`, and `AxisParams=AxisParams(axis=["y", "y", "x"], name=["Revenue", "Margin", "Month"], position=["left", "right", "bottom"], nameGap=25)`. One axis can also use `YAxisParams=YAxisParams(name="Revenue")`. `Update` applies incremental configuration, data replacements and targeted panel edits. Omission inherits; explicit `None`/`NULL` clears.',
  '3. **Compose native configuration** with nested constructors or `NativeChart`. Native arrays remain arrays; incompatible fields and unsupported values refuse rather than being silently dropped. Python reserved words alone receive `_`, for example `global_`.',
  '',
  'Typed configuration parameters and their constructors share the same PascalCase `Params` name, recursively. Ordinary values keep native descriptive names; callbacks use explicit `JS`-suffixed arguments and still require Trust. Axes use the explicit `axis` selector to route an x/y axis or secondary index. There is no `native` dictionary escape hatch or retired `customize` method in these programs.',
  '',
  'A chart type is the geometry: a line, a map, a tree. A display type is the placement: one chart, a grid, tabs, sections, or a board. [Display types](#display-types) shows every placement. Chart families follow.','']
 front+=PROVENANCE
 front+=['','Axis fitting, straight connections, legend names, and provenance captions are stated in [Default presentation contracts](#default-presentation-contracts).','']
 displays=[
  (shots+'lines-grouped-minimal-python.png','Grouped series on one chart','#example-lines-grouped-minimal','Single','`group` draws one series per level on one chart. Omitting DisplayParams keeps type single.'),
  (shots+'lines-facet-minimal-python.png','One chart per group','#example-lines-facet-minimal','Grid','`DisplayParams(type="grid")` builds one independent chart per group level.'),
  (shots+'lines-facet-common-python.png','Three columns of charts','#example-lines-facet-common','Columns','`columns` sets the grid width. This grid uses three columns.'),
  (shots+'lines-display-tabs-python.png','Grouped charts in tabs','#example-lines-display-tabs','Tabs','`type="tabs"` gives each level its own chart, zoom, and legend. `label` names the tab strip.'),
  (shots+'lines-display-sections-python.png','Grouped charts in sections','#example-lines-display-sections','Sections','`type="sections"` stacks one chart per level under its own heading.'),
  (shots+'lines-display-layout-python.png','Asymmetric responsive grid','#example-lines-display-layout','Bento','`layout` names cells, `widths` sets their weights, and `breakpoints` restacks them under a max width.'),
  (shots+'display-minimal-python.png','Two finished charts side by side','#example-display-minimal','Board','`Display` places charts you already built. `kind` defaults to board. `columns` sets the grid. `titles` are panel headers above the charts.'),
  (shots+'display-common-python.png','Named two-row layout','#example-display-common','Named layout','A layout row such as main main side spans named charts. `widths` weights the columns. `titles` adds a panel header without replacing TitleParams.'),
  (shots+'display-relayout-python.png','The same board stacked','#example-display-relayout','Relayout','`Update` replaces the retained layout. Clearing widths drops the previous column weights.'),
  (shots+'tabs-advanced-python.png','Tabs of finished charts','#example-tabs-advanced','Composed tabs','`Display(..., kind="tabs")` puts finished charts in tabs. `kind="sections"` does the same with headings. Grid fields belong on a nested board.'),
 ]
 display=['## Display types','','<a id="composition"></a>','',
  'Display types place charts. They are separate from chart types. Inside a constructor, `DisplayParams` accepts `type`, `columns`, `layout`, `widths`, `breakpoints`, `ids`, `gap`, `min_column`, `row_height`, `aspects`, `height`, and `label`. `type` is single, grid, tabs, or sections. Spatial fields require grid. `label` requires tabs.','',
  'Standalone `Display` accepts `columns`, `layout`, `widths`, `breakpoints`, `ids`, `gap`, `min_column`, `row_height`, `aspects`, `theme`, `height`, `width`, `kind`, and `titles`. `kind` is board, tabs, or sections. On a board, `titles` draws one panel header per chart, using the same header as a grouped grid. That header does not replace `TitleParams`. Supplying both shows both. Tabs and sections use `titles` as the tab or section label. Layout strings, widths, breakpoints, and aspects belong to a board. [Typed display settings](docs-site/source/docs/DISPLAY-PARAMS.md).','',
  '| Placement | What you see |','| --- | --- |']
 for src,alt,href,name,blurb in displays:
  display.append('| '+linked_shot(src,alt,href,360)+' | **['+name+']('+href+')**<br>'+blurb+' |')
 display+=['','The programs for the grid, the column count, constructor tabs, constructor sections, and a two-chart board follow. Bento layout, named boards, relayout, and composed tabs are in [Advanced composition](#advanced-composition). The single-chart group program remains with [Lines](#lines).','',
  pack('lines-facet-minimal'),pack('lines-facet-common'),pack('lines-display-tabs'),pack('lines-display-sections'),pack('display-minimal'),
  '','### Container sizing','',
  'Omit `width` and `height` and the chart fills the element around it. A standalone page draws a box you can drag. The right edge changes width, the bottom edge changes height, and the corner changes both. The same chart instance keeps its data, zoom, and selection. An explicit width or height is only the initial size.','',
  'A Display board keeps its grid and adds column and row dividers. A column drag keeps the two tracks and writes their weights. A row drag changes that row. Nested boards resize on their own. Tabs and sections resize the open panel, not the tab label. Panel headers stay above the chart title.','',
  'When another application owns the box, including an iframe or `data-vi-sizing="host"`, the chart fills that box and does not add a handle. `data-vi-resize="off"` hides handles. The standalone box stays at least 160 by 120. A board track stays at least 100. At 560 pixels or narrower the board stacks and the vertical dividers hide. An aspect panel keeps its ratio. A one-column board follows the container. A spanning cell changes width when a divider on its outer edge moves.','',
  'Save does not read the browser. Python `chart.capture_size(record)` and R `CaptureSize(chart, record)` store the box, then Save and Open restore it.','',
  '<img src="man/figures/sizing/standalone.png" width="640" alt="Standalone chart enlarged by dragging its box">','',
  '<img src="man/figures/sizing/grid.png" width="640" alt="Display grid after dragging a column divider">','',
  '<img src="man/figures/sizing/nested.png" width="640" alt="Nested Display after dragging the inner divider">','',
  '<img src="man/figures/sizing/heatmap.png" width="640" alt="100 by 100 heatmap after enlarging its box">','',
  '<pre><code>import plotengine as pe',
  'import polars as pl',
  '',
  'sales = pl.DataFrame({"month": ["Jan", "Feb", "Mar"], "amount": [42.0, 39.0, 48.0]})',
  'chart = pe.Lines(sales, x="month", y="amount", TitleParams=pe.TitleParams(text="Monthly takings"))',
  'record = {"version": 1, "hosts": [{"id": "host-0", "width": 640, "height": 280}], "boards": []}',
  'kept = chart.capture_size(record)',
  'pe.Save(kept, "sized.viz")',
  '',
  'left = pe.Lines(sales, x="month", y="amount", TitleParams=pe.TitleParams(text="Monthly takings"))',
  'right = pe.Bars(sales, x="month", y="amount", TitleParams=pe.TitleParams(text="Monthly plan"))',
  'board = pe.Display([left, right], columns=2, titles=["Counter", "Target"])',
  'inner = pe.Display([left, right], columns=2, titles=["Inner line", "Inner bars"])',
  'nested = pe.Display([inner, left], columns=1, titles=["Board", "Line"])',
  'cells = pl.DataFrame({',
  '    "x": [f"C{x:02d}" for y in range(100) for x in range(100)],',
  '    "y": [f"R{y:02d}" for y in range(100) for x in range(100)],',
  '    "value": [float(y * 100 + x) for y in range(100) for x in range(100)],',
  '})',
  'heat = pe.Heatmap(cells, x="x", y="y", value="value")',
  '</code></pre>','',
  '<pre><code>library(PlotEngine)',
  'sales &lt;- data.frame(month = c("Jan", "Feb", "Mar"), amount = c(42, 39, 48))',
  'chart &lt;- Lines(sales, x = "month", y = "amount", TitleParams = TitleParams(text = "Monthly takings"))',
  'record &lt;- list(version = 1, hosts = list(list(id = "host-0", width = 640, height = 280)), boards = list())',
  'kept &lt;- CaptureSize(chart, record)',
  'Save(kept, "sized.rds")',
  'left &lt;- Lines(sales, x = "month", y = "amount", TitleParams = TitleParams(text = "Monthly takings"))',
  'right &lt;- Bars(sales, x = "month", y = "amount", TitleParams = TitleParams(text = "Monthly plan"))',
  'board &lt;- Display(list(left, right), columns = 2, titles = c("Counter", "Target"))',
  'inner &lt;- Display(list(left, right), columns = 2, titles = c("Inner line", "Inner bars"))',
  'nested &lt;- Display(list(inner, left), columns = 1, titles = c("Board", "Line"))',
  'cells &lt;- expand.grid(x = sprintf("C%02d", 0:99), y = sprintf("R%02d", 0:99), KEEP.OUT.ATTRS = FALSE)',
  'cells$value &lt;- seq_len(nrow(cells))',
  'heat &lt;- Heatmap(cells, x = "x", y = "y", value = "value")',
  '</code></pre>','']
 custom=['## Customization','','<a id="advanced"></a>','',
  'Titles, axes, legends, tooltips, zoom, colors, and annotations are typed parameters. Pass `TitleParams=TitleParams(...)`, not a loose collection. Omission keeps the current value. Explicit None or NULL clears. `Update` changes the chart you already hold. Signature discovery is the next section. Saving, zooming, and export are in [Interaction and lifecycle](#interaction-and-lifecycle).','',
  by['levels']['blurb'],'']
 for item in by['levels']['examples']:custom.append(example(item))
 custom.append(pack('parameters'))
 advanced=['## Advanced composition','',
  'Complex boards name every cell, restack at a breakpoint, and still update one retained chart. `row_height`, `aspects`, `gap`, and `min_column` control panel space. They do not rescale the supplied values. A responsive breakpoint is `DisplayBreakpointParams` inside `ComponentsParams`.','',
  pack('lines-facet-advanced'),pack('lines-display-layout'),pack('display-common'),pack('display-relayout'),pack('tabs-advanced')]
 i_contracts=a.index('## Default presentation contracts');i_lang=a.index('## Language differences')
 contracts=a[i_contracts:i_lang];del a[i_contracts:i_lang]
 i_lang=a.index('## Language differences');i_api=a.index('## Public API index');lang=a[i_lang:i_api];del a[i_lang:i_api]
 a[a.index('## Limitations'):a.index('## Limitations')]=lang
 insert_before('## Public API index', advanced)
 i=a.index('<a id="save-reopen"></a>')
 a[i+1:i+1]=['<a id="lifecycle-examples"></a>','',pack('lifecycle'),pack('update-continue'),pack('data-only-interval')]
 insert_before('| Installed preview | Visual collection and themes |', [pack('theme-installed'),''])
 insert_before('## Parameter discovery', display+custom)
 insert_before('## Chart types', front)
 insert_before('### Plot types', [pack('agent-discover'),''])
 insert_before('## Language differences', contracts)
 body='\n'.join(a)
 if body.find('## Visual gallery')>body.find('## Chart types'):raise ValueError('Visual gallery follows chart types')
 if '## Expanded plot types' in body:raise ValueError('Expanded plot types returned to the README')
 ids=[item['id'] for fam in families for item in fam['examples']]
 for eid in ids:
  n=body.count('id="example-'+eid+'"')
  if n!=1:raise ValueError('README example %s count %s'%(eid,n))

 text='\n'.join(a).rstrip()+'\n'
 for heading,next_heading,label in [
  ('Parameter discovery','Themes','Inspect signatures and configure one series or dozens'),
  ('Language differences','Limitations','R/Python host differences and supported boundaries'),
 ]:
  start=text.index('## '+heading+'\n');end=text.index('## '+next_heading+'\n',start)
  section=text[start:end];lines=section.splitlines();anchor=next(i for i,v in enumerate(lines) if v.startswith('<a id='))
  lines.insert(anchor+1,'\n<details>\n<summary>'+label+'</summary>\n')
  text=text[:start]+'\n'.join(lines)+'\n</details>\n\n'+text[end:]
 # Avoid duplicating an automatic GitHub heading anchor with an explicit alias.
 automatic={re.sub(r'[^\w\- ]','',h.lower()).replace(' ','-') for h in re.findall(r'^#{1,6} (.+)$',text,re.M)}
 text=re.sub(r'^<a id="([^"]+)"></a>\n',lambda m:'' if m[1] in automatic else m[0],text,flags=re.M)
 return text

def main():
 p=argparse.ArgumentParser();p.add_argument('--check',action='store_true');p.add_argument('--documents-only',action='store_true',help='Deterministic emission from verified example/image manifest');args=p.parse_args()
 manifest=json.loads((EX/'MANIFEST.json').read_text(encoding='utf-8'))
 for r in manifest['examples']:
  if sha(ROOT/r['source'])!=r['source_sha256']:raise ValueError('Example changed without installed verification: '+r['source'])
  if r.get('artifact')and sha(ROOT/r['artifact'])!=r['artifact_sha256']:raise ValueError('Image changed: '+r['artifact'])
 text=render();from check_plotengine_docs import text_integrity;text_integrity(text)
 if args.check:
  if (ROOT/'docs-site/docs/handbook.md').read_text(encoding='utf-8')!=text:raise ValueError('README/generator drift')
 else:(ROOT/'docs-site/docs/handbook.md').write_text(text,encoding='utf-8',newline='\n')
 print(json.dumps({'lines':len(text.splitlines()),'bytes':len(text.encode()),'images':len(re.findall(r'!\[',text)),'programs':len(manifest['examples']),'reference':REFERENCE}))
if __name__=='__main__':main()
