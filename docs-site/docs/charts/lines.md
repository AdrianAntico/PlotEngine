# Lines

A line keeps every supplied point. A missing y stays missing.

## Single series, minimal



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

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(text = "Counter takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-minimal.R)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-minimal-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(text='Counter takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-minimal.py)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-minimal-python.png)

## Grouped series, minimal



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      TitleParams = TitleParams(text = "By counter")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-grouped-minimal.R)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-grouped-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        TitleParams=pe.TitleParams(text='By counter'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-grouped-minimal.py)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-grouped-minimal-python.png)

## One chart per counter

group names the column. DisplayParams=DisplayParams(type="grid") builds one independent chart per observed level. It does not aggregate. The container identifies each group outside the plot; authored titles and subtitles remain separate.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid"
      ),
      TitleParams = TitleParams(text = "Counter takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-facet-minimal.R)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-facet-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
        TitleParams=pe.TitleParams(text='Counter takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-facet-minimal.py)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-facet-minimal-python.png)

## Two views, one table

This call keeps one scenario, so each counter is a single row in a month. The next example keeps both scenarios.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    panel <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
        "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
        "May", "May", "May", "Jun", "Jun", "Jun"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
        21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
      ),
      plan = c(
        20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
        22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
      ),
      scenario = c(
        "base", "base", "base", "base", "base", "base", "base", "base", "base",
        "base", "base", "base", "base", "base", "base", "base", "base", "base",
        "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
        "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
      )
    )

    print(panel)

    base <- panel[scenario == "base"]

    chart <- World(
      base,
      time = "month",
      keys = "region",
      views = list(
        Lines(
          data = base,
          x = "region",
          y = "amount",
          TitleParams = TitleParams(text = "Takings")
        ),
        Bars(
          data = base,
          x = "region",
          y = "plan",
          TitleParams = TitleParams(text = "Plan")
        )
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/world-minimal.R)

    ![Two views, one table](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/world-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    panel = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
                33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
                15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
                46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
            ],
            'plan': [
                20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
                32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
                16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
                42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
            ],
            'scenario': [
                'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
                'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
                'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
                'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
                'alt', 'alt', 'alt',
            ],
        },
    )

    print(panel)

    base = panel.filter(
        pl.col('scenario') == 'base',
    )

    chart = pe.World(
        base,
        time='month',
        keys='region',
        views=[
            pe.Lines(
                data=base,
                x='region',
                y='amount',
                TitleParams=pe.TitleParams(text='Takings'),
            ),
            pe.Bars(
                data=base,
                x='region',
                y='plan',
                TitleParams=pe.TitleParams(text='Plan'),
            ),
        ],
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/world-minimal.py)

    ![Two views, one table](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/world-minimal-python.png)

## Two charts

titles are the panel headers. These charts omit TitleParams. A chart with no TitleParams still keeps its role-derived title inside the plot.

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

    chart <- Display(
      list(
        Lines(data = sales, x = "month", y = "amount"),
        Bars(data = sales, x = "month", y = "plan")
      ),
      columns = 2,
      titles = c("Takings", "Plan")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/display-minimal.R)

    ![Two charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/display-minimal-r.png)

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

    chart = pe.Display(
        [
            pe.Lines(
                data=sales,
                x='month',
                y='amount',
            ),
            pe.Bars(
                data=sales,
                x='month',
                y='plan',
            ),
        ],
        columns=2,
        titles=['Takings', 'Plan'],
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/display-minimal.py)

    ![Two charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/display-minimal-python.png)

## Single series, labeled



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

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      LabelParams = LabelParams(
        show = TRUE
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-common.R)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-common-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        LabelParams=pe.LabelParams(
            show=True,
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-common.py)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-common-python.png)

## Several measures, or a grouped legend

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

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

    chart <- Lines(
      data = sales,
      x = "month",
      y = c("amount", "plan"),
      TitleParams = TitleParams(
        text = "Takings and plan"
      ),
      LegendParams = LegendParams(
        show = TRUE,
        left = "center",
        top = NULL,
        bottom = 8,
        orient = "horizontal"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-grouped-common.R)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-grouped-common-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y=['amount', 'plan'],
        TitleParams=pe.TitleParams(
            text='Takings and plan',
        ),
        LegendParams=pe.LegendParams(
            show=True,
            left='center',
            top=None,
            bottom=8,
            orient='horizontal',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-grouped-common.py)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-grouped-common-python.png)

