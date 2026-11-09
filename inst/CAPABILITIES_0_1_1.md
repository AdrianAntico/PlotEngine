> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# PlotEngine 0.1.1: prepared chart capabilities

The public API takes copied, validated `vi_prepared_data` envelopes. Scientific
packages supply results. PlotEngine draws them; it does not fit
models, calculate intervals, bin samples or infer source authority.

| Public route | Supplied data | Implemented scope and limits |
| --- | --- | --- |
| `vi_plot` | Primary-table x and numeric y columns | Line/bar/scatter, mixed types and explicit multiple axes. |
| `vi_bars` | Explicit wide-table category and series columns | Grouped or signed `samesign` stack; unique nonmissing categories, no aggregation, percent normalization or missing-to-zero filling. Stacks require matching known units. |
| `vi_distribution` | Dots histogram/density/QQ envelope | True numeric bin widths and supplied count-column heights with closure retained; supplied ordered single-group density and QQ coordinates. No binning, density/quantile calculation, reference fit or inferred normality. Unequal-width count-bar area is not normalized probability/density. |
| `vi_uncertainty` | Existing validated primary-table uncertainty ID | Endpoint glyphs by default. `connect=TRUE` explicitly requests straight adjacent-row bands; missing x,estimate or endpoint breaks each connected segment. Available endpoints remain visible when estimate is missing. No point-containment assumption, interval calculation or group joining. |
| `vi_diagnostic` | Explicit residual/calibration/ROC coordinates | Domain/order admission and presentation; no residuals, ROC metrics, probabilities or fitted reference lines are calculated. |
| `vi_layout` | List of independently prepared charts | Responsive small multiples retaining every complete child envelope. No automatic data facets, dataset merging or shared scales. Any child refusal stops export. |
| `vi_palette`, `vi_theme_options` | Explicit named finite palette and styling choice | Default,Okabe-Ito and sequential sequences; no color interpolation/recycling or blanket accessibility qualification. Native registered themes remain Grok's interface. |
| `vi_save` | Retained chart or layout | Revalidated HTML with local adjacent assets. Keep those assets together; saveRDS/readRDS separately retain scientific objects. |

## Ordinary composition without JavaScript

```r
library(PlotEngine)
data <- vi_prepare_data(data.frame(category=c("A","B"),first=c(6,-3),second=c(-2,4)),
  metadata=list(units=lapply(c("first","second"),function(n)
    list(ref=vi_ref(n),unit="USD")),source=list(id="supplied-example"),currentness="unknown"))
grouped <- vi_bars(data,"category",c("first","second"))
stacked <- vi_bars(data,"category",c("first","second"),stack=TRUE)
panels <- vi_layout(list(grouped,stacked))
panels
vi_save(panels,"supplied-panels.html")
saveRDS(panels,"supplied-panels.rds")
```

Run the complete installed examples:

```r
source(system.file("examples","capabilities-0.1.1.R",package="PlotEngine"))
examples$histogram
examples$band
small_multiples
```

The examples contain explicitly supplied demonstration quantities, never claims
of estimated intervals or scientific qualification. `chart$prepared` retains full
metadata and secondary tables. Every inspection, render and export validates again.
`vi_chart_error` carries code,field,reason; `vi_data_error` remains Dots' condition.

## Explicit boundaries

Single-series distribution/uncertainty adapters do not merge multiple declared
groups. Use independently prepared panels. Secondary-table intervals,automatic
facets,weighted/density-normalized histograms,hierarchical/network constructors,
GL/assets and advanced linked/live lifecycle remain roadmap work. Mapped intervals
that cannot be represented refuse instead of silently disappearing. Raw ECharts
options stay available through `vi_chart()`; that does not confer scientific
admission or a high-level constructor qualification.

All 82 maintained AutoPlots exports have explicit migration dispositions in the
versioned catalog. Legacy `R/PlotFunctions.R` remains excluded. The 36 historical
AutoPlots theme names are inventoried, not all ported. AnalyticsWorkstation and its
AutoPlots dependency are unchanged.

## Qualification boundary

Grok's owner correction1d0ee4b defines17-significant-digit native HTML/Shiny
payload serialization and removes the rejected process-global namespace hook.
The direct private `htmlwidgets:::toJSON(widget$x)` call still uses16digits;
its historical failure is preserved and is separate from the native payload.
POSIXct spelling has the explicit contract approximation; exact binary64 wire,
time-axis arithmetic,display rounding and supplied scientific validity are distinct.
Exact-source independent/native/browser qualification is recorded in the Guide,
not implied by catalog status or common-value geometry. No comparative-superiority
or complete-family claim is made.
