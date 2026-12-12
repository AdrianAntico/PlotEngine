# Refresh a saved chart

Save the layout once. Next month, replace the rows while keeping the column names.
R keeps its editable object in an RDS file and Python uses JSON. Each example checks that the updated line has the same plotted series as a new chart built on the replacement data.

=== "R"

    ```r
    library(PlotEngine)
    library(data.table)
    initial <- data.table(day = 1:3, sales = c(8, 13, 11))
    later <- data.table(day = 4:6, sales = c(9, 15, 18))
    chart <- Lines(initial, x = "day", y = "sales", theme = "aurora")
    path <- tempfile(fileext = ".rds")
    Save(chart, path)
    updated <- Update(Open(path), data = later)
    fresh <- Lines(later, x = "day", y = "sales", theme = "aurora")
    stopifnot(identical(PlotOption(updated)$series, PlotOption(fresh)$series))
    ```

=== "Python"

    ```python
    from pathlib import Path
    from tempfile import TemporaryDirectory
    import polars as pl
    import plotengine as pe

    initial = pl.DataFrame({"day": [1, 2, 3], "sales": [8, 13, 11]})
    later = pl.DataFrame({"day": [4, 5, 6], "sales": [9, 15, 18]})
    chart = pe.Lines(initial, x="day", y="sales", theme="aurora")
    with TemporaryDirectory() as folder:
        path = Path(folder) / "chart.json"
        pe.Save(chart, path)
        updated = pe.Update(pe.Open(path), data=later)
    fresh = pe.Lines(later, x="day", y="sales", theme="aurora")
    assert pe.PlotOption(updated)["series"] == pe.PlotOption(fresh)["series"]
    ```

Use [Export](lifecycle.md) for the reader’s copy. Keep the saved chart for the next refresh.
