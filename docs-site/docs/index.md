# PlotEngine

Build the same interactive chart in R and Python, refresh it with new data and share it offline.

## Why PlotEngine?

- **Learn one API for two languages.** [R](reference/r.md) and [Python](reference/python.md) share 250 named `*Params` constructors.
- **Reuse last month’s design.** [Reopen a line chart and replace its rows](guides/refresh.md) to reproduce a fresh chart’s series.
- **Keep your table wide.** [Compare two years](https://github.com/AdrianAntico/PlotEngine/tree/main#a-line-chart-in-30-seconds) by naming both columns in a data.table or Polars frame.
- **Find settings as you work.** [`Discover("Lines")`](guides/params.md) lists typed controls for axes, titles and tooltips.
- **Share interactivity offline.** [`Export`](guides/lifecycle.md) bundles the chart and browser assets in a folder your reader can open locally.

## Try the chart

Hover over a month or drag the navigator to inspect a shorter period.

<iframe src="live/counter/index.html" title="Monthly counter takings" loading="lazy" width="100%" height="490"></iframe>

[Build this chart in R](start/r.md) · [Build it in Python](start/python.md) · [Choose a chart](gallery/types.md)

## How it compares

| Library | Languages and frame input | Settings | Save, reopen and edit | Offline HTML |
|---|---|---|---|---|
| **PlotEngine** | R data.table · Python Polars | Named `*Params` | [`Save` → `Open` → `Update(data=…)`](guides/refresh.md) | Folder with local assets |
| [echarts4r](https://echarts4r.john-coene.com/) | R data frames | Pipeable helpers and lists | RDS round trip and widget helpers | [`saveWidget`](https://rdrr.io/cran/htmlwidgets/man/saveWidget.html) |
| [Plotly](https://plotly.com/python/px-arguments/) | [R](https://plotly.com/r/) data frames · Python includes Polars | R lists · Python graph objects | RDS in R · [figure JSON and updates](https://plotly.com/python/creating-and-updating-figures/) in Python | [Self-contained HTML](https://plotly.com/python/interactive-html-export/) |
| [pyecharts](https://github.com/pyecharts/pyecharts) | Python · [supply series](https://github.com/pyecharts/pyecharts/blob/master/pyecharts/charts/basic_charts/line.py) | Typed `opts` classes | [Dump options](https://github.com/pyecharts/pyecharts/blob/master/pyecharts/charts/base.py) and rebuild the chart | Embed JS or supply local assets |

Choose **echarts4r** for an R pipeline, **Plotly** for the [Dash ecosystem](https://dash.plotly.com/), or **pyecharts** for Python-first ECharts configuration.
PlotEngine fits a team maintaining the same recurring chart in both languages.
