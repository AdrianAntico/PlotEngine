"""Comprehensive README: original VI m6 teaching model, current PlotEngine examples.

Authoring inputs: inst/examples/plotengine/readme/{CONTENT.json,*.py,*.R}.
Runtime construction is deliberately separate from deterministic document emission.
The example manifest binds each full-size picture to its exact installed program.
"""
from pathlib import Path
import argparse,hashlib,json,re,ast,inspect,subprocess,os
ROOT=Path(__file__).resolve().parents[1]
EX=ROOT/'inst/examples/plotengine/readme'
FIG=ROOT/'man/figures/readme-14'
REFERENCE='bb42b5f25b908d25706591798ade181985b570a1'
R_LIVE='library(PlotEngine)\nlibrary(data.table)\nlibrary(shiny)\n\ndata <- data.table(\n  id=c("a", "b"),\n  value=c(1, 2)\n)\nprint(data)\nui <- fluidPage(\n  actionButton("rename", "Change title"),\n  Output("chart", height="400px")\n)\nserver <- function(input, output, session) {\n  chart <- Bars(\n    data,\n    x="id",\n    y="value",\n    keys="id"\n  )\n  output$chart <- Render(chart)\n  live <- Live(\n    "chart",\n    session,\n    chart=chart\n  )\n  observeEvent(input$rename, {\n    Update(\n      live,\n      TitleParams=TitleParams(\n        text="Live supplied bars"\n      )\n    )\n  })\n}\napp <- shinyApp(ui, server)\n# Start explicitly when a browser session is wanted:\n# shiny::runApp(app)\n'
NAV=' / '.join('['+title+'](#'+slug+')'for title,slug in [('Chart gallery','chart-gallery'),('Start here','start-here'),('Three levels','three-levels'),('Foundational','foundational'),('Statistical','statistical'),('Scientific','scientific'),('Relationships','relationships'),('Temporal','temporal'),('Composition','composition'),('Display showcase','display-showcase'),('Customization','advanced'),('Parameters','parameter-discovery'),('Themes','themes'),('Lifecycle','lifecycle'),('Languages','language-differences'),('API index','public-api-index'),('Limitations','limitations')])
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

DISPLAY_SHOWCASE = "## Display showcase\n\nExplore how PlotEngine arranges independently constructed charts. These are actual rendered examples, with complete R and Python programs further below.\n\n| Display type | Preview and example |\n| --- | --- |\n| **Side-by-side charts** | [![Two charts](man/figures/readme-14/display-minimal-python.png)](#example-display-minimal) [R/Python example](#example-display-minimal) |\n| **Configured composition** | [![Configured display](man/figures/readme-14/display-common-python.png)](#example-display-common) [R/Python example](#example-display-common) |\n| **Editable responsive layout** | [![Display relayout](man/figures/readme-14/display-relayout-python.png)](#example-display-relayout) [R/Python example](#example-display-relayout) |\n\nFor grid, tab, section and responsive layout controls, see [DisplayParams](docs/DISPLAY-PARAMS.md) and the [full composition examples](#composition). The previews above illustrate installed examples; they do not claim to exhaust every supported layout.\n\n"

