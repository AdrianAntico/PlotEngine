# Gauge

One row is one gauge. min and max are the scale you supply. The value is not clipped into that scale, and it is not turned into a percent.

## One reading



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    gauge <- data.table(
      name = "Roaster",
      reading = 72
    )

    print(gauge)

    chart <- Gauge(
      data = gauge,
      value = "reading",
      label = "name",
      min = 0,
      max = 100,
      TitleParams = TitleParams(text = "Roaster")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/gauge-minimal.R)

    ![One reading](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/gauge-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    gauge = pl.DataFrame(
        {'name': ['Roaster'], 'reading': [72.0]},
    )

    print(gauge)

    chart = pe.Gauge(
        data=gauge,
        value='reading',
        label='name',
        min=0,
        max=100,
        TitleParams=pe.TitleParams(text='Roaster'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/gauge-minimal.py)

    ![One reading](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/gauge-minimal-python.png)

## Two readings become two gauges

Several rows return a display of one gauge each.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    gauges <- data.table(
      name = c("Roaster", "Bar"),
      reading = c(72, 64)
    )

    print(gauges)

    chart <- Gauge(
      data = gauges,
      value = "reading",
      label = "name",
      min = 0,
      max = 100,
      TitleParams = TitleParams(
        text = "Stations"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/gauge-common.R)

    ![Two readings become two gauges](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/gauge-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    gauges = pl.DataFrame(
        {'name': ['Roaster', 'Bar'], 'reading': [72.0, 64.0]},
    )

    print(gauges)

    chart = pe.Gauge(
        data=gauges,
        value='reading',
        label='name',
        min=0,
        max=100,
        TitleParams=pe.TitleParams(
            text='Stations',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/gauge-common.py)

    ![Two readings become two gauges](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/gauge-common-python.png)

## Native axis detail on one gauge



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    gauge <- data.table(
      name = "Roaster",
      reading = 72
    )

    print(gauge)

    chart <- Gauge(
      data = gauge,
      value = "reading",
      label = "name",
      min = 0,
      max = 100,
      TitleParams = TitleParams(
        text = "Roaster"
      ),
      SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(
        SeriesParams(
          AxisLineParams = AxisLineParams(
            LineStyleParams = LineStyleParams(
              width = 14
            )
          )
        )
      ))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/gauge-advanced.R)

    ![Native axis detail on one gauge](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/gauge-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    gauge = pl.DataFrame(
        {'name': ['Roaster'], 'reading': [72.0]},
    )

    print(gauge)

    chart = pe.Gauge(
        data=gauge,
        value='reading',
        label='name',
        min=0,
        max=100,
        TitleParams=pe.TitleParams(
            text='Roaster',
        ),
        SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
            pe.SeriesParams(
                AxisLineParams=pe.AxisLineParams(
                    LineStyleParams=pe.LineStyleParams(
                        width=14,
                    ),
                ),
            ),
        )),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/gauge-advanced.py)

    ![Native axis detail on one gauge](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/gauge-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    gauge <- data.table(
      name="Roaster",
      reading=72
    )
    print(gauge)
    chart <- Gauge(
      data = gauge,
      value = "reading",
      label = "name",
      min = 0,
      max = 100,
      theme = "ink"
    )

    print(formals(Gauge))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Roaster", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/gauge.R)

    ![Gauge](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/gauge-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    gauge = pl.DataFrame({"name": ["Roaster"], "reading": [72.0]})
    print(gauge)
    chart = pe.Gauge(
        data=gauge,
        value='reading',
        label='name',
        min=0,
        max=100,
        theme='ink',
    )

    import inspect
    print(inspect.signature(pe.Gauge))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Roaster', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/gauge.py)

    ![Gauge](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/gauge-customized-python.png)
