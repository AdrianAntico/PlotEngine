# Boxes

Each row is one five-number summary you already computed. Outliers are a second supplied table, matched on the box label. They are not estimated. A grouped box chart does not take that outlier table; build one chart per group, or compose charts that already have their own outliers.

## Five supplied numbers



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    boxes <- data.table(
      label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
      lower = c(2, 2, 3, 8, 4, 1),
      q1 = c(3.5, 3, 4, 11, 9, 2),
      median = c(4.5, 3.5, 5.5, 13, 14, 3),
      q3 = c(6, 4.5, 7, 16, 21, 5),
      upper = c(9, 7, 11, 22, 36, 8)
    )

    print(boxes)

    chart <- Boxes(
      data = boxes,
      label = "label",
      lower = "lower",
      q1 = "q1",
      median = "median",
      q3 = "q3",
      upper = "upper",
      TitleParams = TitleParams(text = "Summaries")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/boxes-minimal.R)

    ![Five supplied numbers](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/boxes-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    boxes = pl.DataFrame(
        {
            'label': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
            'lower': [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
            'q1': [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
            'median': [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
            'q3': [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
            'upper': [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
        },
    )

    print(boxes)

    chart = pe.Boxes(
        data=boxes,
        label='label',
        lower='lower',
        q1='q1',
        median='median',
        q3='q3',
        upper='upper',
        TitleParams=pe.TitleParams(text='Summaries'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/boxes-minimal.py)

    ![Five supplied numbers](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/boxes-minimal-python.png)

## Supplied outliers

Each outlier row names a box label and a supplied value. Unmatched labels are refused.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    boxes <- data.table(
      label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
      lower = c(2, 2, 3, 8, 4, 1),
      q1 = c(3.5, 3, 4, 11, 9, 2),
      median = c(4.5, 3.5, 5.5, 13, 14, 3),
      q3 = c(6, 4.5, 7, 16, 21, 5),
      upper = c(9, 7, 11, 22, 36, 8)
    )

    outliers <- data.table(
      label = c("Espresso", "Retail"),
      value = c(12, 40)
    )

    print(boxes)

    print(outliers)

    chart <- Boxes(
      data = boxes,
      label = "label",
      lower = "lower",
      q1 = "q1",
      median = "median",
      q3 = "q3",
      upper = "upper",
      outliers = outliers,
      TitleParams = TitleParams(
        text = "Summaries"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/boxes-common.R)

    ![Supplied outliers](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/boxes-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    boxes = pl.DataFrame(
        {
            'label': ['Espresso', 'Tea', 'Pastry', 'Lunch', 'Retail', 'Other'],
            'lower': [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
            'q1': [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
            'median': [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
            'q3': [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
            'upper': [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
        },
    )

    outliers = pl.DataFrame(
        {'label': ['Espresso', 'Retail'], 'value': [12.0, 40.0]},
    )

    print(boxes)

    print(outliers)

    chart = pe.Boxes(
        data=boxes,
        label='label',
        lower='lower',
        q1='q1',
        median='median',
        q3='q3',
        upper='upper',
        outliers=outliers,
        TitleParams=pe.TitleParams(
            text='Summaries',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/boxes-common.py)

    ![Supplied outliers](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/boxes-common-python.png)

## One panel per lab

Each lab keeps the five numbers supplied for that lab. group and an outlier table together are refused.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    boxes_lab <- data.table(
      label = c(
        "Espresso", "Tea", "Pastry", "Lunch", "Espresso", "Tea", "Pastry",
        "Lunch"
      ),
      lower = c(2, 2, 3, 8, 2.2, 1.8, 3.4, 7.5),
      q1 = c(3.5, 3, 4, 11, 3.8, 2.8, 4.4, 10.5),
      median = c(4.5, 3.5, 5.5, 13, 4.8, 3.6, 5.8, 12.4),
      q3 = c(6, 4.5, 7, 16, 6.4, 4.6, 7.4, 15.2),
      upper = c(9, 7, 11, 22, 9.2, 6.8, 11.5, 21),
      lab = c(
        "Morning", "Morning", "Morning", "Morning", "Evening", "Evening",
        "Evening", "Evening"
      )
    )

    print(boxes_lab)

    chart <- Boxes(
      data = boxes_lab,
      label = "label",
      lower = "lower",
      q1 = "q1",
      median = "median",
      q3 = "q3",
      upper = "upper",
      TitleParams = TitleParams(
        text = "Summaries"
      ),
      group = "lab",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/boxes-facet.R)

    ![One panel per lab](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/boxes-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    boxes_lab = pl.DataFrame(
        {
            'label': [
                'Espresso', 'Tea', 'Pastry', 'Lunch', 'Espresso', 'Tea',
                'Pastry', 'Lunch',
            ],
            'lower': [2.0, 2.0, 3.0, 8.0, 2.2, 1.8, 3.4, 7.5],
            'q1': [3.5, 3.0, 4.0, 11.0, 3.8, 2.8, 4.4, 10.5],
            'median': [4.5, 3.5, 5.5, 13.0, 4.8, 3.6, 5.8, 12.4],
            'q3': [6.0, 4.5, 7.0, 16.0, 6.4, 4.6, 7.4, 15.2],
            'upper': [9.0, 7.0, 11.0, 22.0, 9.2, 6.8, 11.5, 21.0],
            'lab': [
                'Morning', 'Morning', 'Morning', 'Morning', 'Evening',
                'Evening', 'Evening', 'Evening',
            ],
        },
    )

    print(boxes_lab)

    chart = pe.Boxes(
        data=boxes_lab,
        label='label',
        lower='lower',
        q1='q1',
        median='median',
        q3='q3',
        upper='upper',
        TitleParams=pe.TitleParams(
            text='Summaries',
        ),
        group='lab',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/boxes-facet.py)

    ![One panel per lab](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/boxes-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    boxes <- data.table(
      label=c("Espresso","Tea","Pastry","Lunch","Retail","Other"),
      lower=c(2,2,3,8,4,1),
      q1=c(3.5,3,4,11,9,2),
      median=c(4.5,3.5,5.5,13,14,3),
      q3=c(6,4.5,7,16,21,5),
      upper=c(9,7,11,22,36,8)
    )
    print(boxes)
    chart <- Boxes(
      data = boxes,
      label = "label",
      lower = "lower",
      q1 = "q1",
      median = "median",
      q3 = "q3",
      upper = "upper",
      theme = "aurora"
    )

    print(formals(Boxes))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Summaries", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/boxes.R)

    ![Boxes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/boxes-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    boxes = pl.DataFrame({
        "label": ["Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"],
        "lower": [2.0, 2.0, 3.0, 8.0, 4.0, 1.0],
        "q1": [3.5, 3.0, 4.0, 11.0, 9.0, 2.0],
        "median": [4.5, 3.5, 5.5, 13.0, 14.0, 3.0],
        "q3": [6.0, 4.5, 7.0, 16.0, 21.0, 5.0],
        "upper": [9.0, 7.0, 11.0, 22.0, 36.0, 8.0],
    })
    print(boxes)
    chart = pe.Boxes(
        data=boxes,
        label='label',
        lower='lower',
        q1='q1',
        median='median',
        q3='q3',
        upper='upper',
        theme='aurora',
    )

    import inspect
    print(inspect.signature(pe.Boxes))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Summaries', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/boxes.py)

    ![Boxes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/boxes-customized-python.png)
