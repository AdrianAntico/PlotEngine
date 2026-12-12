# Sankey

Draw supplied observations with `Sankey`. The examples show the required columns and how to customize the chart.

## Sankey

source, target, and value are the supplied flow. Dock sends 12 to Storage. Storage sends 8, 6, and 3 onward, which is 17. The chart draws each link and does not balance the node.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    links <- data.table(
      source = c(
        "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
      ),
      target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
      value = c(12, 8, 6, 3, 7, 5, 9)
    )

    print(links)

    chart <- Sankey(
      data = links,
      source = "source",
      target = "target",
      value = "value",
      TitleParams = TitleParams(
        text = "Crate flow"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/sankey-advanced.R)

    ![Sankey](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/sankey-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    links = pl.DataFrame(
        {
            'source': [
                'dock', 'storage', 'storage', 'storage', 'roaster', 'kitchen',
                'bar',
            ],
            'target': [
                'storage', 'roaster', 'kitchen', 'retail', 'bar', 'bar',
                'counter',
            ],
            'value': [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0],
        },
    )

    print(links)

    chart = pe.Sankey(
        data=links,
        source='source',
        target='target',
        value='value',
        TitleParams=pe.TitleParams(
            text='Crate flow',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/sankey-advanced.py)

    ![Sankey](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/sankey-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    links <- data.table(
      source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
      target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
      value=c(12,8,6,3,7,5,9)
    )
    print(links)
    chart <- Sankey(
      data = links,
      source = "source",
      target = "target",
      value = "value",
      theme = "copper"
    )

    print(formals(Sankey))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Crate flow", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/sankey.R)

    ![Sankey](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/sankey-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
    print(links)
    chart = pe.Sankey(
        data=links,
        source='source',
        target='target',
        value='value',
        theme='copper',
    )

    import inspect
    print(inspect.signature(pe.Sankey))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Crate flow', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/sankey.py)

    ![Sankey](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/sankey-customized-python.png)
