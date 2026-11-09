> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied multi-level uncertainty and simulation paths

Run from an installed package:

```r
source(system.file("examples", "uncertainty-fan.R", package="PlotEngine"))
shiny::runApp(system.file("examples", "uncertainty-fan-app.R", package="PlotEngine"))
```

The literal CSV fixtures describe two supplied simulated scenarios at irregular times. `vi_interval_fan()` draws explicitly named 90% and 50% predictive intervals; it does not estimate quantiles, normalize uncertainty or infer nesting. Supplied trajectories remain a separate coordinated ordinary line chart. The app switches scenario and displayed interval subset through the existing update bridge, retaining chart instances and source metadata.

Intervals draw in supplied back-to-front order. Bands connect adjacent supplied coordinates visually; they are not intermediate analytical observations. One supplied series is displayed per fan. Nonfinite/unbounded endpoints remain outside the existing painter's supported domain; missing rows break bands. Use explicit panels for separate groups.

The focused installed suite passed 22 expectations. Fourteen Edge/ECharts 6.1.0 checks verified exact supplied band/end/estimate/path values, actual graphics, interval removal, scenario metadata, same-instance updates and saved-board reopening. Original browser harness startup-race diagnostic is retained locally; waiting for mounted instances resolved the harness race without implementation changes. Screenshots show actual browser output, not mockups.

Shared tooltip follow-up on d95489617008042f36ad0ea172f54b91d57c3a14 passed four affected installed expectations and six combined fan/event browser checks. Both supplied levels show exact lower/upper/estimate values and kind/level; band segments no longer appear as misleading scalar estimates. See tooltip-results.json and tooltip.png.
