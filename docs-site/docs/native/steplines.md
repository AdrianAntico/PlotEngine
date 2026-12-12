# StepLines

Use native piecewise-constant drawing between supplied observations.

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
        step="end",
        TitleParams=TitleParams(text="StepLines")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/StepLines.R)

    ![StepLines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/StepLines-r.png)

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
        step='end',
        TitleParams=pe.TitleParams(text="StepLines"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/StepLines.py)

    ![StepLines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/StepLines-python.png)
