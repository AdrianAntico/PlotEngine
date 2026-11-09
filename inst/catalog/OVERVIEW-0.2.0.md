> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# PlotEngine capabilities 0.2.0

This version adds working prepared-data constructors and reusable composition to the owned ECharts binding. It retains the complete gallery/maintained AutoPlots capability roadmap from 0.1.1; a gallery example is not a separate constructor requirement. JSON is authoritative and the RDS cache is checksum-bound. Historical 0.1.0/0.1.1 artifacts remain unchanged.

| User task | Public route | Important admission/limit |
| --- | --- | --- |
| Directed flows | `vi_sankey()` | Supplied nonnegative DAG; no balancing |
| Node/edge relationships | `vi_network()` | Stable IDs; fixed/force/circular placement is display-only |
| Additive partitions | `vi_treemap()`, `vi_sunburst()` | Explicit supplied roots, parent mass and order; no parent expansion |
| Financial summaries | `vi_candlestick()` | Explicit OHLC roles/order/units; no calculations |
| Ordered stages / indicator | `vi_funnel()`, `vi_gauge()` | No inferred rates; gauge domain explicit |
| Categorical matrix | `vi_heatmap()` | Unique cells, explicit domain/palette, missing/absent gaps |
| Mixed bar/line/area and multiple axes | `vi_compose()`, `vi_series()` | Reusable named components; structural mappings protected |
| Long grouped line/bar/area/scatter | `vi_grouped()` | Consumes Dots `vi_prepare_series()`; no cross-group line or hidden aggregation |
| Supplied interval and target/note | `vi_interval()`, `vi_reference()`, `vi_annotation()` | No fitting, statistic estimation or invented uncertainty |
| Consistent presentation | `vi_theme()`, `vi_style()` | Four presets, palettes, typography, axes/legends/tooltips/labels and native patches |

`inst/examples/capabilities-0.2.0.R` contains installed examples. Existing distribution/diagnostic/uncertainty adapters continue to represent owner-supplied analytical outputs. The maintained AutoPlots benchmark uses `R/PlotFunctions_NEW.R` plus maintained themes/helpers; legacy `R/PlotFunctions.R` is excluded. Treemap and heatmap are maintained AutoPlots capabilities, not new-family claims.

Native `vi_chart()` remains the option-level escape hatch. High-level options may customize presentation but cannot silently remap data, datasets, axes or coordinate systems. Invalid retained mutation refuses before save/redraw; repair can be redrawn.

## Evidence and current boundary

Combined implementation a341bdf: 92 installed tests /699 assertions, zero failures/errors/warnings. Fourteen saved examples and14 RDS readbacks rendered; processed tree mass, candle roles, stack results, typed-time values and binary64 controls checked. Graph/Sankey display labels, hierarchy palette/label visibility and dark gauge contrast repairs have browser evidence. R CMDcheck: zeroerrors,zerowarnings,oneinheritedLICENSE NOTE. Grok renderer/boarde2632c2 andDotshelpers80e0461 are integrated unchanged; the owned18page renderer qualification replay passed. Exact final release qualification/publication receipts are maintained separately in the canonical Guide. Preserved timestamp text has six fractional digits; ECharts time coordinates use milliseconds. Date calendar strings follow the renderer/browser calendar interpretation.

This is bounded engineering evidence. Canonical0.1.1 rollback SHA `12acc158d7438e8b44752fded1aac3d43d4b7e0c` remains an immutable rollback point. The complete integrated release is governed by its separate exact-source registry receipt. No Workstation code or AutoPlots dependency change is part of this release.

## Explicit roadmap

Geo/map assets, GL extensions, richer continuous/calendar heatmaps, grouped uncertainty, percent/waterfall/racing compositions, remaining specialized maintained AutoPlots adapters, complete accessible DOM/interaction review and exhaustive family configuration remain explicit per-record gaps. Grok interactions/layouts are integrated and replayed on the combined package; lane tests alone do not qualify the release.
