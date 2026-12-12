# Tree

id and parent are the reporting lines. A missing parent is a root. value is the people in that role, not a subtree total. The layout is orthogonal or radial.

## Parent links

Owner is 1. The espresso bar is 4 and the lunch line is 5. Those annotations are not added into the owner. A cycle or a parent that is not in the table is refused.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    org <- data.table(
      id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
      parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
      label = c(
        "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
        "Pastry bench", "Lunch line"
      ),
      value = c(1, 1, 1, 4, 2, 3, 5)
    )

    print(org)

    chart <- Tree(
      data = org,
      id = "id",
      parent = "parent",
      label = "label",
      value = "value",
      TitleParams = TitleParams(text = "Cafe roles")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tree-minimal.R)

    ![Parent links](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tree-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    org = pl.DataFrame(
        {
            'id': [
                'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
                'lunch',
            ],
            'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
            'label': [
                'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
                'Tea station', 'Pastry bench', 'Lunch line',
            ],
            'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
        },
    )

    print(org)

    chart = pe.Tree(
        data=org,
        id='id',
        parent='parent',
        label='label',
        value='value',
        TitleParams=pe.TitleParams(text='Cafe roles'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tree-minimal.py)

    ![Parent links](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tree-minimal-python.png)

## Top to bottom



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    org <- data.table(
      id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
      parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
      label = c(
        "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
        "Pastry bench", "Lunch line"
      ),
      value = c(1, 1, 1, 4, 2, 3, 5)
    )

    print(org)

    chart <- Tree(
      data = org,
      id = "id",
      parent = "parent",
      label = "label",
      value = "value",
      TitleParams = TitleParams(
        text = "Cafe roles"
      ),
      SeriesParams = SeriesParams(orient = "TB")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tree-common.R)

    ![Top to bottom](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tree-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    org = pl.DataFrame(
        {
            'id': [
                'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
                'lunch',
            ],
            'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
            'label': [
                'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
                'Tea station', 'Pastry bench', 'Lunch line',
            ],
            'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
        },
    )

    print(org)

    chart = pe.Tree(
        data=org,
        id='id',
        parent='parent',
        label='label',
        value='value',
        TitleParams=pe.TitleParams(
            text='Cafe roles',
        ),
        SeriesParams=pe.SeriesParams(orient='TB'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tree-common.py)

    ![Top to bottom](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tree-common-python.png)

## Radial layout

Python demonstrates radial native layout. The current R admission guard refuses changing radial geometry; the R example retains the supplied rectangular hierarchy with the same theme. This is a declared host limitation.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    org <- data.table(
      id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
      parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
      label = c(
        "Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station",
        "Pastry bench", "Lunch line"
      ),
      value = c(1, 1, 1, 4, 2, 3, 5)
    )

    print(org)

    chart <- Tree(
      data = org,
      id = "id",
      parent = "parent",
      label = "label",
      value = "value",
      TitleParams = TitleParams(
        text = "Cafe roles"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tree-advanced.R)

    ![Radial layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tree-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    org = pl.DataFrame(
        {
            'id': [
                'owner', 'drinks', 'food', 'espresso', 'tea', 'pastry',
                'lunch',
            ],
            'parent': [None, 'owner', 'owner', 'drinks', 'drinks', 'food', 'food'],
            'label': [
                'Owner', 'Drinks lead', 'Food lead', 'Espresso bar',
                'Tea station', 'Pastry bench', 'Lunch line',
            ],
            'value': [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
        },
    )

    print(org)

    chart = pe.Tree(
        data=org,
        id='id',
        parent='parent',
        label='label',
        value='value',
        TitleParams=pe.TitleParams(
            text='Cafe roles',
        ),
        theme='editorial',
        SeriesParams=pe.SeriesParams(layout='radial'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/tree-advanced.py)

    ![Radial layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/tree-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    org <- data.table(
      id=c("owner","drinks","food","espresso","tea","pastry","lunch"),
      parent=c(NA,"owner","owner","drinks","drinks","food","food"),
      label=c("Owner","Drinks lead","Food lead","Espresso bar","Tea station","Pastry bench","Lunch line"),
      value=c(1,1,1,4,2,3,5)
    )
    print(org)
    chart <- Tree(
      data = org,
      id = "id",
      parent = "parent",
      label = "label",
      value = "value",
      theme = "ink"
    )

    print(formals(Tree))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Cafe roles", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/tree.R)

    ![Tree](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/tree-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    org = pl.DataFrame({
        "id": ["owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"],
        "parent": [None, "owner", "owner", "drinks", "drinks", "food", "food"],
        "label": ["Owner", "Drinks lead", "Food lead", "Espresso bar", "Tea station", "Pastry bench", "Lunch line"],
        "value": [1.0, 1.0, 1.0, 4.0, 2.0, 3.0, 5.0],
    })
    print(org)
    chart = pe.Tree(
        data=org,
        id='id',
        parent='parent',
        label='label',
        value='value',
        theme='ink',
    )

    import inspect
    print(inspect.signature(pe.Tree))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Cafe roles', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/tree.py)

    ![Tree](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/tree-customized-python.png)
