# Heatmap

Each cell is a supplied x, y, and value. The color scale is display, not a normalization of the numbers.

## Supplied cells



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    heat <- data.table(
      x = c(
        "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed",
        "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
        "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
      ),
      y = c(
        "Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday",
        "Midday", "Midday", "Midday", "Midday", "Midday", "Midday",
        "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon",
        "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close",
        "Close", "Close"
      ),
      value = c(
        22, 24, 26, 25, 28, 18, 12, 41, 44, 48, 46, 52, 49, 33, 36, 38, 40, 42,
        55, 58, 36, 18, 19, 21, 23, 34, 40, 22
      )
    )

    print(heat)

    chart <- Heatmap(
      data = heat,
      x = "x",
      y = "y",
      value = "value",
      TitleParams = TitleParams(text = "Grid")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/heatmap-minimal.R)

    ![Supplied cells](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/heatmap-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    heat = pl.DataFrame(
        {
            'x': [
                'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue',
                'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu',
                'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
                'Sun',
            ],
            'y': [
                'Open', 'Open', 'Open', 'Open', 'Open', 'Open', 'Open',
                'Midday', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
                'Midday', 'Afternoon', 'Afternoon', 'Afternoon', 'Afternoon',
                'Afternoon', 'Afternoon', 'Afternoon', 'Close', 'Close',
                'Close', 'Close', 'Close', 'Close', 'Close',
            ],
            'value': [
                22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0,
                46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0,
                36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0,
            ],
        },
    )

    print(heat)

    chart = pe.Heatmap(
        data=heat,
        x='x',
        y='y',
        value='value',
        TitleParams=pe.TitleParams(text='Grid'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/heatmap-minimal.py)

    ![Supplied cells](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/heatmap-minimal-python.png)

## Axis names



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    heat <- data.table(
      x = c(
        "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed",
        "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat",
        "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
      ),
      y = c(
        "Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday",
        "Midday", "Midday", "Midday", "Midday", "Midday", "Midday",
        "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon",
        "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close",
        "Close", "Close"
      ),
      value = c(
        22, 24, 26, 25, 28, 18, 12, 41, 44, 48, 46, 52, 49, 33, 36, 38, 40, 42,
        55, 58, 36, 18, 19, 21, 23, 34, 40, 22
      )
    )

    print(heat)

    chart <- Update(
      Heatmap(
        data = heat,
        x = "x",
        y = "y",
        value = "value",
        TitleParams = TitleParams(
          text = "Grid"
        )
      ),
      AxisParams = AxisParams(axis = c("x", "y"), name = c("Column", "Row"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/heatmap-common.R)

    ![Axis names](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/heatmap-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    heat = pl.DataFrame(
        {
            'x': [
                'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue',
                'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu',
                'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
                'Sun',
            ],
            'y': [
                'Open', 'Open', 'Open', 'Open', 'Open', 'Open', 'Open',
                'Midday', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
                'Midday', 'Afternoon', 'Afternoon', 'Afternoon', 'Afternoon',
                'Afternoon', 'Afternoon', 'Afternoon', 'Close', 'Close',
                'Close', 'Close', 'Close', 'Close', 'Close',
            ],
            'value': [
                22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0,
                46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0,
                36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0,
            ],
        },
    )

    print(heat)

    chart = pe.Update(
        pe.Heatmap(
            data=heat,
            x='x',
            y='y',
            value='value',
            TitleParams=pe.TitleParams(
                text='Grid',
            ),
        ),
        AxisParams=pe.AxisParams(axis=['x', 'y'], name=['Column', 'Row']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/heatmap-common.py)

    ![Axis names](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/heatmap-common-python.png)

## One grid per block

Each block is its own heatmap. Cell values are not rescaled across blocks.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    heat_block <- data.table(
      x = c(
        "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri",
        "Mon", "Tue", "Wed", "Thu", "Fri", "Mon", "Tue", "Wed", "Thu", "Fri"
      ),
      y = c(
        "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday",
        "Midday", "Midday", "Open", "Open", "Open", "Open", "Open", "Midday",
        "Midday", "Midday", "Midday", "Midday"
      ),
      value = c(
        22, 24, 26, 25, 28, 41, 44, 48, 46, 52, 14, 16, 18, 17, 30, 28, 31, 33,
        36, 44
      ),
      block = c(
        "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor", "Floor",
        "Floor", "Floor", "Patio", "Patio", "Patio", "Patio", "Patio", "Patio",
        "Patio", "Patio", "Patio", "Patio"
      )
    )

    print(heat_block)

    chart <- Heatmap(
      data = heat_block,
      x = "x",
      y = "y",
      value = "value",
      TitleParams = TitleParams(
        text = "Grid"
      ),
      group = "block",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/heatmap-facet.R)

    ![One grid per block](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/heatmap-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    heat_block = pl.DataFrame(
        {
            'x': [
                'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Mon', 'Tue', 'Wed', 'Thu',
                'Fri', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Mon', 'Tue', 'Wed',
                'Thu', 'Fri',
            ],
            'y': [
                'Open', 'Open', 'Open', 'Open', 'Open', 'Midday', 'Midday',
                'Midday', 'Midday', 'Midday', 'Open', 'Open', 'Open', 'Open',
                'Open', 'Midday', 'Midday', 'Midday', 'Midday', 'Midday',
            ],
            'value': [
                22.0, 24.0, 26.0, 25.0, 28.0, 41.0, 44.0, 48.0, 46.0, 52.0,
                14.0, 16.0, 18.0, 17.0, 30.0, 28.0, 31.0, 33.0, 36.0, 44.0,
            ],
            'block': [
                'Floor', 'Floor', 'Floor', 'Floor', 'Floor', 'Floor', 'Floor',
                'Floor', 'Floor', 'Floor', 'Patio', 'Patio', 'Patio', 'Patio',
                'Patio', 'Patio', 'Patio', 'Patio', 'Patio', 'Patio',
            ],
        },
    )

    print(heat_block)

    chart = pe.Heatmap(
        data=heat_block,
        x='x',
        y='y',
        value='value',
        TitleParams=pe.TitleParams(
            text='Grid',
        ),
        group='block',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/heatmap-facet.py)

    ![One grid per block](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/heatmap-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    heat <- data.table(
      x=c("Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun","Mon","Tue","Wed","Thu","Fri","Sat","Sun"),
      y=c("Open","Open","Open","Open","Open","Open","Open","Midday","Midday","Midday","Midday","Midday","Midday","Midday","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Afternoon","Close","Close","Close","Close","Close","Close","Close"),
      value=c(22,24,26,25,28,18,12,41,44,48,46,52,49,33,36,38,40,42,55,58,36,18,19,21,23,34,40,22)
    )
    print(heat)
    chart <- Heatmap(
      data = heat,
      x = "x",
      y = "y",
      value = "value",
      theme = "nocturne"
    )

    print(formals(Heatmap))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Grid", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/heatmap.R)

    ![Heatmap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/heatmap-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    heat = pl.DataFrame({
        "x": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
        "y": ["Open", "Open", "Open", "Open", "Open", "Open", "Open", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Midday", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Afternoon", "Close", "Close", "Close", "Close", "Close", "Close", "Close"],
        "value": [22.0, 24.0, 26.0, 25.0, 28.0, 18.0, 12.0, 41.0, 44.0, 48.0, 46.0, 52.0, 49.0, 33.0, 36.0, 38.0, 40.0, 42.0, 55.0, 58.0, 36.0, 18.0, 19.0, 21.0, 23.0, 34.0, 40.0, 22.0],
    })
    print(heat)
    chart = pe.Heatmap(
        data=heat,
        x='x',
        y='y',
        value='value',
        theme='nocturne',
    )

    import inspect
    print(inspect.signature(pe.Heatmap))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Grid', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/heatmap.py)

    ![Heatmap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/heatmap-customized-python.png)
