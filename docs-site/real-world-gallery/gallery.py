"""Real-world gallery. Public PlotEngine API only.

Display choices made here, and not in the snapshots:
- Earthquake diameter is linear in magnitude between 5 and 36 pixels. Depth is color.
- Storm colors distinguish named storms. They are not a wind scale.
- Yield months are labeled YYYY-MM. The business day stays in the snapshot.
- Treasury tenor order is the published maturity ladder, via a Polars Enum.
- The temperature color scale is symmetric about 0 at 1.48 C, the largest
  absolute monthly anomaly in this table. Measurements are unchanged.
- Carbon-dioxide series names are legend labels. The numbers are the NOAA columns.
- The 400 ppm mark is a round reference line, not an observation.
- Electricity series order is the stack, bottom to top. Annual points are connected.
  Nothing between those published years is a new measurement.
- Planet color is the discovery year. The opening window is 0.3 to 1000 days.
  The longest published period stays in the table.
- Bubble diameter is a linear pixel scale of the square root of population,
  from 6 to 64 pixels. The tooltip shows the population count.
- Life expectancy uses only countries whose names match the bundled map.
- Sunburst sibling order is population, largest first. Values are the snapshot.
"""

from pathlib import Path
import json

import polars as pl
import plotengine as pe

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
HTML = ROOT / "html"
MAP_PATH = ROOT.parent.parent / "inst" / "examples" / "plotengine" / "domains" / "ne_110m_admin_0_countries.geojson"

TENORS = [
    "1 month", "3 month", "6 month", "1 year", "2 year", "3 year",
    "5 year", "7 year", "10 year", "20 year", "30 year",
]
MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
SOURCES = ["Coal", "Oil", "Gas", "Nuclear", "Hydropower", "Bioenergy", "Other renewables", "Wind", "Solar"]
SOURCE_COLOR = {
    "Coal": "#6b7280",
    "Oil": "#ea580c",
    "Gas": "#eab308",
    "Nuclear": "#a78bfa",
    "Hydropower": "#38bdf8",
    "Bioenergy": "#84cc16",
    "Other renewables": "#2dd4bf",
    "Wind": "#22d3ee",
    "Solar": "#facc15",
}
REGION_COLOR = {
    "East Asia & Pacific": "#38bdf8",
    "South Asia": "#fbbf24",
    "Europe & Central Asia": "#a78bfa",
    "Sub-Saharan Africa": "#34d399",
    "Latin America & Caribbean": "#fb7185",
    "Middle East, North Africa, Afghanistan & Pakistan": "#fb923c",
    "North America": "#67e8f9",
}


def load(name):
    return pl.read_csv(DATA / name)


def world():
    return pe.MapDefinition("Natural Earth 1:110m countries", json.loads(MAP_PATH.read_text(encoding="utf-8")))


def paint(chart, colors, *, area=False, scatter=False):
    pieces = []
    for series in pe.PlotOption(chart)["series"]:
        name = series["name"].split(" / ")[0]
        color = colors[name]
        if area:
            style = pe.SeriesParams(
                target=series["id"],
                ItemStyleParams=pe.ItemStyleParams(color=color),
                LineStyleParams=pe.LineStyleParams(color=color, width=1.6),
                AreaStyleParams=pe.AreaStyleParams(color=color, opacity=0.92),
            )
        elif scatter:
            style = pe.SeriesParams(
                target=series["id"],
                ItemStyleParams=pe.ItemStyleParams(color=color, opacity=0.9),
            )
        else:
            style = pe.SeriesParams(
                target=series["id"],
                ItemStyleParams=pe.ItemStyleParams(color=color),
                LineStyleParams=pe.LineStyleParams(color=color, width=1.6),
            )
        pieces.append(style)
    return pe.Update(chart, SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(items=pieces)))


