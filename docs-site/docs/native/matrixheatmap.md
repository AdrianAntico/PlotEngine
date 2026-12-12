# MatrixHeatmap

Display supplied labeled matrix cells without computing correlations or covariances.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    data <- data.table(
        column=c('A','B','A','B'),row=c('p','p','q','q'),value=c(1,2,3,4)
    )
    print(data)

    chart <- MatrixHeatmap(
        data=data,
        x='column',
        y='row',
        value='value',
        TitleParams=TitleParams(text="MatrixHeatmap")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/MatrixHeatmap.R)

    ![MatrixHeatmap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/MatrixHeatmap-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    data = pl.DataFrame(
        {'column':['A','B','A','B'],'row':['p','p','q','q'],'value':[1.,2.,3.,4.]}
    )
    print(data)

    chart = pe.MatrixHeatmap(
        data=data,
        x='column',
        y='row',
        value='value',
        TitleParams=pe.TitleParams(text="MatrixHeatmap"),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/MatrixHeatmap.py)

    ![MatrixHeatmap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/MatrixHeatmap-python.png)
