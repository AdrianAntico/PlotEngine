"""Build the gallery snapshots from the files retrieved on 2026-11-08.

The chart programs read only the snapshots in data/. Measurements are copied,
not redrawn. Filters and the one documented aggregation (month-end Treasury
yields, parent population as the sum of included countries) are printed.
"""
from __future__ import annotations

import json
from pathlib import Path

import polars as pl

RAW = Path(r"C:\Users\Bizon\AppData\Local\Temp\pe-rw-raw")
OUT = Path(__file__).resolve().parent / "data"
NE = Path(__file__).resolve().parents[1] / "inst/examples/plotengine/domains/ne_110m_admin_0_countries.geojson"

# World Bank country name -> Natural Earth 110m properties.name.
# Only differences that are the same territory under another official label.
# Territories Natural Earth does not draw at 110m stay unmatched.
NAME_TO_NATURAL_EARTH = {
    "United States": "United States of America",
    "Russian Federation": "Russia",
    "Egypt, Arab Rep.": "Egypt",
    "Iran, Islamic Rep.": "Iran",
    "Venezuela, RB": "Venezuela",
    "Yemen, Rep.": "Yemen",
    "Korea, Rep.": "South Korea",
    "Korea, Dem. People's Rep.": "North Korea",
    "Congo, Dem. Rep.": "Dem. Rep. Congo",
    "Congo, Rep.": "Congo",
    "Bahamas, The": "Bahamas",
    "Gambia, The": "Gambia",
    "Slovak Republic": "Slovakia",
    "Kyrgyz Republic": "Kyrgyzstan",
    "Lao PDR": "Laos",
    "Syrian Arab Republic": "Syria",
    "Brunei Darussalam": "Brunei",
    "Cote d'Ivoire": "Côte d'Ivoire",
    "Côte d'Ivoire": "Côte d'Ivoire",
    "Viet Nam": "Vietnam",
    "Turkiye": "Turkey",
    "Türkiye": "Turkey",
    "Czech Republic": "Czechia",
    "Bosnia and Herzegovina": "Bosnia and Herz.",
    "Central African Republic": "Central African Rep.",
    "Dominican Republic": "Dominican Rep.",
    "Equatorial Guinea": "Eq. Guinea",
    "Solomon Islands": "Solomon Is.",
    "South Sudan": "S. Sudan",
    "Eswatini": "eSwatini",
    "United Republic of Tanzania": "Tanzania",
    "North Macedonia": "North Macedonia",
    "Taiwan, China": "Taiwan",
    "Somalia, Fed. Rep.": "Somalia",
    "Puerto Rico (US)": "Puerto Rico",
    "Hong Kong SAR, China": None,
    "Macao SAR, China": None,
    "West Bank and Gaza": None,
}


def natural_earth_name(published: str, known: set[str]) -> str | None:
    if published in known:
        return published
    mapped = NAME_TO_NATURAL_EARTH.get(published, "UNLISTED")
    if mapped == "UNLISTED":
        return None
    if mapped is None:
        return None
    if mapped not in known:
        raise SystemExit(f"Crosswalk target is not on the map: {published} -> {mapped}")
    return mapped


MATURITIES = [
    ("DGS1MO", "1 month"),
    ("DGS3MO", "3 month"),
    ("DGS6MO", "6 month"),
    ("DGS1", "1 year"),
    ("DGS2", "2 year"),
    ("DGS3", "3 year"),
    ("DGS5", "5 year"),
    ("DGS7", "7 year"),
    ("DGS10", "10 year"),
    ("DGS20", "20 year"),
    ("DGS30", "30 year"),
]


def write(frame: pl.DataFrame, name: str) -> None:
    path = OUT / name
    frame.write_csv(path)
    print(f"wrote {name} {frame.height} rows {path.stat().st_size} bytes")


def world_bank_records(path: Path) -> pl.DataFrame:
    payload = json.loads(path.read_text(encoding="utf-8"))
    rows = []
    for row in payload[1]:
        value = row.get("value")
        if value is None:
            continue
        rows.append(
            {
                "iso3": row.get("countryiso3code") or "",
                "country": row["country"]["value"],
                "year": int(row["date"]),
                "value": float(value),
            }
        )
    return pl.DataFrame(rows)


