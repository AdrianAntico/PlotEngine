"""Run from an empty output directory with all four packages installed."""
from pathlib import Path

import diagramengine as d
import plotengine as p
import polars as pl
import tableengine as t
import textengine as x


def panels():
    data = pl.DataFrame({
        "Region": ["North", "South", "West", "South", "North", "West", "South"],
        "Store": ["Lake", "Port", "Hill", "Park", "Bay", "Cove", "Vale"],
        "Orders": [12, 18, 23, 9, 10, 15, 14]})
    totals = data.group_by("Region", maintain_order=True).agg(pl.col("Orders").sum())
    chart = p.Bars(totals, x="Region", y="Orders")
    table = t.Table(data.reverse(), ColumnStyleParams=t.ColumnStyleParams("Orders", align="right"))
    note = x.Text(
        x.Heading("{{sum:Orders}} orders to dispatch", level=2),
        x.Paragraph("Stores: {{count}}. Regions: {{keys}}. "
                    "Each bar sums the orders at the stores shown in the table."),
        x.Paragraph("Click South to see its three stores. Search for Park to isolate its nine orders."),
        ThemeParams=x.ThemeParams(mode="ink"), TypographyParams=x.TypographyParams(font_family="sans-serif"))
    nodes = [d.Node(key, label, NodeParams=d.NodeParams(x=20+i*180, y=100, width=140, height=72))
             for i, (key, label) in enumerate([("a", "Pack {{sum:Orders}}"), ("b", "Load vans"), ("c", "Stops: {{count}}")])]
    route = d.Diagram(nodes, [d.Edge("ab", "a", "b"), d.Edge("bc", "b", "c")],
                      title="Dispatch {{sum:Orders}} orders", ThemeParams=d.ThemeParams(mode="ink"))
    return [chart, table, note, route]


if __name__ == "__main__":
    parts = panels()
    for layout in ("board", "tabs", "sections"):
        display = p.Display(parts, kind=layout, columns=2, link_by="Region", link_aggregate="sum",
                            titles=["Dispatch volume", "Store detail", "Selected stores", "Dispatch plan"])
        assert len(p.Mount(display)["charts"]) == 1
        path = Path("py" + layout + ".pe")
        p.Save(display, path)
        p.Export(p.Open(path), path.stem)
