> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Supplied event-time results

```r
source(system.file("examples", "event-time-views.R", package="PlotEngine"))
shiny::runApp(system.file("examples", "event-time-views-app.R", package="PlotEngine"))
```

The literal synthetic fixtures supply survival and two cumulative-incidence functions for two cohorts. VI computes no estimator, hazard, risk set or competing-event allocation. `vi_event_time_views()` accepts an ordinary table plus metadata, or a retained prepared object, and returns ordinary `curve` and optional `risk` charts.

The curve is right-continuous: a supplied value applies until the next supplied time. Native step geometry preserves the irregular coordinates and does not extrapolate beyond the supplied range. Pointwise supplied confidence endpoints are separate glyphs, never an inferred simultaneous band. Risk counts are supplied points at matching times, with the same horizontal scale and panel bounds. Cohort/cause selectors use the existing update bridge.

Focused installed checks: 26 passing assertions. Actual Edge/ECharts6.1.0 checks: 14 passed for literal values, interval endpoints, actual step geometry, aligned panels, same-instance updates, metadata and saved reopening. Initial browser inspection exposed different automatic horizontal scales; this adapter now shares the curve's exact time limits and grid bounds with the risk panel. The original diagnostic is retained locally.

Shared tooltip follow-up executed on d95489617008042f36ad0ea172f54b91d57c3a14: four affected installed expectations and six combined fan/event browser checks pass. Event tooltip now shows lower0.73, upper0.89, estimate0.82, confidence kind and level0.95. Original output omitted lower/kind/level; it is retained locally and not counted as a pass. See tooltip-results.json and tooltip.png.

Limits: one selected supplied function/cohort per view; strictly increasing finite numeric times; no date/calendar conversion, censor-mark inference or uncertainty interpolation. Native overrides remain caller-controlled. Screenshots are actual rendered outputs.
