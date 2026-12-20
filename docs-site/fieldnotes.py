"""Render thirteen editorial plates from the real gallery snapshots.
Run python docs-site/fieldnotes.py with PlotEngine, Playwright and Chromium.
Each chart, including its annotations, is a PlotEngine object.
"""

import json
import math
from pathlib import Path
from statistics import mean
import tempfile
from showcase import pe, curve, chart, OUT, ramp, sync_playwright
from showcase_data import observations

HERE = Path(__file__).parent
SKY, SUN, HOT, ICE, VIOLET = "#51baff", "#ffc75a", "#ff5374", "#54f4cf", "#ac87ff"


def label(x, y, text, color="#bed1e8", size=15, align="left"):
    return [
        pe.GraphicParams(
            type="text",
            x=x,
            y=y,
            z=100,
            silent=True,
            StyleParams=pe.StyleParams(
                text=str(text),
                font=f"bold {size}px Arial",
                fill=color,
                align=align,
                verticalAlign="top",
            ),
        )
    ]


def dot(x, y, color, r=7):
    return label(x, y - r * 0.7, "●", color, r + 3, "center")


def scale(x, y, n, color):
    return [label(x + i * 3, y, "▌", color(i), 11)[0] for i in range(n)]


def panel(series, width, height):
    return chart(
        series,
        height=height,
        GridParams=pe.GridParams(
            left=0, top=0, width=width, height=height, containLabel=False
        ),
        XAxisParams=pe.XAxisParams(type="value", min=0, max=width, show=False),
        YAxisParams=pe.YAxisParams(
            type="value", min=0, max=height, inverse=True, show=False
        ),
    )


def climate():
    rows = observations("gistemp")
    years = list(range(1880, 2026))
    values = [
        [float(r["anomaly_c"]) for r in rows if int(r["year"]) == year]
        for year in years
    ]
    assert all(len(v) == 12 for v in values)
    annual = list(map(mean, values))
    peak = annual.index(max(annual))
    assert years[peak] == 2024
    width = 1040
    left, step = 72, 6.4
    x = lambda i: left + step * (i + 0.5)
    y = lambda v: 238 - v * 91
    series = []
    annotations = []
    for level in [1, 0.5, 0, -0.5]:
        series.append(curve([[left, y(level)], [1007, y(level)]], "#425478", 1, 0.55))
        annotations += label(61, y(level) - 10, f"{level:g}°", size=15, align="right")
    for year in [1880, 1900, 1920, 1940, 1960, 1980, 2000, 2025]:
        annotations += label(x(year - 1880), 304, year, align="center")
    colors = [
        "#61dfff",
        "#266ae2",
        "#314582",
        "#161f41",
        "#9e3168",
        "#ff5266",
        "#ffb643",
        "#fff3ab",
    ]
    color = lambda v: ramp(colors, (v + 1.125) / 2.625)
    # One thin annual column per year, with twelve separate month cells below.
    for j, v in enumerate(annual):
        series.append(curve([[x(j), y(0)], [x(j), y(v)]], color(v), 5, 0.9))
    trend = [[x(i), y(mean(annual[i - 9 : i + 1]))] for i in range(9, len(years))]
    series.append(curve(trend, "#ffffff", 2.6, 1, 5))
    for m in range(12):
        series.append(
            pe.SeriesParams(
                type="scatter",
                symbol="rect",
                symbolSize=[5.8, 9.2],
                data=[
                    dict(value=[x(j), 342 + m * 10], itemStyle=dict(color=color(v[m])))
                    for j, v in enumerate(values)
                ],
            )
        )
    annotations += label(60, 332, "Jan", align="right") + label(
        60, 442, "Dec", align="right"
    )
    annotations += label(74, 114, "━  10-year trailing mean", "#fff", 16)
    annotations += label(
        965, 111, f"2024    +{annual[peak]:.2f}°C", SUN, 19, "right"
    ) + dot(x(peak), y(annual[peak]), SUN)
    annotations += label(
        72,
        479,
        "NASA  /  GISTEMP v4     •     Monthly departures from the 1951–80 mean",
        size=15,
    )
    annotations += label(728, 478, "−1°C", SKY, 15)
    annotations += scale(771, 483, 60, lambda i: color(-1 + i / 24))
    annotations += label(960, 478, "+1.5°C", SUN)
    return (
        width,
        520,
        "01   /   CLIMATE     •     1880 – 2025",
        "2024 was the warmest year in 146 years",
        "Annual means above · 1,752 monthly observations below",
        SUN,
        panel(series, width, 520),
        annotations,
    )


