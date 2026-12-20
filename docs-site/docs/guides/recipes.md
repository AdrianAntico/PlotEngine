# Composition and editing recipes

## Ask what the library can draw

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    print(getNamespaceExports("PlotEngine"))

    print(formals(Lines))

    print(formals(Update))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/agent-discover.R)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    import inspect

    print(pe.__all__)

    print(inspect.signature(pe.Lines))

    print(inspect.signature(pe.Update))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/agent-discover.py)

## The same chart with typed native configuration

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales <- data.table(
      month = c(
        "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
        "Nov", "Dec"
      ),
      amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
      plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
    )

    print(sales)

    chart <- NativeChart(
      SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(
        SeriesParams(
          type = "line",
          data = sales[["amount"]]
        )
      )),
      XAxisParams = XAxisParams(type = "category", data = sales[["month"]]),
      YAxisParams = YAxisParams(type = "value"),
      TitleParams = TitleParams(
        text = "Counter takings"
      )
    )

    chart <- Update(
      chart,
      AxisParams = AxisParams(axis = "y", name = "Takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/api-level-spec.R)

    ![The same chart with typed native configuration](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/api-level-spec-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales = pl.DataFrame(
        {
            'month': [
                'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
                'Oct', 'Nov', 'Dec',
            ],
            'amount': [
                42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
                52.0, 70.0,
            ],
            'plan': [
                44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
                54.0, 66.0,
            ],
        },
    )

    print(sales)

    chart = pe.NativeChart(
        SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(
            pe.SeriesParams(
                type='line',
                data=sales['amount'].to_list(),
            ),
        )),
        XAxisParams=pe.XAxisParams(type='category', data=sales['month'].to_list()),
        YAxisParams=pe.YAxisParams(type='value'),
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
    )

    chart = pe.Update(
        chart,
        AxisParams=pe.AxisParams(axis='y', name='Takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/api-level-spec.py)

    ![The same chart with typed native configuration](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/api-level-spec-python.png)

## Data-only interval option

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    forest <- data.table(
      label = c("Adams 2019", "Berg 2020"),
      estimate = c(1.4, 0.8),
      lower = c(0.6, 0.1),
      upper = c(2.2, 1.5)
    )

    print(forest)

    option <- DataOnlyOption(
      forest,
      kind = "interval",
      label = "label",
      estimate = "estimate",
      lower = "lower",
      upper = "upper",
      title = "Intervals"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/data-only-interval.R)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    forest = pl.DataFrame(
        {
            'label': ['Adams 2019', 'Berg 2020'],
            'estimate': [1.4, 0.8],
            'lower': [0.6, 0.1],
            'upper': [2.2, 1.5],
        },
    )

    print(forest)

    option = pe.DataOnlyOption(
        forest,
        kind='interval',
        label='label',
        estimate='estimate',
        lower='lower',
        upper='upper',
        title='Intervals',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/data-only-interval.py)

## Theme inheritance

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
      Observed = c(24, 32, 29, 45, 48, 58),
      Comparison = c(27, 29, 36, 39, 47, 52)
    )

    print(data)

    base <- Theme(
      "studio"
    )

    research <- Theme(
      "research",
      extends = base,
      LineStyleParams = LineStyleParams(
        width = 4
      ),
      TitleParams = TitleParams(
        TextStyleParams = TextStyleParams(
          fontSize = 24,
          fontFamily = "Georgia, serif"
        )
      )
    )

    print(research)

    path <- tempfile(
      fileext = ".json"
    )

    Save(
      research,
      path
    )

    restored <- Open(
      path
    )

    chart <- Lines(
      data,
      x = "Month",
      y = c("Observed", "Comparison"),
      theme = base
    )

    customized <- Lines(
      data,
      x = "Month",
      y = c("Observed", "Comparison"),
      theme = restored
    )

    customized <- Update(
      customized,
      SeriesParams = SeriesParams(
        target = "Comparison",
        LineStyleParams = LineStyleParams(
          type = "dashed",
          width = 2
        )
      )
    )

    chart <- Display(
      list(
        Inherited = chart,
        Targeted = customized
      ),
      columns = 2
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/theme-inheritance.R)

    ![Theme inheritance](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/theme-inheritance-r.png)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
            'Observed': [24.0, 32.0, 29.0, 45.0, 48.0, 58.0],
            'Comparison': [27.0, 29.0, 36.0, 39.0, 47.0, 52.0],
        },
    )

    print(data)

    base = pe.Theme(
        'studio',
    )

    research = pe.Theme(
        'research',
        extends=base,
        LineStyleParams=pe.LineStyleParams(
            width=4,
        ),
        TitleParams=pe.TitleParams(
            TextStyleParams=pe.TextStyleParams(
                fontSize=24,
                fontFamily='Georgia, serif',
            ),
        ),
    )

    print(research.inspect())

    with TemporaryDirectory() as directory:
        path = Path(directory) / 'research.json'
        pe.Save(research, path)
        restored = pe.Open(path)

    chart = pe.Lines(
        data,
        x='Month',
        y=['Observed', 'Comparison'],
        theme=base,
    )

    customized = pe.Lines(
        data,
        x='Month',
        y=['Observed', 'Comparison'],
        theme=restored,
    )

    customized = pe.Update(
        customized,
        SeriesParams=pe.SeriesParams(
            target='Comparison',
            LineStyleParams=pe.LineStyleParams(
                type='dashed',
                width=2,
            ),
        ),
    )

    chart = pe.Display(
        {'Inherited': chart, 'Targeted': customized},
        columns=2,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/theme-inheritance.py)

    ![Theme inheritance](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/theme-inheritance-python.png)

## Use an installed theme by name

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales <- data.table(
      month = c(
        "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
        "Nov", "Dec"
      ),
      amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
      plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
    )

    print(sales)

    theme <- Theme(
      "nocturne"
    )

    print(theme)

    chart <- Lines(
      sales,
      x = "month",
      y = "amount",
      theme = theme,
      TitleParams = TitleParams(
        text = "Counter takings"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/theme-installed.R)

    ![Use an installed theme by name](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/theme-installed-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales = pl.DataFrame(
        {
            'month': [
                'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
                'Oct', 'Nov', 'Dec',
            ],
            'amount': [
                42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
                52.0, 70.0,
            ],
            'plan': [
                44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
                54.0, 66.0,
            ],
        },
    )

    print(sales)

    theme = pe.Theme(
        'nocturne',
    )

    print(theme.inspect())

    chart = pe.Lines(
        sales,
        x='month',
        y='amount',
        theme=theme,
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/theme-installed.py)

    ![Use an installed theme by name](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/theme-installed-python.png)
