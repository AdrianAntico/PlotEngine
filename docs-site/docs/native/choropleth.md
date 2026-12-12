# Choropleth

Color named local regions using caller-supplied values, without regional aggregation.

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
    index <- fread(file.path(root, "country-display-index.csv"))
    chart <- Choropleth(
      data = index,
      region = "region",
      value = "value",
      map = resource,
      height = 620,
      TitleParams = TitleParams(
        text = "Synthetic display index by country",
        subtext = "Natural Earth 110m. Not a measurement."
      )
    )
    cat(nrow(index), "regions\n")
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/Choropleth.R)

    ![Choropleth](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/Choropleth-r.png)

=== "Python"

    ```python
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
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/Choropleth.py)

    ![Choropleth](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/Choropleth-python.png)
