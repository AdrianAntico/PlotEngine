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

The links work offline. Saving captures the authored display, not a browser session's current filters.

`Save()` captures the companion documents. After `Open()`, recreate the display with a revised document to change that panel. Chart options and live chart updates do not edit companion documents. `Mount()` includes them in the layout HTML and counts only charts in its chart list.

[Detailed guide](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/DISPLAY-PARAMS.md)
