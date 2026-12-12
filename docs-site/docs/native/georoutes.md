# GeoRoutes

Draw directed supplied origin/destination segments; no route finding.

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
    routes <- fread(file.path(root, "routes.csv"))
    chart <- GeoRoutes(
      data = routes,
      from_longitude = "from_longitude",
      from_latitude = "from_latitude",
      to_longitude = "to_longitude",
      to_latitude = "to_latitude",
      name = "segment",
      height = 620,
      map = resource,
      TitleParams = TitleParams(
        text = "Supplied city-to-city segments",
        subtext = "Natural Earth 110m. Segments are not navigated paths."
      )
    )
    cat(nrow(routes), "segments\n")
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/GeoRoutes.R)

    ![GeoRoutes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/GeoRoutes-r.png)

=== "Python"

    ```python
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
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/GeoRoutes.py)

    ![GeoRoutes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/GeoRoutes-python.png)
