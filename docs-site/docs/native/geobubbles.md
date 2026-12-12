# GeoBubbles

Encode supplied geographic magnitudes with an explicit native diameter range.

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
    chart <- GeoBubbles(
      data = cities,
      longitude = "longitude",
      latitude = "latitude",
      value = "magnitude",
      name = "city",
      symbolSize = c(10, 36),
      height = 620,
      map = resource,
      TitleParams = TitleParams(
        text = "Supplied magnitudes as geographic symbols",
        subtext = "Diameter and color encode the same synthetic display index."
      )
    )
    cat(nrow(cities), "cities\n")
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/GeoBubbles.R)

    ![GeoBubbles](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/GeoBubbles-r.png)

=== "Python"

    ```python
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
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/GeoBubbles.py)

    ![GeoBubbles](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/GeoBubbles-python.png)