def countries() -> pl.DataFrame:
    payload = json.loads((RAW / "wb_meta.json").read_text(encoding="utf-8"))
    rows = []
    for row in payload[1]:
        region = row.get("region") or {}
        if region.get("id") in (None, "", "NA"):
            continue
        iso3 = row.get("id") or ""
        if len(iso3) != 3 or not iso3.isalpha():
            continue
        rows.append(
            {
                "iso3": iso3,
                "country": row["name"],
                "region_id": region["id"],
                "region": str(region.get("value") or "").strip(),
            }
        )
    return pl.DataFrame(rows).unique(subset=["iso3"], keep="first")


def prepare_quakes() -> None:
    frame = pl.read_csv(RAW / "usgs.csv", infer_schema_length=20000)
    keep = frame.filter(pl.col("type") == "earthquake").select(
        ["time", "latitude", "longitude", "depth", "mag", "magType", "place"]
    )
    print("quakes types", frame["type"].value_counts().to_dicts())
    print("quakes", keep.height, "mag", keep["mag"].min(), keep["mag"].max(), "depth", keep["depth"].min(), keep["depth"].max())
    write(keep, "earthquakes.csv")


def prepare_storms() -> None:
    text = (RAW / "ibtracs_last3.csv").read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()
    payload = "\n".join([lines[0], *lines[2:]])
    frame = pl.read_csv(payload.encode(), infer_schema_length=8000, null_values=["", " "])
    # 2026 was still inside the Atlantic season on the retrieval date.
    season = 2025
    tracks = frame.filter((pl.col("BASIN") == "NA") & (pl.col("SEASON") == season) & (pl.col("NAME") != "UNNAMED"))
    tracks = tracks.with_columns(pl.col("ISO_TIME").str.to_datetime("%Y-%m-%d %H:%M:%S")).sort(["SID", "ISO_TIME"])
    rows = []
    for part in tracks.partition_by("SID", maintain_order=True):
        name = part["NAME"][0]
        times = part["ISO_TIME"].to_list()
        latitudes = part["LAT"].to_list()
        longitudes = part["LON"].to_list()
        winds = part["USA_WIND"].to_list()
        for index in range(1, part.height):
            hours = (times[index] - times[index - 1]).total_seconds() / 3600
            if hours <= 0 or hours > 12:
                continue
            start = (longitudes[index - 1], latitudes[index - 1])
            end = (longitudes[index], latitudes[index])
            if any(value is None or abs(start[0]) > 180 or abs(end[0]) > 180 or abs(start[1]) > 90 or abs(end[1]) > 90 for value in (*start, *end)):
                continue
            wind = winds[index]
            stamp = times[index].strftime("%d %b %H:%M")
            rows.append(
                {
                    "storm": name,
                    "segment": f"{name} · {stamp} · {int(wind)} kt",
                    "from_longitude": start[0],
                    "from_latitude": start[1],
                    "to_longitude": end[0],
                    "to_latitude": end[1],
                    "wind_kt": int(wind),
                    "iso_time": times[index].strftime("%Y-%m-%d %H:%M:%S"),
                }
            )
    segments = pl.DataFrame(rows)
    print("storms", segments["storm"].n_unique(), "segments", segments.height, "wind", segments["wind_kt"].min(), segments["wind_kt"].max())
    write(segments, "storms.csv")


def prepare_yields() -> None:
    pieces = []
    for series, label in MATURITIES:
        frame = pl.read_csv(RAW / f"{series}.csv", null_values=["."])
        frame = frame.rename({series: "yield_percent"}).with_columns(
            pl.col("observation_date").str.to_date("%Y-%m-%d"),
            pl.lit(label).alias("maturity"),
            pl.lit(series).alias("series"),
        )
        frame = frame.filter(pl.col("yield_percent").is_not_null() & pl.col("yield_percent").is_finite())
        frame = frame.with_columns(pl.col("observation_date").dt.truncate("1mo").alias("month"))
        month_end = frame.sort("observation_date").group_by(["series", "maturity", "month"], maintain_order=True).tail(1)
        pieces.append(month_end.select(["month", "maturity", "series", "observation_date", "yield_percent"]))
    yields = pl.concat(pieces).filter(
        (pl.col("month") >= pl.date(1990, 1, 1)) & (pl.col("month") <= pl.date(2026, 10, 1))
    )
    order = {label: index for index, (_, label) in enumerate(MATURITIES)}
    yields = yields.with_columns(pl.col("maturity").replace_strict(order).alias("tenor_order")).sort(["tenor_order", "month"])
    gap = yields.filter(pl.col("series") == "DGS30").with_columns(pl.col("month").dt.year().alias("year"))
    print("yield rows", yields.height, "months", yields["month"].n_unique(), "DGS30 years", gap["year"].unique().sort().to_list()[:8], "...", gap["year"].unique().sort().to_list()[-4:])
    print("yield range", yields["yield_percent"].min(), yields["yield_percent"].max())
    write(yields.drop("tenor_order"), "yields.csv")


