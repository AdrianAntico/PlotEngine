"""Publish the live yield surface from the same observations as the README plate."""

from pathlib import Path
import json
import plotengine as pe
from fieldnotes import history, terrain, sample, observations, annotated, corridors
from atlas_live import bind


def build(folder, standalone=False):
    months, keys, values = history()
    records = [[m[:7], *[values[m, k] for k in keys]] for m in months]
    dest = folder / "live" / "treasury"
    pe.Export(terrain()[6], dest)
    f = dest / "index.html"
    fragment = Path(__file__).with_name("yield_slice.html").read_text(encoding="utf8")
    f.write_text(
        f.read_text(encoding="utf8").replace(
            "</body>",
            fragment.replace("MONTHLY_RECORDS", json.dumps(records)) + "</body>",
        ),
        encoding="utf8",
    )

    payload = datasets(standalone, dest)
    assemble(dest, standalone, payload)


def datasets(standalone=False, dest=None):
    views = [
        (
            "corridors",
            "Routes",
            "routes",
            "Routes are grouped by destination. Change the minimum or airport below to recalculate the ranking. The comparison is descriptive. Schedules, carriers and weather differ.",
        ),
        (
            "flight",
            "Hours",
            "flights",
            "Filter by airport to inspect scheduled local hours. Late means departing at least 15 minutes behind schedule. NYC is a subtotal. Source: Bureau of Transportation Statistics via nycflights13.",
        ),
        (
            "entry",
            "Fireballs",
            "fire",
            "Search 2013-02-15 for the largest estimate. Coordinates describe detected events. This NASA CNEOS catalog is incomplete.",
        ),
        (
            "solar",
            "Sunspots",
            "sun",
            "Search a year to see the monthly NOAA SWPC sunspot numbers. Each ring spans ten years except the last, which stops in December 2025.",
        ),
        (
            "ocean",
            "Hurricanes",
            "storms",
            "Search Melissa to follow the track by time, location and wind speed in knots. Times are UTC.",
        ),
        (
            "climate",
            "Temperature",
            "gistemp",
            "Hover over an annual bar or a monthly cell. NASA GISTEMP begins in 1880. Each month is measured against its 1951–1980 average. Only complete years through 2025 are shown.",
        ),
        (
            "carbon",
            "CO₂",
            "co2",
            "Search an individual year. The plot subtracts the mean of the twelve monthly readings for each complete year from 1959 through 2025.",
        ),
        (
            "worlds",
            "Exoplanets",
            "exoplanets",
            "Search for a planet or discovery method. Orbital period and radius use log scales. Detection methods influence which planets are found.",
        ),
        (
            "spread",
            "Rate spread",
            "yields",
            "Search 2023-06 to compare the last available yields across maturities. One basis point is 0.01 percentage point.",
        ),
        (
            "terrain",
            "Surface",
            "yields",
            "Drag to rotate. Use Rotate the yield surface above to select any of 84 months and read all eleven yields.",
        ),
        (
            "people",
            "Population",
            "population",
            "Search a region code to inspect its members. The world and region nodes are subtotals. The smallest widths can fall below one pixel.",
        ),
        (
            "income",
            "Income",
            "wellbeing",
            "Search Japan or USA to compare 2023 life expectancy in years and GDP per person at purchasing power parity. Source: World Bank, CC BY 4.0.",
        ),
        (
            "longevity",
            "Longevity",
            "life_expectancy",
            "Only 169 countries matched the map data. Search a region to inspect its range. Source: World Bank, CC BY 4.0.",
        ),
        (
            "power",
            "Power",
            "electricity",
            "Search 2025 to compare generation in TWh from nine sources. Source: Our World in Data and Ember, CC BY.",
        ),
        (
            "epicenters",
            "Earthquakes",
            "earthquakes",
            "Search a location. Circle size represents magnitude, color represents depth in km. Source: USGS.",
        ),
    ]
    from cards import CARDS

    recipes = {"card-" + family.lower(): fn for family, fn, _, _ in CARDS}
    views.extend(
        ("card-" + family.lower(), family, name, guide)
        for family, _, name, guide in CARDS
    )
    _, keys, _ = history()
    subsets = {
        "flight": lambda r: 6 <= int(r["hour"]) <= 22,
        "climate": lambda r: 1880 <= int(r["year"]) <= 2025,
        "carbon": lambda r: 1959 <= int(r["year"]) <= 2025 and r["monthly_average"],
        "terrain": lambda r: "2019" <= r["month"] < "2026" and r["series"] in keys and r["yield_percent"],
        "spread": lambda r: "2000" <= r["month"] < "2026" and r["series"] in ("DGS2","DGS10") and r["yield_percent"],
        "power": lambda r: r["Year"] == "2025",
        "card-lines": lambda r: (
            r["source"] in ("Solar", "Nuclear") and 2000 <= int(r["Year"]) <= 2025
        ),
        "card-bars": lambda r: r["airport"] == "NYC" and r["hour"] == "19",
        "card-surface3d": lambda r: r["airport"] == "NYC" and 6 <= int(r["hour"]) <= 21,
        "card-heatmap": lambda r: 2000 <= int(r["year"]) <= 2025,
        "card-sankey": lambda r: r["Year"] == "2025",
        "card-candles": lambda r: (
            r["series"] == "DGS10" and 2010 <= int(r["month"][:4]) <= 2025
        ),
        "card-network": lambda r: (
            r["origin"] in ("JFK", "EWR", "LGA")
            and r["dest"] in ("SEA", "SFO", "LAX", "MIA", "ORD", "BOS")
        ),
        "card-treemap": lambda r: r["parent"] == "WLD",
        "card-distribution": lambda r: int(r["date"][5:7]) in (1, 2, 3, 7, 8, 9),
    }
    payload = {}
    for k, title, name, guide in views:
        rows = (
            sample(name)
            if name in {"routes", "flights", "fire", "sun"}
            else observations(name)
        )
        if k in subsets:
            rows = list(filter(subsets[k], rows))
        payload[k] = dict(
            title=title,
            guide=guide,
            header=list(rows[0]),
            rows=[list(r.values()) for r in rows],
        )
        if k not in recipes and k != "corridors":
            bind(payload[k], k, rows)
        if k in recipes:
            payload[k]["option"] = recipes[k]().option
            if k == "card-surface3d":
                # The default XYZ callback is executable JS. Keep the payload
                # inert and label the coordinates with flight units in atlas.html.
                payload[k]["option"]["tooltip"].pop("formatter", None)
    from everyday import CASES
    from atlas_components import CACHE
    for key, (title, family, _, finding, columns) in CASES.items():
        payload[key] = dict(title=title, family=family, guide=finding,
                            header=list(columns), rows=list(zip(*columns.values())))
        if dest is not None:
            for mode, suffix in (("simple", ""), ("native", "-native")):
                payload[key][mode] = json.loads((CACHE / (key + suffix + ".option")).read_text("utf8"))
    return payload


