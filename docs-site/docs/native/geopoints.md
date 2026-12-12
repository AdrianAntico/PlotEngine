# GeoPoints

Place supplied longitude/latitude locations over a local map.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    args <- commandArgs(trailingOnly = FALSE)
    file_arg <- args[grepl("^--file=", args)]
    here <- if (length(file_arg)) dirname(sub("^--file=", "", file_arg[[1]])) else getwd()
    local <- file.path(here, "ne_110m_admin_0_countries.geojson")
    bundled <- system.file(
      "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
      package = "PlotEngine"
    )
    path <- if (file.exists(local)) local else bundled
    if (!nzchar(path) || !file.exists(path)) stop("Natural Earth resource is not available")
    root <- dirname(path)
    world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
    resource <- MapDefinition("Natural Earth 110m countries", world)
    cities <- fread(file.path(root, "cities.csv"))
    chart <- GeoPoints(
      data = cities,
      longitude = "longitude",
      latitude = "latitude",
      name = "city",
      symbolSize = 9,
      height = 620,
      map = resource,
      TitleParams = TitleParams(
        text = "Cities on a local world map",
        subtext = "Natural Earth 110m. Supplied city centers."
      )
    )
    cat(nrow(cities), "cities\n")
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/GeoPoints.R)

    ![GeoPoints](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/GeoPoints-r.png)

=== "Python"

    ```python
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
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/GeoPoints.py)

    ![GeoPoints](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/GeoPoints-python.png)
