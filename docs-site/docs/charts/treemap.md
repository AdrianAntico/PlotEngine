# Treemap

Draw supplied observations with `Treemap`. The examples show the required columns and how to customize the chart.

## Treemap

Menu is 240. Drinks and Food are 90 and 80. Those children sum to 170, which is below the parent, and the chart still draws 240. Espresso and Tea are 40 and 28 under Drinks. Pastry and Lunch are 32 and 36 under Food.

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

    chart <- Treemap(
      data = tree,
      roots = c("root"),
      label = "label",
      TitleParams = TitleParams(text = "Shelf area")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/treemap-minimal.R)

    ![Treemap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/treemap-minimal-r.png)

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

    chart = pe.Treemap(
        data=tree,
        roots=['root'],
        label='label',
        TitleParams=pe.TitleParams(text='Shelf area'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/treemap-minimal.py)

    ![Treemap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/treemap-minimal-python.png)

## Treemap with a native tooltip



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

    chart <- Treemap(
      data = tree,
      roots = c("root"),
      label = "label",
      TitleParams = TitleParams(
        text = "Tree"
      ),
      TooltipParams = TooltipParams(
        formatter = "{b}: {c}"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/treemap-advanced.R)

    ![Treemap with a native tooltip](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/treemap-advanced-r.png)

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

    chart = pe.Treemap(
        data=tree,
        roots=['root'],
        label='label',
        TitleParams=pe.TitleParams(
            text='Tree',
        ),
        TooltipParams=pe.TooltipParams(
            formatter='{b}: {c}',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/treemap-advanced.py)

    ![Treemap with a native tooltip](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/treemap-advanced-python.png)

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
    chart <- Treemap(
      data = tree,
      roots = c("root"),
      label = "label",
      theme = "nocturne"
    )

    print(formals(Treemap))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Shelf area", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/treemap.R)

    ![Treemap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/treemap-customized-r.png)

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
    chart = pe.Treemap(
        data=tree,
        roots=['root'],
        label='label',
        theme='nocturne',
    )

    import inspect
    print(inspect.signature(pe.Treemap))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Shelf area', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/treemap.py)

    ![Treemap](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/treemap-customized-python.png)
