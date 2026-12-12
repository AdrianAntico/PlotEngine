# Surface3D

Draw supplied observations with `Surface3D`. The examples show the required columns and how to customize the chart.

## Surface

x is the minute, y is the station, and z is the supplied temperature. The ridge in the middle is in the table. A missing cell would stay a gap.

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

    chart <- Surface3D(
      data = surf,
      x = "x",
      y = "y",
      z = "z",
      TitleParams = TitleParams(text = "Brew temperature")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/surface-minimal.R)

    ![Surface](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/surface-minimal-r.png)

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

    chart = pe.Surface3D(
        data=surf,
        x='x',
        y='y',
        z='z',
        TitleParams=pe.TitleParams(text='Brew temperature'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/surface-minimal.py)

    ![Surface](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/surface-minimal-python.png)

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
    chart <- Surface3D(
      data = surf,
      x = "x",
      y = "y",
      z = "z",
      theme = "studio"
    )

    print(formals(Surface3D))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Brew temperature", TextStyleParams = TextStyleParams(fontSize = 24)),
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/surface3d.R)

    ![Surface3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/surface3d-customized-r.png)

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
    chart = pe.Surface3D(
        data=surf,
        x='x',
        y='y',
        z='z',
        theme='studio',
    )

    import inspect
    print(inspect.signature(pe.Surface3D))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Brew temperature', TextStyleParams=pe.TextStyleParams(fontSize=24)),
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/surface3d.py)

    ![Surface3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/surface3d-customized-python.png)
