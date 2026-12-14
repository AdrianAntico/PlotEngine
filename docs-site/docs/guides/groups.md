# Grouping and display

Use a group column to distinguish series. Use `DisplayParams(type="grid")` to place groups in separate panels. Set common axis bounds when comparing magnitudes across panels.

## Put the chart, data and explanation together

Use `Display()` to place a chart beside an interactive table, a written finding and a process diagram. Pass the objects themselves. The same list works with `kind="board"`, `"tabs"` or `"sections"`.

=== "Python"

    ```python
    import plotengine as pe

    board = pe.Display([chart, table, note, route], kind="board", columns=2,
                       titles=["Dispatch volume", "Station totals", "Extra capacity", "South dispatch"])
    pe.Export(board, "dispatch")
    ```

    [Run the complete Python example](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/mixed_display.py)

=== "R"

    ```r
    board <- PlotEngine::Display(list(chart, tbl, note, route), kind = "board", columns = 2,
                                 titles = c("Dispatch volume", "Station totals", "Extra capacity", "South dispatch"))
    PlotEngine::Export(board, "dispatch")
    ```

    [Run the complete R example](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/mixed_display.R)

Install the packages for the panels you use when authoring or exporting. TableEngine supplies `Table()`, TextEngine supplies `Text()` and DiagramEngine supplies `Diagram()` and 3D scenes. Scene export also requires the scene renderer's dependencies. Chart-only displays need none of these packages.

Open `dispatch/index.html` offline. Search for South in the table and download the filtered rows. The chart keeps all six stations for context. Each panel retains its own controls and appearance. By default, filters apply only to the table.

### Link the panels

Add `link_by="Station"` to the same `Display()` call in either language. Use one filterable, unsuppressed table and a column dataset per chart. Use a single chart category for each distinct nonempty text key. The table can have many rows for each key. Use consistent casing. Row order can differ.

- Search the table for `th` to keep North and South. The bars show 22 and 41 orders.
- Click South to apply an exact Station filter. The table and filtered CSV contain South alone. Click again or choose **Clear Station** to remove that column filter while retaining the search.
- Use `{{sum:Orders}}`, `{{count}}` and `{{keys}}` in TextEngine text or a 2D diagram's title or node labels. These placeholders show the selected numeric sum, row count and keys. The diagram structure stays fixed. Static labels stay as written.

[Linked Python example](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/linked_mixed_display.py) · [Linked R example](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/linked_mixed_display.R)

#### Drill into a region

Use `link_by="Region"` to select every store belonging to a clicked region. Other table filters still apply. With `link_aggregate="sum"`, filtering the table to one store changes its regional bar to that store's orders. The chart measure and numeric table column must have the same name. Also available are `mean`, `min`, `max` and `count` (number of rows). Omit the aggregation to retain the supplied chart values for categories with matching rows.

`{{count}}` counts matching rows. `{{keys}}` lists distinct categories. `{{sum:Orders}}` sums all matching orders.

[Regional drill-down in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/region_display.py) · [Regional drill-down in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/region_display.R)

#### Select several regions

Add `link_selection="multiple"` alongside `link_by="Region"` in either language. The first plot keeps every category visible. Click a bar or its axis label, including a label with no matching orders. Click North and then South to see all five stores and 63 orders across both regions. Each additional click toggles one category. The other plots, table, text and diagram follow the matching records. Search and column filters narrow that selection further.

Remove a region with its selection button or click its bar again. **Clear Region** removes the bar selection while preserving table filters. **Reset view** in the table clears both. Omit `link_selection` to keep the default single-category behavior.

[Multi-select in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/multi_region.py) · [Multi-select in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/multi_region.R)

#### Brush a scatter plot

Use `Points(data, x="Minutes", y="Orders", keys="Store")` as the first chart and set `link_by="Store", link_selection="multiple"` on `Display`. Give each point a text identifier. The table can contain several records per store and can be sorted independently. Use a unique record ID instead if you want each point to select a single record.

Choose **Box Select** or **Lasso Select** in the plot toolbar. Draw around Port and Bay to see 28 orders in the detail chart, text and dispatch diagram. **Export CSV → Filtered rows** gives the two matching records. A new brush replaces the store selection. Brushing empty space gives zero rows. **Clear Store** removes that filter.

This example uses one scatter series and a single column dataset. A visible mark must map to a linked field. Arbitrary 3D objects and network edges have no automatic table mapping.

[Run in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/scatter_display.py) · [Run in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/scatter_display.R)

#### Combine selections across charts

Set `link_by=["Region", "Product"]` in Python or `link_by=c("Region", "Product")` in R, with `link_selection="multiple"` and `link_aggregate="sum"`. Supply the original detail table. Each plot needs one linked field on an axis. With aggregation enabled, each selector (the first plot for a field) applies every filter except its own column filter. A search applies to both. All categories stay on the axis. Empty groups show zero for sums and counts, and no value for means or extrema. Omit aggregation to keep authored selector values. Subsequent plots show matching records grouped by their own field.

Click North and South. Product now shows Books 30, Games 19 and Music 14. Click Books and Games. Region now shows North 22, South 27 and West 23. West remains available to add. A record must match either region **and** either product. The four matching records sum to 49 orders. Clear Region to include all regions while keeping Books and Games. The table's filtered CSV follows the same rules.

Use `{{keys:Region}}` and `{{keys:Product}}` in text or diagram labels to list the distinct values in matching rows. `{{keys}}` uses the first field.

[Cross-filter in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/cross_filter.py) · [Cross-filter in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/cross_filter.R)

The links work offline. Saving captures the authored display, not a browser session's current filters.

`Save()` captures the companion documents. After `Open()`, recreate the display with a revised document to change that panel. Chart options and live chart updates do not edit companion documents. `Mount()` includes them in the layout HTML and counts only charts in its chart list.

[Detailed guide](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/DISPLAY-PARAMS.md)
