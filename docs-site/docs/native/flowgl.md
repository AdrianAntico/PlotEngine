# FlowGL

Animate native graphical particles over a supplied vector field.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)

    # Supplied synthetic constant vectors, not an estimated scientific field.
    data <- data.table(
        x=c(0, 1, 0, 1),
        y=c(0, 0, 1, 1),
        u=c(1, 1, 1, 1),
        v=c(.5, .5, .5, .5)
    )
    print(data)
    chart <- FlowGL(
        data=data,
        x='x',
        y='y',
        u='u',
        v='v',
        TitleParams=TitleParams(text='FlowGL')
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/FlowGL.R)

    ![FlowGL](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/FlowGL-r.png)

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    # Supplied synthetic constant vectors, not an estimated scientific field.
    data = pl.DataFrame(
        {
            'x': [0., 1., 0., 1.],
            'y': [0., 0., 1., 1.],
            'u': [1., 1., 1., 1.],
            'v': [.5, .5, .5, .5],
        }
    )
    print(data)
    chart = pe.FlowGL(
        data=data,
        x='x',
        y='y',
        u='u',
        v='v',
        TitleParams=pe.TitleParams(text='FlowGL'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/domains/FlowGL.py)

    ![FlowGL](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/domains/FlowGL-python.png)
