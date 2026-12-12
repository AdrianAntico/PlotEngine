# SmoothLines

Use native graphical curve interpolation without analytical resampling or fitting.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
    )
    print(data)

    chart <- Lines(
        data=data,
        x='x',
        y='value',
        group='group',
        smooth=TRUE,
        TitleParams=TitleParams(text="SmoothLines")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/SmoothLines.R)

    ![SmoothLines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/SmoothLines-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
    )
    print(data)

    chart = pe.Lines(
        data=data,
        x='x',
        y='value',
        group='group',
        smooth=True,
        TitleParams=pe.TitleParams(text="SmoothLines"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/SmoothLines.py)

    ![SmoothLines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/SmoothLines-python.png)