## Three columns of independent charts



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid",
        columns = 3
      ),
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      AxisParams = AxisParams(axis = "y", name = "Takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-facet-common.R)

    ![Three columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-facet-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
            columns=3,
        ),
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        AxisParams=pe.AxisParams(axis='y', name='Takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-facet-common.py)

    ![Three columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-facet-common-python.png)

## Independent charts in tabs

Each tab is its own chart, with its own zoom, legend, and toolbox.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      DisplayParams = DisplayParams(
        type = "tabs"
      ),
      TitleParams = TitleParams(
        text = "Counter takings"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-display-tabs.R)

    ![Independent charts in tabs](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-display-tabs-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='tabs',
        ),
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-display-tabs.py)

    ![Independent charts in tabs](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-display-tabs-python.png)

## Independent charts in sections



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      DisplayParams = DisplayParams(
        type = "sections"
      ),
      TitleParams = TitleParams(
        text = "Counter takings"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-display-sections.R)

    ![Independent charts in sections](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-display-sections-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='sections',
        ),
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-display-sections.py)

    ![Independent charts in sections](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-display-sections-python.png)

## Two scenarios



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    panel <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
        "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
        "May", "May", "May", "Jun", "Jun", "Jun"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
        21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
      ),
      plan = c(
        20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
        22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
      ),
      scenario = c(
        "base", "base", "base", "base", "base", "base", "base", "base", "base",
        "base", "base", "base", "base", "base", "base", "base", "base", "base",
        "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
        "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
      )
    )

    print(panel)

    chart <- World(
      panel,
      time = "month",
      keys = "region",
      scenario = "scenario",
      columns = 2,
      views = list(
        Lines(
          data = panel,
          x = "region",
          y = "amount",
          TitleParams = TitleParams(
            text = "Takings"
          )
        ),
        Bars(
          data = panel,
          x = "region",
          y = "plan",
          TitleParams = TitleParams(
            text = "Plan"
          )
        )
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/world-common.R)

    ![Two scenarios](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/world-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    panel = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
                33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
                15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
                46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
            ],
            'plan': [
                20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
                32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
                16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
                42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
            ],
            'scenario': [
                'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
                'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
                'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
                'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
                'alt', 'alt', 'alt',
            ],
        },
    )

    print(panel)

    chart = pe.World(
        panel,
        time='month',
        keys='region',
        scenario='scenario',
        columns=2,
        views=[
            pe.Lines(
                data=panel,
                x='region',
                y='amount',
                TitleParams=pe.TitleParams(
                    text='Takings',
                ),
            ),
            pe.Bars(
                data=panel,
                x='region',
                y='plan',
                TitleParams=pe.TitleParams(
                    text='Plan',
                ),
            ),
        ],
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/world-common.py)

    ![Two scenarios](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/world-common-python.png)

## A named layout

The panel headers are Counter and Target. The chart titles are Monthly takings and Monthly plan. The two texts stay independent, including when a later edit changes only one chart title.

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

    chart <- Display(
      list(
        main = Lines(
          data = sales,
          x = "month",
          y = "amount",
          TitleParams = TitleParams(
            text = "Monthly takings"
          )
        ),
        side = Bars(
          data = sales,
          x = "month",
          y = "plan",
          TitleParams = TitleParams(
            text = "Monthly plan"
          )
        )
      ),
      layout = c("main main side"),
      widths = c(1, 1, 1),
      titles = c("Counter", "Target")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/display-common.R)

    ![A named layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/display-common-r.png)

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

    chart = pe.Display(
        {
            'main': pe.Lines(
                data=sales,
                x='month',
                y='amount',
                TitleParams=pe.TitleParams(
                    text='Monthly takings',
                ),
            ),
            'side': pe.Bars(
                data=sales,
                x='month',
                y='plan',
                TitleParams=pe.TitleParams(
                    text='Monthly plan',
                ),
            ),
        },
        layout=['main main side'],
        widths=[1, 1, 1],
        titles=['Counter', 'Target'],
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/display-common.py)

    ![A named layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/display-common-python.png)

## Read a parameter, then keep an unknown native property

Python inspect.signature and R formals show the installed Lines and TitleParams parameters. The examples construct a typed title and use PlotOption to inspect the resulting native option without modifying the chart.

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

    print(formals(Lines))

    print(formals(TitleParams))

    chart <- Lines(
      sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Counter takings"
      )
    )

    option <- PlotOption(
      chart
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parameters.R)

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

    import inspect

    print(inspect.signature(pe.Lines))

    print(inspect.signature(pe.TitleParams))

    chart = pe.Lines(
        sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
    )

    option = pe.PlotOption(
        chart,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parameters.py)

