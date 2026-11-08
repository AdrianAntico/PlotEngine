"""One supplied index controls both diameter and color. Not a measurement."""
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
chart = pe.GeoBubbles(
    cities,
    "longitude",
    "latitude",
    "magnitude",
    map=resource,
    name="city",
    symbolSize=(10, 36),
    height=620,
    TitleParams=pe.TitleParams(
        text="Supplied magnitudes as geographic symbols",
        subtext="Diameter and color encode the same synthetic display index.",
    ),
)
print(cities.height, "cities")
