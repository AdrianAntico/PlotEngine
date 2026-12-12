# PlotEngine

Turn a Polars table into an interactive chart, explore individual observations in your browser and share the result as offline HTML.

```sh
pip install plotengine
```

## Plot twelve months of sales in 30 seconds

A shop wants to see when sales peaked. Supply the month names in calendar order and map the two columns to the axes.

```python
import polars as pl
import plotengine as pe

sales = pl.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
              "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "amount": [42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70],
})

chart = pe.Lines(
    sales, x="month", y="amount",
    TitleParams=pe.TitleParams(text="Counter takings"),
)
pe.Export(chart, "counter-report")
```

Open `counter-report/index.html` and hover over July to read the peak of 74. Share the whole `counter-report` folder so the chart can load its local assets.

![Monthly counter takings peak in July](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/man/figures/readme-14/lines-single-minimal-python.png)

## Explore a different question

A heatmap lets you compare Treasury yields across maturities and dates. A map lets you see where deep earthquakes cluster, with circle size representing magnitude.

![US Treasury yields by month and maturity](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/real-world-gallery/screenshots/yields.png)

![Earthquakes by location, depth and magnitude](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/real-world-gallery/screenshots/earthquakes.png)

Use `pe.Discover()` to browse chart families and themes, or `pe.Discover("Lines")` to inspect the settings for a line chart. Use `pe.Save` and `pe.Open` to keep an editable copy.

[PlotEngine on GitHub](https://github.com/AdrianAntico/PlotEngine) · [Apache License 2.0](https://github.com/AdrianAntico/PlotEngine/blob/main/LICENSE)