def earthquakes(atlas):
    raw = load("earthquakes.csv")
    labeled = raw.with_columns(
        pl.format("{} · M{} · {} km", "place", "mag", "depth").alias("event")
    )
    return pe.GeoBubbles(
        labeled,
        longitude="longitude",
        latitude="latitude",
        value="mag",
        color_value="depth",
        name="event",
        map=atlas,
        symbolSize=(5, 36),
        theme="nocturne",
        height=780,
        TitleParams=pe.TitleParams(
            text="Earthquakes of magnitude 5 and larger",
            subtext="USGS, 1 Nov 2025 through 31 Oct 2026. Diameter follows magnitude. Color follows depth, shallow to deep.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        SeriesParams=pe.SeriesParams(LabelParams=pe.LabelParams(show=False)),
        LegendParams=pe.LegendParams(show=False),
        TooltipParams=pe.TooltipParams(formatter="{b}"),
        VisualMapParams=pe.VisualMapParams(
            text=["Deep", "Shallow"],
            precision=0,
            InRangeParams=pe.InRangeParams(color=["#fb923c", "#fde047", "#38bdf8", "#1e3a8a"]),
        ),
    )


def storms(atlas):
    tracks = load("storms.csv")
    return pe.GeoRoutes(
        tracks,
        from_longitude="from_longitude",
        from_latitude="from_latitude",
        to_longitude="to_longitude",
        to_latitude="to_latitude",
        name="segment",
        group="storm",
        map=atlas,
        theme="nocturne",
        height=780,
        TitleParams=pe.TitleParams(
            text="North Atlantic named storms, 2025",
            subtext="IBTrACS. Six-hour segments joined when the gap is 12 hours or less. Color identifies the storm. Wind in the hover is USA wind, knots.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        GeoParams=pe.GeoParams(center=[-45, 28], zoom=3.2, layoutCenter=None, layoutSize=None, roam=True),
        SeriesParams=pe.SeriesParams(
            symbol=["none", "none"],
            LineStyleParams=pe.LineStyleParams(curveness=0, width=1.8, opacity=0.92),
        ),
        LegendParams=pe.LegendParams(show=True, type="scroll", orient="vertical", right=12, top=96, left="auto"),
        TooltipParams=pe.TooltipParams(formatter="{b}"),
    )


def yields():
    ladder = (
        load("yields.csv")
        .with_columns(
            pl.col("month").str.slice(0, 7).alias("month_label"),
            pl.col("maturity").cast(pl.Enum(TENORS)),
        )
        .sort("month_label")
    )
    low = float(ladder["yield_percent"].min())
    high = float(ladder["yield_percent"].max())
    return pe.Heatmap(
        ladder,
        x="month_label",
        y="maturity",
        value="yield_percent",
        theme="nocturne",
        height=720,
        TitleParams=pe.TitleParams(
            text="US Treasury yields, month by month",
            subtext="FRED constant maturity, percent. Each cell is the last published business day of that month, January 1990 through October 2026. Short maturities that begin later are left blank.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        XAxisParams=pe.XAxisParams(
            name="Month",
            AxisLabelParams=pe.AxisLabelParams(hideOverlap=True),
        ),
        YAxisParams=pe.YAxisParams(name="Maturity", inverse=True),
        GridParams=pe.GridParams(top=118, bottom=72, left=108, right=78, containLabel=True),
        SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(borderWidth=0)),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                xAxisIndex=0, start=0, end=100, filterMode="none"
            ),
            SliderZoomParams=pe.SliderZoomParams(
                xAxisIndex=0, start=0, end=100, filterMode="none", show=True, height=18, bottom=12
            ),
        ),
        LegendParams=pe.LegendParams(show=False),
        VisualMapParams=pe.VisualMapParams(
            min=low,
            max=high,
            precision=2,
            calculable=True,
            orient="vertical",
            left=None,
            bottom=None,
            right=16,
            top="middle",
            itemWidth=14,
            itemHeight=220,
            text=[f"{high:.2f}%", f"{low:.2f}%"],
            InRangeParams=pe.InRangeParams(color=["#0f2744", "#1d4e89", "#3ec6e0", "#f4e04d", "#f97316", "#dc2626"]),
        ),
    )


def temperature():
    record = (
        load("gistemp.csv")
        .with_columns(
            pl.col("year").cast(pl.Utf8),
            pl.col("month").cast(pl.Enum(MONTHS)),
        )
        .sort(["year", "month_number"])
    )
    return pe.Heatmap(
        record,
        x="month",
        y="year",
        value="anomaly_c",
        domain=(-1.48, 1.48),
        theme="nocturne",
        height=860,
        TitleParams=pe.TitleParams(
            text="Global temperature anomaly, month by month",
            subtext="NASA GISTEMP, land-ocean, degrees Celsius relative to 1951–1980. January 1880 through the published months of 2026. Blank cells are unpublished. The scale is symmetric about zero at 1.48 °C.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        XAxisParams=pe.XAxisParams(name="Month", AxisLabelParams=pe.AxisLabelParams(interval=0)),
        YAxisParams=pe.YAxisParams(name="Year", AxisLabelParams=pe.AxisLabelParams(hideOverlap=True)),
        GridParams=pe.GridParams(top=124, bottom=78, left=72, right=36, containLabel=True),
        SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(borderWidth=0)),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                yAxisIndex=0, start=0, end=100, filterMode="none"
            ),
            SliderZoomParams=pe.SliderZoomParams(
                yAxisIndex=0, start=0, end=100, filterMode="none", show=True, width=16, right=8
            ),
        ),
        LegendParams=pe.LegendParams(show=False),
        VisualMapParams=pe.VisualMapParams(
            min=-1.48,
            max=1.48,
            precision=2,
            calculable=True,
            orient="horizontal",
            left="center",
            bottom=18,
            itemWidth=14,
            itemHeight=200,
            text=["+1.48 °C", "−1.48 °C"],
            InRangeParams=pe.InRangeParams(color=["#1d4e89", "#67a9d8", "#f4f1ea", "#e07a5f", "#9b2226"]),
        ),
    )