def ocean():
    rows = observations("storms")
    assert len({r["storm"] for r in rows}) == 13
    world = json.loads(
        (
            HERE.parent
            / "inst/examples/plotengine/domains/ne_110m_admin_0_countries.geojson"
        ).read_text("utf8")
    )

    def loc(lon, lat):
        return [(float(lon) + 104) * 7.6 + 14, 539 - float(lat) * 6.35]

    series = []
    for lon in range(-100, -5, 10):
        series.append(curve([loc(lon, 7), loc(lon, 64)], "#223965", 1, 0.34))
    for lat in range(10, 65, 10):
        series.append(curve([loc(-101, lat), loc(-5, lat)], "#223965", 1, 0.34))
    for feature in world["features"]:
        geom = feature["geometry"]
        for poly in (
            geom["coordinates"]
            if geom["type"] == "MultiPolygon"
            else [geom["coordinates"]]
        ):
            part = []
            for lon, lat in poly[0] + [(0, 0)]:
                if -106 < lon < -3 and 7 < lat < 64:
                    part.append(loc(lon, lat))
                else:
                    if len(part) > 1:
                        series.append(curve(part, "#466391", 1, 0.68))
                    part = []
    colors = ["#3671dc", "#23d4eb", "#ffbc38", "#ff577b", "#ff89ef"]

    def bucket(v):
        return sum(float(v) >= cut for cut in [34, 64, 96, 137])

    for k, c in enumerate(colors):
        segments = [
            dict(
                coords=[
                    loc(r["from_longitude"], r["from_latitude"]),
                    loc(r["to_longitude"], r["to_latitude"]),
                ]
            )
            for r in rows
            if bucket(r["wind_kt"]) == k
        ]
        series.append(
            pe.SeriesParams(
                type="lines",
                coordinateSystem="cartesian2d",
                data=segments,
                LineStyleParams=pe.LineStyleParams(
                    color=c,
                    width=2 + k * 0.75,
                    opacity=0.96,
                    shadowBlur=3 + k,
                    shadowColor=c,
                ),
            )
        )
    note = label(818, 135, "WIND   /   KNOTS", "#c9dbef", 15)
    for i, (c, band) in enumerate(
        zip(colors, ["Below 34", "34 – 63", "64 – 95", "96 – 136", "137 or more"])
    ):
        note += label(816, 171 + 32 * i, "━━", c, 17) + label(
            867, 171 + 32 * i, band, "#eef7ff", 17
        )
    for storm, ox, oy in [
        ("MELISSA", -158, 42),
        ("ERIN", 4, 60),
        ("HUMBERTO", 46, -43),
    ]:
        r = max(
            (r for r in rows if r["storm"] == storm), key=lambda r: int(r["wind_kt"])
        )
        x, y = loc(r["to_longitude"], r["to_latitude"])
        note += dot(x, y, "#fff", 8) + label(
            x + ox, y + oy, f"{storm.title()}   {r['wind_kt']} kt", "#fff", 17
        )
        series.append(
            curve(
                [[x, y], [x + ox + 6, y + oy + (21 if oy < 0 else -2)]],
                "#ebfaff",
                1,
                0.85,
            )
        )
    note += label(535, 314, "N O R T H    A T L A N T I C", "#698bb8", 13)
    note += label(
        32,
        513,
        "NOAA  /  IBTrACS    •    718 track segments    •    Natural Earth coastlines",
        size=15,
    )
    return (
        1040,
        550,
        "02   /   WEATHER     •     NORTH ATLANTIC, 2025",
        "Three storms reached at least 140 knots",
        "Wind speed along 13 named storm tracks",
        ICE,
        panel(series, 1040, 550),
        note,
    )


