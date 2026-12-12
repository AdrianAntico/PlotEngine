# ThemeRiver

Show supplied category magnitudes as a native stream layout.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        x=c(0,0,1,1,2,2),value=c(1,2,2,3,1,4),group=rep(c('A','B'),3)
    )
    print(data)

    chart <- ThemeRiver(
        data=data,
        x='x',
        value='value',
        group='group',
        TitleParams=TitleParams(text="ThemeRiver")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/ThemeRiver.R)

    ![ThemeRiver](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/ThemeRiver-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'x':[0.,0.,1.,1.,2.,2.],'value':[1.,2.,2.,3.,1.,4.],'group':['A','B']*3}
    )
    print(data)

    chart = pe.ThemeRiver(
        data=data,
        x='x',
        value='value',
        group='group',
        TitleParams=pe.TitleParams(text="ThemeRiver"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/ThemeRiver.py)

    ![ThemeRiver](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/ThemeRiver-python.png)
