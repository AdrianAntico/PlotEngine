# Pie

Slice size is the supplied value. A hole makes a donut. A rose keeps one outer radius. No share is computed for you.

## Slices



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    pie <- data.table(
      name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
      n = c(86, 54, 41, 63, 22, 14)
    )

    print(pie)

    chart <- Pie(
      data = pie,
      label = "name",
      value = "n",
      TitleParams = TitleParams(text = "Counter mix")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/pie-minimal.R)

    ![Slices](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/pie-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    pie = pl.DataFrame(
        {
            'name': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
            'n': [86.0, 54.0, 41.0, 63.0, 22.0, 14.0],
        },
    )

    print(pie)

    chart = pe.Pie(
        data=pie,
        label='name',
        value='n',
        TitleParams=pe.TitleParams(text='Counter mix'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/pie-minimal.py)

    ![Slices](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/pie-minimal-python.png)

## Donut



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    pie <- data.table(
      name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
      n = c(86, 54, 41, 63, 22, 14)
    )

    print(pie)

    chart <- Pie(
      data = pie,
      label = "name",
      value = "n",
      TitleParams = TitleParams(
        text = "Counter mix"
      ),
      SeriesParams = SeriesParams(radius = c("55%", "75%"))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/pie-common.R)

    ![Donut](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/pie-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    pie = pl.DataFrame(
        {
            'name': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
            'n': [86.0, 54.0, 41.0, 63.0, 22.0, 14.0],
        },
    )

    print(pie)

    chart = pe.Pie(
        data=pie,
        label='name',
        value='n',
        TitleParams=pe.TitleParams(
            text='Counter mix',
        ),
        SeriesParams=pe.SeriesParams(radius=['55%', '75%']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/pie-common.py)

    ![Donut](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/pie-common-python.png)

## Rose, one chart per desk

A pie keeps each group in its own chart. rose is area or radius. Slice names stay unique inside a desk.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    pie_desk <- data.table(
      name = c(
        "Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other", "Espresso",
        "Tea", "Pastry", "Lunch", "Retail", "Other"
      ),
      n = c(40, 28, 18, 32, 10, 6, 46, 26, 23, 31, 12, 8),
      desk = c(
        "Front", "Front", "Front", "Front", "Front", "Front", "Patio", "Patio",
        "Patio", "Patio", "Patio", "Patio"
      )
    )

    print(pie_desk)

    chart <- Pie(
      data = pie_desk,
      label = "name",
      value = "n",
      TitleParams = TitleParams(
        text = "Counter mix"
      ),
      group = "desk",
      DisplayParams = DisplayParams(
        type = "grid"
      ),
      SeriesParams = SeriesParams(roseType = "area")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/pie-advanced.R)

    ![Rose, one chart per desk](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/pie-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    pie_desk = pl.DataFrame(
        {
            'name': [
                'Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other',
                'Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other',
            ],
            'n': [
                40.0, 28.0, 18.0, 32.0, 10.0, 6.0, 46.0, 26.0, 23.0, 31.0,
                12.0, 8.0,
            ],
            'desk': [
                'Front', 'Front', 'Front', 'Front', 'Front', 'Front', 'Patio',
                'Patio', 'Patio', 'Patio', 'Patio', 'Patio',
            ],
        },
    )

    print(pie_desk)

    chart = pe.Pie(
        data=pie_desk,
        label='name',
        value='n',
        TitleParams=pe.TitleParams(
            text='Counter mix',
        ),
        group='desk',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
        SeriesParams=pe.SeriesParams(roseType='area'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/pie-advanced.py)

    ![Rose, one chart per desk](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/pie-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    pie <- data.table(
      name=c("Espresso","Tea","Pastry","Lunch","Retail","Other"),
      n=c(86,54,41,63,22,14)
    )
    print(pie)
    chart <- Pie(
      data = pie,
      label = "name",
      value = "n",
      theme = "nocturne"
    )

    print(formals(Pie))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Counter mix", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/pie.R)

    ![Pie](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/pie-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    pie = pl.DataFrame({"name": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"], "n": [86.0, 54.0, 41.0, 63.0, 22.0, 14.0]})
    print(pie)
    chart = pe.Pie(
        data=pie,
        label='name',
        value='n',
        theme='nocturne',
    )

    import inspect
    print(inspect.signature(pe.Pie))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Counter mix', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/pie.py)

    ![Pie](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/pie-customized-python.png)
