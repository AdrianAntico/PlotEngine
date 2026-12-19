"""Generate self-contained current-API atlas programs; execute with installed packages.

Prepared illustrative inputs come from the maintained VI README fixtures already
preserved in Git. No predecessor API is executed and no analytical output is fitted.
The render/qualification step supplies the source-bound artifact manifest separately.
"""
from pathlib import Path
import ast
import importlib.util
import json
import re
import hashlib

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/"inst/examples/plotengine/atlas"
SPEC=ROOT/"inst/schema/echarts-option-6.1.0.json"

def reference():
    spec=importlib.util.spec_from_file_location("prepared_readme_inputs",ROOT/"dev/tools/build_readme_m6.py")
    module=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

def rvalue(node):
    if isinstance(node,ast.Name):
        return "trans_r" if node.id=="trans" else node.id
    if isinstance(node,ast.Constant):
        if node.value is None:return "NULL"
        if isinstance(node.value,bool):return "TRUE" if node.value else "FALSE"
        return json.dumps(node.value,ensure_ascii=False)
    if isinstance(node,(ast.List,ast.Tuple)):
        return "c("+", ".join(rvalue(x) for x in node.elts)+")"
    if isinstance(node,ast.Dict):
        return "list("+", ".join(str(k.value)+" = "+rvalue(v) for k,v in zip(node.keys,node.values))+ ")"
    if isinstance(node,ast.UnaryOp) and isinstance(node.op,ast.USub):return "-"+rvalue(node.operand)
    raise ValueError(ast.dump(node))

def format_calls(text,language):
    lines=[]
    for line in text.splitlines():
        if language=="python" and line.endswith(")") and re.match(r"^[a-z_]+ = pe\.[A-Z]",line):
            node=ast.parse(line).body[0]
            call=node.value
            args=[ast.unparse(v) for v in call.args]+[k.arg+"="+ast.unparse(k.value) for k in call.keywords]
            lines.append(ast.unparse(node.targets[0])+" = "+ast.unparse(call.func)+"(\n"+"".join("    "+v+",\n" for v in args)+")")
        elif language=="R" and line.endswith(")") and re.match(r"^[a-z_]+ <- (?:[A-Z][A-Za-z0-9]*|data\.table)\(",line):
            head,body=line.split("(",1);body=body[:-1];parts=[];start=0;depth=0;quote=None
            for i,ch in enumerate(body):
                if quote:
                    if ch==quote and (i==0 or body[i-1]!="\\"):quote=None
                elif ch in ("'",'"'):quote=ch
                elif ch in "([{":depth+=1
                elif ch in ")]}":depth-=1
                elif ch=="," and depth==0:parts.append(body[start:i].strip());start=i+1
            parts.append(body[start:].strip())
            lines.append(head+"(\n"+",\n".join("  "+v for v in parts)+"\n)")
        else:lines.append(line)
    return "\n".join(lines)+"\n"

