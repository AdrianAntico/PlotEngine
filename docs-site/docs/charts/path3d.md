# Path3D

Draw supplied observations with `Path3D`. The examples show the required columns and how to customize the chart.

## Named paths in a supplied order

path identifies each trajectory; order sorts its supplied vertices. Both examples name the path and step columns explicitly, so table row order does not determine the drawing order. Path3D defaults to theme="nocturne" in both languages.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    path_course <- data.table(
      x = c(0, 1, 2, 3, 0, 1, 2),
      y = c(0, 1, 1, 0, 2, 2, 3),
      z = c(0, 2, 1, 0.5, 1, 2.5, 1.5),
      path = c("east", "east", "east", "east", "west", "west", "west"),
      step = c(3, 1, 2, 4, 2, 1, 3)
    )

    print(path_course)

    chart <- Path3D(
      data = path_course,
      x = "x",
      y = "y",
      z = "z",
      path = "path",
      order = "step",
      TitleParams = TitleParams(
        text = "Paths"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/path3d-advanced.R)

    ![Named paths in a supplied order](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/path3d-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    path_course = pl.DataFrame(
        {
            'x': [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0],
            'y': [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0],
            'z': [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5],
            'path': ['east', 'east', 'east', 'east', 'west', 'west', 'west'],
            'step': [3, 1, 2, 4, 2, 1, 3],
        },
    )

    print(path_course)

    chart = pe.Path3D(
        data=path_course,
        x='x',
        y='y',
        z='z',
        path='path',
        order='step',
        TitleParams=pe.TitleParams(
            text='Paths',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/path3d-advanced.py)

    ![Named paths in a supplied order](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/path3d-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    path_course <- data.table(
      x=c(0,1,2,3,0,1,2),
      y=c(0,1,1,0,2,2,3),
      z=c(0,2,1,0.5,1,2.5,1.5),
      path=c("east","east","east","east","west","west","west"),
      step=c(3,1,2,4,2,1,3)
    )
    print(path_course)
    chart <- Path3D(
      data = path_course,
      x = "x",
      y = "y",
      z = "z",
      path = "path",
      order = "step",
      theme = "ink"
    )

    print(formals(Path3D))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Paths", TextStyleParams = TextStyleParams(fontSize = 24)),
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/path3d.R)

    ![Path3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/path3d-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    path_course = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 0.0, 1.0, 2.0], "y": [0.0, 1.0, 1.0, 0.0, 2.0, 2.0, 3.0], "z": [0.0, 2.0, 1.0, 0.5, 1.0, 2.5, 1.5], "path": ["east", "east", "east", "east", "west", "west", "west"], "step": [3, 1, 2, 4, 2, 1, 3]})
    print(path_course)
    chart = pe.Path3D(
        data=path_course,
        x='x',
        y='y',
        z='z',
        path='path',
        order='step',
        theme='ink',
    )

    import inspect
    print(inspect.signature(pe.Path3D))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Paths', TextStyleParams=pe.TextStyleParams(fontSize=24)),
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/path3d.py)

    ![Path3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/path3d-customized-python.png)
