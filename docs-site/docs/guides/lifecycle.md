# Save, open, export and mount

Save the editable chart to continue working. Export an HTML publication for a reader. To embed a chart in a host application, use Assets and Mount. [Executable lifecycle examples](recipes.md).

## Inspect the numbers behind a chart

Choose **Data** in the chart toolbar. Click a column heading to sort, then click again to reverse the order. On a heatmap, each row pairs the two category labels with the cell value. Look for January sales of **38.25** in the example below.

![Dark heatmap grid showing each month, measure and value](../images/data-view/after-heatmap-nocturne.png)

The grid shows the chart's source rows, including rows outside the zoom window. A shared dataset appears once. Sorting uses the underlying values even when the display rounds to four decimal places. The grid is read-only. Use `Update` to change the observations.

**Hide the Data button** by passing the following argument to your chart constructor. Set `show` to true to request it explicitly.

=== "R"

    ```r
    ToolboxParams = ToolboxParams(
      FeatureParams = FeatureParams(DataViewParams = DataViewParams(show = FALSE))
    )
    ```

=== "Python"

    ```python
    ToolboxParams=pe.ToolboxParams(
        FeatureParams=pe.FeatureParams(DataViewParams=pe.DataViewParams(show=False))
    )
    ```

**Offline use.** `Export` includes the TableEngine browser runtime once per publication. When embedding with `Mount`, load all scripts from `Assets` once per page. The grid initializes when you open Data. You do not need a separate TableEngine installation.



[Detailed guide](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/PUBLIC-API-WORKFLOWS.md)
