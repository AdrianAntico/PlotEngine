# Sunburst

Draw supplied observations with `Sunburst`. The examples show the required columns and how to customize the chart.

## Sunburst



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    tree <- data.table(
      id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
      parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
      value = c(240, 90, 80, 40, 28, 32, 36),
      label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
    )

    print(tree)

    chart <- Sunburst(
      data = tree,
      roots = c("root"),
      label = "label",
      TitleParams = TitleParams(
        text = "Rings"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/sunburst-common.R)

    ![Sunburst](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/sunburst-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    tree = pl.DataFrame(
        {
            'id': ['root', 'drinks', 'food', 'espresso', 'tea', 'pastry', 'lunch'],
            'parent': [None, 'root', 'root', 'drinks', 'drinks', 'food', 'food'],
            'value': [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
            'label': ['Menu', 'Drinks', 'Food', 'Espresso', 'Tea', 'Pastry', 'Lunch'],
        },
    )

    print(tree)

    chart = pe.Sunburst(
        data=tree,
        roots=['root'],
        label='label',
        TitleParams=pe.TitleParams(
            text='Rings',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/sunburst-common.py)

    ![Sunburst](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/sunburst-common-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    tree <- data.table(
      id=c("root","drinks","food","espresso","tea","pastry","lunch"),
      parent=c(NA,"root","root","drinks","drinks","food","food"),
      value=c(240,90,80,40,28,32,36),
      label=c("Menu","Drinks","Food","Espresso","Tea","Pastry","Lunch")
    )
    print(tree)
    chart <- Sunburst(
      data = tree,
      roots = c("root"),
      label = "label",
      theme = "nocturne"
    )

    print(formals(Sunburst))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Rings", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE),
      SeriesParams = SeriesParams(center = c('50%', '60%'), radius = c('12%', '64%'))
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/sunburst.R)

    ![Sunburst](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/sunburst-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    tree = pl.DataFrame({
        "id": ["root", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
        "parent": [None, "root", "root", "drinks", "drinks", "food", "food"],
        "value": [240.0, 90.0, 80.0, 40.0, 28.0, 32.0, 36.0],
        "label": ["Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch"],
    })
    print(tree)
    chart = pe.Sunburst(
        data=tree,
        roots=['root'],
        label='label',
        theme='nocturne',
    )

    import inspect
    print(inspect.signature(pe.Sunburst))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Rings', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
        SeriesParams=pe.SeriesParams(center=['50%', '60%'], radius=['12%', '64%']),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/sunburst.py)

    ![Sunburst](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/sunburst-customized-python.png)
