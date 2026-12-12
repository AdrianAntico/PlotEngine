# Bar3D

Each bar is a supplied x, y, and signed height. Duplicate positions are refused. Nothing is binned.

## Supplied heights



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    bars3d <- data.table(
      x = c(0, 1, 2, 0, 1, 2),
      y = c(0, 0, 0, 1, 1, 1),
      z = c(2, 5, 3, 4, 1, 6),
      name = c("a", "b", "c", "d", "e", "f")
    )

    print(bars3d)

    chart <- Bar3D(
      data = bars3d,
      x = "x",
      y = "y",
      z = "z",
      TitleParams = TitleParams(text = "Heights")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bar3d-minimal.R)

    ![Supplied heights](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bar3d-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    bars3d = pl.DataFrame(
        {
            'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
            'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
            'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
            'name': ['a', 'b', 'c', 'd', 'e', 'f'],
        },
    )

    print(bars3d)

    chart = pe.Bar3D(
        data=bars3d,
        x='x',
        y='y',
        z='z',
        TitleParams=pe.TitleParams(text='Heights'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bar3d-minimal.py)

    ![Supplied heights](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bar3d-minimal-python.png)

## Named bars



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    bars3d <- data.table(
      x = c(0, 1, 2, 0, 1, 2),
      y = c(0, 0, 0, 1, 1, 1),
      z = c(2, 5, 3, 4, 1, 6),
      name = c("a", "b", "c", "d", "e", "f")
    )

    print(bars3d)

    chart <- Bar3D(
      data = bars3d,
      x = "x",
      y = "y",
      z = "z",
      id = "name",
      TitleParams = TitleParams(
        text = "Heights"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bar3d-common.R)

    ![Named bars](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bar3d-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    bars3d = pl.DataFrame(
        {
            'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
            'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
            'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
            'name': ['a', 'b', 'c', 'd', 'e', 'f'],
        },
    )

    print(bars3d)

    chart = pe.Bar3D(
        data=bars3d,
        x='x',
        y='y',
        z='z',
        id='name',
        TitleParams=pe.TitleParams(
            text='Heights',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bar3d-common.py)

    ![Named bars](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bar3d-common-python.png)

## An explicit theme

The picture is a WebGL view. A static image export of the GL layer can be blank in some browsers; the page itself is the chart.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    bars3d <- data.table(
      x = c(0, 1, 2, 0, 1, 2),
      y = c(0, 0, 0, 1, 1, 1),
      z = c(2, 5, 3, 4, 1, 6),
      name = c("a", "b", "c", "d", "e", "f")
    )

    print(bars3d)

    chart <- Bar3D(
      data = bars3d,
      x = "x",
      y = "y",
      z = "z",
      TitleParams = TitleParams(
        text = "Heights"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bar3d-advanced.R)

    ![An explicit theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bar3d-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    bars3d = pl.DataFrame(
        {
            'x': [0.0, 1.0, 2.0, 0.0, 1.0, 2.0],
            'y': [0.0, 0.0, 0.0, 1.0, 1.0, 1.0],
            'z': [2.0, 5.0, 3.0, 4.0, 1.0, 6.0],
            'name': ['a', 'b', 'c', 'd', 'e', 'f'],
        },
    )

    print(bars3d)

    chart = pe.Bar3D(
        data=bars3d,
        x='x',
        y='y',
        z='z',
        TitleParams=pe.TitleParams(
            text='Heights',
        ),
        theme='editorial',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bar3d-advanced.py)

    ![An explicit theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bar3d-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    bars3d <- data.table(x=c(0,1,2,0,1,2), y=c(0,0,0,1,1,1), z=c(2,5,3,4,1,6), name=c("a","b","c","d","e","f"))
    print(bars3d)
    chart <- Bar3D(
      data = bars3d,
      x = "x",
      y = "y",
      z = "z",
      theme = "studio"
    )

    print(formals(Bar3D))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Heights", TextStyleParams = TextStyleParams(fontSize = 24)),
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/bar3d.R)

    ![Bar3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/bar3d-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    bars3d = pl.DataFrame({"x": [0.0, 1.0, 2.0, 0.0, 1.0, 2.0], "y": [0.0, 0.0, 0.0, 1.0, 1.0, 1.0], "z": [2.0, 5.0, 3.0, 4.0, 1.0, 6.0], "name": ["a", "b", "c", "d", "e", "f"]})
    print(bars3d)
    chart = pe.Bar3D(
        data=bars3d,
        x='x',
        y='y',
        z='z',
        theme='studio',
    )

    import inspect
    print(inspect.signature(pe.Bar3D))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Heights', TextStyleParams=pe.TextStyleParams(fontSize=24)),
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/bar3d.py)

    ![Bar3D](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/bar3d-customized-python.png)
