# Scene

A scene places the supplied process. Relationship endpoints must exist on the node table. Layout is supplied coordinates, layered ranks, circular, or force. R force and circular accept plain nodes and relationships. Groups, annotations, and custom node dimensions stay on supplied and layered scenes.

## Layered ranks

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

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

    chart <- Scene(
      nodes,
      links,
      layout = "layered",
      TitleParams = TitleParams(text = "Scene")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-minimal.R)

    ![Layered ranks](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-minimal-r.png)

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

    chart = pe.Scene(
        nodes,
        links,
        layout='layered',
        TitleParams=pe.TitleParams(text='Scene'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-minimal.py)

    ![Layered ranks](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-minimal-python.png)

## Circular layout

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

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

    chart <- Scene(
      nodes,
      links,
      layout = "circular",
      TitleParams = TitleParams(
        text = "Scene"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-common.R)

    ![Circular layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-common-r.png)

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

    chart = pe.Scene(
        nodes,
        links,
        layout='circular',
        TitleParams=pe.TitleParams(
            text='Scene',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-common.py)

    ![Circular layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-common-python.png)

## Force layout

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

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

    chart <- Scene(
      nodes,
      links,
      layout = "force",
      TitleParams = TitleParams(
        text = "Scene"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-force.R)

    ![Force layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-force-r.png)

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

    chart = pe.Scene(
        nodes,
        links,
        layout='force',
        TitleParams=pe.TitleParams(
            text='Scene',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-force.py)

    ![Force layout](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-force-python.png)

## Supplied coordinates

Scene reads its supplied node/relationship schema; coordinates use the canonical x/y columns. These roles are not renamed through legacy value/x/y shortcut parameters.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    scene_nodes <- data.table(
      id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
      label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"),
      x = c(0, 1, 2, 2, 3, 4, 4),
      y = c(0, 0, 1, -1, 1, -1, 0)
    )

    links <- data.table(
      source = c(
        "dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"
      ),
      target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
      value = c(12, 8, 6, 3, 7, 5, 9)
    )

    print(scene_nodes)

    print(links)

    chart <- Scene(
      scene_nodes,
      links,
      layout = "supplied",
      TitleParams = TitleParams(
        text = "Scene"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-supplied.R)

    ![Supplied coordinates](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-supplied-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    scene_nodes = pl.DataFrame(
        {
            'id': [
                'dock', 'storage', 'roaster', 'kitchen', 'bar', 'counter',
                'retail',
            ],
            'label': [
                'Dock', 'Storage', 'Roaster', 'Kitchen', 'Bar', 'Counter',
                'Retail',
            ],
            'x': [0.0, 1.0, 2.0, 2.0, 3.0, 4.0, 4.0],
            'y': [0.0, 0.0, 1.0, -1.0, 1.0, -1.0, 0.0],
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

    print(scene_nodes)

    print(links)

    chart = pe.Scene(
        scene_nodes,
        links,
        layout='supplied',
        TitleParams=pe.TitleParams(
            text='Scene',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/scene-supplied.py)

    ![Supplied coordinates](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/scene-supplied-python.png)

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
    chart <- Scene(
      data = nodes,
      relationships = links,
      layout = "layered",
      theme = "ink"
    )

    print(formals(Scene))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Scene", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/scene.R)

    ![Scene](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/scene-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
    links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
    print(nodes)
    print(links)
    chart = pe.Scene(
        data=nodes,
        relationships=links,
        layout='layered',
        theme='ink',
    )

    import inspect
    print(inspect.signature(pe.Scene))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Scene', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/scene.py)

    ![Scene](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/scene-customized-python.png)
