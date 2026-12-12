# PolarBars

Display supplied radial magnitudes at declared angles.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        angle=c(0,90,180,270),radius=c(1,3,2,4)
    )
    print(data)

    chart <- PolarBars(
        data=data,
        angle='angle',
        radius='radius',
        TitleParams=TitleParams(text="PolarBars")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PolarBars.R)

    ![PolarBars](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PolarBars-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'angle':[0.,90.,180.,270.],'radius':[1.,3.,2.,4.]}
    )
    print(data)

    chart = pe.PolarBars(
        data=data,
        angle='angle',
        radius='radius',
        TitleParams=pe.TitleParams(text="PolarBars"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PolarBars.py)

    ![PolarBars](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PolarBars-python.png)
