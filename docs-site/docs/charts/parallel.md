# Parallel

Each column is one supplied measurement and keeps its own range. ticket, wait, remake, and score are not rescaled onto one axis. Five or more axes keep that rule and use the dense axis treatment on a narrower page.

## Four axes

id names the observation. ticket, wait, remake, and score are supplied. A wait of 48 and a score of 30 stay on different scales.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    par <- data.table(
      id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
      ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
      wait = c(48, 22, 36, 18, 44, 26, 40, 20),
      remake = c(8, 16, 24, 14, 30, 12, 22, 28),
      score = c(30, 42, 18, 36, 14, 38, 26, 16)
    )

    print(par)

    chart <- Parallel(
      data = par,
      variables = c("ticket", "wait", "remake", "score"),
      id = "id",
      TitleParams = TitleParams(text = "Service measures")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-minimal.R)

    ![Four axes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    par = pl.DataFrame(
        {
            'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
            'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
            'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
            'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
            'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
        },
    )

    print(par)

    chart = pe.Parallel(
        data=par,
        variables=['ticket', 'wait', 'remake', 'score'],
        id='id',
        TitleParams=pe.TitleParams(text='Service measures'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-minimal.py)

    ![Four axes](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-minimal-python.png)

## One series per cohort



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    par_group <- data.table(
      id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
      ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
      wait = c(48, 22, 36, 18, 44, 26, 40, 20),
      remake = c(8, 16, 24, 14, 30, 12, 22, 28),
      score = c(30, 42, 18, 36, 14, 38, 26, 16),
      cohort = c(
        "Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend",
        "Weekend", "Weekend"
      )
    )

    print(par_group)

    chart <- Parallel(
      data = par_group,
      variables = c("ticket", "wait", "remake", "score"),
      id = "id",
      group = "cohort",
      TitleParams = TitleParams(
        text = "Service measures"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-group.R)

    ![One series per cohort](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-group-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    par_group = pl.DataFrame(
        {
            'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
            'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
            'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
            'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
            'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
            'cohort': [
                'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekend',
                'Weekend', 'Weekend', 'Weekend',
            ],
        },
    )

    print(par_group)

    chart = pe.Parallel(
        data=par_group,
        variables=['ticket', 'wait', 'remake', 'score'],
        id='id',
        group='cohort',
        TitleParams=pe.TitleParams(
            text='Service measures',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-group.py)

    ![One series per cohort](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-group-python.png)

## Five axes, two cohorts

Readable parallel-axis names are supplied column names. Explicitly renaming the prepared columns changes labels only; every observation and value is retained.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    par_dense <- data.table(
      id = c(
        "r01", "r02", "r03", "r04", "r05", "r06", "r07", "r08", "r09", "r10",
        "r11", "r12", "r13", "r14", "r15", "r16", "r17", "r18", "r19", "r20",
        "r21", "r22", "r23", "r24"
      ),
      density = c(
        14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23, 18, 33,
        29, 16, 25, 22, 30, 19
      ),
      roast = c(
        11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15, 9, 16,
        13, 8, 11, 12, 15, 10
      ),
      crema = c(
        4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6, 4, 7, 3
      ),
      acidity = c(
        6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4, 5, 3, 6
      ),
      soluble = c(
        19, 21, 18, 22, 20, 23, 17, 21, 19, 24, 16, 22, 20, 18, 23, 21, 19, 22,
        0.004, 24, 18, 21, 14000, 20
      ),
      cohort = c(rep("Weekday", 12), rep("Weekend", 12))
    )

    print(par_dense)

    labeled <- setnames(
      copy(
        par_dense
      ),
      c("density", "roast", "crema", "acidity", "soluble"),
      c(
        "Bean density", "Roast minutes", "Crema depth", "Cup acidity",
        "Soluble yield percent"
      )
    )

    chart <- Parallel(
      labeled,
      variables = c(
        "Bean density", "Roast minutes", "Crema depth", "Cup acidity",
        "Soluble yield percent"
      ),
      id = "id",
      group = "cohort",
      TitleParams = TitleParams(
        text = "Cup profiles"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-dense.R)

    ![Five axes, two cohorts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-dense-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    par_dense = pl.DataFrame(
        {
            'id': [
                'r01', 'r02', 'r03', 'r04', 'r05', 'r06', 'r07', 'r08', 'r09',
                'r10', 'r11', 'r12', 'r13', 'r14', 'r15', 'r16', 'r17', 'r18',
                'r19', 'r20', 'r21', 'r22', 'r23', 'r24',
            ],
            'density': [
                14, 18, 22, 28, 16, 24, 31, 19, 26, 21, 35, 17, 15, 20, 27, 23,
                18, 33, 29, 16, 25, 22, 30, 19,
            ],
            'roast': [
                11, 9, 13, 16, 10, 12, 15, 8, 14, 11, 17, 10, 12, 10, 14, 15,
                9, 16, 13, 8, 11, 12, 15, 10,
            ],
            'crema': [
                4, 6, 3, 7, 5, 8, 2, 6, 4, 5, 9, 3, 5, 4, 7, 6, 3, 8, 5, 2, 6,
                4, 7, 3,
            ],
            'acidity': [
                6, 4, 7, 3, 5, 8, 2, 6, 4, 5, 3, 7, 5, 6, 3, 4, 8, 2, 6, 7, 4,
                5, 3, 6,
            ],
            'soluble': [
                19.0, 21.0, 18.0, 22.0, 20.0, 23.0, 17.0, 21.0, 19.0, 24.0,
                16.0, 22.0, 20.0, 18.0, 23.0, 21.0, 19.0, 22.0, 0.004, 24.0,
                18.0, 21.0, 14000.0, 20.0,
            ],
            'cohort': [
                'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekday',
                'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekday',
                'Weekday', 'Weekday', 'Weekend', 'Weekend', 'Weekend',
                'Weekend', 'Weekend', 'Weekend', 'Weekend', 'Weekend',
                'Weekend', 'Weekend', 'Weekend', 'Weekend',
            ],
        },
    )

    print(par_dense)

    labeled = par_dense.rename(
        {
            'density': 'Bean density',
            'roast': 'Roast minutes',
            'crema': 'Crema depth',
            'acidity': 'Cup acidity',
            'soluble': 'Soluble yield percent',
        },
    )

    chart = pe.Parallel(
        labeled,
        variables=[
            'Bean density', 'Roast minutes', 'Crema depth', 'Cup acidity',
            'Soluble yield percent',
        ],
        id='id',
        group='cohort',
        TitleParams=pe.TitleParams(
            text='Cup profiles',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-dense.py)

    ![Five axes, two cohorts](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-dense-python.png)

## One panel per cohort

DisplayParams=DisplayParams(type="grid") builds one chart per cohort. group without DisplayParams keeps those cohorts as series on one chart.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    par_group <- data.table(
      id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
      ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
      wait = c(48, 22, 36, 18, 44, 26, 40, 20),
      remake = c(8, 16, 24, 14, 30, 12, 22, 28),
      score = c(30, 42, 18, 36, 14, 38, 26, 16),
      cohort = c(
        "Weekday", "Weekday", "Weekday", "Weekday", "Weekend", "Weekend",
        "Weekend", "Weekend"
      )
    )

    print(par_group)

    chart <- Parallel(
      data = par_group,
      variables = c("ticket", "wait", "remake", "score"),
      id = "id",
      TitleParams = TitleParams(
        text = "Service measures"
      ),
      group = "cohort",
      DisplayParams = DisplayParams(
        type = "grid"
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-facet.R)

    ![One panel per cohort](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-facet-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    par_group = pl.DataFrame(
        {
            'id': ['r1', 'r2', 'r3', 'r4', 'r5', 'r6', 'r7', 'r8'],
            'ticket': [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
            'wait': [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
            'remake': [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
            'score': [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
            'cohort': [
                'Weekday', 'Weekday', 'Weekday', 'Weekday', 'Weekend',
                'Weekend', 'Weekend', 'Weekend',
            ],
        },
    )

    print(par_group)

    chart = pe.Parallel(
        data=par_group,
        variables=['ticket', 'wait', 'remake', 'score'],
        id='id',
        TitleParams=pe.TitleParams(
            text='Service measures',
        ),
        group='cohort',
        DisplayParams=pe.DisplayParams(
            type='grid',
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/parallel-facet.py)

    ![One panel per cohort](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/parallel-facet-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    par <- data.table(
      id=c("r1","r2","r3","r4","r5","r6","r7","r8"),
      ticket=c(12,28,18,36,22,40,16,30),
      wait=c(48,22,36,18,44,26,40,20),
      remake=c(8,16,24,14,30,12,22,28),
      score=c(30,42,18,36,14,38,26,16)
    )
    print(par)
    chart <- Parallel(
      data = par,
      variables = c("ticket", "wait", "remake", "score"),
      id = "id",
      theme = "copper"
    )

    print(formals(Parallel))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Service measures", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/parallel.R)

    ![Parallel](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/parallel-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    par = pl.DataFrame({
        "id": ["r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"],
        "ticket": [12.0, 28.0, 18.0, 36.0, 22.0, 40.0, 16.0, 30.0],
        "wait": [48.0, 22.0, 36.0, 18.0, 44.0, 26.0, 40.0, 20.0],
        "remake": [8.0, 16.0, 24.0, 14.0, 30.0, 12.0, 22.0, 28.0],
        "score": [30.0, 42.0, 18.0, 36.0, 14.0, 38.0, 26.0, 16.0],
    })
    print(par)
    chart = pe.Parallel(
        data=par,
        variables=['ticket', 'wait', 'remake', 'score'],
        id='id',
        theme='copper',
    )

    import inspect
    print(inspect.signature(pe.Parallel))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Service measures', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/parallel.py)

    ![Parallel](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/parallel-customized-python.png)
