"""Twelve data-backed small multiples. Run from a checkout with PlotEngine installed."""

from collections import Counter
import datetime as dt

import tempfile
import polars as pl
from pathlib import Path
from fieldnotes import sample, observations, SKY, SUN, ICE, HOT, VIOLET, label
from showcase import chart, pe, ramp, OUT

WHITE = "#f2f8ff"
SOFT = "#b5cbe8"
colors = [ICE, SKY, VIOLET, HOT, SUN, "#4e5eda", "#f388ca"]
W, H = 480, 330


def card(plot, heading, sub, marks):

    trigger = plot.option.get("tooltip", {}).get("trigger", "item")
    return pe.Update(
        plot,
        width=W,
        TitleParams=pe.TitleParams(
            text=heading,
            subtext=sub,
            left=17,
            top=11,
            itemGap=8,
            TextStyleParams=pe.TextStyleParams(
                color=WHITE, fontSize=24, fontWeight="bold", textShadowBlur=0
            ),
            SubtextStyleParams=pe.SubtextStyleParams(color=SOFT, fontSize=16, fontWeight="bold"),
        ),
        GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(*marks)),
        TooltipParams=pe.TooltipParams(trigger=trigger, confine=True),
    )


def xy(series, categories, low, high, kind="category", xmax=None, extra=None):
    options = dict(
        TooltipParams=pe.TooltipParams(trigger="axis" if kind == "category" else "item"),
        XAxisParams=pe.XAxisParams(
            type=kind, show=False, data=categories, min=0 if xmax else None, max=xmax
        ),
        YAxisParams=pe.YAxisParams(type="value", show=False, min=low, max=high),
        GridParams=pe.GridParams(left=24, right=24, top=98, height=179, containLabel=False),
    )
    options.update(extra or {})
    return chart(series, height=H, **options)


def end(a, b):
    return label(25, 292, a, SOFT, 17) + label(455, 292, b, SOFT, 17, "right")


def lines():
    years = list(range(2000, 2026))
    rows = observations("electricity")
    traces = []
    for name, color in [("Nuclear", VIOLET), ("Solar", SUN)]:
        v = [
            float(r["generation_twh"])
            for r in rows
            if r["source"] == name and int(r["Year"]) in years
        ]
        traces.append(
            pe.SeriesParams(
                type="line",
                name=name,
                data=v,
                smooth=0.25,
                showSymbol=False,
                LineStyleParams=pe.LineStyleParams(
                    width=4, color=color, shadowColor=color, shadowBlur=6
                ),
                AreaStyleParams=pe.AreaStyleParams(color=color, opacity=0.11),
            )
        )
    return card(
        xy(traces, years, 0, 3100),
        "Solar nearly caught nuclear",
        "Global electricity in TWh   /   2000–25",
        label(24, 291, "Solar   2,779", SUN, 18)
        + label(455, 291, "Nuclear   2,812", VIOLET, 18, "right"),
    )