## Replace the table and keep editing

Update(chart, data=revised, TitleParams=TitleParams(text=...)) replaces the retained table and changes its title in both languages. The revised table adds 1 to amount explicitly before Update; PlotEngine does not compute that adjustment. No running session is required for this retained edit.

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

    chart <- Lines(
      sales,
      x = "month",
      y = "amount"
    )

    revised <- copy(sales)[, `:=`(amount, amount + 1)]

    chart <- Update(
      chart,
      data = revised,
      TitleParams = TitleParams(
        text = "Revised takings"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/update-continue.R)

    ![Replace the table and keep editing](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/update-continue-r.png)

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

    chart = pe.Lines(
        sales,
        x='month',
        y='amount',
    )

    revised = sales.with_columns(
        pl.col('amount') + 1,
    )

    chart = pe.Update(
        chart,
        data=revised,
        TitleParams=pe.TitleParams(
            text='Revised takings',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/update-continue.py)

    ![Replace the table and keep editing](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/update-continue-python.png)

## Retained labels, legend, zoom, and theme

Update and Update edit the retained chart. The series are not rebuilt from the table.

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

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Counter takings"
      )
    )

    chart <- Update(
      chart,
      theme = "editorial",
      LegendParams = LegendParams(
        show = TRUE,
        left = "center",
        top = NULL,
        bottom = 8,
        orient = "horizontal"
      ),
      DataZoomParams = DataZoomParams(
        InsideZoomParams = InsideZoomParams(
          filterMode = "none"
        ),
        SliderZoomParams = SliderZoomParams(
          filterMode = "none",
          bottom = 38
        )
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/api-level-customize.R)

    ![Retained labels, legend, zoom, and theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/api-level-customize-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
    )

    chart = pe.Update(
        chart,
        theme='editorial',
        LegendParams=pe.LegendParams(
            show=True,
            left='center',
            top=None,
            bottom=8,
            orient='horizontal',
        ),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                filterMode='none',
            ),
            SliderZoomParams=pe.SliderZoomParams(
                filterMode='none',
                bottom=38,
            ),
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/api-level-customize.py)

    ![Retained labels, legend, zoom, and theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/api-level-customize-python.png)

## Vector broadcast



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar"),
      Revenue = c(100, 125, 140),
      Costs = c(65, 70, 80),
      Profit = c(35, 55, 60)
    )

    print(data)

    chart <- Lines(
      data = data,
      x = "Month",
      y = c("Revenue", "Costs", "Profit")
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = c("Revenue", "Costs", "Profit"),
        LineStyleParams = LineStyleParams(
          width = 3
        )
      )
    )

    print(PlotOption(chart))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-broadcast.R)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar'],
            'Revenue': [100, 125, 140],
            'Costs': [65, 70, 80],
            'Profit': [35, 55, 60],
        },
    )

    print(data)

    chart = pe.Lines(
        data=data,
        x='Month',
        y=['Revenue', 'Costs', 'Profit'],
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target=['Revenue', 'Costs', 'Profit'],
            LineStyleParams=pe.LineStyleParams(
                width=3,
            ),
        ),
    )

    print(pe.PlotOption(chart))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-broadcast.py)

## Vector positional



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar"),
      Revenue = c(100, 125, 140),
      Costs = c(65, 70, 80),
      Profit = c(35, 55, 60)
    )

    print(data)

    chart <- Lines(
      data = data,
      x = "Month",
      y = c("Revenue", "Costs", "Profit")
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = c("Revenue", "Costs", "Profit"),
        LineStyleParams = LineStyleParams(
          width = c(4, 2, 3),
          type = c(Costs = "dashed"),
          opacity = 0.8
        )
      )
    )

    print(PlotOption(chart))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-positional.R)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar'],
            'Revenue': [100, 125, 140],
            'Costs': [65, 70, 80],
            'Profit': [35, 55, 60],
        },
    )

    print(data)

    chart = pe.Lines(
        data=data,
        x='Month',
        y=['Revenue', 'Costs', 'Profit'],
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target=['Revenue', 'Costs', 'Profit'],
            LineStyleParams=pe.LineStyleParams(
                width=[4, 2, 3],
                type={'Costs': 'dashed'},
                opacity=0.8,
            ),
        ),
    )

    print(pe.PlotOption(chart))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-positional.py)

