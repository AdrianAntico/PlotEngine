# Histogram

Bins are the lower, upper, and count you supply. The chart does not bin raw observations.

## Supplied bins



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    hist <- data.table(
      lower = c(0, 10, 20, 30, 40, 50, 60, 70),
      upper = c(10, 20, 30, 40, 50, 60, 70, 80),
      count = c(6, 14, 28, 36, 31, 18, 9, 4)
    )

    print(hist)

    chart <- Histogram(
      data = hist,
      lower = "lower",
      upper = "upper",
      count = "count",
      TitleParams = TitleParams(text = "Counts")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/histogram-minimal.R)

    ![Supplied bins](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/histogram-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    hist = pl.DataFrame(
        {
            'lower': [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
            'upper': [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
            'count': [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0],
        },
    )

    print(hist)

    chart = pe.Histogram(
        data=hist,
        lower='lower',
        upper='upper',
        count='count',
        TitleParams=pe.TitleParams(text='Counts'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/histogram-minimal.py)

    ![Supplied bins](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/histogram-minimal-python.png)

## Title and axis names



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    hist <- data.table(
      lower = c(0, 10, 20, 30, 40, 50, 60, 70),
      upper = c(10, 20, 30, 40, 50, 60, 70, 80),
      count = c(6, 14, 28, 36, 31, 18, 9, 4)
    )

    print(hist)

    chart <- Update(
      Histogram(
        data = hist,
        lower = "lower",
        upper = "upper",
        count = "count",
        TitleParams = TitleParams(
          text = "Counts"
        )
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Bin", "Count"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/histogram-common.R)

    ![Title and axis names](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/histogram-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    hist = pl.DataFrame(
        {
            'lower': [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0],
            'upper': [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0],
            'count': [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0],
        },
    )

    print(hist)

    chart = pe.Update(
        pe.Histogram(
            data=hist,
            lower='lower',
            upper='upper',
            count='count',
            TitleParams=pe.TitleParams(
                text='Counts',
            ),
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Bin', 'Count']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/histogram-common.py)

    ![Title and axis names](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/histogram-common-python.png)

## One histogram per site

Bins stay the supplied edges and counts. Each site is its own chart.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    hist_site <- data.table(
      lower = c(0, 10, 20, 30, 40, 50, 60, 70, 0, 10, 20, 30, 40, 50, 60, 70),
      upper = c(10, 20, 30, 40, 50, 60, 70, 80, 10, 20, 30, 40, 50, 60, 70, 80),
      count = c(4, 11, 22, 30, 24, 14, 7, 3, 8, 16, 26, 28, 22, 12, 6, 2),
      site = c(
        "North", "North", "North", "North", "North", "North", "North", "North",
        "South", "South", "South", "South", "South", "South", "South", "South"
      )
    )

    print(hist_site)

    chart <- Histogram(
      data = hist_site,
      lower = "lower",
      upper = "upper",
      count = "count",
      TitleParams = TitleParams(
        text = "Counts"
      ),
      group = "site",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/histogram-facet.R)

    ![One histogram per site](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/histogram-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    hist_site = pl.DataFrame(
        {
            'lower': [
                0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 0.0, 10.0, 20.0,
                30.0, 40.0, 50.0, 60.0, 70.0,
            ],
            'upper': [
                10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 10.0, 20.0,
                30.0, 40.0, 50.0, 60.0, 70.0, 80.0,
            ],
            'count': [
                4.0, 11.0, 22.0, 30.0, 24.0, 14.0, 7.0, 3.0, 8.0, 16.0, 26.0,
                28.0, 22.0, 12.0, 6.0, 2.0,
            ],
            'site': [
                'North', 'North', 'North', 'North', 'North', 'North', 'North',
                'North', 'South', 'South', 'South', 'South', 'South', 'South',
                'South', 'South',
            ],
        },
    )

    print(hist_site)

    chart = pe.Histogram(
        data=hist_site,
        lower='lower',
        upper='upper',
        count='count',
        TitleParams=pe.TitleParams(
            text='Counts',
        ),
        group='site',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/histogram-facet.py)

    ![One histogram per site](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/histogram-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    hist <- data.table(
      lower=c(0,10,20,30,40,50,60,70),
      upper=c(10,20,30,40,50,60,70,80),
      count=c(6,14,28,36,31,18,9,4)
    )
    print(hist)
    chart <- Histogram(
      data = hist,
      lower = "lower",
      upper = "upper",
      count = "count",
      theme = "studio"
    )

    print(formals(Histogram))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Counts", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/histogram.R)

    ![Histogram](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/histogram-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    hist = pl.DataFrame({"lower": [0.0, 10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0], "upper": [10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], "count": [6.0, 14.0, 28.0, 36.0, 31.0, 18.0, 9.0, 4.0]})
    print(hist)
    chart = pe.Histogram(
        data=hist,
        lower='lower',
        upper='upper',
        count='count',
        theme='studio',
    )

    import inspect
    print(inspect.signature(pe.Histogram))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Counts', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/histogram.py)

    ![Histogram](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/histogram-customized-python.png)