def bars():
    r = [a for a in sample("flights") if a["airport"] == "NYC" and a["hour"] == "19"]
    vals = [round(100 * int(a["delayed"]) / int(a["departures"]), 1) for a in r]
    bars = pe.SeriesParams(
        type="bar",
        name="Late (%)",
        barWidth="74%",
        data=[
            dict(
                value=v,
                itemStyle=dict(
                    color=ramp([SKY, VIOLET, HOT, SUN], (v - 20) / 33),
                    borderRadius=[5, 5, 1, 1],
                ),
            )
            for v in vals
        ],
    )
    return card(
        xy([bars], "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(), 0, 55),
        "July’s 7 pm delay rate hit 52%",
        "New York   /   2013   /   ≥15 minutes late",
        end("Jan", "Dec") + label(225, 293, "Sep low   21.5%", ICE, 16, "center"),
    )


def points():
    rows = observations("earthquakes")
    items = []
    for i, c in enumerate([SKY, VIOLET, HOT]):
        pts = [
            [float(r["mag"]), float(r["depth"])]
            for r in rows
            if (float(r["depth"]) >= 70) + (float(r["depth"]) >= 300) == i
        ]
        items.append(
            pe.SeriesParams(
                type="scatter",
                name=["Shallow", "Intermediate", "Deep"][i],
                data=pts,
                symbolSize=5 + i,
                ItemStyleParams=pe.ItemStyleParams(color=c, opacity=0.72),
            )
        )
    return card(
        xy(
            items,
            [],
            0,
            670,
            "value",
            8,
            {
                "XAxisParams": pe.XAxisParams(type="value", show=False, min=5, max=8),
                "YAxisParams": pe.YAxisParams(
                    type="value", show=False, min=0, max=670, inverse=True
                ),
            },
        ),
        "Most quakes were shallow",
        "USGS   /   83.5% were less than 70 km deep",
        end("M5", "M8") + label(448, 250, "670 km", HOT, 16, "right"),
    )


def heatmap():
    dates = [r for r in observations("gistemp") if 2000 <= int(r["year"]) <= 2025]
    pts = [
        [int(r["year"]) - 2000, 12 - int(r["month_number"]), float(r["anomaly_c"])] for r in dates
    ]
    return card(
        xy(
            [
                pe.SeriesParams(
                    type="heatmap",
                    data=pts,
                    ItemStyleParams=pe.ItemStyleParams(borderWidth=1, borderColor="#061328"),
                )
            ],
            list(range(2000, 2026)),
            0,
            1,
            extra={
                "TooltipParams": pe.TooltipParams(trigger="item"),
                "YAxisParams": pe.YAxisParams(
                    type="category",
                    show=False,
                    data="Dec Nov Oct Sep Aug Jul Jun May Apr Mar Feb Jan".split(),
                ),
                "VisualMapParams": pe.VisualMapParams(
                    min=0,
                    max=1.5,
                    show=False,
                    InRangeParams=pe.InRangeParams(
                        color=["#172550", "#4554bb", "#bc4587", "#ff6541", "#ffe482"]
                    ),
                ),
            },
        ),
        "Warmer months stand out",
        "NASA   /   Jan–Dec down each column",
        end("2000", "2025") + label(240, 292, "0 to +1.5°C · 1951–80 base", SUN, 16, "center"),
    )


def pie():
    methods = Counter(r["method"] for r in observations("exoplanets"))
    count = sum(methods.values())
    parts = [
        ("Transit", methods["Transit"]),
        ("Radial velocity", methods["Radial Velocity"]),
        ("Other", count - methods["Transit"] - methods["Radial Velocity"]),
    ]
    marks = []
    for i, (k, n) in enumerate(parts):
        marks += label(250, 122 + i * 50, f"{k}   {n:,}", colors[i], 17)
    marks += label(130, 174, f"{parts[0][1] / count:.0%}", WHITE, 30, "center")
    return card(
        chart(
            [
                pe.SeriesParams(
                    type="pie",
                    radius=[76, 101],
                    center=[130, 190],
                    padAngle=2,
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(
                        *(
                            pe.DataParams(
                                name=k,
                                value=n,
                                ItemStyleParams=pe.ItemStyleParams(color=colors[i]),
                            )
                            for i, (k, n) in enumerate(parts)
                        )
                    )),
                    LabelParams=pe.LabelParams(show=False),
                )
            ],
            height=H,
        ),
        "Transits dominate discovery",
        "NASA   /   6,063 exoplanets in this sample",
        marks,
    )