def carbon():
    series = load("co2.csv").select(
        "decimal_date",
        pl.col("monthly_average").alias("Monthly average"),
        pl.col("deseasonalized").alias("Deseasonalized trend"),
    )
    chart = pe.Lines(
        series,
        x="decimal_date",
        y=["Monthly average", "Deseasonalized trend"],
        theme="observatory",
        height=680,
        color=["#38bdf8", "#fbbf24"],
        TitleParams=pe.TitleParams(
            text="Mauna Loa carbon dioxide",
            subtext="NOAA monthly average and the published deseasonalized trend, parts per million. March 1958 through September 2026. The vertical scale is fit to the measured range. The dashed line marks 400 ppm.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        XAxisParams=pe.XAxisParams(name="Decimal year", nameLocation="middle", nameGap=36, scale=True),
        YAxisParams=pe.YAxisParams(name="ppm", scale=True, nameLocation="middle", nameGap=48),
        EndLabelParams=pe.EndLabelParams(show=False),
        GridParams=pe.GridParams(top=124, bottom=86, left=72, right=128, containLabel=True),
        LegendParams=pe.LegendParams(show=True, top=58, left="center"),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                xAxisIndex=0, start=0, end=100, filterMode="none"
            ),
            SliderZoomParams=pe.SliderZoomParams(
                xAxisIndex=0, start=0, end=100, filterMode="none", show=True, height=18, bottom=12
            ),
        ),
    )
    chart = paint(chart, {"Monthly average": "#38bdf8", "Deseasonalized trend": "#fbbf24"})
    trend = next(s for s in pe.PlotOption(chart)["series"] if s["name"].startswith("Deseasonalized"))
    return pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target=trend["id"],
            MarkLineParams=pe.MarkLineParams(
                symbol="none",
                DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.DataParams(yAxis=400, name="400 ppm"))),
                LineStyleParams=pe.LineStyleParams(type="dashed", color="#94a3b8", width=1),
                LabelParams=pe.LabelParams(formatter="400 ppm"),
            ),
        ),
    )


def electricity():
    ordered = (
        load("electricity.csv")
        .with_columns(pl.col("source").cast(pl.Enum(SOURCES)))
        .sort(["source", "Year"])
        .with_columns(pl.col("Year").cast(pl.Utf8))
    )
    chart = pe.Areas(
        ordered,
        x="Year",
        y="generation_twh",
        group="source",
        stacked=True,
        smooth=False,
        theme="nocturne",
        height=720,
        TitleParams=pe.TitleParams(
            text="World electricity by source",
            subtext="Our World in Data and Ember, terawatt-hours, 1900–2025. Published zeros stay zero. Bands connect the annual totals. Coal sits at the bottom of the stack.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        XAxisParams=pe.XAxisParams(name="Year", nameLocation="middle", nameGap=32, AxisLabelParams=pe.AxisLabelParams(hideOverlap=True)),
        YAxisParams=pe.YAxisParams(name="Terawatt-hours", min=0, nameLocation="middle", nameGap=56),
        GridParams=pe.GridParams(top=132, bottom=86, left=78, right=28, containLabel=True),
        LegendParams=pe.LegendParams(show=True, type="scroll", top=62, left="center"),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                xAxisIndex=0, start=0, end=100, filterMode="none"
            ),
            SliderZoomParams=pe.SliderZoomParams(
                xAxisIndex=0, start=0, end=100, filterMode="none", show=True, height=18, bottom=12
            ),
        ),
    )
    return paint(chart, SOURCE_COLOR, area=True)


