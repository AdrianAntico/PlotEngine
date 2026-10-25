# Supplied event-time results

```r
source(system.file("examples", "event-time-views.R", package="VisualizationIntelligence"))
shiny::runApp(system.file("examples", "event-time-views-app.R", package="VisualizationIntelligence"))
```

The literal synthetic fixtures supply survival and two cumulative-incidence functions for two cohorts. VI computes no estimator, hazard, risk set or competing-event allocation. `vi_event_time_views()` accepts an ordinary table plus metadata, or a retained prepared object, and returns ordinary `curve` and optional `risk` charts.

The curve is right-continuous: a supplied value applies until the next supplied time. Native step geometry preserves the irregular coordinates and does not extrapolate beyond the supplied range. Pointwise supplied confidence endpoints are separate glyphs, never an inferred simultaneous band. Risk counts are supplied points at matching times, with the same horizontal scale and panel bounds. Cohort/cause selectors use the existing update bridge.

Focused installed checks: 26 passing assertions. Actual Edge/ECharts6.1.0 checks: 14 passed for literal values, interval endpoints, actual step geometry, aligned panels, same-instance updates, metadata and saved reopening. Initial browser inspection exposed different automatic horizontal scales; this adapter now shares the curve's exact time limits and grid bounds with the risk panel. The original diagnostic is retained locally.

Known integration follow-up: the shared uncertainty painter's tooltip correction is owned by Codex. These visual/value checks do not yet establish tooltip endpoint/kind/level fidelity. A focused follow-up will be recorded when that shared correction lands.

Limits: one selected supplied function/cohort per view; strictly increasing finite numeric times; no date/calendar conversion, censor-mark inference or uncertainty interpolation. Native overrides remain caller-controlled. Screenshots are actual rendered outputs.
