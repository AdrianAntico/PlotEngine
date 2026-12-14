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

Open `dispatch/index.html` offline. Search for South in the table and download the filtered rows. The chart keeps all six stations for context. Each panel retains its own controls and appearance. Table filters apply only to the table.

`Save()` captures the companion documents. After `Open()`, recreate the display with a revised document to change that panel. Chart options and live chart updates do not edit companion documents. `Mount()` includes them in the layout HTML and counts only charts in its chart list.

[Detailed guide](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/source/docs/DISPLAY-PARAMS.md)