def worlds():
    rows = observations("exoplanets")
    short = sum(float(r["period_days"]) < 10 for r in rows)
    assert short == 2925
    series = []
    x = lambda d: 59 + math.log10(d * 10) * 52
    y = lambda r: 340 - math.log10(r * 10) * 83
    note = []
    for d, t in [
        (0.1, "0.1"),
        (10, "10"),
        (1000, "1k"),
        (100000, "100k"),
        (10000000, "10m"),
    ]:
        note += label(x(d), 345, t, align="center")
    for r in [0.1, 1, 10]:
        series.append(curve([[50, y(r)], [477, y(r)]], "#354969", 1))
        note += label(42, y(r) - 9, f"{r}", align="right")
    series.append(curve([[x(10), 126], [x(10), 340]], "#f5fcff", 1.4, 0.72))
    note += label(53, 105, "Radius in Earth radii", size=14)
    for method, c in [(None, VIOLET), ("Transit", SKY), ("Radial Velocity", SUN)]:
        points = [
            [x(float(r["period_days"])), y(float(r["radius_earth"]))]
            for r in rows
            if (r["method"] if r["method"] in ["Transit", "Radial Velocity"] else None)
            == method
        ]
        series.append(
            pe.SeriesParams(
                type="scatter",
                data=points,
                symbolSize=4,
                ItemStyleParams=pe.ItemStyleParams(color=c, opacity=0.62),
            )
        )
    note += label(
        481, 370, "Orbital period in days  ·  log scales", size=14, align="right"
    )
    note += (
        label(28, 402, "● Transit", SKY, 16)
        + label(146, 402, "● Radial velocity", SUN, 16)
        + label(323, 402, "● Other", VIOLET, 16)
    )
    return (
        510,
        445,
        "03   /   NASA EXOPLANET ARCHIVE",
        "A year shorter than ten days",
        f"{short:,} of {len(rows):,} recorded planets orbit this quickly",
        SKY,
        panel(series, 510, 445),
        note,
    )


def spread():
    rows = observations("yields")
    yields = {
        (r["month"], r["series"]): float(r["yield_percent"])
        for r in rows
        if r["yield_percent"]
    }
    months = sorted({m for m, k in yields if m >= "2000-01" and m < "2026"})
    gap = [round(100 * (yields[m, "DGS10"] - yields[m, "DGS2"])) for m in months]
    low = gap.index(min(gap))
    assert months[low] == "2023-06-01"
    x = lambda i: 52 + i * 1.38
    y = lambda v: 274 - 0.48 * v
    note = []
    series = []
    for v in [-100, 0, 100, 200, 300]:
        series.append(curve([[51, y(v)], [482, y(v)]], "#586e91", 1, 0.5))
        note += label(45, y(v) - 9, v, align="right")
    for j, v in enumerate(gap):
        series.append(curve([[x(j), y(0)], [x(j), y(v)]], ICE if v >= 0 else HOT, 1.45))
    for yr in [2000, 2005, 2010, 2015, 2020, 2025]:
        note += label(x((yr - 2000) * 12), 351, yr, align="center")
    note += label(472, 146, "10-year minus 2-year", ICE, 16, "right")
    note += label(411, 304, "−106 bp", HOT, 17, "right") + dot(x(low), y(gap[low]), HOT)
    note += label(24, 402, "FRED   /   Month-end spread in basis points", size=15)
    return (
        510,
        445,
        "04   /   US TREASURIES     •     2000 – 2025",
        "When short yields were higher",
        "June 2023   /   2Y  4.87%   /   10Y  3.81%",
        HOT,
        panel(series, 510, 445),
        note,
    )


def history():
    rows = observations("yields")
    keys = [
        "DGS1MO",
        "DGS3MO",
        "DGS6MO",
        "DGS1",
        "DGS2",
        "DGS3",
        "DGS5",
        "DGS7",
        "DGS10",
        "DGS20",
        "DGS30",
    ]
    values = {
        (r["month"], r["series"]): float(r["yield_percent"])
        for r in rows
        if r["yield_percent"]
    }
    months = sorted({m for m, k in values if "2019" <= m < "2026"})
    assert len(months) == 84
    return months, keys, values


