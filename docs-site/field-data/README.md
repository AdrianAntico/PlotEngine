# Field notes

Install PlotEngine and run `python docs-site/yield_lab.py` from the checkout. Open the printed file offline. Choose a chart, then filter its records. Hover over a mark to read its value. Drag either surface to rotate it. All 31 charts are interactive. The Atlas adds inspection labels to annotated charts using [the original data](../atlas_live.py). The **Data** tab uses TableEngine. Sort columns, filter the source records and export CSV without changing the chart. The **R** and **Python** tabs show the matching PlotEngine calls highlighted by TextEngine. Download the script and its JSON file together. Run the script in their directory with PlotEngine installed and a new output directory name. The JSON holds prepared marks and annotations, so you can reproduce the chart without a data download or either presentation engine. The original transformations are in [fieldnotes.py](../fieldnotes.py), [cards.py](../cards.py), [power.py](../power.py) and [showcase_data.py](../showcase_data.py).

For maintainers, the site copies frozen outputs from TableEngine 2.0.0 and TextEngine 2.2.0. After a data or chart edit, run `python docs-site/atlas_components.py` with those packages, Polars and Playwright Chromium installed. Run `python docs-site/check_atlas_programs.py` with both PlotEngine installations and Rscript on PATH. This executes both downloads for each plot, including all 16 route settings, and checks the supplied series and annotations.

## Everyday charts

Start with the column-based API, then choose **NativeChart** to control the axes and individual series. The chart and code change together. Each script includes the same illustrative observations shown in **Data**. Download just the script and run it with PlotEngine installed.

| Question | High-level R · Python | NativeChart R · Python |
| --- | --- | --- |
| Which months beat plan? | [R](../atlas-components/daily-sales.R) · [Python](../atlas-components/daily-sales.py) | [R](../atlas-components/daily-sales-native.R) · [Python](../atlas-components/daily-sales-native.py) |
| What costs the most each month? | [R](../atlas-components/daily-spend.R) · [Python](../atlas-components/daily-spend.py) | [R](../atlas-components/daily-spend-native.R) · [Python](../atlas-components/daily-spend-native.py) |
| Is the ticket backlog shrinking? | [R](../atlas-components/daily-work.R) · [Python](../atlas-components/daily-work.py) | [R](../atlas-components/daily-work-native.R) · [Python](../atlas-components/daily-work-native.py) |
| How much can waits vary at the same volume? | [R](../atlas-components/daily-queue.R) · [Python](../atlas-components/daily-queue.py) | [R](../atlas-components/daily-queue-native.R) · [Python](../atlas-components/daily-queue-native.py) |

## Recreate a thumbnail

From `docs-site`, use the [twelve recipes](../cards.py) with the supplied observations. Each recipe returns an editable PlotEngine chart.

```python
from cards import pe, calendar
pe.Export(calendar(), "daily-highs")
```

The calendar and distribution use [NOAA station USW00094728](https://www.ncei.noaa.gov/access/services/data/v1?dataset=daily-summaries&stations=USW00094728&startDate=2025-01-01&endDate=2025-12-31&units=metric&format=csv) in Central Park. The [365 daily highs](../real-world-gallery/data/central_park.csv) cover 2025. The histogram compares January–March with July–September in 5 °C bins, including each lower bound.

## Export a single PlotEngine chart

From the `docs-site` directory, export any of the 13 annotated figures without a browser.

```python
from fieldnotes import annotated, corridors, pe
chart = annotated(corridors, "JFK", 500)
pe.Export(chart, "jfk-departures")
```

For other views, replace `annotated(corridors, "JFK", 500)` with `annotated(flight)`, `annotated(solar)` or `annotated(entry)` after importing the chosen function from [fieldnotes](../fieldnotes.py). No report framework is required.

## Which New York flights were late?

[Bureau of Transportation Statistics via nycflights13](https://nycflights13.tidyverse.org/reference/flights.html), calendar 2013. [Flight data](https://raw.githubusercontent.com/byuidatascience/data4python4ds/master/data-raw/flights/flights.csv) and [airport coordinates](https://raw.githubusercontent.com/byuidatascience/data4python4ds/master/data-raw/airports/airports.csv). The map pools JFK, EWR and LGA at one schematic origin. Natural Earth outlines are public domain. Arcs connect endpoints and do not describe flight paths.

- Count a delay of at least 15 minutes at departure. Exclude flights without recorded departure delay. Hours refer to scheduled local time. NYC is a subtotal.
- The heatmap covers hours 06 through 22. Blank cells have no recorded departures. Color saturates at 60%.
- The map compares 06:00–09:59 with 17:00–20:59. Keep mapped destinations inside 24–50° N and 66–125° W with at least 500 flights in each window. Rank by evening percentage minus morning percentage. The map labels the five largest and three smallest differences. The offline table recalculates for each origin and minimum.
- Compare historical rates only. Airport, airline, schedule and weather mix can differ between windows.

## Fireballs and sunspots

[NASA CNEOS](https://cneos.jpl.nasa.gov/fireballs/) via the [JPL API](https://ssd-api.jpl.nasa.gov/doc/fireball.html). Estimated total impact energy in kilotons of TNT for events with coordinates in 1990–2025. Coverage is incomplete. Position uses signed coordinates and an illustrative projection.

[NOAA Space Weather Prediction Center](https://services.swpc.noaa.gov/json/solar-cycle/observed-solar-cycle-indices.json). Monthly `observed_swpc_ssn` for 1997–2025, excluding negative missing codes. Ten-year groups use a fixed 120-spoke scale, with 108 observations in the last group. These groups do not define solar cycles.

## Reproduction

The [snapshot script](../snapshots.py) takes a directory for cached raw files. Network sources can be revised. Use the committed CSVs to reproduce this edition. The [remaining sources](../real-world-gallery/SOURCES.md) describe the original charts. These new views group and encode the same observations differently. Storm color now shows wind speed, and the temperature panel includes annual means. World Bank data are licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

To render the annotated images install Playwright and Chromium alongside PlotEngine, then run `python docs-site/fieldnotes.py`. PlotEngine draws both the marks and the annotations.

The atlas uses these PlotEngine options for all 16 route comparisons. JavaScript switches between the options and filters records. The other annotated previews are screenshots of exported charts. The live Treasury page adds a slider and maturity readout to a PlotEngine WebGL export.
