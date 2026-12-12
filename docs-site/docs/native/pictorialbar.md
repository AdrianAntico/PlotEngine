# PictorialBar

Represent supplied category magnitudes through repeated native symbols.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        category=c('A','B','C'),value=c(20,40,30)
    )
    print(data)

    chart <- PictorialBar(
        data=data,
        x='category',
        y='value',
        TitleParams=TitleParams(text="PictorialBar")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PictorialBar.R)

    ![PictorialBar](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PictorialBar-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'category':['A','B','C'],'value':[20.,40.,30.]}
    )
    print(data)

    chart = pe.PictorialBar(
        data=data,
        x='category',
        y='value',
        TitleParams=pe.TitleParams(text="PictorialBar"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/PictorialBar.py)

    ![PictorialBar](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/PictorialBar-python.png)