def terrain():
    months, keys, values = history()
    data = [
        [i, j, values[m, k]] for j, k in enumerate(keys) for i, m in enumerate(months)
    ]
    colors = [
        "#3131a1",
        "#416bfa",
        "#26c9f0",
        "#44f6ca",
        "#dcf665",
        "#ffaf40",
        "#ff547c",
    ]
    graphic = chart(
        [
            pe.SeriesParams(
                type="surface",
                data=data,
                shading="color",
                WireframeParams=pe.WireframeParams(
                    show=True,
                    LineStyleParams=pe.LineStyleParams(width=1, color="#071a3e"),
                ),
            )
        ],
        height=526,
        XAxis3DParams=pe.XAxis3DParams(type="value", show=False, min=0, max=83),
        YAxis3DParams=pe.YAxis3DParams(type="value", show=False, min=0, max=10),
        ZAxis3DParams=pe.ZAxis3DParams(type="value", show=False, min=0, max=6),
        Grid3DParams=pe.Grid3DParams(
            show=False,
            boxWidth=290,
            boxDepth=94,
            boxHeight=85,
            ViewControlParams=pe.ViewControlParams(alpha=28, beta=14, distance=225),
        ),
        VisualMapParams=pe.VisualMapParams(
            show=False,
            seriesIndex=0,
            dimension=2,
            min=0,
            max=6,
            InRangeParams=pe.InRangeParams(color=colors),
        ),
    )
    note = label(
        26, 474, "2019 → 2025   /   Front to back: 1 month → 30 years", size=16
    )
    note += label(665, 92, "JUN 2023   /   2Y  4.87%     10Y  3.81%", ICE, 16)
    for i in range(7):
        note += label(666 + 52 * i, 484, str(i) + "%", size=14, align="center")
    note += scale(666, 471, 105, lambda i: ramp(colors, i / 104))
    return (
        1040,
        526,
        "05   /   WEBGL     •     MONTH-END TREASURY YIELDS",
        "Short rates climbed above the long end",
        "84 months × 11 maturities   /   FRED",
        SUN,
        graphic,
        note,
    )


def sample(name):
    import csv

    with (HERE / "field-data" / (name + ".csv")).open(encoding="utf8") as f:
        return list(csv.DictReader(f))


def dots(points, c, size, opacity=1, glow=0):
    return pe.SeriesParams(
        type="scatter",
        data=points,
        symbolSize=size,
        ItemStyleParams=pe.ItemStyleParams(
            color=c, opacity=opacity, shadowBlur=glow, shadowColor=c
        ),
    )


def flight():
    rows = sample("flights")
    series = []
    note = []
    for j, a in enumerate(["NYC", "EWR", "JFK", "LGA"]):
        x = 38 + 251 * j
        note += label(
            x,
            137,
            ["All three airports", "Newark", "JFK", "LaGuardia"][j],
            ICE if not j else "#ffffff",
            18,
        )
        cells = []
        for h in range(6, 23):
            for m in range(1, 13):
                v = next(
                    (
                        r
                        for r in rows
                        if r["airport"] == a
                        and int(r["hour"]) == h
                        and int(r["month"]) == m
                    ),
                    None,
                )
                if not v:
                    continue
                rate = int(v["delayed"]) / int(v["departures"])
                cells.append(
                    dict(
                        value=[x + 6 + (h - 6) * 13, 170 + m * 19],
                        itemStyle=dict(
                            color=ramp(
                                [
                                    "#15397a",
                                    "#1a89c7",
                                    "#38e4d5",
                                    "#f8ed86",
                                    "#ff7c48",
                                    "#ed315e",
                                ],
                                rate / 0.6,
                            )
                        ),
                    )
                )
            if h in (6, 12, 18, 22):
                note += label(
                    x + 6 + (h - 6) * 13, 420, f"{h:02}", size=15, align="center"
                )
        series.append(pe.SeriesParams(type="scatter", symbol="rect", symbolSize=[12, 18], data=cells))
    for m, t in enumerate("JFMAMJJASOND", 1):
        note += label(12, 161 + m * 19, t, size=14)
    note += label(
        30,
        468,
        "BTS   /   2013 departures   •   Local scheduled hour   •   Blank = no departures",
        size=14,
    )
    for i in range(7):
        note += label(
            703 + i * 48,
            476,
            f"{10 * i}%" + ("+" if i == 6 else ""),
            size=14,
            align="center",
        )
    note += scale(
        703,
        462,
        97,
        lambda i: ramp(
            ["#15397a", "#1a89c7", "#38e4d5", "#f8ed86", "#ff7c48", "#ed315e"], i / 96
        ),
    )
    return (
        1040,
        512,
        "06   /   NEW YORK     •     DEPARTURES AT LEAST 15 MINUTES LATE",
        "At 7 pm, 36% left late. At 6 am, just 8%.",
        "Each cell compares flights in one month and hour. June evenings stand out at all three airports.",
        ICE,
        panel(series, 1040, 512),
        note,
    )