def render():
 families=all_families();model=json.loads((EX/'CONTENT.json').read_text(encoding='utf-8'));by={f['family']:f for f in families};a=[];add=a.extend
 add(['# PlotEngine','','[![PlotEngine architecture: prepared values to living visualizations](man/figures/plotengine-architecture.png)](docs/architecture/plotengine.svg)','','**Prepared values. Intelligent presentation. Native ECharts power.**','','33 chart families, 32 themes, typed configuration, responsive compositions and editable scientific state in R and Python. Start with a table and the columns; reveal only the examples you need.','','<details>','<summary>How PlotEngine treats supplied values, scientific context and provenance</summary>','','PlotEngine draws a chart from a table you have already prepared. It is for R and Python analysts who want the scientific numbers to stay the numbers they supplied, and who still want a chart they can title, zoom, group, save, and reopen.','','A forest interval, histogram count, survival curve, and node annotation are supplied columns. PlotEngine does not estimate, bin, smooth analytical data, or roll a hierarchy up. Computing those values stays with you or the analytical package that produced them. Native line smoothing is a drawing choice, not new observations.','','The same idea is available in R with data.table and Python with Polars. Name your table and columns, apply typed native configuration, and edit with `Update`. `Display` composes independently constructed charts. Within grouped constructors, use `DisplayParams=DisplayParams(...)`; [typed display settings](docs/DISPLAY-PARAMS.md) expose grids, tabs, sections and responsive layouts. `World` walks supplied states. `Save` and `Open` preserve an editable object; `Export` creates browser HTML. Nocturne is the first-call default, with 32 installed themes.','','This comprehensive learning interface restores the original [VisualizationIntelligence README](https://github.com/AdrianAntico/VisualizationIntelligence/blob/'+REFERENCE+'/README.md). Every migrated program constructs and prints its own inputs. Full-size current-package images sit beside the corresponding R/Python code. [Coverage and provenance](inst/examples/plotengine/readme/COVERAGE.json) record every original example, including changed or unsupported interfaces.','','</details>','',''+NAV,'','Regenerate with `python tools/build_readme_m6.py`. [Build and verification instructions](docs/BUILD-VISUAL-ATLAS.md).','','## Display showcase','','<a id="display-showcase"></a>','','',*DISPLAY_SHOWCASE.splitlines()[1:],'','## Chart gallery','','<a id="chart-gallery"></a>','','Each full-sized picture introduces a family. Follow its link to minimal, labeled, grouped, themed and advanced examples in this README. These are actual installed outputs, not decorative concepts.',''])
 chart_names=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'))['public_api']['charts']
 add(['Find a family below, or expand one category for visual previews. Every preview links to its full-size image. Family links land on a labeled disclosure; individual examples and themes also have direct anchors. Browser Find can reveal text inside disclosures.','','| See the result | Find your task and chart family |','| --- | --- |'])
 for slug,title,description,members in model['categories']:
  links=['['+n+'](#'+family_anchor(n)+')' for n in chart_names if not n.endswith('Layer') and family_anchor(n) in members]
  links += ['['+by[n]['title']+'](#'+family_anchor(n)+')' for n in members if n in ['composition','lifecycle','world','evolution']]
  hero=next((by[n].get('hero') for n in members if by[n].get('hero')),None)
  preview=('<a href="'+image(hero,'python')+'"><img src="'+image(hero,'python')+'" width="176" alt="'+title+' - full-size native chart"></a>') if hero else ''
  add(['| '+preview+' | **['+title+'](#gallery-'+slug+')**<br>'+description+'<br>'+' / '.join(links)+' |'])
 add([''])
 for slug,title,description,members in model['categories']:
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
 start=by['lines']['examples'][0]
 add([NAV,'','## Start here','','<a id="start-here"></a>','','A line needs a prepared table, an x column and a y column. This example constructs and prints its own year of counter takings. Omit `theme` to use Nocturne.','','![Start here - Python]('+image(start['id'],'python')+')','',*host_example(start['python'],'python','Start here - Python / Polars'),*host_example(start['r'],'r','Start here - R / data.table',['![Start here - R]('+image(start['id'],'r')+')']),'## Three levels of control','','<a id="three-levels"></a>','','1. **Construct** a supplied-data chart with `Lines`, `Bars`, `Forest`, or another family. `group` and `display` arrange supplied series or independent panels; they do not aggregate.','2. **Customize and continue** with typed parameters such as `TitleParams=TitleParams(...)`, `LineStyleParams=LineStyleParams(...)`, and `AxisParams=AxisParams(axis=["y", "y", "x"], name=["Revenue", "Margin", "Month"], position=["left", "right", "bottom"], nameGap=25)`. One axis can also use `YAxisParams=YAxisParams(name="Revenue")`. `Update` applies incremental configuration, data replacements and targeted panel edits. Omission inherits; explicit `None`/`NULL` clears.','3. **Compose native configuration** with nested constructors or `NativeChart`. Native arrays remain arrays; incompatible fields and unsupported values refuse rather than being silently dropped. Python reserved words alone receive `_`, for example `global_`.','','Typed configuration parameters and their constructors share the same PascalCase `Params` name, recursively. Ordinary values keep native descriptive names; callbacks use explicit `JS`-suffixed arguments and still require Trust. Axes use the explicit `axis` selector to route an x/y axis or secondary index. There is no `native` dictionary escape hatch or retired `customize` method in these programs.',''])
 add([by['levels']['blurb'],''])
 for e in by['levels']['examples']:add([example(e)])
 for slug,title,description,members in model['categories']:
  add(['## '+title,'','<a id="'+slug+'"></a>','',description.replace('Display, tabs, and sections','Display boards, tabs, and sections'),'', ' / '.join('['+by[n]['title']+'](#'+family_anchor(n)+')'for n in members),''])
  for name in members:
   f=by[name]
   if name!=slug:add(['<a id="'+family_anchor(name)+'"></a>',''])
   thumb=('<a href="'+image(f['hero'],'python')+'"><img src="'+image(f['hero'],'python')+'" align="right" width="160" alt="'+f['title']+' - open full-size rendered example"></a>') if f.get('hero') else ''
   add(['### '+f['title']+' '+thumb,'',f['blurb'],'','<details>','<summary>Explore '+f['title']+' - '+str(len(f['examples']))+' examples, from minimal to advanced</summary>',''])
   if name=='evolution':add(['The retired `Evolution` constructor is represented by a single-view `World`. Supplied state, cadence and scenario roles remain explicit. No calendar or interpolation meaning is inferred.',''])
   for e in f['examples']:add([example(e)])
   add(['</details>','<br clear="all">',''])
  add([NAV,''])
 add(['## Parameter discovery','','<a id="parameter-discovery"></a>','','Use ordinary IDE completion and explicit installed signatures: `inspect.signature(pe.Lines)`, `inspect.signature(pe.TitleParams)`, R `formals(Lines)` and `formals(TitleParams)`. Constructor help describes native applicability. The retired natural-language catalog and permissive unknown-field probe are not exported by PlotEngine. Their original demonstration is explicitly replaced with signature/export inspection.','','[Typed parameter/native-path inventory](docs/NATIVE-NAME-CONFIGURATION.md) / [Full API guide](API.md). The naming inventory is a source/signature check, not proof of every native option combination.','','### Configure one series or dozens',''])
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
 add(['## Save, reopen, and live updates','','<a id="lifecycle"></a>','<a id="save-reopen"></a>','','`Save` writes an editable archive; `Open` restores it. `Export` writes HTML. The lifecycle examples above include native configuration and edits after reopening. An archive is the retained scientific/presentation object; it is not an atomic browser camera, zoom, active tab or focus capture.','','For a running Python view, `Live(chart)` opens the existing local session; `Update(live, view=..., ...)` edits a targeted panel and `Snapshot(live)` reads the last observed native-painted state. R uses `Output`, `Render` and `Live` within Shiny. Those session operations need a connected browser; a noninteractive script cannot manufacture a paint acknowledgment.','','<details>','<summary>Python - live session, targeted update and observed snapshot</summary>','',"```python\n# Interactive session: keep this context open while the browser is connected.\n\nimport plotengine as pe\n\nimport polars as pl\n\ndata = pl.DataFrame(\n    {'id': ['a', 'b'], 'value': [1.0, 2.0]},\n)\n\nprint(data)\n\nchart = pe.Bars(\n    data,\n    x='id',\n    y='value',\n    keys='id',\n)\n\nwith pe.Live(chart) as live:\n    print(live.url)\n    live.wait_ready()\n    receipt = pe.Update(\n        live,\n        TitleParams=pe.TitleParams(text='Live supplied bars'),\n    )\n    live.wait_painted(receipt)\n    observed = pe.Snapshot(live)\n```",'','</details>','','The interactive snippet is intentionally not auto-started during documentation regeneration. Its installed lifecycle is covered by the source-specific live acceptance record; the static programs are independently executed.','','The corresponding R session uses the existing Shiny host. This block builds an app; start it explicitly to exercise browser updates.','',*host_example(R_LIVE,'r','R - build a Shiny app with a live title update'),'## Default presentation contracts','','Automatic Cartesian reading space measures native tick glyphs, axis names and adjacent controls in the current viewport. Explicit native geometry and dedicated scientific layouts remain caller-owned. [Scope and limits](docs/AXIS-LAYOUT.md).','','Ordinary Lines and Areas use straight connections between supplied observations in both languages. Explicit `smooth=True` / `smooth=TRUE` requests native curved drawing. Supplied density uses its existing shape-preserving policy; empirical steps, events and scientific trajectories retain their own contracts. None of these choices estimate observations.','','A sole grouped measure uses the supplied group name for its legend and endpoint label. Additional measures/layers include their measure name. Missing source/currentness metadata remains retained without a repetitive placeholder caption; supplied provenance and family-specific scientific qualifications stay visible.','','## Language differences','','<a id="language-differences"></a>','','Both hosts provide the 33 family constructors, typed native components, immutable retained edits, composition, supplied-state Worlds and editable persistence. Deliberate host boundaries remain:','','- R and Python use matching Params constructor names. R examples attach `PlotEngine` and `data.table`, then call exported constructors directly. Namespace qualification is reserved for real name collisions.','- Python uses Polars and `None`; R uses data.table and `NULL`. A reserved Python keyword alone receives an underscore; R/native property spelling is preserved.','- R `Export(chart, path)` has no `overwrite` argument. Python Export accepts it. `Save` has an explicit overwrite choice in both hosts. For editable R charts, use a `.rds` path; other R suffixes select browser HTML.','- Live R rendering belongs to Shiny; Python exposes a local context-managed session. Genuine native completion is required in both.','- Safe data-only export is distinct from interactive rendering and downstream report import/publication. No arbitrary executable JavaScript is made safe by exporting it.','- Removed legacy recipe, discovery and column-style roles are recorded per demonstration in the coverage inventory rather than exposed through compatibility aliases.','','## Public API index','','<a id="public-api-index"></a>','','| Family / operation | Purpose |','| --- | --- |'])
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
  ('Updates, interaction, and persistence',[('Update','Incremental targeted configuration, replacement, data and layout edits'),('Save / Open / Export','Editable archive and browser output'),('PlotOption','Caller-isolated native option inspection'),('Live / State / Snapshot','Mounted sessions and observed native state'),('Play / Pause / Step / Rewind / Seek','Existing supplied playback controls'),('DataOnlyOption','Explicit safe supplied-data representation')]),
 ]:
  add(['### '+label,'','| Operation / configuration | Purpose |','| --- | --- |'])
  for name,meaning in rows:add(['| `'+name+'` | '+meaning+' |'])
  add([''])
 add(['','[Typed component collections and named zoom modes](docs/CONFIGURATION-COLLECTIONS.md) compose advanced configuration without anonymous containers. All nested configuration constructors are documented in the [Params vocabulary and installed help](docs/PARAMS-REFERENCE.md). Exact installed signatures and IDE completion remain authoritative.','','## Limitations','','<a id="limitations"></a>','','- PlotEngine draws supplied values. It does not calculate a forecast, density, confidence interval, optimized allocation or scientific estimator. Illustrative examples are not producer qualifications.','- Conditional color and marker size use native `VisualMapParams` and `InRangeParams`, not legacy column-style aliases. A numeric dimension refers to the transported schema; construction with an explicit numeric mapping preserves the supplied column order. A lightweight update cannot introduce an untransported dimension: use an explicit chart replacement. Native color-key, legend and grid positions must be coordinated when authored together.','- Default outside point labels wrap and stay inside the chart canvas; the native tooltip exposes the full supplied label text. Native overlap hiding remains active for dense labels. Explicit rich, rotated, inside, custom-position or custom-layout labels remain caller-owned.','- Planar Vectors defaults to equal physical x/y units on linear axes in R and Python. Use `aspect="auto"` for independent scaling. Resizing and domain updates fit the existing native plot rectangle without changing supplied endpoints or domains; explicit native styling remains authoritative.','- Native responsive camera-distance rules may reapply zoom at a breakpoint. Camera pose is not archived; 3D supplied-key linking is not currently implemented. Multi-grid native layouts remain caller-owned.','- Save/Open preserves authored native zoom windows. Snapshot records the last observed state; transient pointer pan, atomic camera/zoom changes and active-tab/focus state are not promised archive inputs.','- Native array clearing and field retirement must follow the typed public contract. A native finish is not proof of every compositor frame; queued updates may coalesce paints.','- The original 200 full-replacement R/Shiny workload retained all 200 ordered revisions, exact supplied values and one chart instance. Three final-source Windows samples reached genuine final native completion in 6.5979, 5.9408 and 6.0902s; an unmodified repeat measured 4.7103, 4.7011 and 4.6976s. The repeat met the five-second target, but the earlier samples did not. Rprof was enabled; host/run variation is not a demonstrated product optimization. Native paints may coalesce, so this is not 200 separately painted frames or a general frame-rate guarantee.',
'- Default single plain 3D titles wrap beside Reset and reserve scene space at narrow widths. Physical camera drag/Reset is verified across Points3D, Path3D and Surface3D. Explicit multi-title, rich and custom layouts remain caller-owned; extremely short or dense scenes are not generally qualified.','- Documentation execution does not replace independent product qualification. Runtime and scientific contracts are unchanged by this migration. [Current focused closure evidence and bounds](validation/final-closure/README.md).','',''+NAV,''])
 text='\n'.join(a).rstrip()+'\n'
 from build_domain_gallery import index as domain_index
 text=text.replace('## Chart gallery\n',domain_index()+'\n## Chart gallery\n',1)
 for heading,next_heading,label in [
  ('Parameter discovery','Themes','Inspect signatures and configure one series or dozens'),
  ('Language differences','Public API index','R/Python host differences and supported boundaries'),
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
  if (ROOT/'README.md').read_text(encoding='utf-8')!=text:raise ValueError('README/generator drift')
 else:(ROOT/'README.md').write_text(text,encoding='utf-8',newline='\n')
 print(json.dumps({'lines':len(text.splitlines()),'bytes':len(text.encode()),'images':len(re.findall(r'!\[',text)),'programs':len(manifest['examples']),'reference':REFERENCE}))
if __name__=='__main__':main()
