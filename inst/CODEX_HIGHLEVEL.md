> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# High-level authoring and capability discovery, 0.1.0

The first public subset authors native ECharts options without a piping grammar.
It uses the published renderer contract. No data preparation or scientific
calculation is performed by these helpers. Native option fields remain available.

```r
library(PlotEngine)
rain <- vi_series_spec("bar", c(10, -3, 15), "Rain")
temp <- vi_series_spec("line", c(1.25, 2.5, 1.75), "Temperature", y_axis = 1L,
  options = vi_mark_line_options(2, labels = "Supplied reference"))
option <- vi_cartesian_option(list(rain, temp),
  x_axis = vi_axis_spec("category", data = c("Jan", "Feb", "Mar")),
  y_axis = list(vi_axis_spec("value", "Rain"),
                vi_axis_spec("value", "Temperature", position = "right")),
  title = "Supplied observations",
  options = c(vi_theme_options(), vi_zoom_options(), vi_toolbox_options()))
vi_render(vi_chart(option, vi_controls(renderer = "svg")))
vi_capabilities(priority = "P0", search = "Forecast")
```

Use `vi_series_spec("pie", list(list(name="A",value=6),
list(name="B",value=3)), options=list(radius=list("40%","70%")))` for a supplied
ring composition. For boxplots supply five-number summaries as explicit nested
row lists; this package does not estimate their whiskers. The generic helper
permits native types but does not establish extension availability or qualify
all families. See `catalog/README.md` and the versioned JSON for the full roadmap.

Array boundaries must be unnamed positional vectors/lists; nested point records
retain named fields. Named outer arrays refuse to avoid changing identities.
Matrices and dimensional arrays refuse instead of flattening coordinates; use
explicit native rows or the data owner's preparation API. NA is an explicit gap;
NaN/Inf, factors, Date/POSIXt and integer64 need their owner's admission route.
Native option access through `vi_chart()` remains governed by the renderer's
contract. Helper options extend distinct fields; conflicting fields refuse.
Indexes are native zero-based indexes. Cartesian composition refuses other
coordinate systems; series specifications can express explicit geo/polar options.

`vi_theme_options()` supplies palette/text/canvas overrides. For engine-wide dark
defaults also pass `vi_controls(theme="dark")`. AutoPlots' 36 inventoried theme
names are migration obligations, not automatically available theme assets.

Prepared scientific data must retain its full table-qualified metadata outside
the widget and be revalidated through Dots' actual public API. `vi_plot()` supplies that retained wrapper for primary-table line/bar/scatter
and mixed-series compositions. `vi_plot_option()` and `vi_widget()` revalidate
metadata and mutable mappings at each use. Rendered values alone are not a
retained scientific result or an authority receipt.

Historical0.1.0 rendering integration blocker: [wire precision issue 1](https://github.com/AdrianAntico/PlotEngine/issues/1).
On rendering base4595610, some finite double values change during default
htmlwidgets serialization, including a maximum-double overflow. Common supplied
values in representative browser checks are narrower evidence; full numerical
fidelity was unqualified on that base. Owner correction1d0ee4b now supplies widget-scoped native-payload17digits; direct private serialization remains unchanged. Exact-source qualification and time/scientific domain limits are recorded separately.

## Prepared chart constructor

```r
prepared <- vi_prepare_data(data.frame(month=c("Jan","Feb"), rain=c(10,-3)),
  metadata=list(units=list(list(ref=vi_ref("rain"),unit="mm")),
                source=list(id="supplied-example"),currentness="unknown"))
plot <- vi_plot(prepared, x="month", y="rain", type="bar", title="Supplied rain")
plot                         # print renders through Grok
plot$prepared$metadata        # complete scientific metadata remains in R
vi_plot_option(plot)          # freshly validated native options
vi_widget(plot)               # widget alone; retain plot separately
```

Several y columns accept an explicit type and native y_axis index per series.
A multi-series axis requires matching known units. Unknown/unlike units require
separate axes. Attached uncertainty on mapped x or y refuses until represented;
metadata is never silently stripped. Value x requires plain numeric values.
Time x accepts Date/POSIXct or numeric Unix epoch milliseconds explicitly marked
unit `ms_since_unix_epoch`; character dates are never parsed implicitly.