def planets():
    catalog = load("exoplanets.csv").select(
        "period_days", "radius_earth", "year", "planet", "method", "distance_parsec"
    )
    return pe.Points(
        catalog,
        x="period_days",
        y="radius_earth",
        theme="observatory",
        height=740,
        TitleParams=pe.TitleParams(
            text="Confirmed planets",
            subtext="NASA Exoplanet Archive. Period and radius use logarithmic scales. Color is the year the planet was reported. The window opens on 0.3 to 1,000 days; the slider still reaches the longest published period.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        XAxisParams=pe.XAxisParams(type="log", name="Orbital period (days)", nameLocation="middle", nameGap=36, min=0.1),
        YAxisParams=pe.YAxisParams(type="log", name="Radius (Earth radii)", nameLocation="middle", nameGap=48, scale=True),
        GridParams=pe.GridParams(top=124, bottom=86, left=72, right=88, containLabel=True),
        SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(opacity=0.55)),
        LegendParams=pe.LegendParams(show=False),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                xAxisIndex=0, startValue=0.3, endValue=1000, filterMode="none"
            ),
            SliderZoomParams=pe.SliderZoomParams(
                xAxisIndex=0, startValue=0.3, endValue=1000, filterMode="none", show=True, height=18, bottom=12
            ),
        ),
        TooltipParams=pe.TooltipParams(
            formatter="{@planet}<br/>{@method}<br/>Reported {@year}<br/>{@period_days} days<br/>{@radius_earth} Earth radii",
        ),
        VisualMapParams=pe.VisualMapParams(
            dimension=2,
            min=1992,
            max=2026,
            precision=0,
            calculable=True,
            orient="vertical",
            right=8,
            top="middle",
            text=["2026", "1992"],
            InRangeParams=pe.InRangeParams(color=["#64748b", "#38bdf8", "#fbbf24", "#f97316"]),
        ),
    )


