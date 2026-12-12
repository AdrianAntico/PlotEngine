# PlotEngine

Build an interactive chart from a Polars frame, refresh it with new data and share it offline.

![PlotEngine for R and Python](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/docs/images/showcase/hero.png)

```sh
pip install plotengine
```

## Why PlotEngine?

- **Learn one API for two languages.** [R](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/reference/r.md) and [Python](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/reference/python.md) share 250 named `*Params` constructors.
- **Reuse last month’s design.** [Reopen a line chart and replace its rows](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/guides/refresh.md) to reproduce a fresh chart’s series.
- **Keep your table wide.** [Compare two years](https://github.com/AdrianAntico/PlotEngine/tree/main#a-line-chart-in-30-seconds) by naming both columns in a data.table or Polars frame.
- **Find settings as you work.** [`Discover("Lines")`](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/guides/params.md) lists typed controls for axes, titles and tooltips.
- **Share interactivity offline.** [`Export`](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/guides/lifecycle.md) bundles the chart and browser assets in a folder your reader can open locally.

[Compare PlotEngine with echarts4r, Plotly and pyecharts](https://github.com/AdrianAntico/PlotEngine#how-it-compares)

## Plot two years of sales in 30 seconds

```python
import calendar
import polars as pl
import plotengine as pe

sales = pl.DataFrame({
    "month": list(calendar.month_abbr)[1:],
    "prior": [36, 48, 54, 63, 59, 52,
              46, 43, 47, 62, 68, 58],
    "current": [42, 39, 48, 55, 61, 68,
               74, 71, 63, 58, 52, 70],
})

chart = pe.Lines(
    sales, x="month",
    y=["current", "prior"],
    theme="nocturne", height=350,
    smooth=True,
    ToolboxParams=pe.ToolboxParams(show=False),
    TitleParams=pe.TitleParams(
        text="Counter takings"
    ),
)

pe.Export(chart, "counter-report")
```

Open `counter-report/index.html` and hover over July to compare 74 this year against 46 last year.
Share the whole folder so the chart can load its local assets.

![Monthly counter takings for two years](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/docs/images/showcase/counter.png)

## Explore real data

See how 2,031 earthquakes trace the edges of tectonic plates. Dot size encodes magnitude and color encodes depth.

![Earthquakes by location, depth and magnitude](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/docs/images/showcase/epicenters.png)

[Explore the gallery](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/gallery/real-world.md) · [PlotEngine on GitHub](https://github.com/AdrianAntico/PlotEngine) · [Apache License 2.0](https://github.com/AdrianAntico/PlotEngine/blob/main/LICENSE)
