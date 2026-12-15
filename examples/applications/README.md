# Connected Applications

Start with [the R dispatch desk](dispatch.R) for a small linked board or [the Python builder](build.py) for a custom page. Readers only need a browser. Each HTML file contains its own data and runtime. Distribute it only to people who may read **every** row.

## Run from the repository root

Use Python 3.12 with PlotEngine 0.5.0 from this checkout. Build the wheel through pip so it includes the license records.

```sh
python -m pip install "./python[connected]"
python examples/applications/build.py applications
```

Open `applications/flights.html`. Choose 19:00, click JFK and EWR, then July. The table should contain two groups totaling 1,253 flights. Use **Export CSV → Filtered rows**. Switch to light mode and check the same records.

In R, install the package and its companions once.

```r
install.packages("remotes")
for (pkg in c("TableEngine", "TextEngine", "DiagramEngine")) {
  remotes::install_github(paste0("AdrianAntico/", pkg))
}
remotes::install_local(".")
```

Run from the output directory in a fresh R session.

```sh
cd applications
Rscript ../examples/applications/dispatch.R
cd ..
```

Open `applications/dispatch.html`. Choose North for two records and 22 orders. To exercise all six files in an offline browser, install Playwright and run the checks.

```sh
python -m pip install playwright
python -m playwright install chromium
python examples/applications/check.py applications
```

[Open the seven-page decomposition example](../decomposition/README.md) for model diagnostics, shared filters and an offline traversal test.

## Make it yours

[build.py](build.py) prepares one complete grouped table per story. Each selector uses a unique category per bar. The detail table can contain many rows per category. [stories.json](stories.json) defines labels and assumptions. [shell.html](shell.html) contains the controls and the arithmetic for each finding. Use the public handle after the HTML slot. Keep the data and filtering inside the display. A plain Display with Export is enough when you need no custom controls.

- **Flight desk** and **Model lab** use [2013 NYC flights](../../docs-site/field-data/flights.csv) from [US BTS via nycflights13](https://nycflights13.tidyverse.org/reference/flights.html). Remove the NYC subtotal and compare two smoothed delay rates on the final quarter. The exported rows are grouped counts.
- **Campaign desk** uses [Bank Marketing](https://archive.ics.uci.edu/dataset/222/bank+marketing) by Moro, Rita and Cortez. [prepare_bank.py](prepare_bank.py) groups bank-full.csv by contact channel, prior result and month. The budget projection assumes a stable response rate and measures no causal lift.
- **Curve watch** pairs monthly [Treasury yields](../../docs-site/real-world-gallery/data/yields.csv) for 2015–2024. [Source details](../../docs-site/real-world-gallery/SOURCES.md). Only the long rate moves under the shock.
- **Stock room** uses [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) by Daqing Chen. [prepare_retail.py](prepare_retail.py) uses openpyxl to sum positive UK sales for six items through November 2011. It treats paid sales as demand and excludes cancellations. No stockouts or lost sales are observed.

Both UCI extracts are adapted under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). To rebuild either extract, pass the corresponding CSV or workbook path as the first script argument.
