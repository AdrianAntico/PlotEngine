# Bars

Bars keep the supplied category order. Nothing is ranked unless you order the rows.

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

    chart <- Bars(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(text = "Counter takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-single-minimal.R)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-single-minimal-r.png)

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

    chart = pe.Bars(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(text='Counter takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-single-minimal.py)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-single-minimal-python.png)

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

    chart <- Bars(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      TitleParams = TitleParams(text = "By counter")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-grouped-minimal.R)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-grouped-minimal-r.png)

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

    chart = pe.Bars(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        TitleParams=pe.TitleParams(text='By counter'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-grouped-minimal.py)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-grouped-minimal-python.png)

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

    chart <- Bars(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-facet-minimal.R)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-facet-minimal-r.png)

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

    chart = pe.Bars(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-facet-minimal.py)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-facet-minimal-python.png)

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

    chart <- Bars(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-single-common.R)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-single-common-r.png)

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

    chart = pe.Bars(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-single-common.py)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-single-common-python.png)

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

    chart <- Bars(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-grouped-common.R)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-grouped-common-r.png)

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

    chart = pe.Bars(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-grouped-common.py)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-grouped-common-python.png)

## Two columns of independent charts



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

    chart <- Bars(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid",
        columns = 2
      ),
      TitleParams = TitleParams(
        text = "Counter takings"
      ),
      AxisParams = AxisParams(axis = "y", name = "Takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-facet-common.R)

    ![Two columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-facet-common-r.png)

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

    chart = pe.Bars(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
            columns=2,
        ),
        TitleParams=pe.TitleParams(
            text='Counter takings',
        ),
        AxisParams=pe.AxisParams(axis='y', name='Takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-facet-common.py)

    ![Two columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-facet-common-python.png)

## A bar player with a slower interval



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    evo <- data.table(
      t = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3),
      id = c(
        "Harbor", "Market", "Garden", "Harbor", "Market", "Garden", "Harbor",
        "Market", "Garden", "Harbor", "Market", "Garden"
      ),
      x = c(1, 2, 3, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6),
      y = c(12, 18, 9, 20, 16, 14, 28, 22, 18, 24, 30, 21)
    )

    print(evo)

    chart <- World(
      evo,
      time = "t",
      keys = "id",
      interval = 1500,
      views = list(
        Bars(
          data = evo,
          x = "x",
          y = "y",
          TitleParams = TitleParams(
            text = "States"
          )
        )
      ),
      columns = 1
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/evolution-common.R)

    ![A bar player with a slower interval](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/evolution-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    evo = pl.DataFrame(
        {
            't': [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
            'id': [
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
                'Harbor', 'Market', 'Garden', 'Harbor', 'Market', 'Garden',
            ],
            'x': [1.0, 2.0, 3.0, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6],
            'y': [
                12.0, 18.0, 9.0, 20.0, 16.0, 14.0, 28.0, 22.0, 18.0, 24.0,
                30.0, 21.0,
            ],
        },
    )

    print(evo)

    chart = pe.World(
        evo,
        time='t',
        keys='id',
        interval=1500,
        emphasize='none',
        views=[
            pe.Bars(
                data=evo,
                x='x',
                y='y',
                TitleParams=pe.TitleParams(
                    text='States',
                ),
            ),
        ],
        columns=1,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/evolution-common.py)

    ![A bar player with a slower interval](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/evolution-common-python.png)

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

    chart <- Bars(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-single-advanced.R)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-single-advanced-r.png)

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

    chart = pe.Bars(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-single-advanced.py)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-single-advanced-python.png)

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

    chart <- Bars(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      TitleParams = TitleParams(
        text = "Stacked counters"
      ),
      theme = "ink",
      SeriesParams = SeriesParams(stack = "total")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-grouped-advanced.R)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-grouped-advanced-r.png)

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

    chart = pe.Bars(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        TitleParams=pe.TitleParams(
            text='Stacked counters',
        ),
        theme='ink',
        SeriesParams=pe.SeriesParams(stack='total'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-grouped-advanced.py)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-grouped-advanced-python.png)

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

    chart <- Bars(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-facet-advanced.R)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-facet-advanced-r.png)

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

    chart = pe.Bars(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/bars-facet-advanced.py)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/bars-facet-advanced-python.png)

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
    chart <- Bars(
      data = sales,
      x = "month",
      y = "amount",
      theme = "editorial"
    )

    print(formals(Bars))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Counter takings", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/bars.R)

    ![Bars](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/bars-customized-r.png)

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
    chart = pe.Bars(
        data=sales,
        x='month',
        y='amount',
        theme='editorial',
    )

    import inspect
    print(inspect.signature(pe.Bars))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Counter takings', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/bars.py)

    ![Bars](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/bars-customized-python.png)
