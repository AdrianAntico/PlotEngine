"""Cities on a local Natural Earth map. Coordinates are supplied."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
cities = pl.read_csv(here / "cities.csv")
chart = pe.GeoPoints(
    cities,
    "longitude",
    "latitude",
    map=resource,
    name="city",
    symbolSize=9,
    height=620,
    TitleParams=pe.TitleParams(
        text="Cities on a local world map",
        subtext="Natural Earth 110m. Supplied city centers.",
    ),
)
print(cities.height, "cities")
