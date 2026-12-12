# SurfaceViews

Draw supplied observations with `SurfaceViews`. The examples show the required columns and how to customize the chart.

## Surface and two sections

The board is the supplied grid plus the cuts at the first x and the first y. Absent cells stay gaps.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    surf <- data.table(
      x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
      y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
      z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
    )

    print(surf)

    chart <- SurfaceViews(
      data = surf,
      x = "x",
      y = "y",
      z = "z"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/surface-views.R)

    ![Surface and two sections](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/surface-views-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    surf = pl.DataFrame(
        {
            'x': [
                0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0,
                0.0, 1.0, 2.0, 3.0,
            ],
            'y': [
                0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0,
                3.0, 3.0, 3.0, 3.0,
            ],
            'z': [
                0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0,
                0.0, 2.0, 2.0, 0.0,
            ],
        },
    )

    print(surf)

    chart = pe.SurfaceViews(
        data=surf,
        x='x',
        y='y',
        z='z',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/surface-views.py)

    ![Surface and two sections](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/surface-views-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    surf <- data.table(
      x=c(0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3),
      y=c(0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3),
      z=c(0,2,2,0,2,4,4,2,2,4,4,2,0,2,2,0)
    )
    print(surf)
    chart <- SurfaceViews(
      data = surf,
      x = "x",
      y = "y",
      z = "z",
      theme = "editorial"
    )

    print(formals(SurfaceViews))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/surfaceviews.R)

    ![SurfaceViews](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/surfaceviews-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    surf = pl.DataFrame({
        "x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0, 3.0],
        "y": [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 2.0, 2.0, 2.0, 2.0, 3.0, 3.0, 3.0, 3.0],
        "z": [0.0, 2.0, 2.0, 0.0, 2.0, 4.0, 4.0, 2.0, 2.0, 4.0, 4.0, 2.0, 0.0, 2.0, 2.0, 0.0],
    })
    print(surf)
    chart = pe.SurfaceViews(
        data=surf,
        x='x',
        y='y',
        z='z',
        theme='editorial',
    )

    import inspect
    print(inspect.signature(pe.SurfaceViews))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/surfaceviews.py)

    ![SurfaceViews](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/surfaceviews-customized-python.png)
