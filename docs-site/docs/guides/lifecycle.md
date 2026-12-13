# Save, open, export and mount

Save the editable chart to continue working. Export an HTML publication for a reader. To embed a chart in a host application, use Assets and Mount. [Executable lifecycle examples](recipes.md).

## Inspect the numbers behind a chart

Choose **Data** in the chart toolbar to open the TableEngine table. January sales were **38,251.25** against a plan of **40,000**. Sort the Sales column, search for a month, or use **Export CSV** to download the matching records.

![Monthly revenue heatmap opened as a table with Sales and Plan side by side](../images/data-view/after-heatmap-nocturne.png)

### Choose a layout

The default `wide` layout places series side by side. A heatmap uses the vertical categories as columns. Repeated observations stay separate, and an absent combination stays empty. Scatter plots keep individual observations with their coordinates, size and group when supplied.

![Two stores on each date](../images/data-view/after-date-porcelain.png)

When the columns exceed the available width, scroll along the bottom to see the remaining series. The row count stays visible beside long titles. Hover over a shortened title to read it in full.

![Ten branches across two days with a single horizontal scrollbar below the table](../images/data-view/after-overflow-nocturne.png)

Use `layout="long"` for one row per series observation. The following examples use the same three months and two measures.

=== "R"

    ```r
    library(PlotEngine)
    sales <- data.table::data.table(
      Month = c("Jan", "Feb", "Mar"),
      Sales = c(38251.25, 41300, 46020.40),
      Plan = c(40000, 42000, 44000)
    )
    chart <- Lines(sales, x = "Month", y = c("Sales", "Plan"),
      ToolboxParams = ToolboxParams(
        FeatureParams = FeatureParams(DataViewParams = DataViewParams(layout = "long"))
      )
    )
    Export(chart, "monthly-r")
    ```

=== "Python"

    ```python
    import plotengine as pe
    import polars as pl

    sales = pl.DataFrame({
        "Month": ["Jan", "Feb", "Mar"],
        "Sales": [38251.25, 41300, 46020.40],
        "Plan": [40000, 42000, 44000],
    })
    chart = pe.Lines(sales, x="Month", y=["Sales", "Plan"],
        ToolboxParams=pe.ToolboxParams(
            FeatureParams=pe.FeatureParams(DataViewParams=pe.DataViewParams(layout="long"))
        )
    )
    pe.Export(chart, "monthly-python")
    ```

Pass `show=FALSE` in R or `show=False` in Python to `DataViewParams` to hide the button. Use `Update` to change the chart observations.

### Copy or export

**Copy** uses the selected row. With no selection it copies the matching rows in their current order. **Export CSV** offers all, filtered or selected rows. Numbers display with grouped thousands and a consistent precision per column. Sorting and CSV use the underlying numeric values.

**Offline use.** `Export` includes the shared TableEngine runtime and theme definitions. With `Mount`, load the scripts from `Assets` once per page. No separate TableEngine installation is required.



[Detailed guide](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/PUBLIC-API-WORKFLOWS.md)