def prepare_gistemp() -> None:
    lines = (RAW / "gistemp.csv").read_text(encoding="utf-8").splitlines()
    header = next(line for line in lines if line.startswith("Year,"))
    months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    rows = []
    for line in lines:
        if not line[:4].isdigit():
            continue
        parts = [part.strip() for part in line.split(",")]
        year = int(parts[0])
        for index, month in enumerate(months, start=1):
            token = parts[index]
            value = None if token == "***" or token == "" else float(token)
            rows.append({"year": year, "month": month, "month_number": index, "anomaly_c": value})
    frame = pl.DataFrame(rows).sort(["year", "month_number"])
    print("gistemp", frame["year"].min(), frame["year"].max(), "null months", frame["anomaly_c"].null_count(), "range", frame["anomaly_c"].drop_nulls().min(), frame["anomaly_c"].drop_nulls().max())
    write(frame, "gistemp.csv")


def prepare_co2() -> None:
    rows = []
    for line in (RAW / "co2_mm_mlo.csv").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        if line.lower().startswith("year"):
            continue
        parts = [part.strip() for part in line.split(",")]
        if len(parts) < 5 or not parts[0].isdigit():
            continue
        average = float(parts[3])
        trend = float(parts[4])
        rows.append(
            {
                "year": int(parts[0]),
                "month": int(parts[1]),
                "decimal_date": float(parts[2]),
                "monthly_average": None if average < 0 else average,
                "deseasonalized": None if trend < 0 else trend,
            }
        )
    frame = pl.DataFrame(rows).sort("decimal_date")
    print("co2", frame.height, frame["decimal_date"].min(), frame["decimal_date"].max(), "null average", frame["monthly_average"].null_count())
    print("co2 ends", frame.tail(2).to_dicts())
    write(frame, "co2.csv")


def prepare_electricity() -> None:
    frame = pl.read_csv(RAW / "electricity.csv", infer_schema_length=10000)
    print("electricity entities", [name for name in frame["Entity"].unique().to_list() if "World" in name or "world" in name])
    world = frame.filter(pl.col("Entity") == "World")
    if not world.height:
        world = frame.filter(pl.col("Entity").str.starts_with("World"))
        print("world rows by startswith", world["Entity"].unique().to_list(), world.height)
    sources = ["Coal", "Oil", "Gas", "Nuclear", "Hydropower", "Bioenergy", "Other renewables", "Wind", "Solar"]
    print("world years", world["Year"].min(), world["Year"].max(), "nulls", {name: int(world[name].null_count()) for name in sources})
    if world.height:
        latest = world.sort("Year").tail(1)
        print("latest world", latest.select(["Year", *sources]).to_dicts())
    long = world.unpivot(index=["Entity", "Code", "Year"], on=sources, variable_name="source", value_name="generation_twh").drop_nulls(["generation_twh"])
    print("long", long.height, "complete", long.height == long["Year"].n_unique() * len(sources))
    write(long.select(["Year", "source", "generation_twh"]).sort(["Year", "source"]), "electricity.csv")


def prepare_exoplanets() -> None:
    frame = pl.read_csv(RAW / "exoplanets.csv", infer_schema_length=10000)
    keep = frame.filter((pl.col("pl_orbper") > 0) & (pl.col("pl_rade") > 0)).select(
        pl.col("pl_name").alias("planet"),
        pl.col("discoverymethod").alias("method"),
        pl.col("disc_year").alias("year"),
        pl.col("pl_orbper").alias("period_days"),
        pl.col("pl_rade").alias("radius_earth"),
        pl.col("sy_dist").alias("distance_parsec"),
    )
    print("exoplanets", keep.height, "year", keep["year"].min(), keep["year"].max(), "period", keep["period_days"].min(), keep["period_days"].max())
    write(keep, "exoplanets.csv")


