"""Run with Python 3.12 and plotengine[connected] 0.5.0 from any directory."""
import csv
import json
import sys
from calendar import month_abbr
from collections import defaultdict
from html import escape
from pathlib import Path

import polars as pl
import plotengine as pe
import tableengine as te
import diagramengine as de
import textengine as tx

HERE = Path(__file__).resolve().parent
DOCS = HERE.parents[1] / "docs-site"


def flights():
    raw = pl.read_csv(DOCS / "field-data/flights.csv").filter(pl.col("airport") != "NYC")
    assert raw.select("departures","delayed").sum().row(0) == (328521,72914)
    return raw.sort("hour","airport","month").select(
        Hour=pl.col("hour").cast(pl.String).str.pad_start(2,"0")+":00",
        Airport="airport", Month=pl.col("month").replace_strict(dict(enumerate(month_abbr))),
        Flights="departures", Late="delayed", Within=pl.col("departures")-pl.col("delayed"))


def campaign():
    return pl.read_csv(HERE/"campaign.csv").sort(
        pl.col("Month").replace_strict({m:i for i,m in enumerate(month_abbr)}))


def yields():
    records = defaultdict(dict)
    with (DOCS/"real-world-gallery/data/yields.csv").open() as f:
        for row in csv.DictReader(f):
            date = row["month"][:7]
            if "2015" <= date < "2025" and row["series"] in ("DGS2","DGS10"):
                records[date][row["series"]] = round(100*float(row["yield_percent"]))
    rows = []
    for date, rates in sorted(records.items()):
        spread = rates["DGS10"]-rates["DGS2"]
        rows.append(dict(Year=date[:4], Quarter="Q"+str((int(date[5:])-1)//3+1),
                         Curve="Inverted" if spread<0 else "Flat or positive", Date=date,
                         TwoYear=rates["DGS2"], TenYear=rates["DGS10"], Spread=spread,
                         Inverted=int(spread<0), Months=1))
    assert len(rows)==120
    return pl.DataFrame(rows)


def inventory():
    rows=[]
    for group in pl.read_csv(HERE/"retail.csv",schema_overrides={"Item":pl.String}).partition_by("Item"):
        units=group["Units"].to_list()
        for i in range(3,len(units)):
            actual=units[i]
            row=dict(Month=month_abbr[i+1],Item=group["Item"][0],Units=actual,Orders=1)
            for key,q in [("Last",units[i-1]),("Mean",round(sum(units[i-3:i])/3))]:
                row[key]=q
                row[key+"Short"]=max(0,actual-q)
                row[key+"Over"]=max(0,q-actual)
            rows.append(row)
    return pl.DataFrame(rows).sort(pl.col("Month").replace_strict({m:i for i,m in enumerate(month_abbr)}))


def models():
    # Conditional Bernoulli probabilities with one pseudo-observation per outcome.
    # Fit once on Jan-Sep. Compute exact individual squared errors from grouped counts.
    data=flights()
    train=data.filter(~pl.col("Month").is_in(["Oct","Nov","Dec"]))
    held=data.filter(pl.col("Month").is_in(["Oct","Nov","Dec"]))
    for name,fields in [("HourOnly",["Hour"]),("WithAirport",["Hour","Airport"])]:
        totals=train.group_by(fields).agg(pl.col("Flights","Late").sum())
        probs=totals.select(*fields,((pl.col("Late")+1)/(pl.col("Flights")+2)).alias("p"))
        held=held.join(probs,on=fields,how="left",maintain_order="left")
        assert held["p"].null_count()==0
        held=held.with_columns((pl.col("Late")*(1-pl.col("p"))**2+
                               pl.col("Within")*pl.col("p")**2).round(6).alias(name)).drop("p")
    return held


def selector(data,field,measure,color,line):
    frame=data.group_by(field,maintain_order=True).agg(pl.col(measure).sum())
    chart=pe.Lines if line else pe.Bars
    return chart(frame,field,measure,height=270,animation=False,theme="nocturne",
        backgroundColor="#101d31",ItemStyleParams=pe.ItemStyleParams(color=color),
        GridParams=pe.GridParams(left=68,right=18,top=22,bottom=46,containLabel=False),
        TitleParams=pe.TitleParams(show=False),LabelParams=pe.LabelParams(show=False),
        ToolboxParams=pe.ToolboxParams(show=False), LegendParams=pe.LegendParams(show=False),
        DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(show=False)),
        XAxisParams=pe.XAxisParams(name="",AxisLabelParams=pe.AxisLabelParams(fontSize=13)),
        YAxisParams=pe.YAxisParams(name="",AxisLabelParams=pe.AxisLabelParams(fontSize=13)))


def board(data,c):
    fields=c["fields"]
    charts=[selector(data,k,c["measure"],color,i==0 and c.get("line"))
            for i,(k,color) in enumerate(zip(fields,c["palette"]))]
    text=tx.Text(tx.Heading(c["note"],level=2),tx.Paragraph(c["detail"]),
                 tx.Paragraph(c["caution"]),ThemeParams=tx.ThemeParams(mode="ink"),
                 TypographyParams=tx.TypographyParams(font_family="sans-serif"))
    nodes=[de.Node(key,label,NodeParams=de.NodeParams(x=x,y=y,width=182,height=72))
           for label,(key,x,y) in zip(c["nodes"],[("root",10,92),("a",270,20),("b",270,162)])]
    flow=de.Diagram(nodes,[de.Edge("top","root","a"),de.Edge("bottom","root","b")],
                    title=c["flow"],ThemeParams=de.ThemeParams(mode="ink"))
    numeric=[k for k,t in data.schema.items() if t.is_numeric()]
    grid=te.Table(data,ColumnStyleParams=te.ColumnStyleParams(column=numeric,align="right"))
    return pe.Display([*charts,text,flow,grid],kind="board",columns=2,
        link_by=fields,link_selection="multiple",link_aggregate="sum",
        titles=[*c["titles"],"Reading the selection",c["flow"],"Records  /  search, sort or export"])


def build(folder):
    folder.mkdir(parents=True,exist_ok=True)
    template=(HERE/"shell.html").read_text(encoding="utf8")
    for name,source in zip(["flights","campaign","yields","inventory","models"],
                           [flights,campaign,yields,inventory,models]):
        c=json.loads((HERE/"stories.json").read_text(encoding="utf8"))[name]
        data=source()
        c["id"]=name
        template_license = ' &middot; <a href="https://creativecommons.org/licenses/by/4.0/">License</a>' if name in ("campaign","inventory") else ""
        c["first"]=c["fields"][0].lower()
        c["options"]=data[c["fields"][0]].unique(maintain_order=True).to_list()
        c["total"]=data.select(pl.selectors.numeric()).sum().to_dicts()[0]
        html=template.replace("@@license@@",template_license).replace("@@CONFIG@@",json.dumps(c).replace("<",r"\u003c"))
        for key,value in c.items():
            if isinstance(value,str):
                html=html.replace("@@"+key+"@@",escape(value))
        path=pe.ExportApplication(board(data,c),folder/(name+".html"),html,overwrite=True)
        print(name,len(data),c["total"],path.stat().st_size,flush=True)


if __name__=="__main__":
    build(Path(sys.argv[1]) if len(sys.argv)>1 else Path("applications"))
