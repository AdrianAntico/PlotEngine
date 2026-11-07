import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'x':[5.,17.],'y':[5.,5.],'tx':[17.,11.],'ty':[5.,17.]}
)
print(data)

# Synthetic CC0 regions, not real jurisdictions. No geographic inference.
map = pe.MapDefinition(
    name="Synthetic regions",
    geojson={'type': 'FeatureCollection',
     'features': [{'type': 'Feature',
                   'properties': {'name': 'West'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[0, 0],
                                                 [10, 0],
                                                 [10, 10],
                                                 [0, 10],
                                                 [0, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'East'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[12, 0],
                                                 [22, 0],
                                                 [22, 10],
                                                 [12, 10],
                                                 [12, 0]]]}},
                  {'type': 'Feature',
                   'properties': {'name': 'North'},
                   'geometry': {'type': 'Polygon',
                                'coordinates': [[[6, 12],
                                                 [16, 12],
                                                 [16, 22],
                                                 [6, 22],
                                                 [6, 12]]]}}]},
)

chart = pe.GeoRoutes(
    data=data,
    from_longitude='x',
    from_latitude='y',
    to_longitude='tx',
    to_latitude='ty',
    map=map,
    TitleParams=pe.TitleParams(text="GeoRoutes"),
)
