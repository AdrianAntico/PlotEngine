"""Executable vectorized workflows; keep README and installed examples identical."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'inst/examples/plotengine/vectorized';OUT.mkdir(parents=True,exist_ok=True)
RBASE='''library(PlotEngine)
library(data.table)
data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Costs = c(65, 70, 80),
  Profit = c(35, 55, 60)
)
print(data)
chart <- Lines(
  data = data,
  x = "Month",
  y = c("Revenue", "Costs", "Profit")
)
'''
PYBASE='''import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({
    "Month": ["Jan", "Feb", "Mar"],
    "Revenue": [100, 125, 140],
    "Costs": [65, 70, 80],
    "Profit": [35, 55, 60],
})
print(data)
chart = pe.Lines(
    data=data,
    x="Month",
    y=["Revenue", "Costs", "Profit"],
)
'''
rows=[]
def add(slug,title,r,py):rows.append(dict(slug=slug,title=title,r=RBASE+r,python=PYBASE+py))
add('single','Single-series customization','''chart <- Update(
  chart,
  series = series(
    target = "Revenue",
    lineStyle = lineStyle(
      width = 4
    )
  )
)
''','''chart = pe.Update(
    chart,
    series=pe.series(
        target="Revenue",
        lineStyle=pe.lineStyle(
            width=4,
        ),
    ),
)
''')
add('broadcast','Scalar broadcast','''chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = 3
    )
  )
)
''','''chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width=3,
        ),
    ),
)
''')
add('positional','Complete positional settings with mixed property modes','''chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = c(4, 2, 3),
      type = c(Costs = "dashed"),
      opacity = 0.8
    )
  )
)
''','''chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width=[4, 2, 3],
            type={"Costs": "dashed"},
            opacity=0.8,
        ),
    ),
)
''')
add('selective','Selective named settings','''chart <- Update(
  chart,
  series = series(
    target = c("Revenue", "Costs", "Profit"),
    lineStyle = lineStyle(
      width = c(Costs = 2),
      type = c(Revenue = "solid", Profit = "dashed")
    )
  )
)
''','''chart = pe.Update(
    chart,
    series=pe.series(
        target=["Revenue", "Costs", "Profit"],
        lineStyle=pe.lineStyle(
            width={"Costs": 2},
            type={"Revenue": "solid", "Profit": "dashed"},
        ),
    ),
)
''')
r='';py=''
for name,property,value in [('Revenue','width','4'),('Costs','width','2'),('Costs','type','"dashed"')]:
 r+=f'''chart <- Update(
  chart,
  series = series(
    target = "{name}",
    lineStyle = lineStyle(
      {property} = {value}
    )
  )
)
'''
 py+=f'''chart = pe.Update(
    chart,
    series=pe.series(
        target="{name}",
        lineStyle=pe.lineStyle(
            {property}={value},
        ),
    ),
)
'''
add('successive','Successive Updates retain earlier properties',r,py)
add('save-reopen','Named settings, save, reopen and continue',rows[3]['r'][len(RBASE):]+'''path <- tempfile(fileext = ".rds")
Save(
  chart = chart,
  path = path
)
chart <- Open(
  path = path
)
chart <- Update(
  chart,
  series = series(
    target = "Costs",
    lineStyle = lineStyle(
      opacity = 0.7
    )
  )
)
''',rows[3]['python'][len(PYBASE):]+'''with TemporaryDirectory() as directory:
    path = Path(directory) / "revenue.json"
    pe.Save(
        chart=chart,
        path=path,
    )
    chart = pe.Open(
        path=path,
    )
chart = pe.Update(
    chart,
    series=pe.series(
        target="Costs",
        lineStyle=pe.lineStyle(
            opacity=0.7,
        ),
    ),
)
''')
parts=['## Configure one series or dozens','Copy `series` from `Update`, then `lineStyle` from `series`. Each property resolves independently. Scalars broadcast, unnamed vectors require every target, and named values change only those targets. Subsequent Updates retain everything omitted.']
for row in rows:
 parts+=['### '+row['title']]
 for lang,ext in [('r','R'),('python','py')]:
  source=row[lang]+('\nprint(PlotOption(chart))\n' if lang=='r' else '\nprint(pe.PlotOption(chart))\n')
  (OUT/(row['slug']+'.'+ext)).write_text(source,encoding='utf-8',newline='\n')
  parts+=['<details><summary>'+('R' if lang=='r' else 'Python')+' - complete executable example</summary>\n\n```'+lang+'\n'+source+'```\n\n</details>']
parts+=['### Native arrays and explicit clearing','A native `symbolSize=[8,12]` (R `c(8,12)`) remains one two-dimensional size. Use `symbolSize=perTarget(values=[[8,12],[9,13]])` (R `perTarget(values=list(c(8,12),c(9,13)))`) for distinct native sizes on two targets. The same explicit representation supports arrays, gradients, callbacks and other structured native values; their native schema is still validated. Native data/coordinate/dimension arrays are never implicitly expanded.','Omission inherits. Python `width={"Costs": None}` or R `width=perTarget(values=list(Costs=NULL))` explicitly clears Costs alone. R uses a value list here because `c(Costs=NULL)` discards that entry before the constructor can inspect it. Empty or mixed/duplicated names and incorrect lengths refuse. Single-target configurations keep their native meanings; unresolved per-target values require an explicit multiple-target selector.','Ordinary R live charts can use `Snapshot(live)` after `State(live)` reports the latest request genuinely painted and no sends remain pending. Save the captured value with `Save`; frame players additionally require an acknowledged paused collection. Capture restores the retained recipe and observed selected roots, not unretained native edits, camera or zoom.', 'Targets are exact stable ids or unambiguous names. Two aliases resolving to one series refuse. Positional assignments are resolved once against the declared identities before admission and retained as native patches, never as instructions to reassign after reordering. Duplicate Python dictionary keys cannot be recovered after Python itself has collapsed them; use distinct dictionary keys.','Singleton components and common chart-level styling do not acquire a second vector authority. Use target-aware `series(...)` for per-series settings. Repeated components without a multiple-target selector retain their existing native interface.']
section='\n\n'.join(parts)+'\n'
(ROOT/'docs/VECTORIZED-CONFIGURATION.md').write_text(section,encoding='utf-8',newline='\n')
readme=ROOT/'README.md';text=readme.read_text(encoding='utf-8');start=text.find('## Configure one series or dozens');end=text.find('## Start here')
if start>=0:text=text[:start]+text[end:]
text=text.replace('## Start here',section+'\n## Start here',1)
link='[Configure one series or dozens](#configure-one-series-or-dozens)'
if link not in text:text=text.replace('## Chart atlas',link+'\n\n## Chart atlas',1)
readme.write_text(text,encoding='utf-8',newline='\n')
(OUT/'MANIFEST.json').write_text(json.dumps([dict(slug=r['slug'],title=r['title'],R=r['slug']+'.R',Python=r['slug']+'.py')for r in rows],indent=2)+'\n',encoding='utf-8',newline='\n')
print('Generated six complete bilingual workflows and README section')
