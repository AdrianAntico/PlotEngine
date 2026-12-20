"""Small illustrative tables. Each downloadable program runs on its own."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

CASES = {
    "daily-sales": ("Sales and plan", "Lines", "Monthly sales and plan · USD thousands",
        "August finished $14,000 ahead of plan, but October fell $6,000 short.",
        dict(Month="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(),
             Sales=[38,41,46,43,54,61,67,72,60,52,65,78],
             Plan=[40,42,44,46,49,52,55,58,58,58,63,70])),
    "daily-spend": ("Monthly bills", "Bars", "Household expenses · USD per month",
        "Rent alone costs $140 more than the other five categories combined.",
        dict(Category=["Rent","Food","Travel","Utilities","Health","Other"],
             Dollars=[1560,530,315,235,190,150])),
    "daily-work": ("Open tickets", "Areas", "Support backlog · open tickets at Friday close",
        "After peaking at 89 in week 6, the queue shrank by 61 tickets in six weeks.",
        dict(Week=list(range(1,13)), Tickets=[34,42,38,55,71,89,80,58,49,39,35,28])),
    "daily-queue": ("Lunch rush", "Points", "Lunch orders and average wait · 16 shifts",
        "Two shifts handled 42 orders. Average waits were 6 and 14 minutes. Volume alone misses that difference.",
        dict(Orders=[18,21,23,24,29,32,35,37,38,42,42,45,49,53,56,61],
             Minutes=[3,4,3,5,6,5,7,8,6,6,14,9,10,9,12,13])),
}


def program(key, native, r):
    _, family, title, _, columns = CASES[key]
    x, *ys = columns
    prefix = "" if r else "pe."
    def literal(v):
        if isinstance(v, list) and r:
            return "c(" + ", ".join(map(literal, v)) + ")"
        return json.dumps(v, ensure_ascii=False)

    assign = " <- " if r else " = "
    start = ("library(PlotEngine)\n\nd <- data.table::data.table(\n    " if r else
             "import polars as pl\nimport plotengine as pe\n\nd = pl.DataFrame({\n    ")
    fields = [((k + " = ") if r else literal(k) + ": ") + literal(v) for k,v in columns.items()]
    start += ",\n    ".join(fields) + (")" if r else "})") + "\n\nchart" + assign + prefix
    args = []
    if native:
        family_name = "NativeChart"
        category = isinstance(columns[x][0], str)
        kind = dict(Points="scatter", Lines="line", Areas="line", Bars="bar")[family]
        axis = 'type="category", data=' + ("d$" + x if r else f'd["{x}"].to_list()') if category else 'type="value"'
        args.extend([f'XAxisParams={prefix}XAxisParams(name="{x}", nameLocation="middle", nameGap=32, {axis})',
                     f'YAxisParams={prefix}YAxisParams(name="{ys[0] if len(ys)==1 else "USD thousands"}", type="value")'])
        if len(ys) == 1:
            y = ys[0]
            if category:
                data = "d$" + y if r else f'd["{y}"].to_list()'
            else:
                data = f'Map(c, d${x}, d${y})' if r else f'd.select("{x}", "{y}").rows()'
            color = "#55e6cc"
            parts = [f'type="{kind}"', f'name="{y}"', f'data={data}',
                     f'ItemStyleParams={prefix}ItemStyleParams(color="{color}")']
            if kind == "line":
                parts.append(f'LineStyleParams={prefix}LineStyleParams(width=3)')
            if family == "Areas":
                parts.append(f'AreaStyleParams={prefix}AreaStyleParams(opacity=0.28)')
            if kind == "scatter":
                parts.append("symbolSize=16")
            args.append("SeriesParams=" + prefix+"SeriesParams(\n        "+",\n        ".join(parts)+")")
        else:
            assert category and kind == "line" and len(ys) == 2
            source = "list(" + ", ".join("d$" + y for y in ys) + ")" if r else "[" + ", ".join(f'd["{y}"].to_list()' for y in ys) + "]"
            colors = literal(["#55e6cc", "#bf9bff"])
            styles = literal(["solid", "dashed"])
            args.append(
                f'SeriesParams={prefix}SeriesParams(\n'
                f'        type="line", name={literal(ys)},\n'
                f'        data={prefix}perTarget(values={source}),\n'
                f'        ItemStyleParams={prefix}ItemStyleParams(color={prefix}perTarget(values={colors})),\n'
                f'        LineStyleParams={prefix}LineStyleParams(width=3, type={prefix}perTarget(values={styles}))\n    )'
            )
    else:
        family_name = family
        args.append(f'd, x="{x}", y={literal(ys if len(ys)>1 else ys[0])}')
    if not native or len(ys) == 1:
        args.append(f'LegendParams={prefix}LegendParams(show={"FALSE" if r else "False"})')
    if not native and family == "Points":
        args.append(f'SeriesParams={prefix}SeriesParams(symbolSize=13)')
    args.extend([f'animation={"FALSE" if r else "False"}', 'theme="nocturne"', 'height=420',
                 f'TitleParams={prefix}TitleParams(text={literal(title)})',
                 f'ToolboxParams={prefix}ToolboxParams(show={"FALSE" if r else "False"})'])
    name = key + ("-native" if native else "")
    return (start + family_name + "(\n    " + ",\n    ".join(args) + ")\n" +
            prefix + f'Export(chart, "{name}-{"r" if r else "python"}")')


def generate(folder):
    # Capture the actual Python options once at authoring time, without running
    # user code in the reader or requiring a Python interpreter in the browser.
    with tempfile.TemporaryDirectory() as tmp:
        for key, (_, _, _, _, columns) in CASES.items():
            (folder / (key+".json")).write_text(json.dumps(columns), "utf8")
            for native in (False, True):
                name = key + ("-native" if native else "")
                for ext in ("py","R"):
                    file = name + "." + ext
                    code = program(key, native, ext=="R")
                    (folder / file).write_text(code, "utf8")
                    (Path(tmp) / file).write_text(code, "utf8")
        subprocess.run([sys.executable, "-c", """
import json,runpy,sys
from pathlib import Path
for f in Path('.').glob('*.py'):
    chart = runpy.run_path(str(f))['chart']
    (Path(sys.argv[1]) / (f.stem+'.option')).write_text(json.dumps(chart.option), 'utf8')
""", str(folder.resolve())], cwd=tmp, check=True)
