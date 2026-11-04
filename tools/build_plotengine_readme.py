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

![Maintained Nocturne theme reference](man/figures/readme-m6/theme-nocturne.png)

*Maintained native-engine theme reference from the qualified predecessor's visual lineage. This reference image is not new API acceptance evidence.*

This branch is the full public-API migration in progress, not a released or fully qualified candidate. See [migration status](PLOTENGINE-MIGRATION.md). The predecessor repository remains unchanged.

Every example below constructs and prints its own illustrative observations. No example claims a forecast, optimization result or scientific finding. Configuration uses actual explicit formals, not an arbitrary style dictionary.
''']
manifest=[]
for i,item in enumerate(items,1):
 parts+=['## '+str(i)+'. '+item['title']+'\n',item['note']+'\n','<details open><summary>R</summary>\n\n```r\n'+item['r']+'```\n\n</details>\n','<details><summary>Python</summary>\n\n```python\n'+item['python']+'```\n\n</details>\n']
 for lang,ext in [('r','R'),('python','py')]:
  filename=f'{i:02d}.{ext}';(OUT/filename).write_text(item[lang],encoding='utf-8',newline='\n');manifest.append(dict(workflow=i,title=item['title'],language=lang,path=filename,interactive=item['interactive'],verification='pending current installed replay'))
parts.append('''## Themes, scientific worlds and native coverage

Nocturne is the first-call default. Thirty-two maintained themes remain available. [Theme examples](THEMES.md) teach typed inheritance and reuse. `Theme()` derives an immutable portable value using the same Style vocabulary; explicit chart configuration has higher priority.

`World(data, views, time=..., keys=...)` binds supplied states to retained views. `Play`, `Pause`, `Step`, `Rewind`, `Seek` and `Snapshot` reuse the player and archive lifecycle. A parameter or traversal coordinate is not automatically calendar time. Capture means the last observed acknowledged position, not an atomic camera/zoom/browser snapshot.

The existing statistical, scientific, relationship, geographic and 3D engines remain the implementation basis. [API reference](API.md) and installed help describe the new explicit constructors and native declarations. The single authority is `inst/schema/echarts-option-6.1.0.json`; [coverage inventory](inst/config/plotengine-coverage-1.0.0.json) records implementation, mapping, help and test status. Generated signatures alone do not establish native runtime coverage. Remaining GL semantic coverage and full-product qualification are not marked complete.

## Reproduce these examples

Run `python tools/build_plotengine_readme.py`. Twenty self-contained programs are in `inst/examples/plotengine`; `MANIFEST.json` distinguishes interactive applications. The fixed ten workflows govern this README.
''')
(ROOT/'README.md').write_text('\n'.join(parts),encoding='utf-8',newline='\n')
(OUT/'MANIFEST.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8',newline='\n')
print('Generated ten bilingual workflows / twenty standalone programs')