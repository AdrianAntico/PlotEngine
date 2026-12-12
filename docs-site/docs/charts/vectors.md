# Vectors

Each row is a supplied origin and endpoint on a plane. The segment is the two points. Nothing is integrated.

## Supplied endpoints



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    plane <- data.table(
      x = c(0, 0, 1, 1),
      y = c(0, 1, 0, 1),
      xend = c(1.4, 0.8, 2.2, 1.6),
      yend = c(0.6, 2, 0.4, 1.8)
    )

    print(plane)

    chart <- Vectors(
      data = plane,
      x = "x",
      y = "y",
      xend = "xend",
      yend = "yend",
      TitleParams = TitleParams(
        text = "Vectors"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors-planar.R)

    ![Supplied endpoints](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors-planar-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    plane = pl.DataFrame(
        {
            'x': [0.0, 0.0, 1.0, 1.0],
            'y': [0.0, 1.0, 0.0, 1.0],
            'xend': [1.4, 0.8, 2.2, 1.6],
            'yend': [0.6, 2.0, 0.4, 1.8],
        },
    )

    print(plane)

    chart = pe.Vectors(
        data=plane,
        x='x',
        y='y',
        xend='xend',
        yend='yend',
        TitleParams=pe.TitleParams(
            text='Vectors',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors-planar.py)

    ![Supplied endpoints](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors-planar-python.png)

## Named vectors

id is a supplied name. It is not computed from the endpoints.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    plane <- data.table(
      x = c(0, 0, 1, 1),
      y = c(0, 1, 0, 1),
      xend = c(1.4, 0.8, 2.2, 1.6),
      yend = c(0.6, 2, 0.4, 1.8)
    )

    print(plane)

    chart <- Vectors(
      copy(plane)[, `:=`(id, c("a", "b", "c", "d"))],
      x = "x",
      y = "y",
      xend = "xend",
      yend = "yend",
      id = "id",
      TitleParams = TitleParams(
        text = "Vectors"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors-common.R)

    ![Named vectors](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    plane = pl.DataFrame(
        {
            'x': [0.0, 0.0, 1.0, 1.0],
            'y': [0.0, 1.0, 0.0, 1.0],
            'xend': [1.4, 0.8, 2.2, 1.6],
            'yend': [0.6, 2.0, 0.4, 1.8],
        },
    )

    print(plane)

    chart = pe.Vectors(
        plane.with_columns(
            id=pl.Series(
                ['a', 'b', 'c', 'd'],
            ),
        ),
        x='x',
        y='y',
        xend='xend',
        yend='yend',
        id='id',
        TitleParams=pe.TitleParams(
            text='Vectors',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors-common.py)

    ![Named vectors](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors-common-python.png)

## An explicit theme

Both examples select the installed Editorial theme with theme="editorial". Omitting theme uses Nocturne in both R and Python.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    plane <- data.table(
      x = c(0, 0, 1, 1),
      y = c(0, 1, 0, 1),
      xend = c(1.4, 0.8, 2.2, 1.6),
      yend = c(0.6, 2, 0.4, 1.8)
    )

    print(plane)

    chart <- Vectors(
      data = plane,
      x = "x",
      y = "y",
      xend = "xend",
      yend = "yend",
      TitleParams = TitleParams(
        text = "Vectors"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors-theme.R)

    ![An explicit theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors-theme-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    plane = pl.DataFrame(
        {
            'x': [0.0, 0.0, 1.0, 1.0],
            'y': [0.0, 1.0, 0.0, 1.0],
            'xend': [1.4, 0.8, 2.2, 1.6],
            'yend': [0.6, 2.0, 0.4, 1.8],
        },
    )

    print(plane)

    chart = pe.Vectors(
        data=plane,
        x='x',
        y='y',
        xend='xend',
        yend='yend',
        TitleParams=pe.TitleParams(
            text='Vectors',
        ),
        theme='editorial',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vectors-theme.py)

    ![An explicit theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/vectors-theme-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    plane <- data.table(
      x=c(0,0,1,1),
      y=c(0,1,0,1),
      xend=c(1.4,0.8,2.2,1.6),
      yend=c(0.6,2,0.4,1.8)
    )
    print(plane)
    chart <- Vectors(
      data = plane,
      x = "x",
      y = "y",
      xend = "xend",
      yend = "yend",
      theme = "studio"
    )

    print(formals(Vectors))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Vectors", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/vectors.R)

    ![Vectors](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/vectors-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    plane = pl.DataFrame({"x": [0.0, 0.0, 1.0, 1.0], "y": [0.0, 1.0, 0.0, 1.0], "xend": [1.4, 0.8, 2.2, 1.6], "yend": [0.6, 2.0, 0.4, 1.8]})
    print(plane)
    chart = pe.Vectors(
        data=plane,
        x='x',
        y='y',
        xend='xend',
        yend='yend',
        theme='studio',
    )

    import inspect
    print(inspect.signature(pe.Vectors))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Vectors', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/vectors.py)

    ![Vectors](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/vectors-customized-python.png)
