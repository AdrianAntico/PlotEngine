import plotengine as pe
import polars as pl

data = pl.DataFrame(
    {'region':['West','East','North'],'value':[1.0000000000000002,2.,3.]}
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

chart = pe.Choropleth(
    data=data,
    region='region',
    value='value',
    map=map,
    TitleParams=pe.TitleParams(text="Choropleth"),
)