def wellbeing():
    raw = load("wellbeing.csv")
    view = raw.with_columns(pl.col("population").sqrt().alias("diameter")).select(
        "gdp_per_capita", "life_expectancy", "diameter", "population", "country", "region"
    )
    low = float(view["diameter"].min())
    high = float(view["diameter"].max())
    # The size scale has to be present at construction. A numeric visualMap
    # dimension is what keeps population, country, and diameter in the dataset.
    regions = list(dict.fromkeys(view["region"].to_list()))
    maps = [
        pe.VisualMapParams(
            show=False,
            dimension=2,
            seriesIndex=index,
            min=low,
            max=high,
            InRangeParams=pe.InRangeParams(symbolSize=[6, 64], color=[REGION_COLOR[name], REGION_COLOR[name]]),
        )
        for index, name in enumerate(regions)
    ]
    chart = pe.Points(
        view,
        x="gdp_per_capita",
        y="life_expectancy",
        group="region",
        theme="editorial",
        height=740,
        TitleParams=pe.TitleParams(
            text="Income and length of life, 2023",
            subtext="World Bank. Income is GDP per capita, PPP, constant international dollars. Diameter is a display scale of the square root of population, from 6 to 64 pixels. The hover shows the population count.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        XAxisParams=pe.XAxisParams(type="log", name="GDP per capita", nameLocation="middle", nameGap=36),
        YAxisParams=pe.YAxisParams(scale=True, name="Life expectancy (years)", nameLocation="middle", nameGap=48),
        GridParams=pe.GridParams(top=128, bottom=78, left=72, right=250, containLabel=True),
        LegendParams=pe.LegendParams(show=True, type="scroll", orient="vertical", right=12, top=108, left="auto"),
        TooltipParams=pe.TooltipParams(
            formatter="{@country}<br/>{@region}<br/>{@life_expectancy} years<br/>{@gdp_per_capita} international dollars<br/>{@population} people",
        ),
        VisualMapParams=pe.VisualMapParams(ComponentsParams=pe.ComponentsParams(items=maps)),
    )
    # Legend swatches read the series color. The hidden size scale uses the same color.
    return paint(chart, REGION_COLOR, scatter=True)


def longevity(atlas):
    measured = load("life_expectancy.csv")
    low = float(measured["life_expectancy"].min())
    high = float(measured["life_expectancy"].max())
    return pe.Choropleth(
        measured,
        region="region_name",
        value="life_expectancy",
        map=atlas,
        theme="nocturne",
        height=760,
        TitleParams=pe.TitleParams(
            text="Life expectancy, 2023",
            subtext="World Bank, years. Countries without a published 2023 value, or without a matching name on this map, stay unshaded. The scale runs from the shortest to the longest life in the matched table.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        TooltipParams=pe.TooltipParams(formatter="{b}: {c} years"),
        LegendParams=pe.LegendParams(show=False),
        SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(areaColor="#1c2e3d", borderColor="#9ec3d6", borderWidth=0.6)),
        VisualMapParams=pe.VisualMapParams(
            min=low,
            max=high,
            precision=1,
            text=["Longer", "Shorter"],
            InRangeParams=pe.InRangeParams(color=["#1e3a5f", "#0f766e", "#34d399", "#fde68a"]),
        ),
    )


def population():
    nodes = load("population.csv")
    root = nodes.filter(pl.col("id") == "WLD")
    regions = nodes.filter(pl.col("parent") == "WLD").sort("value", descending=True)
    countries = pl.concat([
        nodes.filter(pl.col("parent") == region).sort("value", descending=True)
        for region in regions["id"].to_list()
    ])
    ordered = pl.concat([root, regions, countries])
    return pe.Sunburst(
        ordered,
        roots=["WLD"],
        label="label",
        theme="nocturne",
        height=820,
        TitleParams=pe.TitleParams(
            text="Where the world's people lived, 2023",
            subtext="World Bank population. The center is the sum of the countries in this chart, 8,039,550,134. Click a region to open it. Supplied additive values. Sibling order is the input order.",
            left=18, top=10, width="78%", itemGap=6,
            TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
            SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
        ),
        TooltipParams=pe.TooltipParams(formatter="{b}: {c}"),
        SeriesParams=pe.SeriesParams(
            radius=["0%", "78%"],
            center=["50%", "56%"],
            # Series minAngle inflates small slices. Zero keeps the published shares.
            # Level labels still hide a slice under 14 degrees. Hover names the rest.
            minAngle=0,
            LabelParams=pe.LabelParams(fontSize=12),
        ),
    )


CHARTS = [
    ("earthquakes", earthquakes),
    ("storms", storms),
    ("yields", yields),
    ("temperature", temperature),
    ("carbon", carbon),
    ("electricity", electricity),
    ("planets", planets),
    ("wellbeing", wellbeing),
    ("longevity", longevity),
    ("population", population),
]


def audit(slug, chart):
    option = pe.PlotOption(chart)
    series = option.get("series") or []
    zoom = option.get("dataZoom")
    visual = option.get("visualMap")
    geo = option.get("geo") or {}
    print(
        slug,
        "series", len(series),
        "zoom", None if not zoom else [(z.get("type"), z.get("xAxisIndex"), z.get("yAxisIndex"), z.get("start"), z.get("end"), z.get("startValue"), z.get("endValue")) for z in zoom],
        "auto", (option.get("grid") or {}).get("viCategoryAuto"),
        "geo", {k: geo.get(k) for k in ("center", "zoom", "layoutCenter", "layoutSize")} if geo else None,
        "visual", "dict" if isinstance(visual, dict) else (len(visual) if visual else None),
    )
    y = option.get("yAxis") if isinstance(option.get("yAxis"), dict) else None
    if y and isinstance(y.get("data"), list):
        labels = y["data"]
        print(" ", slug, "y", labels[:4], labels[-2:], "n", len(labels), "inverse", y.get("inverse"))
    if isinstance(visual, dict):
        print(" ", slug, "vm", {k: visual.get(k) for k in ("orient", "left", "right", "top", "bottom", "itemWidth", "itemHeight")})
    elif isinstance(visual, list):
        for entry in visual:
            print(" ", slug, "vm", entry.get("id"), entry.get("show"), entry.get("dimension"), (entry.get("inRange") or {}).get("color"), entry.get("text"))
    paints = []
    for series in series:
        paints.append((series.get("name"), (series.get("lineStyle") or {}).get("color"), (series.get("itemStyle") or {}).get("color")))
    if len(paints) <= 13:
        print(" ", slug, "paint", paints)


def main():
    HTML.mkdir(exist_ok=True)
    atlas = world()
    built = {}
    for slug, builder in CHARTS:
        try:
            chart = builder(atlas) if slug in ("earthquakes", "storms", "longevity") else builder()
            audit(slug, chart)
            pe.Export(chart, HTML / slug, overwrite=True)
            built[slug] = "ok"
        except Exception as error:
            built[slug] = type(error).__name__ + ": " + str(error).splitlines()[0]
            print("FAIL", slug, built[slug])
    print(json.dumps(built, indent=2))


if __name__ == "__main__":
    main()
