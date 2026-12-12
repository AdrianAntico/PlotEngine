# Getting started in Python

```sh
python -m pip install plotengine
```

Until the first PyPI release, install from a checkout with `python -m pip install ./python`.

## Plot twelve months of counter takings

=== "R"

    ```r
    library(PlotEngine)

    library(data.table)

    sales <- data.table(
      month = c(
        "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct",
        "Nov", "Dec"
      ),
      amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
      plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
    )

    print(sales)

    chart <- Lines(
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(text = "Counter takings")
    )
    ```

    [Download the R program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-minimal.R)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-minimal-r.png)

=== "Python"

    ```python
    import polars as pl

    import plotengine as pe

    sales = pl.DataFrame(
        {
            'month': [
                'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep',
                'Oct', 'Nov', 'Dec',
            ],
            'amount': [
                42.0, 39.0, 48.0, 55.0, 61.0, 68.0, 74.0, 71.0, 63.0, 58.0,
                52.0, 70.0,
            ],
            'plan': [
                44.0, 44.0, 50.0, 54.0, 60.0, 66.0, 70.0, 70.0, 64.0, 58.0,
                54.0, 66.0,
            ],
        },
    )

    print(sales)

    chart = pe.Lines(
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(text='Counter takings'),
    )
    ```

    [Download the Python program](https://github.com/AdrianAntico/PlotEngine/blob/main/inst/examples/plotengine/readme/lines-single-minimal.py)

    ![Single series, minimal](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-minimal-python.png)

## Share the chart

```python
pe.Export(chart, "counter-report")
```

Open `counter-report/index.html` in a browser. Share the directory with its assets. [Save and reopen an editable chart](../guides/lifecycle.md).
