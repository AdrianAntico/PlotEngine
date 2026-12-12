# Ternary

a, b, and c are supplied fractional components. The chart does not check that they sum to one, and it does not normalize them.

## Supplied components

a, b, and c are roast, water, and milk as supplied fractions. Each of these six rows sums to 1. The chart does not check or normalize that sum.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    tern <- data.table(
      a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
      b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
      c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
      name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
    )

    print(tern)

    chart <- Ternary(
      data = tern,
      a = "a",
      b = "b",
      c = "c",
      TitleParams = TitleParams(
        text = "Cup compositions"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/ternary.R)

    ![Supplied components](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/ternary-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    tern = pl.DataFrame(
        {
            'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
            'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
            'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
            'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
        },
    )

    print(tern)

    chart = pe.Ternary(
        data=tern,
        a='a',
        b='b',
        c='c',
        TitleParams=pe.TitleParams(
            text='Cup compositions',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/ternary.py)

    ![Supplied components](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/ternary-python.png)

## Named compositions



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    tern <- data.table(
      a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
      b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
      c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
      name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
    )

    print(tern)

    chart <- Ternary(
      data = tern,
      a = "a",
      b = "b",
      c = "c",
      id = "name",
      TitleParams = TitleParams(
        text = "Compositions"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/ternary-common.R)

    ![Named compositions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/ternary-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    tern = pl.DataFrame(
        {
            'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
            'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
            'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
            'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
        },
    )

    print(tern)

    chart = pe.Ternary(
        data=tern,
        a='a',
        b='b',
        c='c',
        id='name',
        TitleParams=pe.TitleParams(
            text='Compositions',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/ternary-common.py)

    ![Named compositions](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/ternary-common-python.png)

## Corner labels you choose

labels names the three corners. Both examples select Editorial with theme="editorial" and retain the supplied components.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    tern <- data.table(
      a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
      b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
      c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
      name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
    )

    print(tern)

    chart <- Ternary(
      data = tern,
      a = "a",
      b = "b",
      c = "c",
      labels = c("Roast", "Water", "Milk"),
      TitleParams = TitleParams(
        text = "Compositions"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/ternary-advanced.R)

    ![Corner labels you choose](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/ternary-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    tern = pl.DataFrame(
        {
            'a': [0.2, 0.5, 0.1, 0.4, 0.3, 0.15],
            'b': [0.3, 0.2, 0.6, 0.4, 0.1, 0.25],
            'c': [0.5, 0.3, 0.3, 0.2, 0.6, 0.6],
            'name': ['Espresso', 'Cortado', 'Tea', 'Latte', 'Mocha', 'Cappuccino'],
        },
    )

    print(tern)

    chart = pe.Ternary(
        data=tern,
        a='a',
        b='b',
        c='c',
        labels=['Roast', 'Water', 'Milk'],
        TitleParams=pe.TitleParams(
            text='Compositions',
        ),
        theme='editorial',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/ternary-advanced.py)

    ![Corner labels you choose](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/ternary-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    tern <- data.table(
      a=c(0.2,0.5,0.1,0.4,0.3,0.15),
      b=c(0.3,0.2,0.6,0.4,0.1,0.25),
      c=c(0.5,0.3,0.3,0.2,0.6,0.6),
      name=c("Espresso","Cortado","Tea","Latte","Mocha","Cappuccino")
    )
    print(tern)
    chart <- Ternary(
      data = tern,
      a = "a",
      b = "b",
      c = "c",
      theme = "aurora"
    )

    print(formals(Ternary))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Cup compositions", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/ternary.R)

    ![Ternary](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/ternary-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    tern = pl.DataFrame({"a": [0.2, 0.5, 0.1, 0.4, 0.3, 0.15], "b": [0.3, 0.2, 0.6, 0.4, 0.1, 0.25], "c": [0.5, 0.3, 0.3, 0.2, 0.6, 0.6], "name": ["Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino"]})
    print(tern)
    chart = pe.Ternary(
        data=tern,
        a='a',
        b='b',
        c='c',
        theme='aurora',
    )

    import inspect
    print(inspect.signature(pe.Ternary))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Cup compositions', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/ternary.py)

    ![Ternary](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/ternary-customized-python.png)
