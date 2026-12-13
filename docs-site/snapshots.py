"""Rebuild the three additional field notes from public observations. Run explicitly."""

import csv
import json
import sys
from pathlib import Path
from urllib.request import urlretrieve
from collections import defaultdict

cache = Path(sys.argv[1])
cache.mkdir(exist_ok=True, parents=True)
dest = Path(__file__).resolve().parent / "field-data"
dest.mkdir(exist_ok=True)


def source(name, url):
    p = cache / name
    if not p.exists():
        urlretrieve(url, p)
    return p


def save(name, header, rows):
    with (dest / (name + ".csv")).open("w", newline="", encoding="utf8") as f:
        output = csv.writer(f, lineterminator="\n")
        output.writerow(header.split())
        output.writerows(rows)


fire = json.loads(
    source("fire.json", "https://ssd-api.jpl.nasa.gov/fireball.api").read_text()
)
fire_rows = [dict(zip(fire["fields"], r)) for r in fire["data"]]
save(
    "fire",
    "utc kt lat lon",
    [
        [
            r["date"],
            r["impact-e"],
            float(r["lat"]) * (-1 if r["lat-dir"] == "S" else 1),
            float(r["lon"]) * (-1 if r["lon-dir"] == "W" else 1),
        ]
        for r in fire_rows
        if r["lat"] and r["lon"] and "1990" <= r["date"] < "2026"
    ],
)
sun = json.loads(
    source(
        "sun.json",
        "https://services.swpc.noaa.gov/json/solar-cycle/observed-solar-cycle-indices.json",
    ).read_text()
)
save(
    "sun",
    "month swpc",
    [
        (r["time-tag"], r["observed_swpc_ssn"])
        for r in sun
        if "1997" <= r["time-tag"] < "2026" and r["observed_swpc_ssn"] >= 0
    ],
)
with source(
    "airports.csv",
    "https://raw.githubusercontent.com/byuidatascience/data4python4ds/master/data-raw/airports/airports.csv",
).open() as a:
    airports = {r["faa"]: r for r in csv.DictReader(a)}
routes = defaultdict(lambda: [0, 0, 0, 0])
data = defaultdict(lambda: [0, 0])
with source(
    "flights.csv",
    "https://raw.githubusercontent.com/byuidatascience/data4python4ds/master/data-raw/flights/flights.csv",
).open() as f:
    for row in csv.DictReader(f):
        if row["dep_delay"] in ("NA", ""):
            continue
        hour = int(row["hour"])
        if 6 <= hour <= 9 or 17 <= hour <= 20:
            k = 2 if hour >= 17 else 0
            for origin in [row["origin"], "NYC"]:
                route = routes[origin, row["dest"]]
                route[k] += 1
                route[k + 1] += float(row["dep_delay"]) >= 15
        for region in [row["origin"], "NYC"]:
            count = data[region, int(row["month"]), int(row["hour"])]
            count[0] += 1
            count[1] += float(row["dep_delay"]) >= 15
save(
    "flights",
    "airport month hour departures delayed",
    [[*k, *v] for k, v in sorted(data.items())],
)
for h in [6, 18, 19]:
    print(
        h,
        [
            sum(v[i] for (a, m, t), v in data.items() if t == h and a == "NYC")
            for i in (0, 1)
        ],
    )


save(
    "routes",
    "origin dest latitude longitude am late_am pm late_pm",
    [
        [o, d, airports[d]["lat"], airports[d]["lon"], *counts]
        for (o, d), counts in sorted(routes.items())
        if d in airports
        and 24 < float(airports[d]["lat"]) < 50
        and -125 < float(airports[d]["lon"]) < -66
    ],
)
