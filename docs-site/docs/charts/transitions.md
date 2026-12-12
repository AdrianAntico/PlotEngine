# Transitions

The single display is one directed graph, including a self-loop. The board display adds the matrix and the other supplied views. Holding and population tables belong on the board, not on the single graph. Save and reopen use the same archive as any other chart.

## One directed graph

Python source/target and R from/to name the supplied edge columns in these examples. Omitted DisplayParams selects the single directed graph; DisplayParams(type="grid") selects the existing state board.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    states <- data.table(
      id = c("a", "b", "c", "d"),
      label = c("Arrive", "Queue", "Serve", "Leave")
    )

    trans_r <- data.table(
      from = c("a", "b", "c", "b", "c"),
      to = c("b", "c", "d", "b", "b"),
      value = c(8, 6, 5, 2, 1)
    )

    print(states)

    print(trans_r)

    chart <- Transitions(
      states,
      trans_r,
      source = "from",
      target = "to",
      value = "value",
      TitleParams = TitleParams(text = "States")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-minimal.R)

    ![One directed graph](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    states = pl.DataFrame(
        {
            'id': ['a', 'b', 'c', 'd'],
            'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
        },
    )

    trans = pl.DataFrame(
        {
            'source': ['a', 'b', 'c', 'b', 'c'],
            'target': ['b', 'c', 'd', 'b', 'b'],
            'value': [8.0, 6.0, 5.0, 2.0, 1.0],
        },
    )

    print(states)

    print(trans)

    chart = pe.Transitions(
        states,
        trans,
        value='value',
        TitleParams=pe.TitleParams(text='States'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-minimal.py)

    ![One directed graph](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-minimal-python.png)

## Board

display is single, board, grid, tabs, or sections. board and grid are the matrix-and-graph board. tabs and sections place those same views.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    states <- data.table(
      id = c("a", "b", "c", "d"),
      label = c("Arrive", "Queue", "Serve", "Leave")
    )

    trans_r <- data.table(
      from = c("a", "b", "c", "b", "c"),
      to = c("b", "c", "d", "b", "b"),
      value = c(8, 6, 5, 2, 1)
    )

    print(states)

    print(trans_r)

    chart <- Transitions(
      states,
      trans_r,
      source = "from",
      target = "to",
      value = "value",
      DisplayParams = DisplayParams(
        type = "grid"
      ),
      TitleParams = TitleParams(
        text = "States"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-common.R)

    ![Board](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    states = pl.DataFrame(
        {
            'id': ['a', 'b', 'c', 'd'],
            'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
        },
    )

    trans = pl.DataFrame(
        {
            'source': ['a', 'b', 'c', 'b', 'c'],
            'target': ['b', 'c', 'd', 'b', 'b'],
            'value': [8.0, 6.0, 5.0, 2.0, 1.0],
        },
    )

    print(states)

    print(trans)

    chart = pe.Transitions(
        states,
        trans,
        value='value',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
        TitleParams=pe.TitleParams(
            text='States',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-common.py)

    ![Board](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-common-python.png)

## Focus one state

focus must be a supplied state id. On a board, the same argument highlights that state in the views.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    states <- data.table(
      id = c("a", "b", "c", "d"),
      label = c("Arrive", "Queue", "Serve", "Leave")
    )

    trans_r <- data.table(
      from = c("a", "b", "c", "b", "c"),
      to = c("b", "c", "d", "b", "b"),
      value = c(8, 6, 5, 2, 1)
    )

    print(states)

    print(trans_r)

    chart <- Transitions(
      states,
      trans_r,
      source = "from",
      target = "to",
      value = "value",
      focus = "a",
      TitleParams = TitleParams(
        text = "States"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-focus.R)

    ![Focus one state](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-focus-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    states = pl.DataFrame(
        {
            'id': ['a', 'b', 'c', 'd'],
            'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
        },
    )

    trans = pl.DataFrame(
        {
            'source': ['a', 'b', 'c', 'b', 'c'],
            'target': ['b', 'c', 'd', 'b', 'b'],
            'value': [8.0, 6.0, 5.0, 2.0, 1.0],
        },
    )

    print(states)

    print(trans)

    chart = pe.Transitions(
        states,
        trans,
        value='value',
        focus='a',
        TitleParams=pe.TitleParams(
            text='States',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-focus.py)

    ![Focus one state](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-focus-python.png)

## Save the graph and reopen it

The reopened object is the same directed graph. The archive is editable. HTML remains a snapshot.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    states <- data.table(
      id = c("a", "b", "c", "d"),
      label = c("Arrive", "Queue", "Serve", "Leave")
    )

    trans_r <- data.table(
      from = c("a", "b", "c", "b", "c"),
      to = c("b", "c", "d", "b", "b"),
      value = c(8, 6, 5, 2, 1)
    )

    print(states)

    print(trans_r)

    chart <- Transitions(
      states,
      trans_r,
      source = "from",
      target = "to",
      value = "value"
    )

    folder <- tempfile()

    dir.create(
      folder
    )

    archive <- file.path(
      folder,
      "states.rds"
    )

    Save(
      chart,
      archive
    )

    chart <- Open(
      archive
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-reopen.R)

    ![Save the graph and reopen it](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-reopen-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    states = pl.DataFrame(
        {
            'id': ['a', 'b', 'c', 'd'],
            'label': ['Arrive', 'Queue', 'Serve', 'Leave'],
        },
    )

    trans = pl.DataFrame(
        {
            'source': ['a', 'b', 'c', 'b', 'c'],
            'target': ['b', 'c', 'd', 'b', 'b'],
            'value': [8.0, 6.0, 5.0, 2.0, 1.0],
        },
    )

    print(states)

    print(trans)

    import tempfile

    from pathlib import Path

    chart = pe.Transitions(
        states,
        trans,
        value='value',
        TitleParams=pe.TitleParams(
            text='States',
        ),
    )

    folder = Path(
        tempfile.mkdtemp(),
    )

    pe.Save(
        chart,
        folder / 'states.json',
    )

    chart = pe.Open(
        folder / 'states.json',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/transitions-reopen.py)

    ![Save the graph and reopen it](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/transitions-reopen-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    states <- data.table(
      id=c("a","b","c","d"),
      label=c("Arrive","Queue","Serve","Leave")
    )
    trans_r <- data.table(
      from=c("a","b","c","b","c"),
      to=c("b","c","d","b","b"),
      value=c(8,6,5,2,1)
    )
    print(states)
    print(trans_r)
    chart <- Transitions(
      data = states,
      transitions = trans_r,
      source = "from",
      target = "to",
      value = "value",
      theme = "copper"
    )

    print(formals(Transitions))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "States", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/transitions.R)

    ![Transitions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/transitions-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    states = pl.DataFrame({"id": ["a", "b", "c", "d"], "label": ["Arrive", "Queue", "Serve", "Leave"]})
    trans = pl.DataFrame({"source": ["a", "b", "c", "b", "c"], "target": ["b", "c", "d", "b", "b"], "value": [8.0, 6.0, 5.0, 2.0, 1.0]})
    print(states)
    print(trans)
    chart = pe.Transitions(
        data=states,
        transitions=trans,
        value='value',
        theme='copper',
    )

    import inspect
    print(inspect.signature(pe.Transitions))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='States', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/transitions.py)

    ![Transitions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/transitions-customized-python.png)