def lifecycle_sources():
    folder=OUT/"lifecycle";folder.mkdir(exist_ok=True)
    data=dict(scenario=["base"]*9+["alternative"]*9,state=[0,0,0,1,1,1,2,2,2]*2,id=["A","B","C"]*6,value=[5.,8.,6.,7.,9.,5.,9.,10.,7.,4.,7.,5.,6.,8.,7.,7.,9.,8.],comparison=[4.,7.,7.,6.,8.,6.,8.,9.,8.,5.,6.,6.,7.,7.,8.,8.,8.,9.])
    data["heading"]=["Supplied position "+str(x) for x in data["state"]]
    data["explanation"]=["Illustrative supplied observations; position is not calendar time."]*18
    py="import plotengine as pe\nimport polars as pl\n\ndata = pl.DataFrame("+__import__('pprint').pformat(data,width=100,sort_dicts=False)+")\nprint(data)\n"
    py+="""first = data.filter((pl.col('scenario') == 'base') & (pl.col('state') == 0))
line = pe.Lines(first, x='id', y='value', keys='id', selection_group='atlas', toolbox=pe.toolbox(show=False))
bars = pe.Bars(first, x='id', y='comparison', keys='id', selection_group='atlas', toolbox=pe.toolbox(show=False))
chart = pe.World(data, views=[line, bars], time='state', keys='id', scenario='scenario', selection_group='atlas', guide={'heading': 'heading', 'text': 'explanation'}, height=640)
"""
    r="library(PlotEngine)\nlibrary(data.table)\n\ndata <- data.table(\n"+",\n".join("  "+k+" = "+rvalue(ast.parse(repr(v)).body[0].value) for k,v in data.items())+"\n)\nprint(data)\n"
    r+="""first <- data[scenario == "base" & state == 0]
line <- Lines(first, x="id", y="value", keys="id", selection_group="atlas", toolbox=toolbox(show=FALSE))
bars <- Bars(first, x="id", y="comparison", keys="id", selection_group="atlas", toolbox=toolbox(show=FALSE))
chart <- World(data, views=list(line,bars), time="state", keys="id", scenario="scenario", selection_group="atlas", guide=list(heading="heading",text="explanation"), height=640)
"""
    (folder/"world.py").write_text(format_calls(py,"python"),encoding="utf-8")
    (folder/"world.R").write_text(format_calls(r,"R"),encoding="utf-8")
    py="""import plotengine as pe
import polars as pl
from pathlib import Path
from tempfile import TemporaryDirectory

data = pl.DataFrame({'Month': ['Jan','Feb','Mar','Apr','May','Jun'], 'Observed': [24.,32.,29.,45.,48.,58.], 'Comparison': [27.,29.,36.,39.,47.,52.]})
print(data)
base = pe.Theme('studio')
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
chart = pe.Lines(data, x='Month', y=['Observed','Comparison'], theme=base)
customized = pe.Lines(data, x='Month', y=['Observed','Comparison'], theme=restored)
customized = pe.Update(
    customized,
    series=pe.series(target='Comparison',
        lineStyle=pe.lineStyle(
            type='dashed',
            width=2,
        ),
    ),
)
"""
    r="""library(PlotEngine)
library(data.table)
data <- data.table(Month=c("Jan","Feb","Mar","Apr","May","Jun"),Observed=c(24,32,29,45,48,58),Comparison=c(27,29,36,39,47,52))
print(data)
base <- Theme("studio")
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
restored <- Open(path)
chart <- Lines(data,x="Month",y=c("Observed","Comparison"),theme=base)
customized <- Lines(data,x="Month",y=c("Observed","Comparison"),theme=restored)
customized <- Update(
  customized,
  series=series(target="Comparison",
    lineStyle=lineStyle(
      type="dashed",
      width=2
    )
  )
)
"""
    (folder/"inheritance.py").write_text(format_calls(py,"python"),encoding="utf-8")
    (folder/"inheritance.R").write_text(format_calls(r,"R"),encoding="utf-8")
    (folder/"MANIFEST.json").write_text(json.dumps([dict(slug="world"),dict(slug="inheritance")],indent=2)+"\n",encoding="utf-8")

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    m=reference()
    examples=[e for f in m.all_families() for e in f["examples"]]
    families=[n for n in json.loads(SPEC.read_text())["public_api"]["charts"] if not n.endswith("Layer")]
    themes=["nocturne","studio","editorial","aurora","copper","ink"]
    rows=[]
    for i,family in enumerate(families):
        example=next(e for e in examples if "vi."+family+"(" in (e.get("python") or ""))
        tree=ast.parse(example["python"])
        call=next(n for n in ast.walk(tree) if isinstance(n,ast.Call) and isinstance(n.func,ast.Attribute) and n.func.attr==family)
        args=list(call.args);kwargs=[k for k in call.keywords if k.arg!="title"]
        if args:
            kwargs.insert(0,ast.keyword(arg="data",value=args.pop(0)))
        if args:
            kwargs.insert(1,ast.keyword(arg="transitions" if family=="Transitions" else "relationships",value=args.pop(0)))
        if args:raise ValueError(family)
        theme=themes[i%len(themes)]
        kwargs.append(ast.keyword(arg="theme",value=ast.Constant(theme)))
        # A selected frame remains the supplied native registry, never a fitted surface.
        py_call="chart = pe."+family+"(\n"+"".join("    "+k.arg+"="+ast.unparse(k.value)+",\n" for k in kwargs)+")"
        r_call="chart <- "+family+"(\n"+",\n".join("  "+k.arg+" = "+rvalue(k.value) for k in kwargs)+"\n)"
        py=m.standalone_python(py_call.replace("pe.","vi.")).replace("import plotengine as vi","import plotengine as pe").replace("vi.","pe.")
        if family=="Transitions":r_call=r_call.replace("  value =",'  source = "from",\n  target = "to",\n  value =')
        r=m.standalone_r(r_call).replace('invisible(vi_config(trust=TRUE))\n','')
        # Inspection is ordinary public configuration and IDE signatures.
        py+="\n\nimport inspect\nprint(inspect.signature(pe."+family+"))\nprint(pe.PlotOption(chart))\n\ncustomized = pe.Update(\n    chart,\n    title=pe.title(fontSize=24),\n    tooltip=pe.tooltip(confine=True),\n)\n"
        r+="\n\nprint(formals("+family+"))\nprint(PlotOption(chart))\n\ncustomized <- Update(\n  chart,\n  title = title(fontSize = 24),\n  tooltip = tooltip(confine = TRUE)\n)\n"
        title=next((k.value.value for k in call.keywords if k.arg=="title" and isinstance(k.value,ast.Constant)),None)
        if title:
            py=py.replace("pe.title(fontSize=24)","pe.title(\n        text="+repr(title)+",\n        fontSize=24,\n    )")
            r=r.replace("title(fontSize = 24)","title(\n    text = "+json.dumps(title)+",\n    fontSize = 24\n  )")
        if family in ("Surface3D","Points3D","Path3D","Bar3D","Vectors3D"):
            py=py.rstrip().removesuffix(")")+"    grid3D=pe.grid3D(\n        viewControl=pe.viewControl(\n            alpha=32,\n            beta=35,\n            distance=260,\n            autoRotate=False,\n        ),\n    ),\n)\n"
            r=r.rstrip().removesuffix(")")+",\n  grid3D = grid3D(\n    viewControl = viewControl(\n      alpha = 32,\n      beta = 35,\n      distance = 260,\n      autoRotate = FALSE\n    )\n  )\n)\n"
        if family in ("Funnel","Sunburst"):
            # Keep the customized title and mandatory source/scope caption clear
            # through ordinary discoverable native series frame properties.
            properties="top=118,\n    bottom=28" if family=="Funnel" else "center=['50%', '60%'],\n    radius=['12%', '64%']"
            rproperties="top = 118,\n  bottom = 28" if family=="Funnel" else "center = c('50%', '60%'),\n  radius = c('12%', '64%')"
            py=py.rstrip().removesuffix(")")+"    "+properties+",\n)\n"
            r=r.rstrip().removesuffix(")")+",\n  "+rproperties+"\n)\n"
        if family=="Forest":
            py=py.rstrip().removesuffix(")")+"    axis=pe.axis(\n        axis='x',\n        index=0,\n        min=-1,\n        max=2.5,\n        scale=True,\n    ),\n)\n"
            r=r.rstrip().removesuffix(")")+",\n  axis = axis(\n    axis = 'x',\n    index = 0,\n    min = -1,\n    max = 2.5,\n    scale = TRUE\n  )\n)\n"
        py=format_calls(py,"python");r=format_calls(r.replace("\n,\n",",\n"),"R")
        slug=family.lower()
        for ext,src in [("py",py),("R",r)]:
            (OUT/(slug+"."+ext)).write_text(src,encoding="utf-8",newline="\n")
        rows.append(dict(family=family,slug=slug,theme=theme,fixture=example["fixture"],scope=next(f["blurb"] for f in m.all_families() if example in f["examples"]),python_sha256=hashlib.sha256(py.encode()).hexdigest(),R_sha256=hashlib.sha256(r.encode()).hexdigest(),verification="pending installed execution"))
    theme_rows=[]
    for name in json.loads((ROOT/"inst/designs/theme-catalog.json").read_text()):
        theme_dir=OUT/"themes";theme_dir.mkdir(exist_ok=True)
        py=m.standalone_python("chart = vi.Areas(data=sales, x='month', y=['amount', 'plan'])").replace("import plotengine as vi","import plotengine as pe").replace("vi.","pe.")
        py=py.rsplit("chart =",1)[0]+"theme = pe.Theme("+repr(name)+")\nprint(theme.inspect())\n"+"\n".join([
            "main = pe.Areas(sales, x='month', y=['amount', 'plan'], theme=theme, height=460)",
            "bars = pe.Bars(sales, x='month', y='amount', theme=theme, height=460)",
            "points = pe.Points(sales, x='amount', y='plan', theme=theme, height=460)",
            "chart = pe.Display({'main': main, 'bars': bars, 'points': points}, layout=['main main', 'bars points'], breakpoints=pe.ComponentsParams(pe.DisplayBreakpointParams(max_width=700, layout=['main', 'bars', 'points'])), row_height=460)"])+"\n"
        r=m.standalone_r('chart <- Areas(sales,x="month",y=c("amount","plan"))').replace('invisible(vi_config(trust=TRUE))\n','')
        r=r.rsplit("chart <-",1)[0]+"theme <- Theme("+json.dumps(name)+")\nprint(theme)\n"+"\n".join([
            'main <- Areas(sales, x="month", y=c("amount","plan"), theme=theme, height=460)',
            'bars <- Bars(sales, x="month", y="amount", theme=theme, height=460)',
            'points <- Points(sales, x="amount", y="plan", theme=theme, height=460)',
            'chart <- Display(list(main=main,bars=bars,points=points), layout=c("main main","bars points"), breakpoints=ComponentsParams(DisplayBreakpointParams(max_width = 700L, layout = c("main","bars","points"))), row_height=460)'])+"\n"
        py=format_calls(py,"python");r=format_calls(r,"R")
        for ext,src in [("py",py),("R",r)]:
            (theme_dir/(name+"."+ext)).write_text(src,encoding="utf-8",newline="\n")
        theme_rows.append(dict(theme=name,python_sha256=hashlib.sha256(py.encode()).hexdigest(),R_sha256=hashlib.sha256(r.encode()).hexdigest()))
    assert len(theme_rows)==32
    (theme_dir/"MANIFEST.json").write_text(json.dumps(theme_rows,indent=2)+"\n",encoding="utf-8")
    lifecycle_sources()
    assert len(rows)==33
    (OUT/"MANIFEST.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf-8")
    print("Generated",len(rows),"bilingual independent current-API family programs")

if __name__=="__main__":
    raise SystemExit("Historical atlas authoring is retired. Use dev/tools/execute_readme_m6.py and dev/tools/build_readme_m6.py for the comprehensive current README.")