def sankey():
    rows = [r for r in observations("electricity") if r["Year"] == "2025"]
    flows = [
        ("Coal", "Fossil"),
        ("Gas", "Fossil"),
        ("Oil", "Fossil"),
        ("Hydropower", "Renewable"),
        ("Wind", "Renewable"),
        ("Solar", "Renewable"),
        ("Bioenergy", "Renewable"),
        ("Other renewables", "Renewable"),
        ("Nuclear", "Nuclear "),
    ]
    values = {r["source"]: float(r["generation_twh"]) for r in rows}
    names = [a for a, b in flows] + ["Fossil", "Renewable", "Nuclear "]

    return card(
        chart(
            [
                pe.SeriesParams(
                    type="sankey",
                    left=26,
                    right=137,
                    top=92,
                    bottom=26,
                    nodeWidth=11,
                    nodeGap=5,
                    layoutIterations=0,
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(
                        *(
                            pe.DataParams(name=n, ItemStyleParams=pe.ItemStyleParams(color=c))
                            for n, c in zip(
                                names,
                                [HOT, VIOLET, SKY, SKY, ICE, SUN, VIOLET, HOT, SUN, HOT, ICE, SUN],
                            )
                        )
                    )),
                    LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(
                        *(pe.LinksParams(source=a, target=b, value=values[a]) for a, b in flows)
                    )),
                    LineStyleParams=pe.LineStyleParams(
                        color="gradient", opacity=0.82, curveness=0.52
                    ),
                    LabelParams=pe.LabelParams(show=False),
                )
            ],
            height=H,
        ),
        "Fossil fuels still led in 2025",
        "Global generation   /   Ember and OWID",
        label(355, 143, "Fossil 57.4%", HOT, 16)
        + label(355, 241, "Renew. 33.8%", ICE, 16)
        + label(355, 283, "Nuclear 8.8%", SUN, 16),
    )


def network():
    targets = "SEA SFO LAX MIA ORD BOS".split()
    names = ["JFK", "EWR", "LGA"] + targets
    nodes = []
    for i, n in enumerate(names):
        left = i < 3
        x, y = (0, 22 + 74 * i) if left else (320, (i - 3) * 40)
        nodes.append(
            pe.DataParams(
                name=n,
                x=x,
                y=y,
                symbolSize=22 if left else 12,
                ItemStyleParams=pe.ItemStyleParams(color=colors[i] if left else WHITE),
                LabelParams=pe.LabelParams(
                    show=True,
                    color=WHITE,
                    fontSize=16,
                    position="left" if left else "right",
                ),
            )
        )
    links = [
        pe.LinksParams(
            source=r["origin"],
            target=r["dest"],
            value=int(r["am"]) + int(r["pm"]),
            LineStyleParams=pe.LineStyleParams(
                width=(int(r["am"]) + int(r["pm"])) / 620,
                color=colors[names.index(r["origin"])],
                opacity=0.85,
                curveness=0.12,
            ),
        )
        for r in sample("routes")
        if r["origin"] in names[:3] and r["dest"] in targets
    ]
    return card(
        chart(
            [
                pe.SeriesParams(
                    type="graph",
                    layout="none",
                    left=83,
                    right=81,
                    top=95,
                    bottom=52,
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(*nodes)),
                    LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(*links)),
                )
            ],
            height=H,
        ),
        "Who served the West Coast?",
        "Thicker links mean more NYC departures",
        label(22, 296, "2013   /   6–10 am and 5–9 pm windows", size=16),
    )


def candles():
    rows = observations("yields")
    years = list(range(2010, 2026))
    groups = [
        [
            float(r["yield_percent"])
            for r in rows
            if r["series"] == "DGS10" and int(r["month"][:4]) == yr
        ]
        for yr in years
    ]
    assert all(len(g) == 12 for g in groups)
    return card(
        xy(
            [
                pe.SeriesParams(
                    type="candlestick",
                    data=[[g[0], g[-1], min(g), max(g)] for g in groups],
                    ItemStyleParams=pe.ItemStyleParams(
                        color=ICE, color0=HOT, borderColor=ICE, borderColor0=HOT
                    ),
                )
            ],
            years,
            0,
            5,
        ),
        "10-year yields jumped in 2022",
        "FRED   /   Jan to Dec and month-end range",
        end("2010", "2025") + label(240, 292, "2022   1.79% → 3.88%", ICE, 17, "center"),
    )


