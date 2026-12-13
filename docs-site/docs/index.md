# PlotEngine

Build the same interactive chart in R and Python, refresh it with new data and share it offline.

## Why PlotEngine?

- **Move between R and Python without relearning the chart.** The [R](reference/r.md) and [Python](reference/python.md) APIs share chart names and 250 named `*Params` constructors.
- **Choose the view that fits the question.** Explore [33 chart families](gallery/types.md), [32 themes](gallery/themes.md) and [WebGL surfaces and 3D points](guides/spatial.md) with runnable examples.
- **Fine-tune a chart without another coding cycle.** [Plot Studio](guides/studio.md) opens saved Python charts locally so you can edit mappings and styling against a live preview.
- **Refresh a recurring report without rebuilding it.** [Save, reopen and update](guides/refresh.md) the chart with new rows, then check the result against a fresh build.
- **Keep a Shiny chart live.** [Send updates from a reactive observer](guides/live.md) to the chart already mounted in the app.
- **Deliver the format your audience needs.** [Offline HTML](guides/lifecycle.md) keeps interactivity, while [PowerPoint and Word](guides/office.md) support editable charts or image fallbacks by chart type.

## Try the chart

**Which months paid for the year’s growth?** This illustrative shop gained 65 units. Hover over July and November to compare takings with last year and see the monthly difference.

<iframe src="live/comparison/index.html" title="Counter takings and monthly changes" width="100%" height="660"></iframe>

[Full width](live/comparison/index.html) · [R recipe](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.R) · [Python recipe](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.py)

### Start with a single line

Hover over a month or drag the navigator to inspect a shorter period.

<iframe src="live/counter/index.html" title="Monthly counter takings" loading="lazy" width="100%" height="490"></iframe>

[Build this chart in R](start/r.md) · [Build it in Python](start/python.md) · [Choose a chart](gallery/types.md)

## How it compares

**Choose PlotEngine for recurring reports, especially when your team works in both R and Python.** Use the same chart and settings names in either language. When next month’s numbers arrive, [reopen the chart and refresh its data](guides/refresh.md), then share an [interactive offline copy](guides/lifecycle.md) or put it in [PowerPoint or Word](guides/office.md).

| Library | Language and settings | Chart range and 3D | Themes | Sharing and editing |
|---|---|---|---|---|
| **PlotEngine** | R data.table and Python Polars, matching `*Params` | 33 families plus native variants, WebGL | 32 named designs | Editable [archives](guides/refresh.md), offline folder, slides and documents |
| [echarts4r](https://echarts4r.john-coene.com/reference/) | R data frames and pipes | ECharts, maps and GL series | Built-ins and custom themes | RDS, [HTML widgets](https://rdrr.io/cran/htmlwidgets/man/saveWidget.html), Shiny |
| [Plotly](https://plotly.com/python/) | R lists and Python graph objects, different APIs | Statistical, scientific and [3D](https://plotly.com/python/3d-charts/) | Templates | Figure JSON, [single HTML file](https://plotly.com/python/interactive-html-export/), static images |
| [pyecharts](https://github.com/pyecharts/pyecharts) | Python series and typed `opts` | ECharts and 3D chart classes | Named and custom themes | HTML templates and option JSON, local assets for offline use |

**When does another library fit better?** For a pipe-first R workflow, echarts4r fits naturally. Plotly is a good fit for [Dash](https://dash.plotly.com/) or delivery as a single HTML file. For direct control of ECharts options and HTML templates in Python, consider pyecharts.

### Opening a large line chart

At one million points, **PlotEngine Python produced the smallest folder** and **pyecharts opened first**. If opening time matters most, check the size you actually use.

Median offline render time in seconds / complete export in decimal MB.

| Export | 10,000 | 100,000 | 1,000,000 |
|---|---:|---:|---:|
| PlotEngine Python | 0.385 / 1.58 | 0.817 / 2.45 | 8.816 / 12.05 |
| PlotEngine R | 0.405 / 2.28 | 0.803 / 3.15 | 9.165 / 12.75 |
| echarts4r | 0.250 / 3.82 | 0.487 / 5.77 | 3.186 / 26.17 |
| pyecharts | 0.201 / 2.26 | 0.452 / 12.67 | 2.866 / 118.57 |
| Plotly Python (Scattergl) | 1.338 / 4.91 | 2.937 / 5.78 | 19.353 / 15.38 |

Three new pages per size in one running headless Chromium on Windows. The clock runs from local navigation through the supplied point count, chart axes and two animation frames. It excludes construction, export and browser launch. The same signal uses each library’s own styling and controls. PlotEngine includes a zoom slider. Pyecharts uses a local ECharts script. WebGL performance depends on the machine.

[Python harness](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/line_benchmark.py) · [R exports](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/line_benchmark.R) · [Versions, bytes and all runs](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/line-results.json)
