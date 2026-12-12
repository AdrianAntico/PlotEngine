# Points

Points plot supplied coordinates. The examples use group for series colors and the ordinary symbolSize value for marker sizing; no score is estimated.

## Single series, minimal



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      TitleParams = TitleParams(text = "Tickets and plan")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-single-minimal.R)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-single-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        TitleParams=pe.TitleParams(text='Tickets and plan'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-single-minimal.py)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-single-minimal-python.png)

## Grouped series, minimal



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      TitleParams = TitleParams(text = "By counter")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-grouped-minimal.R)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-grouped-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        TitleParams=pe.TitleParams(text='By counter'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-grouped-minimal.py)

    ![Grouped series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-grouped-minimal-python.png)

## One chart per counter

group names the column. DisplayParams=DisplayParams(type="grid") builds one independent chart per observed level. It does not aggregate. The container identifies each group outside the plot; authored titles and subtitles remain separate.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid"
      ),
      TitleParams = TitleParams(text = "Tickets and plan")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-facet-minimal.R)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-facet-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
        TitleParams=pe.TitleParams(text='Tickets and plan'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-facet-minimal.py)

    ![One chart per counter](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-facet-minimal-python.png)

## Supplied states

t is the supplied state, 0 through 3. id is Harbor, Market, or Garden. x and y are the supplied position in that state. The player does not insert a state between them.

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
      interval = 1000,
      views = list(
        Points(
          data = evo,
          x = "x",
          y = "y",
          TitleParams = TitleParams(text = "Counter positions")
        )
      ),
      columns = 1
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/evolution-minimal.R)

    ![Supplied states](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/evolution-minimal-r.png)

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
        interval=1000,
        emphasize='none',
        views=[
            pe.Points(
                data=evo,
                x='x',
                y='y',
                TitleParams=pe.TitleParams(text='Counter positions'),
            ),
        ],
        columns=1,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/evolution-minimal.py)

    ![Supplied states](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/evolution-minimal-python.png)

## Single series, labeled

Changed public contract: column-driven color_by/size_by are not exposed by the replacement Points API. This example uses explicit grouping for color and a supplied fixed marker size; it does not claim data-driven size equivalence.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      SeriesParams = SeriesParams(symbolSize = 16),
      TitleParams = TitleParams(
        text = "Tickets and plan"
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Ticket", "Plan"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-single-common.R)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-single-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        SeriesParams=pe.SeriesParams(symbolSize=16),
        TitleParams=pe.TitleParams(
            text='Tickets and plan',
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Ticket', 'Plan']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-single-common.py)

    ![Single series, labeled](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-single-common-python.png)

## Several measures, or a grouped legend

Python accepts several y columns in one argument. The R call uses the same y vector when the constructor does.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      TitleParams = TitleParams(
        text = "By counter"
      ),
      LegendParams = LegendParams(
        show = TRUE,
        left = "right",
        top = "middle",
        orient = "vertical"
      ),
      SeriesParams = SeriesParams(symbolSize = 16)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-grouped-common.R)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-grouped-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        TitleParams=pe.TitleParams(
            text='By counter',
        ),
        LegendParams=pe.LegendParams(
            show=True,
            left='right',
            top='middle',
            orient='vertical',
        ),
        SeriesParams=pe.SeriesParams(symbolSize=16),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-grouped-common.py)

    ![Several measures, or a grouped legend](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-grouped-common-python.png)

## Two columns of independent charts



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid",
        columns = 2
      ),
      TitleParams = TitleParams(
        text = "Tickets and plan"
      ),
      AxisParams = AxisParams(axis = "y", name = "Plan")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-facet-common.R)

    ![Two columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-facet-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
            columns=2,
        ),
        TitleParams=pe.TitleParams(
            text='Tickets and plan',
        ),
        AxisParams=pe.AxisParams(axis='y', name='Plan'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-facet-common.py)

    ![Two columns of independent charts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-facet-common-python.png)

## Theme, zoom, and a native legend gap

legend.itemGap and tooltip.confine are ECharts fields. Update then moves the legend on the retained chart. An omitted theme is already nocturne; editorial is an explicit registry theme.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      TitleParams = TitleParams(
        text = "Tickets and plan"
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
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Ticket", "Plan"))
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-single-advanced.R)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-single-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        TitleParams=pe.TitleParams(
            text='Tickets and plan',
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
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Ticket', 'Plan']),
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-single-advanced.py)

    ![Theme, zoom, and a native legend gap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-single-advanced-python.png)

## Grouped series, stacked or layered



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      TitleParams = TitleParams(
        text = "By counter"
      ),
      theme = "editorial",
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-grouped-advanced.R)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-grouped-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        TitleParams=pe.TitleParams(
            text='By counter',
        ),
        theme='editorial',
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-grouped-advanced.py)

    ![Grouped series, stacked or layered](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-grouped-advanced-python.png)

