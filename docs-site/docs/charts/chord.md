# Chord

Each ribbon is a supplied nonnegative mass. The angles are the chord layout. The chart does not add those masses into a node total.

## Supplied exchanges

Each ribbon is one supplied link value. The chart does not add those values into a node total. Every endpoint has to be a node id. A negative mass is refused.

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

    chart <- Chord(
      nodes,
      links,
      TitleParams = TitleParams(text = "Route mass")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/chord-minimal.R)

    ![Supplied exchanges](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/chord-minimal-r.png)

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

    chart = pe.Chord(
        nodes,
        links,
        TitleParams=pe.TitleParams(text='Route mass'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/chord-minimal.py)

    ![Supplied exchanges](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/chord-minimal-python.png)

## Two masses between the same desks

The replacement Chord uses the supplied relationship table id column. Rename edge to id explicitly; all repeated endpoint pairs and their masses remain separate.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    chord_nodes <- data.table(
      id = c("Harbor", "Market", "Garden"),
      label = c("Harbor", "Market", "Garden")
    )

    chord_edges <- data.table(
      edge = c("hm-a", "hm-b", "mg", "gh"),
      source = c("Harbor", "Harbor", "Market", "Garden"),
      target = c("Market", "Market", "Garden", "Harbor"),
      value = c(12, 4, 9, 7)
    )

    print(chord_nodes)

    print(chord_edges)

    chart <- Chord(
      chord_nodes,
      setnames(
        copy(
          chord_edges
        ),
        "edge",
        "id"
      ),
      TitleParams = TitleParams(
        text = "Exchanges"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/chord-common.R)

    ![Two masses between the same desks](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/chord-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    chord_nodes = pl.DataFrame(
        {
            'id': ['Harbor', 'Market', 'Garden'],
            'label': ['Harbor', 'Market', 'Garden'],
        },
    )

    chord_edges = pl.DataFrame(
        {
            'edge': ['hm-a', 'hm-b', 'mg', 'gh'],
            'source': ['Harbor', 'Harbor', 'Market', 'Garden'],
            'target': ['Market', 'Market', 'Garden', 'Harbor'],
            'value': [12.0, 4.0, 9.0, 7.0],
        },
    )

    print(chord_nodes)

    print(chord_edges)

    chart = pe.Chord(
        chord_nodes,
        chord_edges.rename(
            {'edge': 'id'},
        ),
        TitleParams=pe.TitleParams(
            text='Exchanges',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/chord-common.py)

    ![Two masses between the same desks](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/chord-common-python.png)

## An explicit theme

Both examples select Editorial with theme="editorial". The supplied nodes and links define this chord; compose separately constructed charts with Display for multiple views.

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

    chart <- Chord(
      nodes,
      links,
      TitleParams = TitleParams(
        text = "Exchanges"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/chord-advanced.R)

    ![An explicit theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/chord-advanced-r.png)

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

    chart = pe.Chord(
        nodes,
        links,
        TitleParams=pe.TitleParams(
            text='Exchanges',
        ),
        theme='editorial',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/chord-advanced.py)

    ![An explicit theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/chord-advanced-python.png)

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
    chart <- Chord(
      data = nodes,
      relationships = links,
      theme = "nocturne"
    )

    print(formals(Chord))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Route mass", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/chord.R)

    ![Chord](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/chord-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    nodes = pl.DataFrame({"id": ["dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"], "label": ["Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"]})
    links = pl.DataFrame({"source": ["dock", "storage", "storage", "storage", "roaster", "kitchen", "bar"], "target": ["storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"], "value": [12.0, 8.0, 6.0, 3.0, 7.0, 5.0, 9.0]})
    print(nodes)
    print(links)
    chart = pe.Chord(
        data=nodes,
        relationships=links,
        theme='nocturne',
    )

    import inspect
    print(inspect.signature(pe.Chord))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Route mass', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/chord.py)

    ![Chord](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/chord-customized-python.png)
