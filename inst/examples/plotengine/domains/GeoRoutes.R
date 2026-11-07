library(PlotEngine)
library(data.table)

data <- data.table(
    x=c(5,17),y=c(5,5),tx=c(17,11),ty=c(5,17)
)
print(data)

# Synthetic CC0 regions, not real jurisdictions.
map <- MapDefinition(
    name="Synthetic regions",
    geojson=jsonlite::fromJSON(
        paste0(
            '{"type":"FeatureCollection","features":[{"type":"Feature","p',
            'roperties":{"name":"West"},"geometry":{"type":"Polygon","coo',
            'rdinates":[[[0,0],[10,0],[10,10],[0,10],[0,0]]]}},{"type":"F',
            'eature","properties":{"name":"East"},"geometry":{"type":"Pol',
            'ygon","coordinates":[[[12,0],[22,0],[22,10],[12,10],[12,0]]]',
            '}},{"type":"Feature","properties":{"name":"North"},"geometry',
            '":{"type":"Polygon","coordinates":[[[6,12],[16,12],[16,22],[',
            '6,22],[6,12]]]}}]}'
        ),
        simplifyVector=FALSE
    )
)

chart <- GeoRoutes(
    data=data,
    from_longitude='x',
    from_latitude='y',
    to_longitude='tx',
    to_latitude='ty',
    map=map,
    TitleParams=TitleParams(text="GeoRoutes")
)
