# Areas

An area is a line with a fill. The y values stay the values you supplied.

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

    chart <- Areas(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(text = "Counter takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-single-minimal.R)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-single-minimal-r.png)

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

    chart = pe.Areas(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(text='Counter takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-single-minimal.py)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-single-minimal-python.png)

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

    chart <- Areas(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      TitleParams = TitleParams(text = "By counter")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-grouped-minimal.R)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-grouped-minimal-r.png)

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

    chart = pe.Areas(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        TitleParams=pe.TitleParams(text='By counter'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-grouped-minimal.py)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-grouped-minimal-python.png)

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

    chart <- Areas(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-facet-minimal.R)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-facet-minimal-r.png)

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

    chart = pe.Areas(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-facet-minimal.py)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-facet-minimal-python.png)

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

    chart <- Areas(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-single-common.R)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-single-common-r.png)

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

    chart = pe.Areas(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-single-common.py)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-single-common-python.png)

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

    chart <- Areas(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-grouped-common.R)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-grouped-common-r.png)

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

    chart = pe.Areas(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-grouped-common.py)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-grouped-common-python.png)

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

    chart <- Areas(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-facet-common.R)

    ![Two columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-facet-common-r.png)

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

    chart = pe.Areas(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-facet-common.py)

    ![Two columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-facet-common-python.png)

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

    chart <- Areas(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-single-advanced.R)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-single-advanced-r.png)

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

    chart = pe.Areas(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-single-advanced.py)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-single-advanced-python.png)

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

    chart <- Areas(
      data = sales_region,
      x = "month",
      y = "amount",
      group = "region",
      TitleParams = TitleParams(
        text = "Stacked counters"
      ),
      theme = "ink",
      SeriesParams = SeriesParams(stack = "total"),
      AreaStyleParams = AreaStyleParams(
        opacity = 0.45
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-grouped-advanced.R)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-grouped-advanced-r.png)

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

    chart = pe.Areas(
        data=sales_region,
        x='month',
        y='amount',
        group='region',
        TitleParams=pe.TitleParams(
            text='Stacked counters',
        ),
        theme='ink',
        SeriesParams=pe.SeriesParams(stack='total'),
        AreaStyleParams=pe.AreaStyleParams(
            opacity=0.45,
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-grouped-advanced.py)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-grouped-advanced-python.png)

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

    chart <- Areas(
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-facet-advanced.R)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-facet-advanced-r.png)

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

    chart = pe.Areas(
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/areas-facet-advanced.py)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/areas-facet-advanced-python.png)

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
    chart <- Areas(
      data = sales,
      x = "month",
      y = "amount",
      theme = "nocturne"
    )

    print(formals(Areas))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Counter takings", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/areas.R)

    ![Areas](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/areas-customized-r.png)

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
    chart = pe.Areas(
        data=sales,
        x='month',
        y='amount',
        theme='nocturne',
    )

    import inspect
    print(inspect.signature(pe.Areas))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Counter takings', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/areas.py)

    ![Areas](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/areas-customized-python.png)
