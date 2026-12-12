# Funnel

Stage names are unique inside one funnel. The examples order the supplied rows before construction; native sorting after admission is protected as geometry. Grouped stages can form independent charts, and separately constructed funnels compose with Display.

## Supplied stage order



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    funnel_a <- data.table(
      stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
      n = c(120, 74, 41, 28, 16)
    )

    print(funnel_a)

    chart <- Funnel(
      data = funnel_a,
      label = "stage",
      value = "n",
      TitleParams = TitleParams(text = "Visits to commits")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/funnel-minimal.R)

    ![Supplied stage order](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/funnel-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    funnel_a = pl.DataFrame(
        {
            'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
            'n': [120.0, 74.0, 41.0, 28.0, 16.0],
        },
    )

    print(funnel_a)

    chart = pe.Funnel(
        data=funnel_a,
        label='stage',
        value='n',
        TitleParams=pe.TitleParams(text='Visits to commits'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/funnel-minimal.py)

    ![Supplied stage order](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/funnel-minimal-python.png)

## Sort descending

R orders the supplied stage rows explicitly before construction; native sorting after admission is protected as geometry. Values are unchanged.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    funnel_a <- data.table(
      stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
      n = c(120, 74, 41, 28, 16)
    )

    print(funnel_a)

    chart <- Funnel(
      data = funnel_a[order(-n)],
      label = "stage",
      value = "n",
      TitleParams = TitleParams(
        text = "Visits to commits"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/funnel-common.R)

    ![Sort descending](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/funnel-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    funnel_a = pl.DataFrame(
        {
            'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
            'n': [120.0, 74.0, 41.0, 28.0, 16.0],
        },
    )

    print(funnel_a)

    chart = pe.Funnel(
        data=funnel_a,
        label='stage',
        value='n',
        TitleParams=pe.TitleParams(
            text='Visits to commits',
        ),
        SeriesParams=pe.SeriesParams(sort='descending'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/funnel-common.py)

    ![Sort descending](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/funnel-common-python.png)

## Two funnels in one display



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    funnel_a <- data.table(
      stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
      n = c(120, 74, 41, 28, 16)
    )

    funnel_b <- data.table(
      stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
      n = c(90, 60, 33, 20, 11)
    )

    print(funnel_a)

    print(funnel_b)

    chart <- Display(
      list(
        Funnel(
          data = funnel_a,
          label = "stage",
          value = "n",
          TitleParams = TitleParams(
            text = "Front"
          )
        ),
        Funnel(
          data = funnel_b,
          label = "stage",
          value = "n",
          TitleParams = TitleParams(
            text = "Patio"
          )
        )
      ),
      columns = 2,
      titles = c("Front", "Patio")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/funnel-advanced.R)

    ![Two funnels in one display](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/funnel-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    funnel_a = pl.DataFrame(
        {
            'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
            'n': [120.0, 74.0, 41.0, 28.0, 16.0],
        },
    )

    funnel_b = pl.DataFrame(
        {
            'stage': ['Visit', 'Inquire', 'Propose', 'Revise', 'Commit'],
            'n': [90.0, 60.0, 33.0, 20.0, 11.0],
        },
    )

    print(funnel_a)

    print(funnel_b)

    chart = pe.Display(
        [
            pe.Funnel(
                data=funnel_a,
                label='stage',
                value='n',
                TitleParams=pe.TitleParams(
                    text='Front',
                ),
            ),
            pe.Funnel(
                data=funnel_b,
                label='stage',
                value='n',
                TitleParams=pe.TitleParams(
                    text='Patio',
                ),
            ),
        ],
        columns=2,
        titles=['Front', 'Patio'],
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/funnel-advanced.py)

    ![Two funnels in one display](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/funnel-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    funnel_a <- data.table(
      stage=c("Visit","Inquire","Propose","Revise","Commit"),
      n=c(120,74,41,28,16)
    )
    print(funnel_a)
    chart <- Funnel(
      data = funnel_a,
      label = "stage",
      value = "n",
      theme = "copper"
    )

    print(formals(Funnel))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Visits to commits", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE),
      SeriesParams = SeriesParams(top = 118, bottom = 28)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/funnel.R)

    ![Funnel](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/funnel-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    funnel_a = pl.DataFrame({"stage": ["Visit", "Inquire", "Propose", "Revise", "Commit"], "n": [120.0, 74.0, 41.0, 28.0, 16.0]})
    print(funnel_a)
    chart = pe.Funnel(
        data=funnel_a,
        label='stage',
        value='n',
        theme='copper',
    )

    import inspect
    print(inspect.signature(pe.Funnel))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Visits to commits', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
        SeriesParams=pe.SeriesParams(top=118, bottom=28),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/funnel.py)

    ![Funnel](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/funnel-customized-python.png)