def assemble(dest, standalone, payload):
    from atlas_components import install

    programs = install(dest.parent, payload)
    template = Path(__file__).with_name("atlas.html").read_text("utf8")
    template = template.replace("ATLAS_INSPECTOR", Path(__file__).with_name("atlas_inspect.js").read_text("utf8"))
    template = template.replace(
        "ATLAS_CODE", json.dumps(programs).replace("<", r"\u003c")
    )
    # file:// cannot fetch adjacent JSON using XMLHttpRequest. Keep inert text
    # blocks so a download needs neither a network nor an eagerly parsed tree.
    marks = []
    for f in sorted((dest.parent / "recipes").glob("*.json")):
        value = json.dumps(f.read_text("utf8"), ensure_ascii=False).replace(
            "<", r"\u003c"
        )
        marks.append(
            f'<script id="marks-{f.stem}" type="application/json">{value}</script>'
        )
    template = template.replace("<!-- CHART_INPUTS -->", "\n".join(marks))
    grids = {f.stem: f"recipes/{f.name}" for f in sorted((dest.parent / "recipes").glob("*.html"))}
    template = template.replace("ATLAS_GRIDS", json.dumps(grids))
    maps = {
        f"{airport}-{limit}": annotated(corridors, airport, limit).option
        for airport in ["NYC", "JFK", "LGA", "EWR"]
        for limit in [100, 250, 500, 1000]
    }
    template = template.replace(
        "ROUTE_OPTIONS", json.dumps(maps, separators=(",", ":"))
    )
    content = template.replace(
        "ATLAS_PAYLOAD", json.dumps(payload).replace("<", r"\u003c")
    )
    (dest.parent / "atlas.html").write_text(content, "utf8")


if __name__ == "__main__":
    import tempfile

    directory = Path(tempfile.mkdtemp(prefix="plotengine-"))
    build(directory, True)
    print(directory / "live" / "atlas.html")
