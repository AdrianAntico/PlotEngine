# Getting started in Python

Use Python 3.10 or newer. Install from PyPI.

```sh
pip install plotengine
```

PlotEngine accepts both **pandas and Polars DataFrames**. For pandas support, run `pip install "plotengine[pandas]"`. If your x-axis uses a pandas index, call `df.reset_index()` first to make it a column.

For a source checkout, run `python -m pip install ./python` from the repository root.

## Plot twelve months of counter takings

Choose the tab for your installation. This example uses the light `arctic` theme. Change it to `nocturne` for a dark chart or [browse all themes](../gallery/themes.md).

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

    chart = pe.Lines(
        theme=pe.Theme("arctic"),
        data=sales,
        x='month',
        y='amount',
        TitleParams=pe.TitleParams(text='Counter takings'),
    )

    pe.Export(chart, "counter-report")
    ```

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

    chart <- Lines(
      theme = Theme("arctic"),
      data = sales,
      x = "month",
      y = "amount",
      TitleParams = TitleParams(text = "Counter takings")
    )

    Export(chart, "counter-report")
    ```

## Check the result

Open `counter-report/index.html` in a browser. Hover over July to check the peak of 74. For another export, choose a new folder name. Share the directory with its assets. [Save and reopen an editable chart](../guides/lifecycle.md).
