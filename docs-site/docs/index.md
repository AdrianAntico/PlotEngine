# PlotEngine

Build the same interactive chart in R and Python, refresh it with new data and share it offline.

PlotEngine bundles [Apache ECharts 6.1.0](https://github.com/AdrianAntico/PlotEngine/blob/main/THIRD_PARTY_NOTICES) as its JavaScript rendering engine and ECharts-GL 2.1.0 for WebGL.

## Why PlotEngine?

- **Move between R and Python without relearning the chart.** The [R](reference/r.md) and [Python](reference/python.md) APIs share chart names and 250 named `*Params` constructors.
- **Choose the view that fits the question.** Explore [33 chart families](gallery/types.md), [32 themes](gallery/themes.md) and [WebGL surfaces and 3D points](guides/spatial.md) with runnable examples.
- **Refresh a recurring report without rebuilding it.** [Save, reopen and update](guides/refresh.md) the chart with new rows, then check the result against a fresh build.
- **Keep a Shiny chart live.** [Send updates from a reactive observer](guides/live.md) to the chart already mounted in the app.
- **Deliver the format your audience needs.** [Offline HTML](guides/lifecycle.md) keeps interactivity, while [PowerPoint and Word](guides/office.md) support editable charts or image fallbacks by chart type.

## Connected Analytics

[![Select two regions and two products to see 49 orders](images/showcase/connected.png)](live/connected/index.html)

[Try the dispatch board](live/connected/index.html) · [Build it in R or Python](guides/groups.md#connected-analytics)

Select North and South, then Books and Games. Four records account for 49 orders. Search the table to narrow the selection across all panels.

[Build a seven-page demand analysis](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/decomposition) with your own layout, linked charts and a searchable record explorer.

## Try the chart

**Which months paid for the year’s growth?** This illustrative shop gained 65 units. Hover over July and November to compare takings with last year and see the monthly difference.

<iframe src="live/comparison/index.html" title="Counter takings and monthly changes" width="100%" height="660"></iframe>

[Full width](live/comparison/index.html) · [R recipe](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.R) · [Python recipe](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.py)

### Start with a single line

Hover over a month or drag the navigator to inspect a shorter period.

<iframe src="live/counter/index.html" title="Monthly counter takings" loading="lazy" width="100%" height="490"></iframe>

[Build this chart in R](start/r.md) · [Build it in Python](start/python.md) · [Choose a chart](gallery/types.md)

## Chart showcase

### The yield curve turned upside down

[![WebGL surface of 84 monthly yield curves across 11 maturities](images/showcase/story-terrain.png)](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/fieldnotes.py)

In June 2023, two-year Treasuries yielded 1.06 percentage points more than ten-year Treasuries. [Build this chart](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/fieldnotes.py)

### Across the Atlantic

[![Atlantic hurricane tracks with peak winds marked for Melissa, Erin and Humberto](images/showcase/story-ocean.png)](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/fieldnotes.py)

Follow the 2025 storm tracks to see where Melissa reached 165 knots. [Build this chart](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/fieldnotes.py)

### Where the world’s electricity came from

[![Electricity flows from nine sources into three groups](images/showcase/power.png)](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/power.py)

In 2025, solar generation came within 33 TWh of nuclear power, while fossil fuels still supplied 57.4% of the total. [Build this chart](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/power.py)

### A century of warming, month by month

[![Annual global temperatures and a heatmap of monthly anomalies from 1880 through 2025](images/showcase/story-climate.png)](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/fieldnotes.py)

Read 1,752 monthly temperature anomalies alongside the annual record to see how 2024 reached 1.28 °C above the 1951–1980 average. [Build this chart](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/fieldnotes.py)
