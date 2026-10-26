# From prepared data to an editable analytical display

Use `vi_discover()` for a compact start guide, or give a specific analytical intent. Familiar constructors accept tables and variables directly. The same `vi_customize()` and `vi_design_apply()` calls work on retained charts, native scientific views, bound players, boards, tabs, sections, and supported Shiny proxies.

```r
library(VisualizationIntelligence)
library(data.table)
d <- data.table(region=c("North","South"), orders=c(42,68), rate=c(.12,.23))
chart <- Bars(d,"region","orders",
  layers=list(vi_layer("rate",type="line",axis="right")),
  y_formatter="{value} orders", secondary_formatter="{value} ratio",
  label_overlap=TRUE, legend="bottom")
```

Axis formatters accept native text templates or `htmlwidgets::JS()`. Primary and secondary value axes have separate named formatters. `vi_customize()` also supplies `z_label`, `z_min`, `z_max`, and `z_formatter` for 3D views. `label_width` truncates display text while retaining its supplied value; `label_overlap` requests native overlap avoidance where the family supports it. Full native options take final precedence.

## Register once; modify after construction

```r
r <- vi_design_register(vi_design_registry(),"team",list(mode="dark",colors="#38bdf8"))
chart <- vi_design_apply(chart,"team",r)
chart <- vi_customize(chart,font_family="Georgia",padding=c(30,30,45,35))
```

Explicit native settings, named series colors, callbacks, supplied values and identities survive subsequent semantic designs. Scatter and line marks now follow semantic palettes, alongside bars and native scientific marks. A materialized display retains small R presentation-intent attributes, not another copy of its observations.

## Restyle all supplied states

```r
player <- Evolution(states,"id","value",time="time",keys="id",scenario="scenario")
player <- vi_design_apply(player,"team",r)
player <- vi_customize(player,title="Supplied scenarios",y_formatter="{value} units")
```

These edits update every preloaded frame, including callbacks and navigation metadata. For a proxy bound with `vi_bind_frames()`, `vi_customize(proxy,...)`, named `vi_update(proxy,...)`, and `vi_design_apply(proxy,...)` restyle the existing collection through the same public bridge. They preserve supported current keys, selection and player settings; `vi_ready(proxy)` checks actual acknowledgement of the latest model/collection, including linked-player receipts; `vi_state(proxy)` supplies details. Neither reports completion from an R send alone. Explicit complete-chart/data replacement retains its existing meaning. Semantic edits retain engine initialization; an explicit renderer/initialization change still requires a remount.

Automatic scene placement now assigns each supplied node once, so self-links and feedback cannot push nodes repeatedly across the canvas. Nested groups and directional connectors retain the existing scene model. Placement is display geometry, not an inferred analytical order or a globally optimized graph layout.

## Save, reopen, combine, export

```r
display <- Display(chart,another_chart,columns=2,link="entities",link_mode="selection")
vi_save(display,"analysis.rds")
reopened <- vi_customize(vi_open("analysis.rds"),font_family="Georgia")
vi_export(reopened,"portable-display")
```

RDS saves an editable authored R visualization, including its supplied data, frames and callbacks. It does not capture an unrequested browser session or Shiny application state. HTML remains available with `vi_save(...,"analysis.html")`; keep its assets together. `vi_export()` creates the existing portable HTML bundle and integrity manifest. Existing files require explicit overwrite for `vi_save()`.

## Agents use the same lifecycle

`vi_spec_validate(spec,data=inputs,designs=r)` accepts the registry used for rendering. `vi_spec_inspect()` labels the object as an unbound specification, with the applicable update API and authored settings. `vi_spec_export()` and `vi_spec_import()` round-trip JSON with external data references; large tables remain outside JSON. `vi_spec_update()` binds or replaces a supplied frame collection through `vi_bind_frames()`, retaining the normal browser acknowledgement and initialization rules. `vi_spec_patch()` merges small changes; `vi_spec_modify()` retains whole-field replacement. Scientific frame specs construct the first chart from the selected supplied state, avoiding a repeated full grid as the initial surface. Python/Polars and MCP remain future consumers of this shared contract.

## Runnable installed workflows

Run `Rscript <installed-package>/examples/product-experience-3.R NEW_DIRECTORY` in a clean session for mixed comparisons, linked scenarios, automatic nested feedback diagrams, dense labels, scientific surface playback, tabs/sections, editable reopening and spec/design readback. Run `shiny::runApp(system.file("examples","product-experience-3-live-app.R",package="VisualizationIntelligence"))` for actual coordinated scenario navigation, collection-wide restyling, callback replacement and refusal recovery.

Native overlap avoidance is family-dependent; it is not a promise of collision-free arbitrary diagrams or 3D labels. Rebuilding large preloaded collections still serializes their supplied frames. RDS is an R-native editable format; portable external-data specification JSON remains separate. General accessibility, production concurrency and sustained GPU/heap qualification remain open. No scientific estimates or intermediate analytical states are calculated by VI.
