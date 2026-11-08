"""Local Natural Earth geography stays detached, stable, and numerically exact."""
import json
from pathlib import Path
import polars as pl
import plotengine as pe

ROOT = Path(__file__).resolve().parents[2] / "inst" / "examples" / "plotengine" / "domains"


def world():
    payload = json.loads((ROOT / "ne_110m_admin_0_countries.geojson").read_text(encoding="utf-8"))
    return pe.MapDefinition("Natural Earth 110m countries", payload), payload


def test_natural_earth_resource_is_stable_and_geographic():
    resource, payload = world()
    assert resource == pe.MapDefinition("Natural Earth 110m countries", payload)
    names = [f["properties"]["name"] for f in resource["geoJSON"]["features"]]
    assert len(names) == 177 and len(set(names)) == 177
    for required in ("United States of America", "France", "Antarctica", "Fiji"):
        assert required in names
    assert resource["id"].startswith("pe-map-")
    assert "http" not in json.dumps(resource["geoJSON"])

    def pole(coords, found):
        if isinstance(coords[0], (int, float)):
            if coords[1] == -90:
                found.append(coords)
        else:
            for child in coords:
                pole(child, found)
    found = []
    for feature in resource["geoJSON"]["features"]:
        if feature["properties"]["name"] == "Antarctica":
            pole(feature["geometry"]["coordinates"], found)
    assert found


def test_supplied_city_and_country_values_are_not_rewritten():
    resource, _payload = world()
    cities = pl.read_csv(ROOT / "cities.csv")
    points = pe.GeoPoints(cities, "longitude", "latitude", map=resource, name="city")
    london = points.option["series"][0]["data"][0]
    assert london["name"] == "London"
    assert london["value"] == [cities["longitude"][0], cities["latitude"][0]]
    assert points.option["geo"]["top"] == 75
    assert points.option["geo"]["roam"] is True
    assert points.option["geo"]["map"] == resource["id"]
    routes = pl.read_csv(ROOT / "routes.csv")
    segments = pe.GeoRoutes(
        routes, "from_longitude", "from_latitude", "to_longitude", "to_latitude",
        map=resource, name="segment",
    )
    first = segments.option["series"][0]["data"][0]
    assert first["name"] == routes["segment"][0]
    assert first["coords"][0] == [routes["from_longitude"][0], routes["from_latitude"][0]]
    assert first["coords"][1] == [routes["to_longitude"][0], routes["to_latitude"][0]]
    index = pl.read_csv(ROOT / "country-display-index.csv")
    regions = pe.Choropleth(index, "region", "value", map=resource)
    fiji = next(item for item in regions.option["series"][0]["data"] if item["name"] == "Fiji")
    assert fiji["value"] == index.filter(pl.col("region") == "Fiji")["value"][0]
    assert regions.option["series"][0]["label"]["show"] is False
    assert regions.option["series"][0]["label"]["backgroundColor"] == regions.option["backgroundColor"]