def entry():
    rows = sample("fire")
    series = []

    def project(lon, lat):
        return [
            520 + float(lon) * 2.6 * math.cos(math.radians(float(lat) * 0.64)),
            326 - float(lat) * 2.12,
        ]

    for lon in range(-180, 181, 30):
        series.append(
            curve([project(lon, l) for l in range(-80, 81)], "#395079", 1, 0.48)
        )
    for lat in range(-75, 76, 15):
        series.append(curve([project(l, lat) for l in (-180, 180)], "#395079", 1, 0.48))
    world = json.loads(
        (
            HERE.parent
            / "inst/examples/plotengine/domains/ne_110m_admin_0_countries.geojson"
        ).read_text("utf8")
    )
    coasts = []
    for f in world["features"]:
        g = f["geometry"]
        for p in (
            g["coordinates"] if g["type"] == "MultiPolygon" else [g["coordinates"]]
        ):
            coasts.extend(
                dict(coords=[project(*a), project(*b)])
                for a, b in zip(p[0], p[0][1:])
                if abs(a[0] - b[0]) < 180 and min(a[1], b[1]) > -80
            )
    series.append(
        pe.SeriesParams(
            type="lines",
            coordinateSystem="cartesian2d",
            data=coasts,
            LineStyleParams=pe.LineStyleParams(
                color="#5893bb", width=0.85, opacity=0.62
            ),
        )
    )
    note = []
    for i, (lo, hi, c, size, legend) in enumerate(
        [
            (0, 1, SKY, 4, "< 1 kt"),
            (1, 10, ICE, 7, "1 to <10"),
            (10, 100, SUN, 13, "10 to <100"),
            (100, 500, HOT, 23, "100+ kt"),
        ]
    ):
        points = [
            project(r["lon"], r["lat"]) for r in rows if lo <= float(r["kt"]) < hi
        ]
        series.append(dots(points, c, size, 0.85, size * 0.75))
        note += label(588 + i * 105, 529, "● " + legend, c, 15)
    note += label(
        29,
        529,
        "NASA / CNEOS   •   Estimated impact energy in kilotons of TNT",
        size=15,
    )
    high = max(rows, key=lambda r: float(r["kt"]))
    x, y = project(high["lon"], high["lat"])
    note += label(715, 126, "15 FEB 2013   /   441 kt", HOT, 18)
    series.append(curve([[x, y], [711, 143]], "#fe8599", 1.5))
    return (
        1040,
        570,
        "07   /   ATMOSPHERE     •     1990 – 2025",
        "One fireball released an estimated 441 kilotons",
        f"{len(rows)} reports with coordinates. The largest released nine times the estimated energy of the next largest.",
        HOT,
        panel(series, 1040, 570),
        note,
    )


def solar():
    rows = sample("sun")
    assert len(rows) == 348
    series = []
    note = []
    for j in range(3):
        x = 188 + j * 332
        p = lambda m, r: [
            x + r * math.sin(m * math.pi / 60),
            288 - r * math.cos(m * math.pi / 60),
        ]
        for v in [50, 100, 150, 200]:
            series.append(
                curve([p(i, 31 + v * 0.49) for i in range(121)], "#42557e", 1, 0.55)
            )
        subset = rows[j * 120 : (j + 1) * 120]
        for i, row in enumerate(subset):
            v = float(row["swpc"])
            c = ramp([VIOLET, "#f44995", "#ff673c", "#ffba39", "#fff7c7"], v / 225)
            series.append(curve([p(i, 31), p(i, 31 + 0.49 * v)], c, 3, 0.96, 3))
        high = max(subset, key=lambda r: float(r["swpc"]))
        note += label(x, 278, high["swpc"], SUN, 17, "center")
        note += label(
            x,
            439,
            subset[0]["month"][:4] + " – " + subset[-1]["month"][:4],
            "#fff",
            20,
            "center",
        )
        note += label(x, 466, "Peak   /   " + high["month"], SUN, 15, "center")
    note += label(
        29,
        515,
        "NOAA / SWPC   •   One spoke per month, clockwise from January. Rings mark 50, 100, 150 and 200.",
        size=16,
    )
    return (
        1040,
        555,
        "08   /   SUNSPOT NUMBER     •     1997 – 2025",
        "The middle decade had the weakest peak",
        "Monthly sunspot number on a shared scale. The final circle has nine years of data.",
        SUN,
        panel(series, 1040, 555),
        note,
    )


