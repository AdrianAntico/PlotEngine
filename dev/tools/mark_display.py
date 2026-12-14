"""Run from an empty output directory with all four packages installed."""
import json
from pathlib import Path

import diagramengine as d
import plotengine as p
import polars as pl
import tableengine as t
import textengine as x


def panels():
    data = pl.DataFrame({
        "Minutes": [3, 6, 15, 4, 8, 12, 11], "Region": ["North", "South", "West", "South", "North", "West", "South"],
        "Store": ["Lake", "Port", "Hill", "Park", "Bay", "Cove", "Vale"],
        "Orders": [12, 18, 23, 9, 10, 15, 14]})
    data = data.with_columns((pl.col("Orders") * 2).alias("Load"))
    chart = p.Points(data, x="Minutes", y="Orders", keys="Store")
    detail = p.Bars(data, x="Store", y="Orders", TitleParams=p.TitleParams(text="Matching orders"))
    table = t.Table(data.reverse(), ColumnStyleParams=t.ColumnStyleParams("Orders", align="right"))
    note = x.Text(
        x.Heading("{{sum:Orders}} orders to dispatch", level=2),
        x.Paragraph("Stores: {{count}}. Locations: {{keys}}. "
                    "The first chart keeps every store available."),
        x.Paragraph("Select stores in any chart. Click again to remove a store."),
        ThemeParams=x.ThemeParams(mode="ink"), TypographyParams=x.TypographyParams(font_family="sans-serif"))
    nodes = [d.Node(key, label, NodeParams=d.NodeParams(x=20+i*180, y=100, width=140, height=72))
             for i, (key, label) in enumerate([("a", "Pack {{sum:Orders}}"), ("b", "Load vans"), ("c", "Stops: {{count}}")])]
    route = d.Diagram(nodes, [d.Edge("ab", "a", "b"), d.Edge("bc", "b", "c")],
                      title="Dispatch {{sum:Orders}} orders", ThemeParams=d.ThemeParams(mode="ink"))
    edges = pl.DataFrame({"source": ["Lake"] * 6, "target": data["Store"].to_list()[1:], "value": [1]*6})
    nodes = data.with_columns(pl.col("Store").alias("id"), pl.col("Store").alias("label"),
                              pl.Series("parent", [None] + ["Lake"]*6))
    geo = Path(__file__).resolve().parents[2] / "inst/examples/plotengine/domains/regions.geojson"
    area = p.MapDefinition("Dispatch", json.loads(geo.read_text()))
    zones = pl.DataFrame({"Zone":["West","East","North"],"Orders":[12,18,23],
                          "lon":[5.,17.,11.],"lat":[5.,5.,17.]})
    tree = nodes.with_columns(pl.Series("value",[101,18,23,9,10,15,14]))
    spread = data.with_columns((pl.col("Orders")+i).alias(k) for i,k in
                               enumerate(["low","open","mid","close","high"]))
    bins = pl.DataFrame({"start":range(7),"end":range(1,8),"count":data["Orders"]})
    mix = pl.DataFrame({"a":[.1,.2,.3,.4,.5,.6,.7],"b":[.3,.4,.2,.1,.3,.2,.1],
                        "c":[.6,.4,.5,.5,.2,.2,.2]})
    plots = [
        p.Pie(data, label="Store", value="Orders"),
        p.Funnel(data, label="Store", value="Orders"),
        p.Heatmap(data, x="Store", y="Region", value="Orders"),
        p.Network(nodes, edges),
        p.Sankey(edges, source="source", target="target", value="value"),
        p.Tree(nodes, id="id", parent="parent", label="label"),
        p.Points3D(data, x="Minutes", y="Orders", z="Load"),
        p.Bar3D(data, x="Minutes", y="Orders", z="Load"),
        chart,
        p.Choropleth(zones, "Zone", "Orders", map=area),
        p.GeoPoints(zones, "lon", "lat", map=area),
        p.Treemap(tree, roots=["Lake"], label="label"),
        p.Sunburst(tree, roots=["Lake"], label="label"),
        p.Radar(data, variables=["Minutes","Orders","Load"],
                bounds={k:[0,50] for k in ("Minutes","Orders","Load")}, label="Store"),
        p.PolarScatter(data, "Load", "Minutes"),
        p.Boxes(spread, label="Store", lower="low", q1="open", median="mid", q3="close", upper="high"),
        p.Candles(spread, x="Store"),
        p.Chord(nodes, edges),
        p.Transitions(nodes, edges, source="source", target="target", value="value"),
        p.Histogram(bins, lower="start", upper="end", count="count"),
        p.Forest(spread, label="Store", estimate="mid", lower="low", upper="high"),
        p.Parallel(data, variables=["Minutes","Orders","Load"], id="Store"),
        p.Calendar(data.with_columns(pl.Series("day",[f"2026-03-0{i}" for i in range(1,8)])),
                   date="day", value="Orders"),
        p.Ternary(mix, a="a", b="b", c="c"),
        p.Vectors(spread, x="low", y="open", xend="mid", yend="high"),
        p.Distribution(data, x="Minutes", y="Orders", kind="qq"),
        p.Lines(data, x="Store", y="Orders", SeriesParams=p.SeriesParams(showSymbol=True,symbolSize=10)), p.Areas(data, x="Store", y="Orders", SeriesParams=p.SeriesParams(showSymbol=True,symbolSize=10))]
    labels = {"Store": data["Store"].to_list()}
    for bad in ([], [{"Store":["Port"]}], [{"Store":["unknown"]*7}]):
        try:
            p.Display([plots[2], table], link_by="Store", link_marks=bad)
        except ValueError as exc:
            assert "link_marks" in str(exc)
        else:
            raise AssertionError("Invalid cell keys were accepted")
    display = p.Display([*plots[:2],table,detail,note,route,*plots[2:]], columns=2,
                        link_by="Store", link_selection="multiple",
                        link_marks=[None,None,None,labels,None,None,None,labels,labels,None,
                                    {"Store":["Lake","Port","Hill"]},{"Store":["Lake","Port","Hill"]},
                                    None,None,None,labels,labels,labels,None,None,labels,labels,None,labels,
                                    labels,labels,labels,None,None],
                        titles=["Orders","Volume","Store detail","Matching orders","Selected stores",
                                "Dispatch","Regions","Network","Flow","Hierarchy","Points","Heights","Brush",
                                "Service areas","Locations","Treemap","Rings","Profiles","Polar",
                                "Ranges","Sessions","Transfers","Steps","Bins","Intervals","Measures","Days",
                                "Fractions","Vectors","Quantiles","Trend","Area"])
    p.Save(display,"py.pe")
    p.Export(p.Open("py.pe"),"py")


if __name__ == "__main__":
    panels()
