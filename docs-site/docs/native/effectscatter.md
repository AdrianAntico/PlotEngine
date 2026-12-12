# EffectScatter

Emphasize exact Cartesian points with native hover-triggered ripples.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        x=c(1,2,3),y=c(3,1,4)
    )
    print(data)

    chart <- EffectScatter(
        data=data,
        x='x',
        y='y',
        TitleParams=TitleParams(text="EffectScatter")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/EffectScatter.R)

    ![EffectScatter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/EffectScatter-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'x':[1.,2.,3.],'y':[3.,1.,4.]}
    )
    print(data)

    chart = pe.EffectScatter(
        data=data,
        x='x',
        y='y',
        TitleParams=pe.TitleParams(text="EffectScatter"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/EffectScatter.py)

    ![EffectScatter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/EffectScatter-python.png)
