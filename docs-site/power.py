"""Run python docs-site/power.py with the same dependencies as showcase.py."""

from decimal import Decimal
from pathlib import Path
import tempfile

from showcase import OUT, ICE, BLUE, CORAL, MINT, PURPLE, GOLD, pe, chart, sync_playwright
from showcase_data import observations


def power():
    # Our World in Data / Ember. One record per energy source for 2025.
    amounts = {
        r["source"]: Decimal(r["generation_twh"])
        for r in observations("electricity")
        if r["Year"] == "2025"
    }
    groups = [
        ("Fossil fuels", CORAL, {"Coal": "#f75887", "Gas": "#ff9267", "Oil": GOLD}),
        (
            "Renewables",
            ICE,
            {
                "Hydropower": BLUE,
                "Solar": MINT,
                "Wind": ICE,
                "Bioenergy": "#a7ed82",
                "Other renewables": "#ceebfb",
            },
        ),
        ("Nuclear", PURPLE, {"Nuclear": PURPLE}),
    ]
    total = sum(amounts.values())
    nodes, links = [], []

    def node(name, color, depth, position="right"):
        nodes.append(
            pe.DataParams(
                name=name,
                depth=depth,
                LabelParams=pe.LabelParams(
                    position=position,
                    color="#eff6ff",
                    fontSize=17,
                    distance=10,
                    backgroundColor="#0b1733" if depth == 1 else "transparent",
                    padding=[5, 8] if depth == 1 else 0,
                    borderRadius=4,
                    fontWeight=600 if depth == 1 else 400,
                ),
                ItemStyleParams=pe.ItemStyleParams(color=color, borderWidth=0),
            )
        )
        return name

    def connect(source, target, value):
        links.append(pe.LinksParams(source=source, target=target, value=float(value)))

    start = node("World", "#889aff", 0, "left")
    for category, color, fuels in groups:
        amount = sum(amounts[f] for f in fuels)
        hub = node(f"{category}  {amount/total:.1%}", color, 1)
        connect(start, hub, amount)
        for fuel, shade in fuels.items():
            connect(hub, node(f"{fuel}   {amounts[fuel]:,.0f}", shade, 2), amounts[fuel])
    assert sum(1 for _, _, fuels in groups for f in fuels) == len(amounts)
    return chart(
        [
            pe.SeriesParams(
                type="sankey",
                left=96,
                right=244,
                top=114,
                bottom=38,
                nodeWidth=12,
                nodeGap=26,
                layoutIterations=0,
                draggable=False,
                DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(*nodes)),
                LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(*links)),
                LineStyleParams=pe.LineStyleParams(color="gradient", opacity=0.8, curveness=0.56),
            )
        ],
        height=625,
        TitleParams=pe.TitleParams(
            text="What powered the world in 2025?",
            subtext=f"{total:,.0f} TWh generated   /   Share by source group   /   Generation by source in TWh",
            left=16,
            top=12,
            itemGap=3,
            TextStyleParams=pe.TextStyleParams(fontSize=23, color="#f0f7ff", fontFamily="Arial"),
            SubtextStyleParams=pe.SubtextStyleParams(
                fontSize=15, color="#b2c9ef", fontFamily="Arial"
            ),
        ),
    )


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        folder = Path(tmp) / "energy"
        pe.Export(power(), folder)
        browser = pw.chromium.launch()
        page = browser.new_page(
            viewport={"width": 1110, "height": 700}, device_scale_factor=2, offline=True
        )
        page.goto((folder / "index.html").as_uri())
        page.wait_for_selector("canvas")
        page.wait_for_timeout(550)
        b = page.locator(".plotengine").first.bounding_box()
        page.screenshot(
            path=OUT / "power.png",
            clip=dict(x=b["x"] + 1, y=b["y"] + 1, width=b["width"] - 2, height=b["height"] - 2),
        )
        browser.close()
