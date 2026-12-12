# Network

Nodes and links are the rows you supply. A zero weight stays zero. Nothing is balanced or aggregated.

## Supplied routes

The node id is the structural identity. source and target on a link must be those ids. value is the supplied crate count on that route.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    nodes <- data.table(
      id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
      label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
    )

    links <- data.table(
      source = c(
        "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
      ),
      target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
      value = c(12, 8, 6, 3, 7, 5, 9)
    )

    print(nodes)

    print(links)

    chart <- Network(
      nodes,
      links,
      TitleParams = TitleParams(text = "Cafe routes")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/network-minimal.R)

    ![Supplied routes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/network-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    nodes = pl.DataFrame(
        {
            'id': [
                'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
                'retail',
            ],
            'label': [
                'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
                'Retail',
            ],
        },
    )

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

    print(nodes)

    print(links)

    chart = pe.Network(
        nodes,
        links,
        TitleParams=pe.TitleParams(text='Cafe routes'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/network-minimal.py)

    ![Supplied routes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/network-minimal-python.png)

## Weights on a circle



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    nodes <- data.table(
      id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
      label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
    )

    links <- data.table(
      source = c(
        "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
      ),
      target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
      value = c(12, 8, 6, 3, 7, 5, 9)
    )

    print(nodes)

    print(links)

    chart <- Network(
      nodes,
      links,
      value = "value",
      layout = "circular",
      TitleParams = TitleParams(
        text = "Links"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/network-common.R)

    ![Weights on a circle](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/network-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    nodes = pl.DataFrame(
        {
            'id': [
                'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
                'retail',
            ],
            'label': [
                'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
                'Retail',
            ],
        },
    )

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

    print(nodes)

    print(links)

    chart = pe.Network(
        nodes,
        links,
        value='value',
        layout='circular',
        TitleParams=pe.TitleParams(
            text='Links',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/network-common.py)

    ![Weights on a circle](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/network-common-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    nodes <- data.table(
      id=c("dock","storage","roaster","kitchen","bar","counter","retail"),
      label=c("Dock","Storage","Roaster","Kitchen","Bar","Counter","Retail")
    )
    links <- data.table(
      source=c("dock","storage","storage","storage","roaster","kitchen","bar"),
      target=c("storage","roaster","kitchen","retail","bar","bar","counter"),
      value=c(12,8,6,3,7,5,9)
    )
    print(nodes)
    print(links)
    chart <- Network(
      data = nodes,
      relationships = links,
      theme = "aurora"
    )

    print(formals(Network))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Cafe routes", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/network.R)

    ![Network](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/network-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
    links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
    print(nodes)
    print(links)
    chart = pe.Network(
        data=nodes,
        relationships=links,
        theme='aurora',
    )

    import inspect
    print(inspect.signature(pe.Network))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Cafe routes', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/network.py)

    ![Network](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/network-customized-python.png)
