# PolarScatter

Place supplied points in angle/radius coordinates.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        angle=c(0,90,180,270),radius=c(1,3,2,4)
    )
    print(data)

    chart <- PolarScatter(
        data=data,
        angle='angle',
        radius='radius',
        TitleParams=TitleParams(text="PolarScatter")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PolarScatter.R)

    ![PolarScatter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PolarScatter-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
    )
    print(data)

    chart = pe.PolarScatter(
        data=data,
        angle='angle',
        radius='radius',
        TitleParams=pe.TitleParams(text="PolarScatter"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PolarScatter.py)

    ![PolarScatter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PolarScatter-python.png)