def prepare_world_bank() -> None:
    meta = countries()
    life = world_bank_records(RAW / "wb_lex.csv").rename({"value": "life_expectancy"})
    pop = world_bank_records(RAW / "wb_pop.csv").rename({"value": "population"})
    gdp = world_bank_records(RAW / "wb_gdp.csv").rename({"value": "gdp_per_capita"})
    print("wb meta", meta.height, "life", life.height, "pop", pop.height, "gdp", gdp.height)
    life_c = life.join(meta, on="iso3", how="inner", suffix="_meta").drop("country_meta")
    pop_c = pop.join(meta, on="iso3", how="inner", suffix="_meta").drop("country_meta")
    gdp_c = gdp.join(meta, on="iso3", how="inner", suffix="_meta").drop("country_meta")
    known = {feature["properties"]["name"] for feature in json.loads(NE.read_text(encoding="utf-8"))["features"]}
    mapped = []
    unmatched = []
    for row in life_c.iter_rows(named=True):
        target = natural_earth_name(row["country"], known)
        if target is None:
            unmatched.append(row["country"])
            continue
        mapped.append({**row, "region_name": target})
    life_map = pl.DataFrame(mapped)
    clashes = life_map.filter(pl.col("region_name").is_duplicated())
    if clashes.height:
        print("NAME CLASH", clashes["region_name"].unique().to_list())
        life_map = life_map.filter(~pl.col("region_name").is_in(clashes["region_name"].unique().to_list()))
    print("life matched", life_map.height, "unmatched", unmatched)
    write(life_map.select(["iso3", "country", "region", "region_name", "life_expectancy"]), "life_expectancy.csv")
    bubbles = (
        life_c.select(["iso3", "country", "region", "life_expectancy"])
        .join(gdp_c.select(["iso3", "gdp_per_capita"]), on="iso3", how="inner")
        .join(pop_c.select(["iso3", "population"]), on="iso3", how="inner")
        .filter((pl.col("gdp_per_capita") > 0) & (pl.col("population") > 0) & (pl.col("life_expectancy") > 0))
        .sort(["region", "country"])
    )
    print("bubbles", bubbles.height, "regions", bubbles["region"].unique().sort().to_list())
    write(bubbles, "wellbeing.csv")
    regions = pop_c["region"].unique(maintain_order=True).to_list()
    region_nodes = []
    country_nodes = []
    for region in regions:
        part = pop_c.filter(pl.col("region") == region)
        kids = [
            {"id": row["iso3"], "parent": row["region_id"], "value": row["population"], "label": row["country"]}
            for row in part.iter_rows(named=True)
        ]
        region_nodes.append(
            {
                "id": part["region_id"][0],
                "parent": "WLD",
                "value": float(sum(kid["value"] for kid in kids)),
                "label": region,
            }
        )
        country_nodes.extend(kids)
    nodes = [{"id": "WLD", "parent": None, "value": float(sum(node["value"] for node in region_nodes)), "label": "World"}, *region_nodes, *country_nodes]
    tree = pl.DataFrame(nodes)
    print("population nodes", tree.height, "world", tree["value"][0])
    write(tree, "population.csv")


def prepare_central_park() -> None:
    frame = pl.read_csv(RAW / "central_park.csv")
    keep = frame.select(
        pl.col("DATE").alias("date"),
        pl.col("TMAX").alias("tmax_c"),
        pl.col("TMIN").alias("tmin_c"),
        pl.col("NAME").alias("station"),
    )
    print("central park", keep.height, "null tmax", keep["tmax_c"].null_count(), "range", keep["tmax_c"].min(), keep["tmax_c"].max())
    write(keep, "central_park.csv")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    prepare_quakes()
    prepare_storms()
    prepare_yields()
    prepare_gistemp()
    prepare_co2()
    prepare_electricity()
    prepare_exoplanets()
    prepare_world_bank()
    prepare_central_park()
