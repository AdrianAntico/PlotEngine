# Distribution

A density here is a supplied curve, not a density estimated from raw points. kind selects density, histogram, or qq and draws it with Lines, Bars, or Points. group overlays series. DisplayParams=DisplayParams(type="grid") builds one chart per series.

## One supplied curve



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    dens <- data.table(
      x = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12),
      y = c(
        0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
        0.04
      )
    )

    print(dens)

    chart <- Distribution(
      data = dens,
      x = "x",
      y = "y",
      kind = "density",
      TitleParams = TitleParams(text = "Curve")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/distribution-minimal.R)

    ![One supplied curve](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/distribution-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    dens = pl.DataFrame(
        {
            'x': [
                0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
                12.0,
            ],
            'y': [
                0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
                0.16, 0.08, 0.04,
            ],
        },
    )

    print(dens)

    chart = pe.Distribution(
        data=dens,
        x='x',
        y='y',
        kind='density',
        TitleParams=pe.TitleParams(text='Curve'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/distribution-minimal.py)

    ![One supplied curve](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/distribution-minimal-python.png)

## Overlaid curves

Both languages overlay the supplied series. Native monotone curves draw between the supplied points. No density values are estimated or observations added.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    dens_series <- data.table(
      x = c(
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
        10, 11, 12
      ),
      y = c(
        0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
        0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06,
        0.04, 0.03
      ),
      series = c(
        "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
        "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
        "Morning", "Evening", "Evening", "Evening", "Evening", "Evening",
        "Evening", "Evening", "Evening", "Evening", "Evening", "Evening",
        "Evening", "Evening"
      )
    )

    print(dens_series)

    chart <- Distribution(
      data = dens_series,
      x = "x",
      y = "y",
      group = "series",
      kind = "density",
      TitleParams = TitleParams(
        text = "Curves"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/distribution-group.R)

    ![Overlaid curves](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/distribution-group-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    dens_series = pl.DataFrame(
        {
            'x': [
                0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
                12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0,
                11.0, 12.0,
            ],
            'y': [
                0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
                0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36,
                0.22, 0.12, 0.08, 0.06, 0.04, 0.03,
            ],
            'series': [
                'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
                'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
                'Morning', 'Morning', 'Morning', 'Evening', 'Evening',
                'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
                'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
                'Evening',
            ],
        },
    )

    print(dens_series)

    chart = pe.Distribution(
        data=dens_series,
        x='x',
        y='y',
        group='series',
        kind='density',
        TitleParams=pe.TitleParams(
            text='Curves',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/distribution-group.py)

    ![Overlaid curves](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/distribution-group-python.png)

## One curve per series

DisplayParams=DisplayParams(type="grid") builds one independent chart per series. A second measure on one curve uses layers on Lines, shown in the Lines section.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    dens_series <- data.table(
      x = c(
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
        10, 11, 12
      ),
      y = c(
        0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08,
        0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36, 0.22, 0.12, 0.08, 0.06,
        0.04, 0.03
      ),
      series = c(
        "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
        "Morning", "Morning", "Morning", "Morning", "Morning", "Morning",
        "Morning", "Evening", "Evening", "Evening", "Evening", "Evening",
        "Evening", "Evening", "Evening", "Evening", "Evening", "Evening",
        "Evening", "Evening"
      )
    )

    print(dens_series)

    chart <- Distribution(
      data = dens_series,
      x = "x",
      y = "y",
      kind = "density",
      TitleParams = TitleParams(
        text = "Curve"
      ),
      group = "series",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/distribution-facet.R)

    ![One curve per series](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/distribution-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    dens_series = pl.DataFrame(
        {
            'x': [
                0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
                12.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0,
                11.0, 12.0,
            ],
            'y': [
                0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28,
                0.16, 0.08, 0.04, 0.08, 0.18, 0.32, 0.48, 0.58, 0.52, 0.36,
                0.22, 0.12, 0.08, 0.06, 0.04, 0.03,
            ],
            'series': [
                'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
                'Morning', 'Morning', 'Morning', 'Morning', 'Morning',
                'Morning', 'Morning', 'Morning', 'Evening', 'Evening',
                'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
                'Evening', 'Evening', 'Evening', 'Evening', 'Evening',
                'Evening',
            ],
        },
    )

    print(dens_series)

    chart = pe.Distribution(
        data=dens_series,
        x='x',
        y='y',
        kind='density',
        TitleParams=pe.TitleParams(
            text='Curve',
        ),
        group='series',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/distribution-facet.py)

    ![One curve per series](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/distribution-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    dens <- data.table(
      x=c(0,1,2,3,4,5,6,7,8,9,10,11,12),
      y=c(0.04,0.08,0.16,0.28,0.42,0.55,0.62,0.58,0.44,0.28,0.16,0.08,0.04)
    )
    print(dens)
    chart <- Distribution(
      data = dens,
      x = "x",
      y = "y",
      kind = "density",
      theme = "editorial"
    )

    print(formals(Distribution))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Curve", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/distribution.R)

    ![Distribution](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/distribution-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    dens = pl.DataFrame({"x": [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0], "y": [0.04, 0.08, 0.16, 0.28, 0.42, 0.55, 0.62, 0.58, 0.44, 0.28, 0.16, 0.08, 0.04]})
    print(dens)
    chart = pe.Distribution(
        data=dens,
        x='x',
        y='y',
        kind='density',
        theme='editorial',
    )

    import inspect
    print(inspect.signature(pe.Distribution))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Curve', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/distribution.py)

    ![Distribution](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/distribution-customized-python.png)
