# Grouping and display

Use a group column to distinguish series. Use `DisplayParams(type="grid")` to place groups in separate panels. Set common axis bounds when comparing magnitudes across panels.

## Connected Analytics

[Open the interactive dispatch board](../live/connected/index.html)

[![Four records and 49 orders selected](../images/showcase/connected.png)](../live/connected/index.html)

### Install the optional panels

For all four engines use Python 3.11–3.14. The connected extra installs TableEngine, TextEngine (distributed as `textengine-py`) and DiagramEngine. For chart-only work install `plotengine` on Python 3.10 or newer.

```sh
python -m pip install "plotengine[connected]"
```

In R, install the authoring packages from GitHub. Windows source builds require Rtools.

```r
install.packages("remotes")
for (pkg in c("PlotEngine", "TableEngine", "TextEngine", "DiagramEngine")) {
  remotes::install_github(paste0("AdrianAntico/", pkg))
}
```

Recipients need only the exported folder and a browser. The ordinary Data View toolbar ships with PlotEngine.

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

This example uses one scatter series and a single column dataset. A visible mark must map to a linked field. For 3D points and networks, see the mark mappings below.

[Run in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/scatter_display.py) · [Run in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/scatter_display.R)

#### Link slices, cells, nodes and 3D points

[Run the 29-plot example in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/mark_display.R) · [Run it in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/mark_display.py)

Select **Port** in the pie and **Bay** in the funnel. The reversed store table, order chart, dispatch text and diagram now show two stores and 28 orders. Search for Bay in the table to narrow the selection to 10 orders. Clear the search to recover both.

Use `link_by` for the text field that connects records. Named slices, stages, tree nodes, regions and network nodes can match automatically when the labels or IDs identify a single table column. For a numeric mark such as a 3D point, supply its identity in `link_marks`. Each slot corresponds to a **plot** in display order. Omit the table, text and diagram from that list.

=== "Python"

    ```python
    import plotengine as p
    import polars as pl
    import tableengine as t

    data = pl.DataFrame({"Store": ["Lake", "Port", "Bay"], "Minutes": [3, 6, 8],
                         "Orders": [12, 18, 10], "Staff": [2, 3, 1]})
    points = p.Points3D(data, x="Minutes", y="Orders", z="Staff")
    bars = p.Bars(data, x="Store", y="Orders")
    board = p.Display([points, t.Table(data.reverse()), bars], link_by="Store",
                      link_selection="multiple",
                      link_marks=[{"Store": data["Store"].to_list()}, None])
    p.Export(board, "stores")
    ```

=== "R"

    ```r
    library(PlotEngine)
    data <- data.table::data.table(Store=c("Lake","Port","Bay"), Minutes=c(3,6,8),
                                   Orders=c(12,18,10), Staff=c(2,3,1))
    points <- Points3D(data, x="Minutes", y="Orders", z="Staff")
    bars <- Bars(data, x="Store", y="Orders")
    board <- Display(list(points, TableEngine::Table(data[.N:1]), bars), link_by="Store",
                     link_selection="multiple",
                     link_marks=list(list(Store=data$Store), NULL))
    Export(board, "stores")
    ```

Supply labels in the series' original mark order, before interactive sorting or zoom. For a tree, visit the parent before its children. Each label must exist in the linked table. Repeated keys select every matching record. For a heatmap, use a unique cell ID to select one cell or repeat a region key across that region's cells. Rebuild the mapping when reordering the source observations.

- Native selectors keep their original values, positions within the data and hierarchy. The selection emphasizes matches. Use a separate grouped detail chart with `link_aggregate` for recalculated totals.
- A node click selects that node's key. In multiple mode a flow edge selects its two endpoints. This does not identify one transaction between them.
- Clickable line and area points need visible symbols. Use `SeriesParams(showSymbol=True, symbolSize=10)` in Python or `SeriesParams(showSymbol=TRUE, symbolSize=10)` in R.
- One mark per key is unnecessary. A meaningful identity for each selectable mark is essential. Continuous surfaces, 3D paths, river bands, arbitrary layered scenes and composite diagnostics have no general mark mapping. Use a discrete companion plot for those selections. Box and lasso linking applies to keyed Cartesian scatter plots. A 3D plot uses clicks.

#### Combine selections across charts

Set `link_by=["Region", "Product"]` in Python or `link_by=c("Region", "Product")` in R, with `link_selection="multiple"` and `link_aggregate="sum"`. Supply the original detail table. Each plot needs one linked field on an axis. With aggregation enabled, each selector (the first plot for a field) applies every filter except its own column filter. A search applies to both. All categories stay on the axis. Empty groups show zero for sums and counts, and no value for means or extrema. Omit aggregation to keep authored selector values. Subsequent plots show matching records grouped by their own field.

Click North and South. Product now shows Books 30, Games 19 and Music 14. Click Books and Games. Region now shows North 22, South 27 and West 23. West remains available to add. A record must match either region **and** either product. The four matching records sum to 49 orders. Clear Region to include all regions while keeping Books and Games. The table's filtered CSV follows the same rules.

