# Working API comparison 0.3.0

All three disposable frontends complete the same eight task recipes on installed source `56708228bae0d43310344dc62cda74df78a2f642`: 24 recipes, 67 R oracles, 27 saved/readback browser charts, no browser page errors. They use the same renderer, data helpers, chart types and themes. No human usability superiority is established.

| Task | A characters | B characters | C characters |
|---|---:|---:|---:|
| bar | 86 | 119 | 86 |
| grouped | 177 | 210 | 177 |
| mixed | 214 | 281 | 248 |
| presentation | 397 | 518 | 497 |
| styles | 371 | 329 | 305 |
| reuse | 560 | 561 | 491 |
| recovery | 348 | 431 | 403 |
| specialized | 113 | 141 | 136 |

Characters count deparsed R code including fixture metadata declarations. They describe these recipes, not task completion time or overall quality. All candidates support a three-argument call. Actual formals: A33, B8, C17.

A offers familiar named arguments and named-list reuse. Parallel per-series vectors and a growing constructor surface are its scaling costs. B offers one configuration path, discoverable typed helpers and reusable settings, with an extra navigation step for common local presentation changes. C retains ordinary direct settings and B-style configuration; explicit local arguments override configuration, including explicit NULL. This requires strict precedence and a deliberately small direct layer.

The provisional engineering choice is C backed by B configuration. This follows task coverage, reusable series components, local override behavior and extensibility, plus independent read-only review. It does not follow code length alone. Final selection remains contingent on Grok/Dots reconciliation and production controls. A is not portrayed as incapable of reuse, and B is not portrayed as more burdensome for the simplest call.

Adversarial controls exposed shared prototype gaps:nested saved fields are not fully revalidated; unknown rendered series style targets are silently ignored; backend and option compilation consume settings at different times. A also has a single grid switch, so it cannot express independent x/y grid settings through its ordinary trial arguments, whereas B/C can. These findings are retained;they are not presented as release-ready behavior.

New production user-setting helpers independently address nested reconstruction/revalidation and named-target errors. Isolated installation currently passes all96 tests/725 assertions, including all historical0.2 tests. This qualifies only that bounded settings implementation, not a0.3 release. Data preparation, option compilation, integration, final gallery, publication and readiness remain outstanding.

Evidence:`C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VisualizationIntelligence-0.3.0-Codex`. See api-trials-attempt-2/RESULTS.json and ORACLES.json;browser/TRIAL_BROWSER_RESULTS.json;API_COMPARISON_INDEPENDENT_REVIEW.txt;PROTOTYPE_ADVERSARIAL_OBSERVATIONS_UNCONFOUNDED.json. Retained failed runs distinguish harness mistakes from prototype findings.

AutoPlots benchmark is maintained `R/PlotFunctions_NEW.R`,`R/revised_echarts4r_functions.R`,`R/theme_helpers.R` and `R/AccessoryFunctions.R` at `fd94ec27898eaadb01b1351044cb1fab1591bae3`. Legacy `R/PlotFunctions.R` is excluded. Measured signature counts (e.g.Bar324, Line333) describe navigation surface, not capability superiority. No dependency or API grammar is inherited.
