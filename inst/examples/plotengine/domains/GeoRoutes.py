"""Supplied city-to-city segments. These are not navigated paths."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
routes = pl.read_csv(here / "routes.csv")
chart = pe.GeoRoutes(
    routes,
    "from_longitude",
    "from_latitude",
    "to_longitude",
    "to_latitude",
    map=resource,
    name="segment",
    height=620,
    TitleParams=pe.TitleParams(
        text="Supplied city-to-city segments",
        subtext="Natural Earth 110m. Segments are not navigated paths.",
    ),
)
print(routes.height, "segments")