Use `{{keys:Region}}` and `{{keys:Product}}` in text or diagram labels to list the distinct values in matching rows. `{{keys}}` uses the first field.

[Cross-filter in Python](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/cross_filter.py) · [Cross-filter in R](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/cross_filter.R)

The links work offline. Saving captures the authored display, not a browser session's current filters.

`Save()` captures the companion documents. After `Open()`, recreate the display with a revised document to change that panel. Chart options and live chart updates do not edit companion documents. `Mount()` includes them in the layout HTML and counts only charts in its chart list.


## Connected Applications

PlotEngine 0.5.0 lets you publish a custom HTML page with linked charts, tables, text and diagrams. Follow the [seven-page bike demand example](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/decomposition) to inspect prediction errors, change the selected measure and explore the underlying records.

Use TableEngine 2.0.2 or newer for large linked tables. Eligible read-only tables with at least 50,000 rows display the visible blocks while calculating filters and totals over all matching records. The file still includes every row. Share it only with readers who can access the full dataset.

Build a page around a linked board with your own controls and calculations. Each example opens as a single file. Save it locally to keep the charts, filters, narrative, diagram and data available offline. The source links in the footer require a connection.

| Open an example | Try this |
| --- | --- |
| [Flight desk](../live/applications/flights.html) | Choose 19:00, then JFK and EWR, then July. Export the two matching rows. |
| [Campaign desk](../live/applications/campaign.html) | Change the price per contact and compare the historical response rates. |
| [Curve watch](../live/applications/yields.html) | Choose 2023. How far must long yields rise to reverse the mean inversion? |
| [Stock room](../live/applications/inventory.html) | Select item 47566. The cheaper ordering policy changes. |
| [Model lab](../live/applications/models.html) | Adding airport improves the overall holdout score. Does it help at Newark? |

[Build all five examples or start with the R dispatch desk](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/applications)

Use the dispatch board from the cross-filter scripts above with Region and Product linked and multiple selection enabled. In Python assign the display to `board` and import PlotEngine as `pe`. In both languages, place exactly one `<!--plotengine-->` inside your trusted HTML body. Put scripts that use the handle after that slot.

=== "Python"

    ```python
    template = '<!doctype html><title>Orders</title><h1>Orders</h1><!--plotengine-->'
    pe.ExportApplication(board, "orders.html", template)
    ```

=== "R"

    ```r
    template <- "<!doctype html><title>Orders</title><h1>Orders</h1><!--plotengine-->"
    PlotEngine::ExportApplication(board, "orders.html", template)
    ```

Use the handle from a script after the slot. The table owns the filters. Values within a field combine with OR, separate fields combine with AND. Each selector reflects the other fields.

```js
const app = window.plotApplication;
const unsubscribe = app.subscribe(({count, sums}) => {
  document.querySelector("h1").textContent = count + " records";
});
app.ready.then(() => app.select("Region", ["North", "South"]));
```

- `inspect()` returns a copy of the latest count, sums and dimensions. Before the first result it returns null. Subscribe to observe changes after asynchronous selections.
- Use `link_selection="multiple"` for sets. Select text keys. Pass `null` to clear that field or `[]` to match nothing.
- `appearance("light")` and `appearance("dark")` change the panels. Style the surrounding page in your template.
- `update(0, {title: {text: "Selected orders"}})` styles the first chart. The index counts charts only, starting at zero. Supported settings are title, grid, legend, tooltip, textStyle, color and backgroundColor.
- Call `unsubscribe()` to stop listening. `dispose()` removes the mounted panels and observers. For new data, use the ordered scripts from Assets once and call `PlotEngine.application.mount(emptyElement, record)` with the parsed JSON from a new Mount. Each mount returns its own handle.

Include one complete linked TableEngine table. Its rows are embedded in the file. Filtering is for exploration and cannot restrict access to sensitive records. Only load trusted templates and mount records. Use Save on the display to retain the authored model and keep the template separately. Browser selections last until the page is reloaded.

### Revisit a chart without rebuilding it

For custom pages with canvas charts, create one cache per application after the scripts load.
Give each chart a stable key and change its revision whenever its data, styling or options change.
The option builder runs on a miss or a changed revision. Each call binds the current click handler.

~~~js
const charts = PlotEngine.application.chartCache({maxIdle: 12, maxCanvasBytes: 16 * 1024 * 1024})
const chart = charts.show(host, 'rides', revision, () => option, onPoint)
// Before removing the chart's sized container
charts.release(host)
// When the application closes
charts.dispose()
~~~

Use a connected, dedicated container with a nonzero width and height. Releasing it detaches
the chart and clears the click callback. Call `show` again with the same key to reattach it.
`has(key)` checks for an idle instance. `inspect()` reports active and parked counts and
estimated idle canvas bytes. The oldest inactive charts are disposed first. Active charts,
JavaScript objects and GPU overhead are outside the idle pixel budget. This applies to
individual figures. Continue to use `mount` and its handle for linked boards.

[Detailed guide](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/DISPLAY-PARAMS.md)