## Vector save reopen



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar"),
      Revenue = c(100, 125, 140),
      Costs = c(65, 70, 80),
      Profit = c(35, 55, 60)
    )

    print(data)

    chart <- Lines(
      data = data,
      x = "Month",
      y = c("Revenue", "Costs", "Profit")
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = c("Revenue", "Costs", "Profit"),
        LineStyleParams = LineStyleParams(
          width = c(Costs = 2),
          type = c(Revenue = "solid", Profit = "dashed")
        )
      )
    )

    path <- tempfile(
      fileext = ".rds"
    )

    Save(
      chart = chart,
      path = path
    )

    chart <- Open(
      path = path
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = "Costs",
        LineStyleParams = LineStyleParams(
          opacity = 0.7
        )
      )
    )

    print(PlotOption(chart))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-save-reopen.R)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar'],
            'Revenue': [100, 125, 140],
            'Costs': [65, 70, 80],
            'Profit': [35, 55, 60],
        },
    )

    print(data)

    chart = pe.Lines(
        data=data,
        x='Month',
        y=['Revenue', 'Costs', 'Profit'],
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target=['Revenue', 'Costs', 'Profit'],
            LineStyleParams=pe.LineStyleParams(
                width={'Costs': 2},
                type={'Revenue': 'solid', 'Profit': 'dashed'},
            ),
        ),
    )

    with TemporaryDirectory() as directory:
        path = Path(directory) / 'revenue.json'
        pe.Save(chart=chart, path=path)
        chart = pe.Open(path=path)

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target='Costs',
            LineStyleParams=pe.LineStyleParams(
                opacity=0.7,
            ),
        ),
    )

    print(pe.PlotOption(chart))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-save-reopen.py)

## Vector selective



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar"),
      Revenue = c(100, 125, 140),
      Costs = c(65, 70, 80),
      Profit = c(35, 55, 60)
    )

    print(data)

    chart <- Lines(
      data = data,
      x = "Month",
      y = c("Revenue", "Costs", "Profit")
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = c("Revenue", "Costs", "Profit"),
        LineStyleParams = LineStyleParams(
          width = c(Costs = 2),
          type = c(Revenue = "solid", Profit = "dashed")
        )
      )
    )

    print(PlotOption(chart))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-selective.R)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar'],
            'Revenue': [100, 125, 140],
            'Costs': [65, 70, 80],
            'Profit': [35, 55, 60],
        },
    )

    print(data)

    chart = pe.Lines(
        data=data,
        x='Month',
        y=['Revenue', 'Costs', 'Profit'],
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target=['Revenue', 'Costs', 'Profit'],
            LineStyleParams=pe.LineStyleParams(
                width={'Costs': 2},
                type={'Revenue': 'solid', 'Profit': 'dashed'},
            ),
        ),
    )

    print(pe.PlotOption(chart))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-selective.py)

## Vector single



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar"),
      Revenue = c(100, 125, 140),
      Costs = c(65, 70, 80),
      Profit = c(35, 55, 60)
    )

    print(data)

    chart <- Lines(
      data = data,
      x = "Month",
      y = c("Revenue", "Costs", "Profit")
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = "Revenue",
        LineStyleParams = LineStyleParams(
          width = 4
        )
      )
    )

    print(PlotOption(chart))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-single.R)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar'],
            'Revenue': [100, 125, 140],
            'Costs': [65, 70, 80],
            'Profit': [35, 55, 60],
        },
    )

    print(data)

    chart = pe.Lines(
        data=data,
        x='Month',
        y=['Revenue', 'Costs', 'Profit'],
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target='Revenue',
            LineStyleParams=pe.LineStyleParams(
                width=4,
            ),
        ),
    )

    print(pe.PlotOption(chart))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-single.py)

## Vector successive



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    data <- data.table(
      Month = c("Jan", "Feb", "Mar"),
      Revenue = c(100, 125, 140),
      Costs = c(65, 70, 80),
      Profit = c(35, 55, 60)
    )

    print(data)

    chart <- Lines(
      data = data,
      x = "Month",
      y = c("Revenue", "Costs", "Profit")
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = "Revenue",
        LineStyleParams = LineStyleParams(
          width = 4
        )
      )
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = "Costs",
        LineStyleParams = LineStyleParams(
          width = 2
        )
      )
    )

    chart <- Update(
      chart,
      SeriesParams = SeriesParams(
        target = "Costs",
        LineStyleParams = LineStyleParams(
          type = "dashed"
        )
      )
    )

    print(PlotOption(chart))
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-successive.R)

