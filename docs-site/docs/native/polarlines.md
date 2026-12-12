# PolarLines

Connect supplied angle/radius observations in native polar coordinates.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        angle=c(0,90,180,270),radius=c(1,3,2,4)
    )
    print(data)

    chart <- PolarLines(
        data=data,
        angle='angle',
        radius='radius',
        TitleParams=TitleParams(text="PolarLines")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PolarLines.R)

    ![PolarLines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PolarLines-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
    )
    print(data)

    chart = pe.PolarLines(
        data=data,
        angle='angle',
        radius='radius',
        TitleParams=pe.TitleParams(text="PolarLines"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PolarLines.py)

    ![PolarLines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PolarLines-python.png)