def carbon():
    rows = [
        r
        for r in observations("co2")
        if 1959 <= int(r["year"]) <= 2025 and r["monthly_average"]
    ]
    series = []
    note = []
    for year in range(1959, 2026):
        group = [r for r in rows if int(r["year"]) == year]
        if len(group) != 12:
            continue
        avg = mean(float(r["monthly_average"]) for r in group)
        coords = [
            [
                61 + (int(r["month"]) - 1) * 83,
                284 - (float(r["monthly_average"]) - avg) * 31,
            ]
            for r in group
        ]
        series.append(
            curve(
                coords,
                ramp([SKY, VIOLET, HOT, SUN], (year - 1959) / 66),
                3 if year in [1959, 2025] else 1.4,
                1 if year in [1959, 2025] else 0.46,
            )
        )
    for j, m in enumerate("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()):
        note += label(61 + j * 83, 443, m, align="center")
    for v in [-4, -2, 0, 2, 4]:
        note += label(35, 275 - v * 31, v, align="right")
        series.append(
            curve(
                [[51, 284 - v * 31], [988, 284 - v * 31]],
                "#879abe",
                1,
                0.65 if not v else 0.23,
            )
        )
    note += label(
        28,
        489,
        "NOAA   /   Mauna Loa   •   Monthly CO₂ minus each complete year’s mean in ppm",
    )
    note += label(800, 489, "● 1959", SKY) + label(903, 489, "● 2025", SUN)
    return (
        1040,
        531,
        "09   /   CARBON DIOXIDE     •     1959 – 2025",
        "A spring crest and an autumn trough",
        "Remove the annual level and a repeating seasonal pattern emerges.",
        SKY,
        panel(series, 1040, 531),
        note,
    )


def people():
    rows = observations("population")
    regions = sorted(
        [r for r in rows if r["parent"] == "WLD"], key=lambda r: -float(r["value"])
    )
    series = []
    note = []
    for i, r in enumerate(regions):
        y = 148 + 50 * i
        note += label(
            28,
            y - 9,
            r["label"] if r["id"] != "MEA" else "MENA, Afghanistan & Pakistan",
            size=15,
        )
        members = sorted(
            [m for m in rows if m["parent"] == r["id"]],
            key=lambda m: -float(m["value"]),
        )
        x = 271
        for j, m in enumerate(members):
            w = float(m["value"]) * 2.78e-7
            if w >= 1:
                series.append(
                    pe.SeriesParams(
                        type="scatter",
                        symbol="rect",
                        symbolSize=[max(0.5, w - 1), 29],
                        data=[[x + w / 2, y]],
                        ItemStyleParams=pe.ItemStyleParams(
                            color=[ICE, SKY, VIOLET, SUN, HOT][j % 5]
                        ),
                    )
                )
            if w > 100:
                note += label(x + w / 2, y - 9, m["label"], "#081430", 15, "center")
            x += w
        note += label(x + 9, y - 9, f"{float(r['value']) / 1e9:.2f}B", "#fff", 16)
    note += label(
        28,
        488,
        "World Bank   /   2023   •   Width shows population. Countries under one pixel count toward totals.",
    )
    return (
        1040,
        536,
        "10   /   POPULATION     •     217 ECONOMIES",
        "Two regions account for half the population",
        "East Asia & Pacific and South Asia together had 4.02 billion people out of 8.04 billion in this sample.",
        ICE,
        panel(series, 1040, 536),
        note,
    )


def income():
    rows = observations("wellbeing")
    x = lambda r: 70 + 408 * math.log10(float(r["gdp_per_capita"]) / 800)
    y = lambda r: 427 - 9 * (float(r["life_expectancy"]) - 52)
    note = []
    series = []
    for v in [55, 65, 75, 85]:
        t = 427 - 9 * (v - 52)
        series.append(curve([[67, t], [992, t]], "#394969", 1))
        note += label(53, t - 8, v, align="right")
    for v in [1000, 3000, 10000, 30000, 100000]:
        note += label(70 + 408 * math.log10(v / 800), 448, f"{v:,}", align="center")
    for r in sorted(rows, key=lambda r: -float(r["population"])):
        series.append(
            dots(
                [[x(r), y(r)]],
                ICE if r["iso3"] in ["USA", "JPN"] else SKY,
                4 + 0.00135 * math.sqrt(float(r["population"])),
                0.67,
                4,
            )
        )
    for key, side in [("JPN", -1), ("USA", 1)]:
        r = next(r for r in rows if r["iso3"] == key)
        a, b = x(r), y(r)
        note += dot(a, b, ICE)
        note += label(
            a + side * 23,
            b + (-25 if side < 0 else 36),
            f"{key}   {float(r['life_expectancy']):.1f}",
            ICE,
            16,
            "right" if side < 0 else "left",
        )
        series.append(
            curve([[a, b], [a + side * 21, b + (-14 if side < 0 else 40)]], ICE, 1)
        )
    note += label(
        28,
        493,
        "World Bank   /   GDP per capita in international dollars at PPP, log scale   •   Larger circles indicate more people",
    )
    return (
        1040,
        536,
        "11   /   INCOME & HEALTH     •     197 ECONOMIES, 2023",
        "Life expectancy in Japan exceeded the US by 5.7 years",
        "Life expectancy at birth was higher in Japan despite lower GDP per person than in the United States.",
        ICE,
        panel(series, 1040, 536),
        note,
    )


def longevity():
    rows = observations("life_expectancy")
    series = []
    note = []
    x = lambda v: 280 + (v - 54) * 22.5
    for v in [55, 60, 65, 70, 75, 80, 85]:
        note += label(x(v), 468, v, align="center")
        series.append(curve([[x(v), 122], [x(v), 454]], "#2c3f65", 1))
    for i, (avg, name, values) in enumerate(
        sorted(
            (mean(v), k, v)
            for k in set(r["region"] for r in rows)
            for v in [[float(r["life_expectancy"]) for r in rows if r["region"] == k]]
        )
    ):
        y = 145 + i * 48
        c = ramp([HOT, SUN, ICE, SKY], i / 6)
        note += label(
            25,
            y - 8,
            ("MENA, Afghanistan & Pakistan" if name.startswith("Middle East") else name)
            + f" ({len(values)})",
            size=14,
        )
        series.append(curve([[x(min(values)), y], [x(max(values)), y]], c, 1.5))
        series.append(
            dots(
                [[x(v), y + (j % 3 - 1) * 6] for j, v in enumerate(sorted(values))],
                c,
                8,
                0.87,
                4,
            )
        )
    note += label(
        25,
        511,
        "World Bank   /   Years at birth   •   Each point is a country. Only economies matched to map boundaries appear.",
    )
    return (
        1040,
        549,
        "12   /   LIFE EXPECTANCY     •     169 COUNTRIES, 2023",
        "Nearly 30 years separate the extremes",
        "Compare the range inside each region. Numbers in parentheses count the countries shown.",
        VIOLET,
        panel(series, 1040, 549),
        note,
    )


def corridors(origin="NYC", minimum=500):
    rows = [
        r
        for r in sample("routes")
        if r["origin"] == origin and min(int(r["am"]), int(r["pm"])) >= minimum
    ]

    def delta(r):
        return 100 * (
            int(r["late_pm"]) / int(r["pm"]) - int(r["late_am"]) / int(r["am"])
        )

    rows.sort(key=delta, reverse=True)
    if origin == "NYC" and minimum == 500:
        assert len(rows) == 37 and delta(rows[-1]) > 0 and rows[0]["dest"] == "MDW"

    def loc(lon, lat):
        return [
            40 + (lon + 125) * 10.6,
            532 - (lat - 24) * 14 + 0.04 * (lon + 95) ** 2 * -1,
        ]

    series = []
    world = json.loads(
        (
            HERE.parent
            / "inst/examples/plotengine/domains/ne_110m_admin_0_countries.geojson"
        ).read_text("utf8")
    )
    for f in world["features"]:
        g = f["geometry"]
        for p in (
            g["coordinates"] if g["type"] == "MultiPolygon" else [g["coordinates"]]
        ):
            pts = []
            for lon, lat in p[0] + [(0, 0)]:
                if -126 < lon < -65 and 24 < lat < 50:
                    pts.append(loc(lon, lat))
                else:
                    if len(pts) > 1:
                        series.append(curve(pts, "#45658a", 1.2, 0.7))
                    pts = []
    a, b = loc(-74, 40.71)
    note = label(a + 13, b - 9, origin, "#fff", 15)
    for r in reversed(rows):
        x, y = loc(float(r["longitude"]), float(r["latitude"]))
        c = ramp([ICE, SKY, VIOLET, "#f173cf", HOT], (delta(r) - 17) / 23)
        path = [
            [
                a + (x - a) * t / 40,
                b + (y - b) * t / 40 - abs(x - a) * 0.45 * t / 40 * (1 - t / 40),
            ]
            for t in range(41)
        ]
        series.extend([curve(path, c, 1.7, 0.8, 4), dots([[x, y]], c, 8, 1, 9)])
        key = r["dest"]
        if key in ["SEA", "LAX", "SFO", "AUS", "MIA", "MDW", "DEN", "BOS"]:
            ox, oy = {
                "SEA": (-20, -44),
                "SFO": (-41, -7),
                "LAX": (-40, 3),
                "MDW": (-5, -89),
                "DEN": (-37, 10),
                "BOS": (12, -14),
            }.get(key, (8, 8))
            if key == "MDW":
                series.append(curve([[x, y], [x + 3, y - 69]], "#ff8ba3", 1.3))
            note += label(x + ox, y + oy, key, "#fff", 15)
    series.append(dots([[a, b]], "#fff", 11, 1, 14))
    note += label(700, 143, "EXTRA DELAY RISK   /   PERCENTAGE POINTS", ICE, 14)
    for i, r in enumerate(rows[:5] + rows[5:][-3:]):
        v = delta(r)
        c = ramp([ICE, SKY, VIOLET, "#f173cf", HOT], (v - 17) / 23)
        y = 189 + i * 30 + (23 if i >= 5 else 0)
        note += label(700, y - 10, r["dest"], size=16) + label(
            1012, y - 10, f"{v:+.1f}", c, 16, "right"
        )
        series.append(
            curve([[751, y], [751 + v * min(5, 190 / delta(rows[0])), y]], c, 9)
        )
    top = rows[0]
    name = "Chicago Midway" if top["dest"] == "MDW" else top["dest"]
    early, late = int(top["am"]), int(top["pm"])
    am, pm = int(top["late_am"]), int(top["late_pm"])
    note += label(
        700,
        466,
        f"{name}   /   {100 * am / early:.1f}% → {100 * pm / late:.1f}%",
        "#fff",
        18,
    )
    note += label(
        700, 494, f"{am:,} of {early:,} AM   •   {pm:,} of {late:,} PM", size=15
    )
    note += label(
        28,
        557,
        f"BTS   /   2013   •   ≥{minimum} departures per window   •   {origin}   •   Excludes missing departure delays",
        size=15,
    )
    count = sum(delta(r) > 0 for r in rows)
    scope = f"all {count}" if count == len(rows) else f"{count} of {len(rows)}"
    return (
        1040,
        608,
        "13   /   AVIATION     •     NEW YORK TO THE CONTIGUOUS US",
        f"Evenings ran late more often for {scope} destinations",
        "Share leaving ≥15 minutes late   /   17:00–20:59 and 06:00–09:59 local time",
        ICE,
        panel(series, 1040, 608),
        note,
    )


VIEWS = (
    corridors,
    flight,
    entry,
    solar,
    climate,
    ocean,
    worlds,
    spread,
    terrain,
    carbon,
    people,
    income,
    longevity,
)


def annotated(fn, *args):
    w, h, section, headline, caption, accent, plot, marks = fn(*args)
    title = label(26, 19, section.split(" / ", 1)[-1].strip(), accent, 14)
    title += label(25, 43, headline, "#f4f8ff", 34 if w > 600 else 27)
    title += label(26, 86 if w > 600 else 79, caption, size=17 if w > 600 else 16)
    return pe.Update(plot, width=w, GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(*(title + marks))))


def render():
    with tempfile.TemporaryDirectory() as tmp, sync_playwright() as pw:
        browser = pw.chromium.launch(args=["--enable-unsafe-swiftshader"])
        for fn in VIEWS:
            w, h = fn()[:2]
            folder = Path(tmp) / fn.__name__
            pe.Export(annotated(fn), folder)
            page = browser.new_page(
                viewport=dict(width=w + 80, height=h + 80), device_scale_factor=2
            )
            errors = []
            page.on("pageerror", lambda exc: errors.append(str(exc)))
            page.goto((folder / "index.html").as_uri())
            canvas = page.locator("[_echarts_instance_]").first
            canvas.wait_for()
            page.wait_for_timeout(1800 if fn == terrain else 550)
            if errors:
                raise RuntimeError(errors)
            canvas.screenshot(path=OUT / f"story-{fn.__name__}.png")
            page.close()
        browser.close()


if __name__ == "__main__":
    render()
