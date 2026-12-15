# PlotEngine

Build an interactive chart from your data, refresh it with new data and share it offline.

PlotEngine bundles [Apache ECharts 6.1.0](https://github.com/AdrianAntico/PlotEngine/blob/main/THIRD_PARTY_NOTICES) as its JavaScript rendering engine and ECharts-GL 2.1.0 for WebGL.

![PlotEngine for R and Python](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/docs/images/showcase/hero.png)

```sh
pip install plotengine
```

PlotEngine accepts both **pandas and Polars DataFrames**. For pandas support, run `pip install "plotengine[pandas]"`.

## Connected Analytics

Click a region, narrow the results by product and export the matching orders. The charts, table, text and diagram update together offline.

On Python 3.11–3.14, install `python -m pip install "plotengine[connected]"` to author all four panels. The chart library alone supports Python 3.10 and newer.

[Build a seven-page demand analysis](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/decomposition) with a custom HTML layout, linked filters and a record explorer. The offline file contains all embedded rows.

[Run the linked example](https://github.com/AdrianAntico/PlotEngine/blob/main/dev/tools/cross_filter.py) · [Explore the chart showcase](https://github.com/AdrianAntico/PlotEngine#chart-showcase)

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
    TitleParams=pe.TitleParams(text="Counter takings"),
)

from pathlib import Path
from uuid import uuid4
out = Path("counter-report")
if out.exists():
    out = Path(f"counter-{uuid4().hex[:8]}")
pe.Export(chart, out)
print(out / "index.html")
```

Open the printed `index.html` path and hover over July to compare 74 this year against 46 last year.
Share the whole folder so the chart can load its local assets.

[Add monthly gains and losses](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/counter.py) to see how July and August supplied 56 of the 65 extra units.

![Counter takings with changes relative to last year](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/docs/images/showcase/counter-comparison.png)

## Explore real data

Follow 13 storms across the North Atlantic. The brightest pink segments mark winds of at least 137 knots.

![Atlantic storms in 2025 with peak winds annotated](https://raw.githubusercontent.com/AdrianAntico/PlotEngine/main/docs-site/docs/images/showcase/story-ocean.png)

[Explore the gallery](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/docs/gallery/real-world.md) · [PlotEngine on GitHub](https://github.com/AdrianAntico/PlotEngine) · [Apache License 2.0](https://github.com/AdrianAntico/PlotEngine/blob/main/LICENSE)
