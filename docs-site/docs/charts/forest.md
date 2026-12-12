# Forest

Each row is one named study, a supplied estimate, and a supplied interval. label is the name. estimate, lower, and upper are preserved. The interval is not pooled or recalculated.

## Supplied intervals

label names the study. estimate, lower, and upper are the supplied interval. Nothing is pooled.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    forest <- data.table(
      label = c(
        "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022",
        "Ford 2023"
      ),
      estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5),
      lower = c(0.6, 0.1, -0.4, -0.9, 0.4, -0.1),
      upper = c(2.2, 1.5, 1, 0.5, 1.8, 1.1)
    )

    print(forest)

    chart <- Forest(
      data = forest,
      label = "label",
      estimate = "estimate",
      lower = "lower",
      upper = "upper",
      TitleParams = TitleParams(text = "Supplied effects")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/forest-minimal.R)

    ![Supplied intervals](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/forest-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    forest = pl.DataFrame(
        {
            'label': [
                'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
                'Ellis 2022', 'Ford 2023',
            ],
            'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
            'lower': [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
            'upper': [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
        },
    )

    print(forest)

    chart = pe.Forest(
        data=forest,
        label='label',
        estimate='estimate',
        lower='lower',
        upper='upper',
        TitleParams=pe.TitleParams(text='Supplied effects'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/forest-minimal.py)

    ![Supplied intervals](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/forest-minimal-python.png)

## A supplied reference



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    forest <- data.table(
      label = c(
        "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022",
        "Ford 2023"
      ),
      estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5),
      lower = c(0.6, 0.1, -0.4, -0.9, 0.4, -0.1),
      upper = c(2.2, 1.5, 1, 0.5, 1.8, 1.1)
    )

    print(forest)

    chart <- Forest(
      data = forest,
      label = "label",
      estimate = "estimate",
      lower = "lower",
      upper = "upper",
      reference = 0,
      TitleParams = TitleParams(
        text = "Intervals"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/forest-common.R)

    ![A supplied reference](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/forest-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    forest = pl.DataFrame(
        {
            'label': [
                'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
                'Ellis 2022', 'Ford 2023',
            ],
            'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
            'lower': [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
            'upper': [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
        },
    )

    print(forest)

    chart = pe.Forest(
        data=forest,
        label='label',
        estimate='estimate',
        lower='lower',
        upper='upper',
        reference=0,
        TitleParams=pe.TitleParams(
            text='Intervals',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/forest-common.py)

    ![A supplied reference](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/forest-common-python.png)

## One forest per set

Each set keeps the estimates and intervals supplied for that set.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    forest_study <- data.table(
      label = c(
        "Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Adams 2019",
        "Berg 2020", "Chen 2021", "Diaz 2021"
      ),
      estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4),
      lower = c(0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1),
      upper = c(2.2, 1.5, 1, 0.5, 1.9, 1.1, 0.9, 0.3),
      set = c("One", "One", "One", "One", "Two", "Two", "Two", "Two")
    )

    print(forest_study)

    chart <- Forest(
      data = forest_study,
      label = "label",
      estimate = "estimate",
      lower = "lower",
      upper = "upper",
      TitleParams = TitleParams(
        text = "Intervals"
      ),
      group = "set",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/forest-facet.R)

    ![One forest per set](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/forest-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    forest_study = pl.DataFrame(
        {
            'label': [
                'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
                'Adams 2019', 'Berg 2020', 'Chen 2021', 'Diaz 2021',
            ],
            'estimate': [1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4],
            'lower': [0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1],
            'upper': [2.2, 1.5, 1.0, 0.5, 1.9, 1.1, 0.9, 0.3],
            'set': ['One', 'One', 'One', 'One', 'Two', 'Two', 'Two', 'Two'],
        },
    )

    print(forest_study)

    chart = pe.Forest(
        data=forest_study,
        label='label',
        estimate='estimate',
        lower='lower',
        upper='upper',
        TitleParams=pe.TitleParams(
            text='Intervals',
        ),
        group='set',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/forest-facet.py)

    ![One forest per set](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/forest-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    forest <- data.table(
      label=c("Adams 2019","Berg 2020","Chen 2021","Diaz 2021","Ellis 2022","Ford 2023"),
      estimate=c(1.4,0.8,0.3,-0.2,1.1,0.5),
      lower=c(0.6,0.1,-0.4,-0.9,0.4,-0.1),
      upper=c(2.2,1.5,1.0,0.5,1.8,1.1)
    )
    print(forest)
    chart <- Forest(
      data = forest,
      label = "label",
      estimate = "estimate",
      lower = "lower",
      upper = "upper",
      theme = "aurora"
    )

    print(formals(Forest))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Supplied effects", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE),
      AxisParams = AxisParams(
        axis = "x",
        index = 0,
        min = -1,
        max = 2.5,
        scale = TRUE,
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/forest.R)

    ![Forest](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/forest-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    forest = pl.DataFrame({
        "label": ["Adams 2019", "Berg 2020", "Chen 2021", "Diaz 2021", "Ellis 2022", "Ford 2023"],
        "estimate": [1.4, 0.8, 0.3, -0.2, 1.1, 0.5],
        "lower": [0.6, 0.1, -0.4, -0.9, 0.4, -0.1],
        "upper": [2.2, 1.5, 1.0, 0.5, 1.8, 1.1],
    })
    print(forest)
    chart = pe.Forest(
        data=forest,
        label='label',
        estimate='estimate',
        lower='lower',
        upper='upper',
        theme='aurora',
    )

    import inspect
    print(inspect.signature(pe.Forest))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Supplied effects', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
        AxisParams=pe.AxisParams(
            axis='x',
            index=0,
            min=-1,
            max=2.5,
            scale=True,
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/forest.py)

    ![Forest](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/forest-customized-python.png)
