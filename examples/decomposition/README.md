# District · Capital Bikeshare demand lab

Build one portable seven-page HTML file. No server, API key, or live data connection is required to read it. Each file contains the evaluation records. Only distribute it to readers who may see the whole sample.

## Reproduce from the repository root

Use a fresh Python 3.12 environment. This example uses the 0.5.0 code in the checkout.

```sh
python -m pip install "./python[connected]" "numpy==2.3.2" "polars==1.35.2" "tableengine==2.0.1" "textengine-py==2.2.0" "diagramengine==8.0.0"
python examples/decomposition/build.py output/index.html
python examples/decomposition/audit.py output/index.html
python -m pip install playwright
python -m playwright install chromium
python examples/decomposition/check.py output/index.html
python examples/decomposition/interactions.py output/index.html
python examples/decomposition/profile_panels.py output/index.html
python examples/decomposition/paint.py output/index.html
```

[build.py](build.py) fits the models, assembles the tables, narrative and diagrams, and exports the page. [desk.html](desk.html) is the editable shell. It uses PlotOption series and axes for the page charts and the bundled browser renderer for dynamic data. The evidence boards use Display, Mount and the public application handle. Repeated reader resources share a dictionary. The browser only mounts the requested board. Full-page exports require no additional files. Print captures the current analysis without the record explorer.

## An investigation to try

1. **Executive** shows how the two approaches compare on 184 evaluation days. Select August and then November. The result changes direction.
2. **Analytics** opens a daily reconciliation. Reset, choose October 29 and compare the unexplained gap to the individual contributions.
3. **Influencibility** prices a hypothetical pilot. Try the same response on workdays and other days. The response, net value and cost are user assumptions.
4. **Variable Explorer** separates the input values, signed contributions, rider segments and residuals for all twelve terms.
5. **PCA Explorer** shows frozen rotation weights, variance and score projections. Select a weight to open the underlying term.
6. **Model Statistics** ranks the worst misses. Select a date to return to the calculation.
7. **Categorization** explains observed quantities, derived features, contextual variables and assumptions.

Month, workday status and weather carry across pages. Filters are intersected. The record explorer has its own search, bar selections and filtered CSV. They narrow the local view. Changing the evidence source or page clears that local view. The evidence charts show means per day. All 30 boards have the same 184 days and three selector dimensions, with different measures and detail fields. The 90 selector views reuse this design. These boards share one layout, row identities and selector domains. Changing the measure rebinds the existing bar charts and updates the text and diagram. Only the grid is reconstructed when its columns change. Switching boards preserves page filters and clears local search and chart selections. A different layout, row identity or selector domain requires a full mount. The 33 page chart slots include repeated comparison charts. Variable and component selectors reuse slots.

## Data and interpretation

[Hadi Fanaee-T (2013), Bike Sharing, UCI Machine Learning Repository](https://doi.org/10.24432/C5W894), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [day.csv](day.csv) is the daily table from the source archive. The application adds derived columns and model outputs. Counts represent rentals, not unique riders or unmet demand.

Ordinary least squares and PCA use January 2011 through June 2012 only. The lag comparison uses actual rentals seven days earlier. Realized weather makes the model a retrospective diagnostic. The fitted effects reconcile to predictions and are conditional associations. The pilot is a sensitivity analysis with no estimated causal return. The report does not identify station bottlenecks, provide prediction intervals or recommend an operating forecast.

[audit.py](audit.py) recomputes predictions from an unscaled design, checks each day and reconstructs standardized inputs from component scores. [check.py](check.py) records offline page loads in new browser contexts, an investigation ending in a verified CSV and a traversal of all seven pages and 30 boards. Times include automation and scrolling. [profile_panels.py](profile_panels.py) checks all selector values, table payloads, text and node labels, and full-precision filtered exports after switches. It also checks accessible chart names, reverse switches under an October filter, and a Workday bar click that leaves 22 days. [paint.py](paint.py) instruments the sandbox readers in memory. It measures from the change event through matching content and a subsequent animation frame in all four engines. The 1440 by 2400 viewport fits the complete board. This proxy includes one scripted scroll to the board and excludes locator checks. It does not measure physical screen presentation. [interactions.py](interactions.py) tests a real chart click, scenario changes, all terms and components, table search, appearance switching and state after PDF export.
