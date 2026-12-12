# Diagnostics

Residuals, calibration, and ROC views plot the coordinates you supply. The kind selects the presentation, not a model.

## Residuals



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    diag <- data.table(
      fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
      residual = c(
        1.2,
        -0.8,
        2.1,
        -1.4,
        0.6,
        -2.2,
        1.8,
        -0.4,
        2.6,
        -1.1,
        0.3,
        -2.5,
        1.5,
        -0.7,
        2,
        -1.6
      )
    )

    print(diag)

    chart <- Diagnostics(
      data = diag,
      x = "fitted",
      y = "residual",
      TitleParams = TitleParams(text = "Residuals")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/diagnostics-minimal.R)

    ![Residuals](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/diagnostics-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    diag = pl.DataFrame(
        {
            'fitted': [
                8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
                54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
            ],
            'residual': [
                1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
                -2.5, 1.5, -0.7, 2.0, -1.6,
            ],
        },
    )

    print(diag)

    chart = pe.Diagnostics(
        data=diag,
        x='fitted',
        y='residual',
        TitleParams=pe.TitleParams(text='Residuals'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/diagnostics-minimal.py)

    ![Residuals](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/diagnostics-minimal-python.png)

## Named residual axis



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    diag <- data.table(
      fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
      residual = c(
        1.2,
        -0.8,
        2.1,
        -1.4,
        0.6,
        -2.2,
        1.8,
        -0.4,
        2.6,
        -1.1,
        0.3,
        -2.5,
        1.5,
        -0.7,
        2,
        -1.6
      )
    )

    print(diag)

    chart <- Update(
      Diagnostics(
        data = diag,
        x = "fitted",
        y = "residual",
        kind = "residuals",
        TitleParams = TitleParams(
          text = "Residuals"
        )
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Fitted", "Residual"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/diagnostics-common.R)

    ![Named residual axis](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/diagnostics-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    diag = pl.DataFrame(
        {
            'fitted': [
                8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
                54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
            ],
            'residual': [
                1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
                -2.5, 1.5, -0.7, 2.0, -1.6,
            ],
        },
    )

    print(diag)

    chart = pe.Update(
        pe.Diagnostics(
            data=diag,
            x='fitted',
            y='residual',
            kind='residuals',
            TitleParams=pe.TitleParams(
                text='Residuals',
            ),
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Fitted', 'Residual']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/diagnostics-common.py)

    ![Named residual axis](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/diagnostics-common-python.png)

## Native point size



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    diag <- data.table(
      fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
      residual = c(
        1.2,
        -0.8,
        2.1,
        -1.4,
        0.6,
        -2.2,
        1.8,
        -0.4,
        2.6,
        -1.1,
        0.3,
        -2.5,
        1.5,
        -0.7,
        2,
        -1.6
      )
    )

    print(diag)

    chart <- Diagnostics(
      data = diag,
      x = "fitted",
      y = "residual",
      TitleParams = TitleParams(
        text = "Residuals"
      ),
      SeriesParams = SeriesParams(symbolSize = 16)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/diagnostics-advanced.R)

    ![Native point size](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/diagnostics-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    diag = pl.DataFrame(
        {
            'fitted': [
                8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0,
                54.0, 58.0, 63.0, 68.0, 72.0, 78.0,
            ],
            'residual': [
                1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3,
                -2.5, 1.5, -0.7, 2.0, -1.6,
            ],
        },
    )

    print(diag)

    chart = pe.Diagnostics(
        data=diag,
        x='fitted',
        y='residual',
        TitleParams=pe.TitleParams(
            text='Residuals',
        ),
        SeriesParams=pe.SeriesParams(symbolSize=16),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/diagnostics-advanced.py)

    ![Native point size](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/diagnostics-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    diag <- data.table(
      fitted=c(8,14,18,22,27,31,36,40,45,49,54,58,63,68,72,78),
      residual=c(1.2,-0.8,2.1,-1.4,0.6,-2.2,1.8,-0.4,2.6,-1.1,0.3,-2.5,1.5,-0.7,2.0,-1.6)
    )
    print(diag)
    chart <- Diagnostics(
      data = diag,
      x = "fitted",
      y = "residual",
      theme = "studio"
    )

    print(formals(Diagnostics))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Residuals", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/diagnostics.R)

    ![Diagnostics](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/diagnostics-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    diag = pl.DataFrame({
        "fitted": [8.0, 14.0, 18.0, 22.0, 27.0, 31.0, 36.0, 40.0, 45.0, 49.0, 54.0, 58.0, 63.0, 68.0, 72.0, 78.0],
        "residual": [1.2, -0.8, 2.1, -1.4, 0.6, -2.2, 1.8, -0.4, 2.6, -1.1, 0.3, -2.5, 1.5, -0.7, 2.0, -1.6],
    })
    print(diag)
    chart = pe.Diagnostics(
        data=diag,
        x='fitted',
        y='residual',
        theme='studio',
    )

    import inspect
    print(inspect.signature(pe.Diagnostics))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Residuals', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/diagnostics.py)

    ![Diagnostics](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/diagnostics-customized-python.png)
