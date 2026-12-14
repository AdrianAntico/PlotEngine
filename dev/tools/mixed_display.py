"""Run from an empty output directory with all four packages installed."""
from pathlib import Path

import diagramengine as d
import plotengine as p
import polars as pl
import tableengine as t
import textengine as x


def panels():
    data = pl.DataFrame({"Station": ["North", "South", "East", "West", "Central", "Airport"],
                         "Orders": [22, 41, 35, 17, 33, 24]})
    chart = p.Bars(data, x="Station", y="Orders")
    table = t.Table(data, ColumnStyleParams=t.ColumnStyleParams("Orders", align="right"))
    note = x.Text(
        x.Heading("South leads with 41 orders", level=2),
        x.Paragraph("South, East and Central exceed the 30-order capacity of one van. "
                    "Together they need space for 19 more orders."),
        x.Paragraph("Try filtering the table to South. Its 11 extra orders account for more than half the overflow."),
        ThemeParams=x.ThemeParams(mode="ink"), TypographyParams=x.TypographyParams(font_family="sans-serif"))
    nodes = [d.Node(key, label, NodeParams=d.NodeParams(x=20+i*180, y=100, width=140, height=72))
             for i, (key, label) in enumerate([("a", "Pack 41"), ("b", "Load 30"), ("c", "Route 11")])]
    route = d.Diagram(nodes, [d.Edge("ab", "a", "b"), d.Edge("bc", "b", "c")],
                      title="One van leaves 11 orders to reroute", ThemeParams=d.ThemeParams(mode="ink"))
    return [chart, table, note, route]


if __name__ == "__main__":
    parts = panels()
    for layout in ("board", "tabs", "sections"):
        display = p.Display(parts, kind=layout, columns=2,
                            titles=["Dispatch volume", "Station totals", "Extra capacity", "South dispatch"])
        assert len(p.Mount(display)["charts"]) == 1
        path = Path("py" + layout + ".pe")
        p.Save(display, path)
        p.Export(p.Open(path), path.stem)
