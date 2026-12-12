# Points3D

Draw supplied observations with `Points3D`. The examples show the required columns and how to customize the chart.

## Points in three dimensions

Points3D uses theme="nocturne" by default in both R and Python. The example plots the supplied x, y, and z columns without changing their values.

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

    chart <- Points3D(
      data = surf,
      x = "x",
      y = "y",
      z = "z",
      TitleParams = TitleParams(
        text = "Points"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points3d-common.R)

    ![Points in three dimensions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points3d-common-r.png)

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

    chart = pe.Points3D(
        data=surf,
        x='x',
        y='y',
        z='z',
        TitleParams=pe.TitleParams(
            text='Points',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points3d-common.py)

    ![Points in three dimensions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points3d-common-python.png)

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
    chart <- Points3D(
      data = surf,
      x = "x",
      y = "y",
      z = "z",
      theme = "editorial"
    )

    print(formals(Points3D))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Points", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE),
      Grid3DParams = Grid3DParams(
        ViewControlParams = ViewControlParams(
          alpha = 32,
          beta = 35,
          distance = 260,
          autoRotate = FALSE
        )
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/points3d.R)

    ![Points3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/points3d-customized-r.png)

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
    chart = pe.Points3D(
        data=surf,
        x='x',
        y='y',
        z='z',
        theme='editorial',
    )

    import inspect
    print(inspect.signature(pe.Points3D))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Points', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
        Grid3DParams=pe.Grid3DParams(
            ViewControlParams=pe.ViewControlParams(
                alpha=32,
                beta=35,
                distance=260,
                autoRotate=False,
            ),
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/points3d.py)

    ![Points3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/points3d-customized-python.png)
