# Calendar

Each row is one supplied day and one supplied value. Missing days stay missing. They are not filled with zero. The range must contain every supplied day.

## Supplied days



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    calendar_days <- data.table(
      day = c(
        "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
        "2026-01-27"
      ),
      n = c(12, 18, 9, 22, 15, 11)
    )

    print(calendar_days)

    chart <- Calendar(
      data = calendar_days,
      date = "day",
      value = "n",
      TitleParams = TitleParams(text = "January")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/calendar-minimal.R)

    ![Supplied days](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/calendar-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    calendar_days = pl.DataFrame(
        {
            'day': [
                '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
                '2026-01-20', '2026-01-27',
            ],
            'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
        },
    )

    print(calendar_days)

    chart = pe.Calendar(
        data=calendar_days,
        date='day',
        value='n',
        TitleParams=pe.TitleParams(text='January'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/calendar-minimal.py)

    ![Supplied days](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/calendar-minimal-python.png)

## An explicit month

date_range is the display window. Days outside it are refused. Days inside it that have no row stay empty.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    calendar_days <- data.table(
      day = c(
        "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
        "2026-01-27"
      ),
      n = c(12, 18, 9, 22, 15, 11)
    )

    print(calendar_days)

    chart <- Calendar(
      data = calendar_days,
      date = "day",
      value = "n",
      date_range = c("2026-01-01", "2026-01-31"),
      TitleParams = TitleParams(
        text = "January"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/calendar-common.R)

    ![An explicit month](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/calendar-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    calendar_days = pl.DataFrame(
        {
            'day': [
                '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
                '2026-01-20', '2026-01-27',
            ],
            'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
        },
    )

    print(calendar_days)

    chart = pe.Calendar(
        data=calendar_days,
        date='day',
        value='n',
        date_range=['2026-01-01', '2026-01-31'],
        TitleParams=pe.TitleParams(
            text='January',
        ),
        theme='editorial',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/calendar-common.py)

    ![An explicit month](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/calendar-common-python.png)

## A native cell size

ECharts resolves fixed opposite edges before cellSize. Clear the generated right/bottom and width/height constraints to author actual 18-pixel cells; the supplied dates and values stay unchanged.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    calendar_days <- data.table(
      day = c(
        "2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20",
        "2026-01-27"
      ),
      n = c(12, 18, 9, 22, 15, 11)
    )

    print(calendar_days)

    chart <- Calendar(
      data = calendar_days,
      date = "day",
      value = "n",
      TitleParams = TitleParams(
        text = "January"
      ),
      CalendarParams = CalendarParams(
        cellSize = c(18, 18),
        right = NULL,
        bottom = NULL,
        width = NULL,
        height = NULL
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/calendar-advanced.R)

    ![A native cell size](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/calendar-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    calendar_days = pl.DataFrame(
        {
            'day': [
                '2026-01-02', '2026-01-05', '2026-01-09', '2026-01-14',
                '2026-01-20', '2026-01-27',
            ],
            'n': [12.0, 18.0, 9.0, 22.0, 15.0, 11.0],
        },
    )

    print(calendar_days)

    chart = pe.Calendar(
        data=calendar_days,
        date='day',
        value='n',
        TitleParams=pe.TitleParams(
            text='January',
        ),
        CalendarParams=pe.CalendarParams(
            cellSize=[18, 18],
            right=None,
            bottom=None,
            width=None,
            height=None,
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/calendar-advanced.py)

    ![A native cell size](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/calendar-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    calendar_days <- data.table(
      day=c("2026-01-02","2026-01-05","2026-01-09","2026-01-14","2026-01-20","2026-01-27"),
      n=c(12,18,9,22,15,11)
    )
    print(calendar_days)
    chart <- Calendar(
      data = calendar_days,
      date = "day",
      value = "n",
      theme = "copper"
    )

    print(formals(Calendar))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "January", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/calendar.R)

    ![Calendar](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/calendar-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    calendar_days = pl.DataFrame({"day": ["2026-01-02", "2026-01-05", "2026-01-09", "2026-01-14", "2026-01-20", "2026-01-27"], "n": [12.0, 18.0, 9.0, 22.0, 15.0, 11.0]})
    print(calendar_days)
    chart = pe.Calendar(
        data=calendar_days,
        date='day',
        value='n',
        theme='copper',
    )

    import inspect
    print(inspect.signature(pe.Calendar))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='January', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/calendar.py)

    ![Calendar](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/calendar-customized-python.png)
