# Radar

One row is one profile. Every variable needs an explicit min and max, and every value must sit inside those bounds. Values are not normalized.

## Two profiles



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    radar <- data.table(
      profile = c("Harbor", "Market"),
      clarity = c(8, 6),
      coverage = c(7, 9),
      stability = c(6, 7),
      speed = c(9, 5)
    )

    print(radar)

    chart <- Radar(
      data = radar,
      variables = c("clarity", "coverage", "stability", "speed"),
      bounds = list(
        clarity = c(0, 10),
        coverage = c(0, 10),
        stability = c(0, 10),
        speed = c(0, 10)
      ),
      label = "profile",
      TitleParams = TitleParams(text = "Profiles")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/radar-minimal.R)

    ![Two profiles](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/radar-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    radar = pl.DataFrame(
        {
            'profile': ['Harbor', 'Market'],
            'clarity': [8.0, 6.0],
            'coverage': [7.0, 9.0],
            'stability': [6.0, 7.0],
            'speed': [9.0, 5.0],
        },
    )

    print(radar)

    chart = pe.Radar(
        data=radar,
        variables=['clarity', 'coverage', 'stability', 'speed'],
        bounds={
            'clarity': [0, 10],
            'coverage': [0, 10],
            'stability': [0, 10],
            'speed': [0, 10],
        },
        label='profile',
        TitleParams=pe.TitleParams(text='Profiles'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/radar-minimal.py)

    ![Two profiles](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/radar-minimal-python.png)

## A named theme



=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    radar <- data.table(
      profile = c("Harbor", "Market"),
      clarity = c(8, 6),
      coverage = c(7, 9),
      stability = c(6, 7),
      speed = c(9, 5)
    )

    print(radar)

    chart <- Radar(
      data = radar,
      variables = c("clarity", "coverage", "stability", "speed"),
      bounds = list(
        clarity = c(0, 10),
        coverage = c(0, 10),
        stability = c(0, 10),
        speed = c(0, 10)
      ),
      label = "profile",
      TitleParams = TitleParams(
        text = "Profiles"
      ),
      theme = "editorial"
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/radar-common.R)

    ![A named theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/radar-common-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    radar = pl.DataFrame(
        {
            'profile': ['Harbor', 'Market'],
            'clarity': [8.0, 6.0],
            'coverage': [7.0, 9.0],
            'stability': [6.0, 7.0],
            'speed': [9.0, 5.0],
        },
    )

    print(radar)

    chart = pe.Radar(
        data=radar,
        variables=['clarity', 'coverage', 'stability', 'speed'],
        bounds={
            'clarity': [0, 10],
            'coverage': [0, 10],
            'stability': [0, 10],
            'speed': [0, 10],
        },
        label='profile',
        TitleParams=pe.TitleParams(
            text='Profiles',
        ),
        theme='editorial',
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/radar-common.py)

    ![A named theme](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/radar-common-python.png)

## A wider native radius

At least three distinct variables are required. group without DisplayParams is refused, because a radar is not a series split. Use DisplayParams=DisplayParams(type="grid") when each group should be its own chart.

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    radar <- data.table(
      profile = c("Harbor", "Market"),
      clarity = c(8, 6),
      coverage = c(7, 9),
      stability = c(6, 7),
      speed = c(9, 5)
    )

    print(radar)

    chart <- Radar(
      data = radar,
      variables = c("clarity", "coverage", "stability", "speed"),
      bounds = list(
        clarity = c(0, 10),
        coverage = c(0, 10),
        stability = c(0, 10),
        speed = c(0, 10)
      ),
      label = "profile",
      TitleParams = TitleParams(
        text = "Profiles"
      ),
      RadarParams = RadarParams(
        radius = "68%",
        center = c("50%", "45%")
      )
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/radar-advanced.R)

    ![A wider native radius](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/radar-advanced-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    radar = pl.DataFrame(
        {
            'profile': ['Harbor', 'Market'],
            'clarity': [8.0, 6.0],
            'coverage': [7.0, 9.0],
            'stability': [6.0, 7.0],
            'speed': [9.0, 5.0],
        },
    )

    print(radar)

    chart = pe.Radar(
        data=radar,
        variables=['clarity', 'coverage', 'stability', 'speed'],
        bounds={
            'clarity': [0, 10],
            'coverage': [0, 10],
            'stability': [0, 10],
            'speed': [0, 10],
        },
        label='profile',
        TitleParams=pe.TitleParams(
            text='Profiles',
        ),
        RadarParams=pe.RadarParams(
            radius='68%',
            center=['50%', '45%'],
        ),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/radar-advanced.py)

    ![A wider native radius](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/radar-advanced-python.png)

## From the first chart to a customized view

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    radar <- data.table(
      profile=c("Harbor","Market"),
      clarity=c(8,6),
      coverage=c(7,9),
      stability=c(6,7),
      speed=c(9,5)
    )
    print(radar)
    chart <- Radar(
      data = radar,
      variables = c("clarity", "coverage", "stability", "speed"),
      bounds = list(clarity = c(0, 10), coverage = c(0, 10), stability = c(0, 10), speed = c(0, 10)),
      label = "profile",
      theme = "aurora"
    )

    print(formals(Radar))
    print(PlotOption(chart))

    customized <- Update(
      chart,
      TitleParams = TitleParams(text = "Profiles", TextStyleParams = TextStyleParams(fontSize = 24)),
      TooltipParams = TooltipParams(confine = TRUE)
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/radar.R)

    ![Radar](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/radar-customized-r.png)

=== "Python"

    ```python
    import polars as pl
    import plotengine as pe
    radar = pl.DataFrame({"profile": ["Harbor", "Market"], "clarity": [8.0, 6.0], "coverage": [7.0, 9.0], "stability": [6.0, 7.0], "speed": [9.0, 5.0]})
    print(radar)
    chart = pe.Radar(
        data=radar,
        variables=['clarity', 'coverage', 'stability', 'speed'],
        bounds={'clarity': [0, 10], 'coverage': [0, 10], 'stability': [0, 10], 'speed': [0, 10]},
        label='profile',
        theme='aurora',
    )

    import inspect
    print(inspect.signature(pe.Radar))
    print(pe.PlotOption(chart))

    customized = pe.Update(
        chart,
        TitleParams=pe.TitleParams(text='Profiles', TextStyleParams=pe.TextStyleParams(fontSize=24)),
        TooltipParams=pe.TooltipParams(confine=True),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/atlas/radar.py)

    ![Radar](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/plotengine-atlas/radar-customized-python.png)