## Independent charts, one column



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    orders <- data.table(
      region = c(
        "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor",
        "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market",
        "Market", "Market", "Market", "Market", "Market", "Market", "Garden",
        "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden",
        "Garden", "Garden"
      ),
      amount = c(
        22, 28, 31, 35, 18, 40, 26, 33, 29, 37, 30, 34, 27, 41, 25, 36, 32, 38,
        23, 45, 14, 19, 16, 22, 12, 25, 18, 21, 15, 27
      ),
      plan = c(
        24, 26, 30, 33, 22, 36, 28, 31, 27, 34, 32, 33, 29, 37, 28, 35, 30, 36,
        26, 40, 18, 20, 17, 21, 15, 23, 19, 22, 16, 24
      )
    )

    print(orders)

    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      group = "region",
      DisplayParams = DisplayParams(
        type = "grid",
        columns = 1,
        gap = 12
      ),
      TitleParams = TitleParams(
        text = "Tickets and plan"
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

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-facet-advanced.R)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-facet-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    orders = pl.DataFrame(
        {
            'region': [
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Harbor',
                'Harbor', 'Harbor', 'Harbor', 'Harbor', 'Market', 'Market',
                'Market', 'Market', 'Market', 'Market', 'Market', 'Market',
                'Market', 'Market', 'Garden', 'Garden', 'Garden', 'Garden',
                'Garden', 'Garden', 'Garden', 'Garden', 'Garden', 'Garden',
            ],
            'amount': [
                22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0,
                30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0,
                14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0,
            ],
            'plan': [
                24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0,
                32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0,
                18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0,
            ],
        },
    )

    print(orders)

    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        group='region',
        DisplayParams=pe.DisplayParams(
            type='grid',
            columns=1,
            gap=12,
        ),
        TitleParams=pe.TitleParams(
            text='Tickets and plan',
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

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/points-facet-advanced.py)

    ![Independent charts, one column](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/points-facet-advanced-python.png)

## A guide on a numeric view

The guide reads the first supplied observation of each state. It does not add a state.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    guide_frame <- data.table(
      t = c(1, 2, 3),
      id = c("a", "a", "a"),
      x = c(0, 1, 2),
      y = c(3, 5, 4),
      heading = c("Open", "Next", "Later"),
      note = c("Start", "Middle", "Close"),
      xmin = c(0, 0, 0),
      xmax = c(3, 3, 3),
      ymin = c(0, 0, 0),
      ymax = c(8, 8, 8),
      px = c(0, 1, 2),
      py = c(3, 5, 4),
      plabel = c("A", "A", "A")
    )

    print(guide_frame)

    chart <- World(
      guide_frame,
      time = "t",
      keys = "id",
      GuideParams = GuideParams(
        heading = "heading",
        text = "note",
        xlim = c("xmin", "xmax"),
        ylim = c("ymin", "ymax"),
        point = c("px", "py", "plabel")
      ),
      views = list(
        Points(
          data = guide_frame,
          x = "x",
          y = "y",
          TitleParams = TitleParams(
            text = "Position"
          )
        )
      ),
      columns = 1
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/world-advanced.R)

    ![A guide on a numeric view](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/world-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    guide_frame = pl.DataFrame(
        {
            't': [1, 2, 3],
            'id': ['a', 'a', 'a'],
            'x': [0.0, 1.0, 2.0],
            'y': [3.0, 5.0, 4.0],
            'heading': ['Open', 'Next', 'Later'],
            'note': ['Start', 'Middle', 'Close'],
            'xmin': [0.0, 0.0, 0.0],
            'xmax': [3.0, 3.0, 3.0],
            'ymin': [0.0, 0.0, 0.0],
            'ymax': [8.0, 8.0, 8.0],
            'px': [0.0, 1.0, 2.0],
            'py': [3.0, 5.0, 4.0],
            'plabel': ['A', 'A', 'A'],
        },
    )

    print(guide_frame)

    chart = pe.World(
        guide_frame,
        time='t',
        keys='id',
        GuideParams=pe.GuideParams(
            heading='heading',
            text='note',
            xlim=['xmin', 'xmax'],
            ylim=['ymin', 'ymax'],
            point=['px', 'py', 'plabel'],
        ),
        views=[
            pe.Points(
                data=guide_frame,
                x='x',
                y='y',
                TitleParams=pe.TitleParams(
                    text='Position',
                ),
            ),
        ],
        columns=1,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/world-advanced.py)

    ![A guide on a numeric view](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/world-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    orders <- data.table(
      region=c("Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Harbor","Market","Market","Market","Market","Market","Market","Market","Market","Market","Market","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden","Garden"),
      amount=c(22,28,31,35,18,40,26,33,29,37,30,34,27,41,25,36,32,38,23,45,14,19,16,22,12,25,18,21,15,27),
      plan=c(24,26,30,33,22,36,28,31,27,34,32,33,29,37,28,35,30,36,26,40,18,20,17,21,15,23,19,22,16,24)
    )
    print(orders)
    chart <- Points(
      data = orders,
      x = "amount",
      y = "plan",
      theme = "studio"
    )

    print(formals(Points))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Tickets and plan", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/points.R)

    ![Points](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/points-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    orders = pl.DataFrame({
        "region": ["Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Harbor", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Market", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden", "Garden"],
        "amount": [22.0, 28.0, 31.0, 35.0, 18.0, 40.0, 26.0, 33.0, 29.0, 37.0, 30.0, 34.0, 27.0, 41.0, 25.0, 36.0, 32.0, 38.0, 23.0, 45.0, 14.0, 19.0, 16.0, 22.0, 12.0, 25.0, 18.0, 21.0, 15.0, 27.0],
        "plan": [24.0, 26.0, 30.0, 33.0, 22.0, 36.0, 28.0, 31.0, 27.0, 34.0, 32.0, 33.0, 29.0, 37.0, 28.0, 35.0, 30.0, 36.0, 26.0, 40.0, 18.0, 20.0, 17.0, 21.0, 15.0, 23.0, 19.0, 22.0, 16.0, 24.0],
    })
    print(orders)
    chart = pe.Points(
        data=orders,
        x='amount',
        y='plan',
        theme='studio',
    )

    import inspect
    print(inspect.signature(pe.Points))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Tickets and plan', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/points.py)

    ![Points](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/points-customized-python.png)
