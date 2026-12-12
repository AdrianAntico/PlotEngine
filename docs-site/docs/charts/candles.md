# Candles

Each category has one open, close, low, and high. The chart does not repair an incomplete session.

## Supplied sessions



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    candles <- data.table(
      day = c(
        "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
        "d11", "d12"
      ),
      open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
      close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
      low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
      high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
    )

    print(candles)

    chart <- Candles(
      data = candles,
      x = "day",
      TitleParams = TitleParams(text = "Sessions")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/candles-minimal.R)

    ![Supplied sessions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/candles-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    candles = pl.DataFrame(
        {
            'day': [
                'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
                'd10', 'd11', 'd12',
            ],
            'open': [
                10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
                13.6, 15.0,
            ],
            'close': [
                11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
                15.0, 14.4,
            ],
            'low': [
                9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
                13.4, 14.0,
            ],
            'high': [
                12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
                15.4, 15.6,
            ],
        },
    )

    print(candles)

    chart = pe.Candles(
        data=candles,
        x='day',
        TitleParams=pe.TitleParams(text='Sessions'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/candles-minimal.py)

    ![Supplied sessions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/candles-minimal-python.png)

## Named axis



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    candles <- data.table(
      day = c(
        "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
        "d11", "d12"
      ),
      open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
      close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
      low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
      high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
    )

    print(candles)

    chart <- Update(
      Candles(
        data = candles,
        x = "day",
        TitleParams = TitleParams(
          text = "Sessions"
        )
      ),
      AxisParams = AxisParams(axis = "y", name = "Price")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/candles-common.R)

    ![Named axis](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/candles-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    candles = pl.DataFrame(
        {
            'day': [
                'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
                'd10', 'd11', 'd12',
            ],
            'open': [
                10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
                13.6, 15.0,
            ],
            'close': [
                11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
                15.0, 14.4,
            ],
            'low': [
                9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
                13.4, 14.0,
            ],
            'high': [
                12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
                15.4, 15.6,
            ],
        },
    )

    print(candles)

    chart = pe.Update(
        pe.Candles(
            data=candles,
            x='day',
            TitleParams=pe.TitleParams(
                text='Sessions',
            ),
        ),
        AxisParams=pe.AxisParams(axis='y', name='Price'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/candles-common.py)

    ![Named axis](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/candles-common-python.png)

## One panel per book

Each book keeps its own open, close, low, and high. A repeated day inside one book is still refused.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    candles_book <- data.table(
      day = c(
        "d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10",
        "d11", "d12", "d13", "d14", "d15", "d16"
      ),
      open = c(
        10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4,
        14.8, 15.2, 14.6
      ),
      close = c(
        11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4, 14.8,
        15.2, 14.6, 15.4
      ),
      low = c(
        9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14, 14.1,
        14.4, 14.2, 14.3
      ),
      high = c(
        12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6, 15.2,
        15.8, 15.6, 16
      ),
      book = c(
        "House", "House", "House", "House", "House", "House", "House", "House",
        "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest", "Guest"
      )
    )

    print(candles_book)

    chart <- Candles(
      data = candles_book,
      x = "day",
      TitleParams = TitleParams(
        text = "Sessions"
      ),
      group = "book",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/candles-facet.R)

    ![One panel per book](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/candles-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    candles_book = pl.DataFrame(
        {
            'day': [
                'd01', 'd02', 'd03', 'd04', 'd05', 'd06', 'd07', 'd08', 'd09',
                'd10', 'd11', 'd12', 'd13', 'd14', 'd15', 'd16',
            ],
            'open': [
                10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2,
                13.6, 15.0, 14.4, 14.8, 15.2, 14.6,
            ],
            'close': [
                11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6,
                15.0, 14.4, 14.8, 15.2, 14.6, 15.4,
            ],
            'low': [
                9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1,
                13.4, 14.0, 14.1, 14.4, 14.2, 14.3,
            ],
            'high': [
                12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8,
                15.4, 15.6, 15.2, 15.8, 15.6, 16.0,
            ],
            'book': [
                'House', 'House', 'House', 'House', 'House', 'House', 'House',
                'House', 'Guest', 'Guest', 'Guest', 'Guest', 'Guest', 'Guest',
                'Guest', 'Guest',
            ],
        },
    )

    print(candles_book)

    chart = pe.Candles(
        data=candles_book,
        x='day',
        TitleParams=pe.TitleParams(
            text='Sessions',
        ),
        group='book',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/candles-facet.py)

    ![One panel per book](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/candles-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    candles <- data.table(
      day=c("d01","d02","d03","d04","d05","d06","d07","d08","d09","d10","d11","d12"),
      open=c(10,11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15),
      close=c(11,10.5,12,11.2,12.8,12.2,13.5,13,14.2,13.6,15,14.4),
      low=c(9,10,10.2,10.8,11,11.6,12,12.4,12.8,13.1,13.4,14),
      high=c(12,12,12.4,12.6,13.2,13.4,14,14.2,14.6,14.8,15.4,15.6)
    )
    print(candles)
    chart <- Candles(
      data = candles,
      x = "day",
      theme = "ink"
    )

    print(formals(Candles))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Sessions", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/candles.R)

    ![Candles](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/candles-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    candles = pl.DataFrame({
        "day": ["d01", "d02", "d03", "d04", "d05", "d06", "d07", "d08", "d09", "d10", "d11", "d12"],
        "open": [10.0, 11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0],
        "close": [11.0, 10.5, 12.0, 11.2, 12.8, 12.2, 13.5, 13.0, 14.2, 13.6, 15.0, 14.4],
        "low": [9.0, 10.0, 10.2, 10.8, 11.0, 11.6, 12.0, 12.4, 12.8, 13.1, 13.4, 14.0],
        "high": [12.0, 12.0, 12.4, 12.6, 13.2, 13.4, 14.0, 14.2, 14.6, 14.8, 15.4, 15.6],
    })
    print(candles)
    chart = pe.Candles(
        data=candles,
        x='day',
        theme='ink',
    )

    import inspect
    print(inspect.signature(pe.Candles))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Sessions', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/candles.py)

    ![Candles](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/candles-customized-python.png)