=== "Python"

    ```python
    import plotengine as pe

    import polars as pl

    from pathlib import Path

    from tempfile import TemporaryDirectory

    data = pl.DataFrame(
        {
            'Month': ['Jan', 'Feb', 'Mar'],
            'Revenue': [100, 125, 140],
            'Costs': [65, 70, 80],
            'Profit': [35, 55, 60],
        },
    )

    print(data)

    chart = pe.Lines(
        data=data,
        x='Month',
        y=['Revenue', 'Costs', 'Profit'],
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target='Revenue',
            LineStyleParams=pe.LineStyleParams(
                width=4,
            ),
        ),
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target='Costs',
            LineStyleParams=pe.LineStyleParams(
                width=2,
            ),
        ),
    )

    chart = pe.Update(
        chart,
        SeriesParams=pe.SeriesParams(
            target='Costs',
            LineStyleParams=pe.LineStyleParams(
                type='dashed',
            ),
        ),
    )

    print(pe.PlotOption(chart))
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/vector-successive.py)

## Theme, zoom, and a native legend gap

legend.itemGap and tooltip.confine are ECharts fields. Update then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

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

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      theme = "editorial",
      LegendParams = LegendParams(
        itemGap = 28
      ),
      TooltipParams = TooltipParams(
        confine = TRUE
      ),
      DataZoomParams = DataZoomParams(
        InsideZoomParams = InsideZoomParams(
          filterMode = "none"
        ),
        SliderZoomParams = SliderZoomParams(
          filterMode = "none",
          bottom = 38
        )
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings"))
    )

    chart <- Update(
      chart,
      LegendParams = LegendParams(
        show = TRUE,
        left = "center",
        top = NULL,
        bottom = 8,
        orient = "horizontal"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-advanced.R)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-advanced-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        theme='editorial',
        LegendParams=pe.LegendParams(
            itemGap=28,
        ),
        TooltipParams=pe.TooltipParams(
            confine=True,
        ),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                filterMode='none',
            ),
            SliderZoomParams=pe.SliderZoomParams(
                filterMode='none',
                bottom=38,
            ),
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
    )

    chart = pe.Update(
        chart,
        LegendParams=pe.LegendParams(
            show=True,
            left='center',
            top=None,
            bottom=8,
            orient='horizontal',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-advanced.py)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-advanced-python.png)

## Grouped series, stacked or layered



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      theme = "editorial",
      TitleParams = TitleParams(
        text = "By counter"
      ),
      LineStyleParams = LineStyleParams(
        width = 4
      ),
      smooth = TRUE
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-grouped-advanced.R)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-grouped-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        theme='editorial',
        TitleParams=pe.TitleParams(
            text='By counter',
        ),
        LineStyleParams=pe.LineStyleParams(
            width=4,
        ),
        smooth=True,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-grouped-advanced.py)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-grouped-advanced-python.png)

## Independent charts, one column



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid",
        columns = 1,
        gap = 12
      ),
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      theme = "aurora",
      DataZoomParams = DataZoomParams(
        InsideZoomParams = InsideZoomParams(
          filterMode = "none"
        ),
        SliderZoomParams = SliderZoomParams(
          filterMode = "none",
          bottom = 38
        )
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-facet-advanced.R)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-facet-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
            columns=1,
            gap=12,
        ),
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        theme='aurora',
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                filterMode='none',
            ),
            SliderZoomParams=pe.SliderZoomParams(
                filterMode='none',
                bottom=38,
            ),
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-facet-advanced.py)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-facet-advanced-python.png)

## Asymmetric responsive layout

The layout names are the group levels. At 700px the span clears and the three charts stack.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales_region <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jul", "Jul",
        "Jul", "Aug", "Aug", "Aug", "Sep", "Sep", "Sep", "Oct", "Oct", "Oct",
        "Nov", "Nov", "Nov", "Dec", "Dec", "Dec"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 16, 22, 14, 22, 26, 18, 28, 30, 21, 34, 33, 24, 40, 36, 27,
        46, 39, 30, 44, 38, 28, 36, 34, 22, 30, 31, 18, 24, 28, 15, 38, 35, 26
      )
    )

    print(sales_region)

    chart <- Lines(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      DisplayParams = DisplayParams(
        type = "grid",
        layout = c("Harbor Harbor", "Market Garden"),
        widths = c(2, 1),
        breakpoints = ComponentsParams(
          DisplayBreakpointParams(
            max_width = 700,
            layout = c("Harbor", "Market", "Garden")
          )
        )
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-display-layout.R)

    ![Asymmetric responsive layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-display-layout-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales_region = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jul', 'Jul', 'Jul', 'Aug', 'Aug', 'Aug', 'Sep', 'Sep', 'Sep',
                'Oct', 'Oct', 'Oct', 'Nov', 'Nov', 'Nov', 'Dec', 'Dec', 'Dec',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 16.0, 22.0, 14.0, 22.0, 26.0, 18.0, 28.0,
                30.0, 21.0, 34.0, 33.0, 24.0, 40.0, 36.0, 27.0, 46.0, 39.0,
                30.0, 44.0, 38.0, 28.0, 36.0, 34.0, 22.0, 30.0, 31.0, 18.0,
                24.0, 28.0, 15.0, 38.0, 35.0, 26.0,
            ],
        },
    )

    print(sales_region)

    chart = pe.Lines(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        DisplayParams=pe.DisplayParams(
            type='grid',
            layout=['Harbor Harbor', 'Market Garden'],
            widths=[2, 1],
            breakpoints=pe.ComponentsParams(
                pe.DisplayBreakpointParams(
                    max_width=700,
                    layout=['Harbor', 'Market', 'Garden'],
                ),
            ),
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-display-layout.py)

    ![Asymmetric responsive layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-display-layout-python.png)

## A second measure as a layer

A layer adds a measure. R refuses layers on a long grouped chart. Group the counters in the grouped example, or add the layer on one series as shown here.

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

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      layers = list(
        LineLayer(
          y = "plan",
          LineStyleParams = LineStyleParams(
            type = "dashed"
          ),
          name = "Plan"
        )
      ),
      TitleParams = TitleParams(
        text = "Takings and plan"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-layer.R)

    ![A second measure as a layer](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-layer-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        layers=[
            pe.LineLayer(
                y='plan',
                LineStyleParams=pe.LineStyleParams(
                    type='dashed',
                ),
                name='Plan',
            ),
        ],
        TitleParams=pe.TitleParams(
            text='Takings and plan',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-layer.py)

    ![A second measure as a layer](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-layer-python.png)

## Emphasize values that differ from the previous state

emphasize='change' rings a point whose supplied value differs from the previous state in that scenario. The ring is display-only.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    panel <- data.table(
      month = c(
        "Jan", "Jan", "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr",
        "Apr", "Apr", "May", "May", "May", "Jun", "Jun", "Jun", "Jan", "Jan",
        "Jan", "Feb", "Feb", "Feb", "Mar", "Mar", "Mar", "Apr", "Apr", "Apr",
        "May", "May", "May", "Jun", "Jun", "Jun"
      ),
      region = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden", "Harbor", "Market", "Garden", "Harbor", "Market", "Garden",
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden", "Harbor", "Market",
        "Garden"
      ),
      amount = c(
        18, 24, 12, 22, 26, 16, 28, 30, 20, 34, 33, 24, 40, 36, 27, 36, 34, 22,
        21, 27, 15, 26, 29, 19, 33, 34, 23, 39, 37, 28, 46, 40, 31, 41, 38, 26
      ),
      plan = c(
        20, 25, 14, 23, 27, 17, 27, 29, 19, 32, 32, 23, 38, 35, 26, 37, 35, 24,
        22, 26, 16, 25, 28, 18, 31, 33, 22, 36, 35, 26, 42, 38, 29, 40, 37, 27
      ),
      scenario = c(
        "base", "base", "base", "base", "base", "base", "base", "base", "base",
        "base", "base", "base", "base", "base", "base", "base", "base", "base",
        "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt",
        "alt", "alt", "alt", "alt", "alt", "alt", "alt", "alt"
      )
    )

    print(panel)

    chart <- World(
      panel,
      time = "month",
      keys = "region",
      interval = 1000,
      scenario = "scenario",
      views = list(
        Lines(
          data = panel,
          x = "region",
          y = "amount",
          TitleParams = TitleParams(
            text = "Takings"
          )
        )
      ),
      columns = 1
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/evolution-advanced.R)

    ![Emphasize values that differ from the previous state](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/evolution-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    panel = pl.DataFrame(
        {
            'month': [
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
                'Jan', 'Jan', 'Jan', 'Feb', 'Feb', 'Feb', 'Mar', 'Mar', 'Mar',
                'Apr', 'Apr', 'Apr', 'May', 'May', 'May', 'Jun', 'Jun', 'Jun',
            ],
            'region': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'amount': [
                18.0, 24.0, 12.0, 22.0, 26.0, 16.0, 28.0, 30.0, 20.0, 34.0,
                33.0, 24.0, 40.0, 36.0, 27.0, 36.0, 34.0, 22.0, 21.0, 27.0,
                15.0, 26.0, 29.0, 19.0, 33.0, 34.0, 23.0, 39.0, 37.0, 28.0,
                46.0, 40.0, 31.0, 41.0, 38.0, 26.0,
            ],
            'plan': [
                20.0, 25.0, 14.0, 23.0, 27.0, 17.0, 27.0, 29.0, 19.0, 32.0,
                32.0, 23.0, 38.0, 35.0, 26.0, 37.0, 35.0, 24.0, 22.0, 26.0,
                16.0, 25.0, 28.0, 18.0, 31.0, 33.0, 22.0, 36.0, 35.0, 26.0,
                42.0, 38.0, 29.0, 40.0, 37.0, 27.0,
            ],
            'scenario': [
                'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
                'base', 'base', 'base', 'base', 'base', 'base', 'base', 'base',
                'base', 'base', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
                'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt', 'alt',
                'alt', 'alt', 'alt',
            ],
        },
    )

    print(panel)

    chart = pe.World(
        panel,
        time='month',
        keys='region',
        interval=1000,
        emphasize='change',
        scenario='scenario',
        views=[
            pe.Lines(
                data=panel,
                x='region',
                y='amount',
                TitleParams=pe.TitleParams(
                    text='Takings',
                ),
            ),
        ],
        columns=1,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/evolution-advanced.py)

    ![Emphasize values that differ from the previous state](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/evolution-advanced-python.png)

## Stack the same two charts

Update(board, layout=..., widths=None) in Python, or widths=NULL in R, replaces the retained placement with two rows and clears the previous column-width weights. This example edits a retained Display; it does not open a browser session or demonstrate live relayout.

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

    board <- Display(
      list(
        main = Lines(
          sales,
          x = "month",
          y = "amount"
        ),
        side = Bars(
          sales,
          x = "month",
          y = "plan"
        )
      ),
      layout = c("main main side"),
      widths = c(1, 1, 1)
    )

    chart <- Update(
      board,
      layout = c("main", "side"),
      widths = NULL
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/display-relayout.R)

    ![Stack the same two charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/display-relayout-r.png)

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

    board = pe.Display(
        {
            'main': pe.Lines(
                sales,
                x='month',
                y='amount',
            ),
            'side': pe.Bars(
                sales,
                x='month',
                y='plan',
            ),
        },
        layout=['main main side'],
        widths=[1, 1, 1],
    )

    chart = pe.Update(
        board,
        layout=['main', 'side'],
        widths=None,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/display-relayout.py)

    ![Stack the same two charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/display-relayout-python.png)

## Tabs, then edit one view

Python targets the stable panel title; R Update selects the corresponding panel with one-based view=1. Both edit the existing composed chart.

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

    chart <- Display(
      list(
        Takings = Lines(
          sales,
          x = "month",
          y = "amount"
        ),
        Plan = Bars(
          sales,
          x = "month",
          y = "plan"
        )
      ),
      kind = "tabs"
    )

    chart <- Update(
      chart,
      view = 1,
      AxisParams = AxisParams(axis = "y", name = "Takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tabs-advanced.R)

    ![Tabs, then edit one view](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tabs-advanced-r.png)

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

    chart = pe.Display(
        {
            'Takings': pe.Lines(
                sales,
                x='month',
                y='amount',
            ),
            'Plan': pe.Bars(
                sales,
                x='month',
                y='plan',
            ),
        },
        kind='tabs',
    )

    chart = pe.Update(
        chart,
        view='Takings',
        AxisParams=pe.AxisParams(axis='y', name='Takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tabs-advanced.py)

    ![Tabs, then edit one view](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tabs-advanced-python.png)

## Create, configure zoom, save, reopen, edit, and export

The examples retain month keys, configure zoom and axes with Update, then Save, Open, edit the reopened title, and Export browser HTML. They do not issue a programmatic selection command. The archive remains editable; HTML is a rendered snapshot.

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

    chart <- Lines(
      sales,
      x = "month",
      y = "amount",
      keys = "month"
    )

    chart <- Update(
      chart,
      TitleParams = TitleParams(
        text = "Revised takings"
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings")),
      DataZoomParams = DataZoomParams(
        InsideZoomParams = InsideZoomParams(
          start = 0,
          end = 60
        ),
        SliderZoomParams = SliderZoomParams(
          start = 0,
          end = 60
        )
      )
    )

    folder <- tempfile()

    dir.create(
      folder
    )

    archive <- file.path(
      folder,
      "amounts.rds"
    )

    Save(
      chart,
      archive
    )

    chart <- Open(
      archive
    )

    chart <- Update(
      chart,
      TitleParams = TitleParams(
        text = "After reopen"
      )
    )

    Export(
      chart,
      file.path(
        folder,
        "amounts"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lifecycle.R)

    ![Create, configure zoom, save, reopen, edit, and export](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lifecycle-r.png)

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

    import tempfile

    from pathlib import Path

    chart = pe.Lines(
        sales,
        x='month',
        y='amount',
        keys='month',
    )

    chart = pe.Update(
        chart,
        TitleParams=pe.TitleParams(
            text='Revised takings',
        ),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                start=0,
                end=60,
            ),
            SliderZoomParams=pe.SliderZoomParams(
                start=0,
                end=60,
            ),
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Month', 'Takings']),
    )

    folder = Path(
        tempfile.mkdtemp(),
    )

    pe.Save(
        chart,
        folder / 'amounts.json',
    )

    chart = pe.Open(
        folder / 'amounts.json',
    )

    chart = pe.Update(
        chart,
        TitleParams=pe.TitleParams(
            text='After reopen',
        ),
    )

    pe.Export(
        chart,
        folder / 'amounts',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lifecycle.py)

    ![Create, configure zoom, save, reopen, edit, and export](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lifecycle-python.png)

## Native legend gap, then a retained legend move

legend.itemGap and tooltip.confine are ECharts fields. The legend move afterwards does not rebuild the line.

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

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      LegendParams = LegendParams(
        itemGap = 28
      ),
      TooltipParams = TooltipParams(
        confine = TRUE
      )
    )

    chart <- Update(
      chart,
      LegendParams = LegendParams(
        show = TRUE,
        left = "center",
        top = NULL,
        bottom = 8,
        orient = "horizontal"
      ),
      DataZoomParams = DataZoomParams(
        InsideZoomParams = InsideZoomParams(
          filterMode = "none"
        ),
        SliderZoomParams = SliderZoomParams(
          filterMode = "none",
          bottom = 38
        )
      ),
      AxisParams = AxisParams(axis = "y", name = "Takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/api-level-native.R)

    ![Native legend gap, then a retained legend move](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/api-level-native-r.png)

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

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        LegendParams=pe.LegendParams(
            itemGap=28,
        ),
        TooltipParams=pe.TooltipParams(
            confine=True,
        ),
    )

    chart = pe.Update(
        chart,
        LegendParams=pe.LegendParams(
            show=True,
            left='center',
            top=None,
            bottom=8,
            orient='horizontal',
        ),
        DataZoomParams=pe.DataZoomParams(
            InsideZoomParams=pe.InsideZoomParams(
                filterMode='none',
            ),
            SliderZoomParams=pe.SliderZoomParams(
                filterMode='none',
                bottom=38,
            ),
        ),
        AxisParams=pe.AxisParams(axis='y', name='Takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/api-level-native.py)

    ![Native legend gap, then a retained legend move](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/api-level-native-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    sales <- data.table(
      month=c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"),
      amount=c(42,39,48,55,61,68,74,71,63,58,52,70),
      plan=c(44,44,50,54,60,66,70,70,64,58,54,66)
    )
    print(sales)
    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      theme = "editorial"
    )

    print(formals(Lines))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Counter takings", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/lines.R)

    ![Lines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/lines-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    sales = pl.DataFrame({
        "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
        "amount": [42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0, 52.0, 70.0],
        "plan": [44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0, 54.0, 66.0],
    })
    print(sales)
    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        theme='editorial',
    )

    import inspect
    print(inspect.signature(pe.Lines))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Counter takings', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/lines.py)

    ![Lines](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/lines-customized-python.png)