def calendar():
    readings = observations("central_park")
    dates = [dt.date.fromisoformat(r["date"]) for r in readings]
    values = [float(r["tmax_c"]) for r in readings]
    assert len(dates) == 365 and max(values) == 37.2
    return card(
        chart(
            [
                pe.SeriesParams(
                    type="heatmap",
                    coordinateSystem="calendar",
                    data=[[str(day), v] for day, v in zip(dates, values)],
                )
            ],
            height=H,
            CalendarParams=pe.CalendarParams(
                range="2025",
                left=24,
                right=24,
                top=110,
                bottom=74,
                DayLabelParams=pe.DayLabelParams(show=False),
                MonthLabelParams=pe.MonthLabelParams(show=False),
                YearLabelParams=pe.YearLabelParams(show=False),
                SplitLineParams=pe.SplitLineParams(show=False),
                ItemStyleParams=pe.ItemStyleParams(borderColor="#071127", borderWidth=1),
            ),
            VisualMapParams=pe.VisualMapParams(
                min=-5,
                max=37.2,
                show=False,
                InRangeParams=pe.InRangeParams(color=["#546dff", SKY, ICE, SUN, HOT]),
            ),
        ),
        "June 24 hit 37.2°C",
        "Central Park   /   Daily highs in 2025",
        end("Jan   ·   NOAA", "Dec") + label(240, 292, "−5°C → 37°C", SUN, 16, "center"),
    )


def treemap():
    rows = observations("population")
    regions = [r for r in rows if r["parent"] == "WLD"]
    nodes = [
        dict(name=r["label"], value=float(r["value"]), itemStyle=dict(color=colors[i]))
        for i, r in enumerate(regions)
    ]
    return card(
        chart(
            [
                pe.SeriesParams(
                    type="treemap",
                    top=92,
                    bottom=54,
                    left=23,
                    right=23,
                    roam=False,
                    nodeClick=False,
                    data=nodes,
                    BreadcrumbParams=pe.BreadcrumbParams(show=False),
                    LabelParams=pe.LabelParams(show=False),
                    ItemStyleParams=pe.ItemStyleParams(gapWidth=3, borderWidth=0),
                )
            ],
            height=H,
        ),
        "4.02 billion in two regions",
        "World Bank   /   2023 population by region",
        label(24, 292, "East Asia & Pacific", colors[2], 16)
        + label(450, 292, "South Asia", colors[5], 16, "right"),
    )


def distribution():
    rows = observations("central_park")
    bounds = list(range(-15, 45, 5))
    parts = []
    for first, color, name in [(1, SKY, "Jan–Mar"), (7, SUN, "Jul–Sep")]:
        values = [float(r["tmax_c"]) for r in rows if first <= int(r["date"][5:7]) < first + 3]
        counts = [sum(lo <= v < lo + 5 for v in values) for lo in bounds]
        assert sum(counts) == len(values)
        parts.append(
            pe.SeriesParams(
                type="bar",
                name=name,
                barWidth="70%",
                barGap="-100%",
                data=counts,
                ItemStyleParams=pe.ItemStyleParams(
                    color=color, opacity=0.85, borderRadius=[5, 5, 0, 0]
                ),
            )
        )
    return card(
        xy(parts, [f"{v} to <{v + 5}°C" for v in bounds], 0, 55),
        "How hot was Central Park?",
        "2025 daily highs   /   Days per 5°C bin",
        label(23, 290, "−15°C", size=16)
        + label(115, 290, "Jan–Mar", SKY, 17)
        + label(260, 290, "Jul–Sep", SUN, 17)
        + label(456, 290, "45°C", size=16, align="right"),
    )


