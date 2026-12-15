"""Fresh Python publisher. Only installed public APIs."""
import json
from pathlib import Path
import sys
from time import perf_counter
import polars as pl
import plotengine as pe
import tableengine as te
import textengine as tx
import diagramengine as de

out, kind, n = Path(sys.argv[1]), sys.argv[2], int(sys.argv[3])
out.mkdir(parents=True,exist_ok=True)
here = Path(__file__).parent
start = perf_counter()
clock = start
times = {}
def tick(stage):
    global clock
    now = perf_counter()
    times[stage] = round(1000*(now-clock),2)
    clock = now
    print(stage,times[stage],flush=True)

def bar(data):
    return pe.Bars(data,"Region","Orders",animation=False,ToolboxParams=pe.ToolboxParams(show=False))

labels = ["North","South","East","West"]
if kind == "charts":
    data = pl.DataFrame({"Region":labels,"Orders":[1,2,3,4]})
    tick("prepare")
    with (out/"charts.json").open("w",encoding="utf8") as f:
        f.write("[")
        for j in range(n):
            if j: f.write(",")
            f.write(pe.Mount(bar(data.with_columns(pl.col("Orders")+j)))["json"])
        f.write("]")
    tick("charts")
    n = 10000
data = pl.DataFrame({"Region":labels*(n//4),"Orders":pl.int_range(0,n,eager=True)%100+1})
tick("data")
chart = bar(data.group_by("Region",maintain_order=True).agg(pl.col("Orders").sum()))
tick("plot")
table = te.Table(data)
tick("table")
text = tx.Text(tx.Paragraph("Orders {{sum:Orders}} on {{count}} rows"))
tick("text")
diagram = de.Diagram([de.Node("a","Pack {{count}}"),de.Node("b","Ship",NodeParams=de.NodeParams(x=240,y=100))],
                     [de.Edge("ab","a","b")],title="Fulfillment")
tick("diagram")
board = pe.Display([chart,table,text,diagram],kind="board",columns=2,link_by="Region",link_aggregate="sum",
                   titles=["Orders","Records","Volume","Dispatch"])
tick("compose")
pe.ExportApplication(board,out/"index.html",(here/"template.html").read_text(),overwrite=True)
tick("export")
(out/"publish.json").write_text(json.dumps(times))
