# light-contrast

Use `contrast-light` in R and Python.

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
      "contrast-light"
    )

    print(theme)

    main <- Areas(
      sales,
      x = "month",
      y = c("amount", "plan"),
      theme = theme,
      height = 460
    )

    bars <- Bars(
      sales,
      x = "month",
      y = "amount",
      theme = theme,
      height = 460
    )

    points <- Points(
      sales,
      x = "amount",
      y = "plan",
      theme = theme,
      height = 460
    )

    chart <- Display(
      list(
        main = main,
        bars = bars,
        points = points
      ),
      layout = c("main main", "bars points"),
      breakpoints = ComponentsParams(
        DisplayBreakpointParams(
          max_width = 700L,
          layout = c("main", "bars", "points")
        )
      ),
      row_height = 460
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/theme-contrast-light.R)

    ![Theme contrast light](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/theme-contrast-light-r.png)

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
        'contrast-light',
    )

    print(theme.inspect())

    main = pe.Areas(
        sales,
        x='month',
        y=['amount', 'plan'],
        theme=theme,
        height=460,
    )

    bars = pe.Bars(
        sales,
        x='month',
        y='amount',
        theme=theme,
        height=460,
    )

    points = pe.Points(
        sales,
        x='amount',
        y='plan',
        theme=theme,
        height=460,
    )

    chart = pe.Display(
        {'main': main, 'bars': bars, 'points': points},
        layout=['main main', 'bars points'],
        breakpoints=pe.ComponentsParams(
            pe.DisplayBreakpointParams(
                max_width=700,
                layout=['main', 'bars', 'points'],
            ),
        ),
        row_height=460,
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/theme-contrast-light.py)

    ![Theme contrast light](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/theme-contrast-light-python.png)
