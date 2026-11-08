"""Synthetic display index on Natural Earth countries. Not a measurement."""
import json
from pathlib import Path
import plotengine as pe
import polars as pl

here = Path(__file__).resolve().parent
world = json.loads(
    (here / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8")
)
resource = pe.MapDefinition("Natural Earth 110m countries", world)
index = pl.read_csv(here / "country-display-index.csv")
chart = pe.Choropleth(
    index,
    "region",
    "value",
    map=resource,
    height=620,
    TitleParams=pe.TitleParams(
        text="Synthetic display index by country",
        subtext="Natural Earth 110m. Not a measurement.",
    ),
)
print(index.height, "regions")