def surface3d():
    rows = [r for r in sample("flights") if r["airport"] == "NYC" and 6 <= int(r["hour"]) <= 21]
    assert len(rows) == 192
    data = [
        [
            int(r["hour"]),
            int(r["month"]),
            100 * int(r["delayed"]) / int(r["departures"]),
        ]
        for r in rows
    ]

    return card(
        pe.Surface3D(
            pl.DataFrame(data, schema=["hour", "month", "late_pct"], orient="row"),
            x="hour",
            y="month",
            z="late_pct",
            backgroundColor="#071127",
            animation=False,
            LegendParams=pe.LegendParams(show=False),
            ToolboxParams=pe.ToolboxParams(show=False),
            SeriesParams=pe.SeriesParams(
                shading="color",
                WireframeParams=pe.WireframeParams(
                    show=True,
                    LineStyleParams=pe.LineStyleParams(color="#071127", width=1.5),
                ),
            ),
            height=H,
            XAxis3DParams=pe.XAxis3DParams(type="value", show=False, min=6, max=21),
            YAxis3DParams=pe.YAxis3DParams(type="value", show=False, min=1, max=12),
            ZAxis3DParams=pe.ZAxis3DParams(type="value", show=False, min=0, max=65),
            Grid3DParams=pe.Grid3DParams(
                show=False,
                top=5,
                left=0,
                right=0,
                bottom=0,
                environment="#071127",
                boxWidth=175,
                boxHeight=72,
                boxDepth=100,
                ViewControlParams=pe.ViewControlParams(
                    alpha=26, beta=-24, distance=234, center=[0, 0, 0]
                ),
            ),
            MediaParams=pe.MediaParams(
                QueryParams=pe.QueryParams(maxWidth=W),
                OptionParams=pe.OptionParams(
                    Grid3DParams=pe.Grid3DParams(
                        show=False,
                        top=5,
                        left=0,
                        right=0,
                        bottom=0,
                        environment="#071127",
                        boxWidth=175,
                        boxHeight=72,
                        boxDepth=100,
                        ViewControlParams=pe.ViewControlParams(
                            alpha=26, beta=-24, distance=234, center=[0, 0, 0]
                        ),
                    )
                ),
            ),
            VisualMapParams=pe.VisualMapParams(
                show=False,
                InRangeParams=pe.InRangeParams(color=["#4339cb", SKY, ICE, SUN, HOT]),
            ),
        ),
        "The evening delay ridge",
        "NYC 2013   /   Share leaving ≥15 min late",
        end("6 am → 9 pm", "Jan → Dec in depth"),
    )


CARDS = [
    (
        "Lines",
        lines,
        "electricity",
        "Compare global solar and nuclear generation in TWh since 2000. Our World in Data and Ember, CC BY.",
    ),
    (
        "Bars",
        bars,
        "flights",
        "The NYC bars show the percentage delayed by at least 15 minutes at 19:00 by scheduled month.",
    ),
    (
        "Points",
        points,
        "earthquakes",
        "Magnitude increases from left to right. Each point sits at its depth below the surface. USGS, November 2025 to October 2026.",
    ),
    (
        "Heatmap",
        heatmap,
        "gistemp",
        "Each column represents one year. Color shows monthly temperature departure in °C from the 1951–80 mean.",
    ),
    (
        "Pie",
        pie,
        "exoplanets",
        "NASA Exoplanet Archive. Share of planets by detection method in this sample, with rare methods grouped.",
    ),
    (
        "Sankey",
        sankey,
        "electricity",
        "Follow the nine energy sources into three groups by 2025 generation in TWh. Our World in Data and Ember, CC BY.",
    ),
    (
        "Network",
        network,
        "routes",
        "2013 New York departures to six destinations. Width combines both time windows, with missing departure delays excluded.",
    ),
    (
        "Candles",
        candles,
        "yields",
        "Each candle uses the January and December 10-year Treasury yields and the lowest and highest month-end readings of that year. FRED.",
    ),
    (
        "Surface3D",
        surface3d,
        "flights",
        "Airports combined. One point for each local scheduled hour and month. Warmer and higher means a higher delayed percentage.",
    ),
    (
        "Calendar",
        calendar,
        "central_park",
        "NOAA, New York Central Park. Each column is a week starting Sunday. Color encodes the daily maximum temperature in °C.",
    ),
    (
        "Treemap",
        treemap,
        "population",
        "Area represents each region’s population total. World Bank, CC BY 4.0.",
    ),
    (
        "Distribution",
        distribution,
        "central_park",
        "NOAA, New York Central Park. Compare the distributions of daily high temperatures in the first and third quarters of 2025.",
    ),
]


def render():
    from playwright.sync_api import sync_playwright

    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        for family, fn, _, _ in CARDS:
            target = Path(tmp) / family
            pe.Export(fn(), target)
            page = browser.new_page(
                viewport=dict(width=550, height=410),
                device_scale_factor=2,
                offline=True,
            )
            errors = []
            page.on("pageerror", lambda e: errors.append(str(e)))
            page.goto((target / "index.html").as_uri())
            page.wait_for_selector("canvas")
            page.wait_for_timeout(1500 if family == "Surface3D" else 250)
            assert not errors, errors
            page.locator("[_echarts_instance_]").first.screenshot(
                path=OUT / f"card-{family.lower()}.png"
            )
            page.close()
        browser.close()


if __name__ == "__main__":
    render()
