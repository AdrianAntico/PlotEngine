# Vectors3D

Draw supplied observations with `Vectors3D`. The examples show the required columns and how to customize the chart.

## 3D vectors

Vectors3D draws each supplied origin and endpoint. Both languages default to theme="nocturne"; this example supplies x, y, z, xend, yend, and zend explicitly.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    vecs <- data.table(
      x = c(0, 0, 0),
      y = c(0, 0, 0),
      z = c(0, 0, 0),
      xend = c(2, 1, 1.2),
      yend = c(1, 2, 0.4),
      zend = c(0.4, 0.2, 1.5)
    )

    print(vecs)

    chart <- Vectors3D(
      data = vecs,
      x = "x",
      y = "y",
      z = "z",
      xend = "xend",
      yend = "yend",
      zend = "zend",
      TitleParams = TitleParams(
        text = "Vectors"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors3d.R)

    ![3D vectors](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors3d-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    vecs = pl.DataFrame(
        {
            'x': [0.0, 0.0, 0.0],
            'y': [0.0, 0.0, 0.0],
            'z': [0.0, 0.0, 0.0],
            'xend': [2.0, 1.0, 1.2],
            'yend': [1.0, 2.0, 0.4],
            'zend': [0.4, 0.2, 1.5],
        },
    )

    print(vecs)

    chart = pe.Vectors3D(
        data=vecs,
        x='x',
        y='y',
        z='z',
        xend='xend',
        yend='yend',
        zend='zend',
        TitleParams=pe.TitleParams(
            text='Vectors',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors3d.py)

    ![3D vectors](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors3d-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    vecs <- data.table(
      x=c(0,0,0),
      y=c(0,0,0),
      z=c(0,0,0),
      xend=c(2,1,1.2),
      yend=c(1,2,0.4),
      zend=c(0.4,0.2,1.5)
    )
    print(vecs)
    chart <- Vectors3D(
      data = vecs,
      x = "x",
      y = "y",
      z = "z",
      xend = "xend",
      yend = "yend",
      zend = "zend",
      theme = "editorial"
    )

    print(formals(Vectors3D))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Vectors", TextStyleParams = TextStyleParams(fontSize = 24)),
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/vectors3d.R)

    ![Vectors3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/vectors3d-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    vecs = pl.DataFrame({"x": [0.0, 0.0, 0.0], "y": [0.0, 0.0, 0.0], "z": [0.0, 0.0, 0.0], "xend": [2.0, 1.0, 1.2], "yend": [1.0, 2.0, 0.4], "zend": [0.4, 0.2, 1.5]})
    print(vecs)
    chart = pe.Vectors3D(
        data=vecs,
        x='x',
        y='y',
        z='z',
        xend='xend',
        yend='yend',
        zend='zend',
        theme='editorial',
    )

    import inspect
    print(inspect.signature(pe.Vectors3D))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Vectors', TextStyleParams=pe.TextStyleParams(fontSize=24)),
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/vectors3d.py)

    ![Vectors3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/vectors3d-customized-python.png)
