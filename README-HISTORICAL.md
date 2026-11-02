# VisualizationIntelligence

Historical product page. Not current guidance. The harbor themes `vi` and `vi-dark` below are not the installed first call. Current charts omit `theme` and apply nocturne. Use [README.md](README.md).

[Editable supplied scientific worlds](inst/examples/living-worlds/README.md): reopen players and linked displays, revise supplied states or timing, retain mappings, and compare owner-produced constraint branches. Scientific and renderer limitations are explicit.

[Native Python package](python/README.md): Polars/Pandas inputs, shared specifications and renderer, offline reports, scientific views and live Python updates; no R dependency.

[Product Maturity 6.0](inst/PRODUCT_MATURITY_6.md): live lifecycle, supplied paint state, bounded resources and editable installed workflows.

[Product Completion 5.0](inst/PRODUCT_COMPLETION_5.md): reliable named edits, editable workflows, reduced-motion controls and truthful engine recovery.

[Product Completion 4.0 workflows](inst/PRODUCT_COMPLETION_4.md): compact player restyling, editable reports, coordinated live updates, and keyboard navigation.

Charts from R that look finished before you touch a theme.

Pass a table or a native [Apache ECharts](https://echarts.apache.org/) option. The installed widget draws it with the harbor theme `vi`, or `vi-dark` when you ask for it. A field you set replaces that default. You do not configure dozens of colors, fonts, and gaps to get a chart you can show someone.

The [full gallery](GALLERY.md) is the catalog: every picture is a screenshot of the installed widget, every example is runnable, and each one says whether it is a native ECharts series or a VI enhancement. The Apache gallery is the rendering reference. This page is the reason to open the package.

## Light and dark, with no extra arguments

<p>
<img src="man/figures/vi-hero.png" width="420" alt="Cafe orders: navy revenue bars and an amber visits line">
<img src="man/figures/vi-hero-dark.png" width="420" alt="The same cafe orders on the dark theme">
</p>

## What the package adds

<p>
<img src="man/figures/vi-scene.png" width="320" alt="Layered scoring pipeline with orthogonal connectors">
<img src="man/figures/vi-flow.png" width="320" alt="Supplied flow arrows with two phase trajectories">
<img src="man/figures/vi-transitions.png" width="320" alt="Transition matrix, directed graph, holding curve, and population curve">
</p>

Process diagrams, supplied scientific geometry, and a coordinated transition board are ordinary public calls. Endpoints, contour vertices, and transition values stay the rows you pass. The package does not invent the points in between.

More of the same standard of finish: [distributions](GALLERY.md#distribution-and-uncertainty), [hierarchies and flows](GALLERY.md#partitions-flows-and-measures), [radar, boxplot, calendar, tree, and a parallel ensemble](GALLERY.md#native-families-and-a-parallel-ensemble), [evolution over supplied frames](GALLERY.md#evolution-over-supplied-frames), [supplied field cross-sections](GALLERY.md#supplied-field-and-cross-sections), [supplied interval fans](GALLERY.md#supplied-interval-fan), [supplied 3D states](GALLERY.md#supplied-spatial-states), and [pages of linked charts](GALLERY.md#linked-revenue-and-visits).

The [high-level API guide](inst/PRODUCT_EXPERIENCE_3.md) covers one-call charts, reusable designs, supplied scientific views, composition, and live customization, with [runnable examples](inst/examples/product-experience-3.R).

## One chart

```r
orders <- data.table::data.table(
  month = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  revenue = c(42, 48, 45, 61, 58, 72),
  visits = c(320, 340, 300, 410, 390, 460)
)
VisualizationIntelligence::Bars(
  dt = orders, XVar = "month", YVar = c("revenue", "visits"),
  title = "Cafe orders"
)
```

The named constructors render automatically when printed and remain retained charts for composition and live updates. `Bars()`, `Lines()`, `Areas()` and `Points()` expose common settings through R autocomplete; `Forest()`, `Ternary()` and `Surface3D()` keep the scientific owner's direct parameters. [Analytical intent discovery](inst/CAPABILITY_INTELLIGENCE.md) finds declared inputs and executable shared-spec templates. [Human and agent experience](inst/HUMAN_AGENT_EXPERIENCE.md) covers semantic designs, portable theme/preset registries and external-data specifications, with [ten installed runnable demonstrations](inst/examples/human-agent-experience.R) and a [live spec update app](inst/examples/human-agent-live-app.R).

`vi_controls(theme = "vi-dark")` is the dark pair. Native ECharts options go through `vi_chart()`. The [gallery](GALLERY.md) has the rest of the constructors, including scenes, boards, vector fields, contours, transition views, and cartesian 3D.

Executable JavaScript is off until the developer opts in. `vi_config(trust = TRUE)` in R and `vi.configure(trust=True)` in Python permit callbacks and custom executable renderers for that session or context. Use either one only when the developer trusts the code source. A `trust` field inside a specification does not grant that permission. Declarative ECharts options stay available with the default.

## Supplied 3D

<img src="man/figures/vi-surface-3d.png" width="640" alt="Supplied response surface with two modes, navy in the low values and amber at the peaks">

`vi_surface_3d()`, `vi_points_3d()`, `vi_path_3d()`, and `vi_vectors_3d()` take a table and column names. A supplied frame player can rebuild the same surface as the rows change. The [spatial gallery](GALLERY.md#supplied-spatial-states) has the dark theme, the point cloud, the paths, the vector field, and the forecast frames.

<img src="man/figures/vi-motion-board.png" width="640" alt="One supplied state across a density, a field, trajectories, a process, a transition matrix, and an outcome line">

The same supplied scenario and time can move those 3D views together with a process scene, a transition matrix, and an outcome line. Matched vertices glide between the frames you supply. While they move, the chart says the paint is visual and the supplied frame is the seek target. The [motion gallery](GALLERY.md#supplied-mathematical-motion) shows baseline time 1, that glide, and baseline time 2.

Analytical boards draw returned outputs from ScopingIntelligence, NetworkIntelligence, ProbabilityEngine, ForecastIntelligence, MathematicalIntelligence, DecisionIntelligence, RankingIntelligence, MeasurementIntelligence, StructuralIntelligence, SurveyIntelligence, and FinancialIntelligence. The [analytical gallery](GALLERY.md#analytical-experiences) has the inquiry graph, the diffusion, the probability geometry, the regime forecast, the linear structure, the frontier, the ranking, the measurement architecture, the structural decomposition, the survey totals, and the claim. The same returned loadings now take a context-aware reading: four significant digits when the values are separated, and more digits, up to fifteen, when a closer pair would otherwise look the same. The [adaptive presentation gallery](GALLERY.md#adaptive-presentation) shows that reading beside long labels, a declared currency unit, a quiet axis, a process scene, and the same board at desktop, 700px, and mobile widths. The [visual excellence gallery](GALLERY.md#visual-excellence) continues it: a narrow title wraps, a quiet color bar keeps both ends, and a pair past eight digits stays distinct. The [visual product gallery](GALLERY.md#visual-product) carries the same charts into a narrow frame: long stage names turn so each one can be read, and a quiet surface keeps its color-bar ends off the axes. The [visual maturity gallery](GALLERY.md#visual-maturity) stands those stage names upright, keeps the same names on a horizontal bar, places the quiet-surface axis titles, and draws a graph whose edges share a target. The [visual readiness gallery](GALLERY.md#visual-readiness) carries those charts onto a dark canvas: axis text lifts with the background, a supplied dollar amount keeps its decimals, and a quiet surface keeps its color-bar ends. The [shared rendering gallery](GALLERY.md#shared-rendering) opens those same ECharts assets from Python: a Polars frame supplies the stage totals, a Pandas frame supplies the quiet-forecast readings, and the page does not start R. The [Python package gallery](GALLERY.md#python-package) is built by `visualization_intelligence`: Polars stage frames, a Pandas quiet forecast, and a supplied tetrahedron, opened with those same scripts.

## Not in this gallery

Geographic maps are not registered. Globe, bar3D, graphGL, and ray-marched volume are not in this build. Pictorial bar, theme river, and the Apache data-transform pages are not demonstrated. The coverage list is at the top of the [gallery](GALLERY.md).


[Living scientific worlds: named World/vi_world construction, targeted editing, and supplied calendar fixtures](inst/examples/scientific-world/README.md).
