# StackedAreas

Stack supplied areas using the existing native graphical layout.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        x=rep(c('A','B','C'),2),value=c(2,4,3,3,2,5),group=rep(c('one','two'),each=3)
    )
    print(data)

    chart <- Areas(
        data=data,
        x='x',
        y='value',
        group='group',
        stacked=TRUE,
        TitleParams=TitleParams(text="StackedAreas")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/StackedAreas.R)

    ![StackedAreas](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/StackedAreas-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'x':['A','B','C','A','B','C'],'value':[2.,4.,3.,3.,2.,5.],'group':['one']*3+['two']*3}
    )
    print(data)

    chart = pe.Areas(
        data=data,
        x='x',
        y='value',
        group='group',
        stacked=True,
        TitleParams=pe.TitleParams(text="StackedAreas"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/StackedAreas.py)

    ![StackedAreas](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/StackedAreas-python.png)
