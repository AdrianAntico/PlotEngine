"""Generate the fixed ten PlotEngine teaching workflows and standalone programs."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'inst/examples/plotengine';OUT.mkdir(parents=True,exist_ok=True)
R='''library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

'''
PY='''import plotengine as pe
import polars as pl

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100.0, 125.0, 140.0],
    "Forecast": [110.0, 130.0, 150.0],
    "Volume": [10.0, 12.0, 14.0],
})
print(data)

'''
def rc(y='"Revenue"',extra=''):
 return 'chart <- Lines(\n  data,\n  x = "Month",\n  y = '+y+(',\n'+extra if extra else '')+'\n)\nchart\n'
def pc(y='"Revenue"',extra=''):
 return 'chart = pe.Lines(\n    data,\n    x="Month",\n    y='+y+',\n'+extra+'\n)\nchart\n'
items=[]
def add(title,r,py,note='',interactive=False):items.append(dict(title=title,r=R+r,python=PY+py,note=note,interactive=interactive))
add('Create an ordinary chart',rc(),pc(),'Constructors create new charts from supplied observations. No update session is needed.')
add('Plot multiple Y columns',rc('c("Revenue", "Forecast")'),pc('["Revenue", "Forecast"]'),'Each supplied Y column becomes an independently identifiable series.')
add('Assign series to different axes',rc('c("Revenue", "Volume")','''  y_axis = c(0L, 1L),
  AxisStyle = AxisStyle(
    axis = "y",
    index = 1L,
    name = "Volume"
  )'''),pc('["Revenue", "Volume"]','''    y_axis=[0, 1],
    AxisStyle=pe.AxisStyle(
        axis="y",
        index=1,
        name="Volume",
    ),'''),'Native axis indexes are zero-based in both languages. Supplied frame positions remain one-based.')
add('Style all applicable series',rc('c("Revenue", "Forecast")','''  TitleStyle = TitleStyle(
    text = "Supplied observations",
    fontSize = 22
  ),
  LineStyle = LineStyle(
    width = 3,
    type = "solid",
    shadowBlur = 6
  ),
  LegendStyle = LegendStyle(
    orient = "horizontal",
    itemGap = 28
  ),
  TooltipStyle = TooltipStyle(
    trigger = "axis",
    confine = TRUE
  )'''),pc('["Revenue", "Forecast"]','''    TitleStyle=pe.TitleStyle(
        text="Supplied observations",
        fontSize=22,
    ),
    LineStyle=pe.LineStyle(
        width=3,
        type="solid",
        shadowBlur=6,
    ),
    LegendStyle=pe.LegendStyle(
        orient="horizontal",
        itemGap=28,
    ),
    TooltipStyle=pe.TooltipStyle(
        trigger="axis",
        confine=True,
    ),'''),'Canonical ECharts names remain exact. Only genuine Python keywords receive a trailing underscore: `global_` maps to native `global`. Omission inherits; `NULL`/`None` explicitly clears.')
add('Style one specific series',rc('c("Revenue", "Forecast")','''  LineStyle = LineStyle(width = 3),
  SeriesStyle = SeriesStyle(
    series = "Forecast",
    LineStyle = LineStyle(
      width = 5,
      type = "dashed"
    )
  )'''),pc('["Revenue", "Forecast"]','''    LineStyle=pe.LineStyle(width=3),
    SeriesStyle=pe.SeriesStyle(
        series="Forecast",
        LineStyle=pe.LineStyle(
            width=5,
            type="dashed",
        ),
    ),'''),'Use an exact authored id or unambiguous literal series name. Invalid targets refuse before live admission.')
add('Add layers of different types',rc('c("Revenue", "Forecast")','''  layers = list(
    BarLayer(
      y = "Volume",
      axis = 1L,
      id = "volume",
      ItemStyle = ItemStyle(opacity = 0.65)
    )
  )'''),pc('["Revenue", "Forecast"]','''    layers=[
        pe.BarLayer(
            y="Volume",
            axis=1,
            id="volume",
            ItemStyle=pe.ItemStyle(opacity=0.65),
        ),
    ],'''),'Typed layers retain explicit supplied columns, native axes and authored identities. They do not estimate new values.')
add('Discover available Style parameters','''print(names(formals(Lines)))
print(names(formals(LineStyle)))
print(names(formals(AxisStyle)))
print(names(formals(SeriesStyle)))
# Interactive help: ?LegendStyle
''','''import inspect

print(inspect.signature(pe.Lines))
print(inspect.signature(pe.LineStyle))
print(inspect.signature(pe.AxisStyle))
print(inspect.signature(pe.SeriesStyle))
# Interactive help: help(pe.LegendStyle)
''','Both levels expose actual callable signatures. Nested constructors provide their own named parameters, type hints and native-value documentation.')
add('Change configuration in an application with Update',rc('c("Revenue", "Forecast")')+'''library(shiny)

ui <- fluidPage(
  Output("plot", height = "460px"),
  actionButton("change", "Thicker Forecast"),
  verbatimTextOutput("status")
)
server <- function(input, output, session) {
  output$plot <- Render(chart)
  live <- Live("plot", session, chart = chart)
  observeEvent(input$change, {
    Update(
      live,
      SeriesStyle = SeriesStyle(
        series = "Forecast",
        LineStyle = LineStyle(width = 5)
      )
    )
  })
  output$status <- renderPrint(State(live))
}
shinyApp(ui, server)
''',pc('["Revenue", "Forecast"]')+'''import webbrowser

with pe.Live(chart) as live:
    webbrowser.open(live.url)
    live.wait_ready(timeout=120)
    receipt = pe.Update(
        live,
        SeriesStyle=pe.SeriesStyle(
            series="Forecast",
            LineStyle=pe.LineStyle(width=5),
        ),
    )
    live.wait_painted(receipt)
    input("Press Enter to close this live example")
''','R sends are asynchronous: `State()` reports the actual browser acknowledgement. Python can wait for native paint. Style updates send presentation changes, not replacement observations. The same `Update()` edits a retained chart before saving.',True)
add('Compose multiple charts',rc('c("Revenue", "Forecast")')+'''support <- Bars(
  data,
  x = "Month",
  y = "Volume"
)
board <- Display(
  list(main = chart, support = support),
  columns = 3L,
  layout = c("main main support"),
  breakpoints = list("700" = c("main", "support"))
)
board <- Update(
  board,
  view = "support",
  TitleStyle = TitleStyle(text = "Supplied volume")
)
board
''',pc('["Revenue", "Forecast"]')+'''support = pe.Bars(
    data,
    x="Month",
    y="Volume",
)
board = pe.Display(
    {"main": chart, "support": support},
    columns=3,
    layout=["main main support"],
    breakpoints={700: ["main", "support"]},
)
board = pe.Update(
    board,
    view="support",
    TitleStyle=pe.TitleStyle(text="Supplied volume"),
)
board
''','For four equal panels use `Display(list(a, b, c, d), columns=2)` in R or `Display([a, b, c, d], columns=2)` in Python. Stable names and nested paths target one leaf. `group` with `display="grid"` partitions a supplied group column.')
add('Save and export results',rc()+'''archive <- tempfile(fileext = ".rds")
Save(chart, archive)
reopened <- Open(archive)
reopened <- Update(
  reopened,
  LineStyle = LineStyle(width = 5)
)
export_directory <- tempfile("plotengine-export-")
Export(reopened, export_directory)
print(export_directory)
''',pc()+'''from pathlib import Path
from tempfile import TemporaryDirectory

with TemporaryDirectory() as directory:
    directory = Path(directory)
    pe.Save(chart, directory / "chart.json")
    reopened = pe.Open(directory / "chart.json")
    reopened = pe.Update(
        reopened,
        LineStyle=pe.LineStyle(width=5),
    )
    html = pe.Export(reopened, directory / "html")
    print(html)
''','Editable R archives use `.rds`. Python retains its portable archive. Interactive HTML is distinct from an editable archive or callback-free `DataOnlyOption()` output.')
parts=['''# PlotEngine

**Supplied data. Canonical typed ECharts configuration. One Update API.**

Create a chart, discover its styling in your IDE, and keep the same vocabulary when it becomes an application. R uses data.table; Python uses Polars. PlotEngine owns representation and interaction. Your analytical package owns the calculations.

![PlotEngine supplied-series example, rendered by the installed Python package](man/figures/plotengine/areas-python.png)

*Actual installed PlotEngine output. Nocturne is the first-call default; observations are explicitly illustrative. [R and Python programs](#visual-gallery) reproduce the image through the public API.*

This development branch implements the replacement public API. It is not a release: the synchronous full-replacement update workload remains a material performance limitation. See [migration status](PLOTENGINE-MIGRATION.md). The predecessor repository remains unchanged.

Every example below constructs and prints its own illustrative observations. No example claims a forecast, optimization result or scientific finding. Configuration uses actual explicit formals, not an arbitrary style dictionary.
''']
manifest=[]
for i,item in enumerate(items,1):
 parts+=['## '+str(i)+'. '+item['title']+'\n',item['note']+'\n','<details open><summary>R</summary>\n\n```r\n'+item['r']+'```\n\n</details>\n','<details><summary>Python</summary>\n\n```python\n'+item['python']+'```\n\n</details>\n']
 for lang,ext in [('r','R'),('python','py')]:
  filename=f'{i:02d}.{ext}';(OUT/filename).write_text(item[lang],encoding='utf-8',newline='\n');manifest.append(dict(workflow=i,title=item['title'],language=lang,path=filename,interactive=item['interactive'],verification='pending current installed replay'))
# Documentation examples only; the installed public API owns all rendering.
gallery=[]
def literal_r(value):
 if value is None:return 'NULL'
 if value is True:return 'TRUE'
 if value is False:return 'FALSE'
 if isinstance(value,str):return json.dumps(value,ensure_ascii=False)
 if isinstance(value,(list,tuple)):return 'c('+', '.join(literal_r(v) for v in value)+')'
 return repr(value)
def gallery_add(slug,title,data,roles,theme='nocturne',extra_r='',extra_py=''):
 r='library(PlotEngine)\nlibrary(data.table)\n\ndata <- data.table(\n'+',\n'.join('  '+k+' = '+literal_r(v) for k,v in data.items())+'\n)\nprint(data)\n\n'
 py='import plotengine as pe\nimport polars as pl\n\ndata = pl.DataFrame({\n'+',\n'.join('    '+repr(k)+': '+repr(v) for k,v in data.items())+'\n})\nprint(data)\n\n'
 family=roles.pop('_family');caption=roles.pop('_caption','Illustrative supplied observations; no analytical result asserted')
 r+='chart <- '+family+'(\n  data,\n'+''.join('  '+k+' = '+literal_r(v)+',\n'for k,v in roles.items())+'  theme = '+literal_r(theme)+',\n  TitleStyle = TitleStyle(\n    text = '+literal_r(title)+'\n  )'+extra_r+'\n)\nchart\n'
 py+='chart = pe.'+family+'(\n    data,\n'+''.join('    '+k+'='+repr(v)+',\n'for k,v in roles.items())+'    theme='+repr(theme)+',\n    TitleStyle=pe.TitleStyle(\n        text='+repr(title)+',\n        subtext='+repr(caption)+',\n    ),'+extra_py+'\n)\nchart\n'
 gallery.append(dict(slug=slug,title=title,r=r,python=py))
signal={'Month':['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],'Observed':[24.,32.,29.,45.,48.,58.,54.,72.,68.,83.,91.,104.],'Comparison':[27.,29.,36.,39.,47.,52.,61.,64.,76.,79.,94.,98.]}
gallery_add('areas','Supplied series',signal,{'_family':'Areas','x':'Month','y':['Observed','Comparison']})
gallery_add('bars','Compare supplied categories',{'Category':['North','East','West','South'],'Value':[34.,58.,47.,71.]},{'_family':'Bars','x':'Category','y':'Value'},theme='studio')
gallery_add('heatmap','Read every supplied cell',{'x':['A','B','C','D']*3,'y':['P1']*4+['P2']*4+['P3']*4,'value':[-0.,1.0000000000000002,4.,2.,3.,7.,5.,1.,6.,2.,8.,4.]},{'_family':'Heatmap','x':'x','y':'y','value':'value','domain':[-1.,9.]},theme='aurora')
gallery_add('forest','Supplied bounds',{'Term':['Input A','Input B','Input C','Input D'],'Estimate':[1.2,.75,1.6,.95],'Lower':[.8,.4,1.1,.65],'Upper':[1.7,1.2,2.,1.3]},{'_family':'Forest','label':'Term','estimate':'Estimate','lower':'Lower','upper':'Upper','reference':1.,'_caption':'Illustrative supplied bounds; no confidence or coverage claim'},theme='editorial')
gallery_add('ternary','Supplied compositions',{'id':['a','b','c','d','e'],'a':[.2,.4,.6,.15,.25],'b':[.3,.2,.1,.6,.5],'c':[.5,.4,.3,.25,.25]},{'_family':'Ternary','a':'a','b':'b','c':'c','id':'id','labels':['Alpha','Beta','Gamma'],'_caption':'Supplied components; geometry is not stretched to fill the panel'},theme='copper')
gallery_add('surface3d','Explore a supplied surface',{'x':[0.,1.,2.,3.]*4,'y':[0.]*4+[1.]*4+[2.]*4+[3.]*4,'z':[-0.,1.0000000000000002,2.,1.,1.,3.,4.,2.,2.,4.,6.,3.,1.,2.,3.,2.]},{'_family':'Surface3D','x':'x','y':'y','z':'z','shading':'realistic','_caption':'Sixteen supplied grid values; no fitted model or estimator'},extra_r=',\n  Grid3DStyle = Grid3DStyle(\n    viewControl = ViewControlStyle(\n      alpha = 30,\n      beta = 35,\n      distance = 180,\n      autoRotate = FALSE\n    )\n  ),\n  RealisticMaterialStyle = RealisticMaterialStyle(\n    roughness = 0.45,\n    metalness = 0.15\n  )',extra_py='\n    Grid3DStyle=pe.Grid3DStyle(\n        viewControl=pe.ViewControlStyle(\n            alpha=30,\n            beta=35,\n            distance=180,\n            autoRotate=False,\n        ),\n    ),\n    RealisticMaterialStyle=pe.RealisticMaterialStyle(\n        roughness=0.45,\n        metalness=0.15,\n    ),')
r=gallery[0]['r'].rsplit('\nchart\n',1)[0]+'''\nsupport <- Bars(\n  data,\n  x = "Month",\n  y = "Observed"\n)\nchart <- Display(\n  list(main = chart, support = support),\n  layout = "main main support",\n  breakpoints = list("700" = c("main", "support")),\n  row_height = 340\n)\nchart\n'''
py=gallery[0]['python'].rsplit('\nchart\n',1)[0]+'''\nsupport = pe.Bars(\n    data,\n    x="Month",\n    y="Observed",\n)\nchart = pe.Display(\n    {"main": chart, "support": support},\n    layout=["main main support"],\n    breakpoints={700: ["main", "support"]},\n    row_height=340,\n)\nchart\n'''
gallery.append(dict(slug='composition',title='Asymmetric, responsive composition',r=r,python=py))
parts+=['## Visual gallery\n','Inputs are supplied explicitly and printed. Appearance comes from PlotEngine and its existing ECharts engine. Static images do not establish interaction lifecycle acceptance.\n']
for item in gallery:
 parts+=['### '+item['title']+'\n','| Python | R |\n|---|---|\n| ![Python '+item['title']+'](man/figures/plotengine/'+item['slug']+'-python.png) | ![R '+item['title']+'](man/figures/plotengine/'+item['slug']+'-r.png) |\n']
 if item['slug']=='forest':
  parts+=['The same supplied-row inspector remains visible at390px, below the plot.\n','| Python at390px | R at390px |\n|---|---|\n| ![Python mobile supplied rows](man/figures/plotengine/forest-mobile-python.png) | ![R mobile supplied rows](man/figures/plotengine/forest-mobile-r.png) |\n']
 for lang,ext,label in [('r','R','R'),('python','py','Python')]:
  filename='gallery/'+item['slug']+'.'+ext;path=OUT/filename;path.parent.mkdir(exist_ok=True);path.write_text(item[lang],encoding='utf-8',newline='\n')
  parts+=['<details><summary>'+label+' â€” self-contained program</summary>\n\n```'+('r' if lang=='r' else 'python')+'\n'+item[lang]+'```\n\n</details>\n']
  manifest.append(dict(gallery=item['slug'],title=item['title'],language=lang,path=filename,interactive=False,artifact='man/figures/plotengine/'+item['slug']+'-'+('r' if lang=='r' else 'python')+'.png',verification='historical image; current source-bound gallery uses atlas/BUILD-MANIFEST.json'))

parts.append('''## Themes, scientific worlds and native coverage

Nocturne is the first-call default. Thirty-two maintained themes remain available. [Theme examples](THEMES.md) teach typed inheritance and reuse. `Theme()` derives an immutable portable value using the same Style vocabulary; explicit chart configuration has higher priority.

`World(data, views, time=..., keys=...)` binds supplied states to retained views. `Play`, `Pause`, `Step`, `Rewind`, `Seek` and `Snapshot` reuse the player and archive lifecycle. A parameter or traversal coordinate is not automatically calendar time. Capture means the last observed acknowledged position, not an atomic camera/zoom/browser snapshot.

The existing statistical, scientific, relationship, geographic and 3D engines remain the implementation basis. [API reference](API.md) and installed help describe the new explicit constructors and native declarations. The single authority is `inst/schema/echarts-option-6.1.0.json`; [coverage inventory](inst/config/plotengine-coverage-1.0.0.json) records implementation, mapping, help and test status. Generated signatures alone do not establish native runtime coverage. Remaining GL semantic coverage and full-product qualification are not marked complete.

## Reproduce these examples

Run `python tools/build_plotengine_readme.py`. The ten bilingual workflows and fourteen visual programs are in `inst/examples/plotengine`; `MANIFEST.json` distinguishes interactive applications. The fixed ten workflows teach the API; visual programs exercise representative families.
''')
guide=['# PlotEngine public API workflows\n','[Visual atlas](../README.md) ? [Families](../GALLERY.md) ? [Themes](../THEMES.md)\n']
for i,item in enumerate(items,1):
 guide += ['## '+str(i)+'. '+item['title'],item['note'],'<details open><summary>R</summary>\n\n```r\n'+item['r']+'```\n\n</details>','<details><summary>Python</summary>\n\n```python\n'+item['python']+'```\n\n</details>']
(ROOT/'docs'/'PUBLIC-API-WORKFLOWS.md').write_text('\n\n'.join(guide)+'\n',encoding='utf-8',newline='\n')
(OUT/'MANIFEST.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8',newline='\n')
print('Generated ten bilingual workflows and seven bilingual visual examples')