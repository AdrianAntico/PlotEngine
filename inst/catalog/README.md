> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

Current installed catalog: **0.3.0**, 163 current capability records preserving all 146 original IDs, with [implemented workflow overview](OVERVIEW-0.3.0.md) and [sprint examples](../FOUR_HOUR_PRODUCT_SPRINT.md). Current discovery is `Discover()`. Radar, Tree, Calendar, Bar3D, and Chord are installed public constructors; their 0.3.0 records say so. The 0.1.1 inventory below is retained historical context. Its ROADMAP and deferred rows, including radar, tree, calendar, and bar3D, do not describe the current constructors.

# PlotEngine capability catalog 0.1.1

Primary reference: [Apache ECharts gallery](https://echarts.apache.org/examples/en/). The catalog groups reusable capabilities and combinations; one example does not imply one constructor.

Coverage: 146 capability records; 436 gallery example mappings (377 core, 59 GL); 82 maintained AutoPlots exports; 36 inventoried theme names. Gallery categories and additional semantic requirements are recorded separately.

## Using the catalog

JSON is authoritative. This overview and the RDS reader cache are derived artifacts. `vi_capabilities()` filters the installed catalog for discovery. Each record contains support, renderer requirements, API route, data roles and transformations, presentation controls, implementation gaps and analytical/Product priority. This is documentation/discovery, not scientific admission.

## Implemented scope

Native series and axis specifications, mixed Cartesian/multiple-axis composition, palette options, zoom/toolbox and supplied reference lines form the initial coherent subset. Grok owns rendering; Dots owns preparation and semantic validation. `vi_plot()` consumes Dots prepared data for primary-table and mixed-y compositions. 0.1.1 adds grouped/signed bars,supplied histogram/density/QQ/diagnostic coordinates,explicit supplied uncertainty and responsive independent layouts. Full metadata is retained and inspection/redraw revalidate. A generic helper does not implement every family or analytical constructor. Prepared-data constructor status and qualification evidence are explicit per record.

ECharts GL, BMap/map assets, live action/linked lifecycle and additional accessible DOM controls need separate assets/interfaces. Inventoried AutoPlots theme names do not claim ported assets or qualified contrast.

## Capability roadmap

| ID | Capability | API route | Priority | Status |
| --- | --- | --- | --- | --- |
| echarts.line | Line | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.bar | Bar | constructor_candidate | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| echarts.pie | Pie | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.scatter | Scatter | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.map | GEO/Map | constructor_candidate | P1 | ROADMAP |
| echarts.candlestick | Candlestick | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.radar | Radar | constructor_candidate | P1 | ROADMAP |
| echarts.boxplot | Boxplot | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.heatmap | Heatmap | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.graph | Graph | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.lines | Lines | native_option | P1 | ROADMAP |
| echarts.tree | Tree | constructor_candidate | P1 | ROADMAP |
| echarts.treemap | Treemap | constructor_candidate | P1 | ROADMAP |
| echarts.sunburst | Sunburst | constructor_candidate | P1 | ROADMAP |
| echarts.parallel | Parallel | constructor_candidate | P1 | ROADMAP |
| echarts.sankey | Sankey | constructor_candidate | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| echarts.funnel | Funnel | constructor_candidate | P1 | ROADMAP |
| echarts.gauge | Gauge | constructor_candidate | P1 | ROADMAP |
| echarts.pictorialBar | PictorialBar | native_option | P1 | ROADMAP |
| echarts.themeRiver | ThemeRiver | constructor_candidate | P1 | ROADMAP |
| echarts.calendar | Calendar | composition | P1 | ROADMAP |
| echarts.matrix | Matrix | composition | P1 | ROADMAP |
| echarts.chord | Chord | constructor_candidate | P1 | ROADMAP |
| echarts.custom | Custom | native_option | P1 | ROADMAP |
| echarts.dataset | Dataset | composition | P1 | ROADMAP |
| echarts.dataZoom | DataZoom | composition | P1 | ROADMAP |
| echarts.graphic | Graphic | composition | P1 | ROADMAP |
| echarts.rich | Rich Text | composition | P1 | ROADMAP |
| echarts.globe | 3D Globe | native_option | P2 | EXTENSION_DEFERRED |
| echarts.bar3D | 3D Bar | native_option | P2 | EXTENSION_DEFERRED |
| echarts.scatter3D | 3D Scatter | native_option | P2 | EXTENSION_DEFERRED |
| echarts.surface | 3D Surface | native_option | P2 | EXTENSION_DEFERRED |
| echarts.map3D | 3D Map | native_option | P2 | EXTENSION_DEFERRED |
| echarts.lines3D | 3D Lines | native_option | P2 | EXTENSION_DEFERRED |
| echarts.line3D | 3D Line | native_option | P2 | EXTENSION_DEFERRED |
| echarts.scatterGL | Scatter GL | native_option | P2 | EXTENSION_DEFERRED |
| echarts.linesGL | Lines GL | native_option | P2 | EXTENSION_DEFERRED |
| echarts.flowGL | Flow GL | native_option | P2 | EXTENSION_DEFERRED |
| echarts.graphGL | Graph GL | native_option | P2 | EXTENSION_DEFERRED |
| compose.geo3D | 3D geographical coordinate system | composition | P2 | EXTENSION_DEFERRED |
| compose.area | Area and stacked area | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.step | Before/middle/after step line | composition | P1 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.smooth | Smooth presentation curve | composition | P1 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.horizontal | Horizontal bar/box/importance | composition | P0 | ROADMAP |
| compose.grouped | Grouped series | composition | P0 | ROADMAP |
| compose.stacked | Signed stacked series | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| compose.percent | Explicit percent stack | composition | P1 | ROADMAP |
| compose.waterfall | Waterfall composition | composition | P1 | ROADMAP |
| compose.racing | Ordered/racing bars | composition | P2 | ROADMAP |
| compose.bubble | Bubble size/color encodings | composition | P1 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.effectScatter | Effect scatter | composition | P1 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.donut | Donut/ring composition | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.rose | Rose radius/area encoding | composition | P1 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.nested_pie | Nested rings | composition | P2 | ROADMAP |
| compose.polar | Polar/angle-radius composition | composition | P1 | ROADMAP |
| compose.radial_tree | Radial tree layout | composition | P1 | ROADMAP |
| compose.hierarchy_drilldown | Hierarchy drilldown | composition | P1 | ROADMAP |
| compose.interval_band | Supplied uncertainty band | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| compose.interval_range | Range/interval marks | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| compose.geo_overlay | Geo scatter/lines overlay | composition | P1 | ROADMAP |
| compose.mixed_axes | Mixed bar/line and multiple axes | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| compose.multiple_grids | Coordinated multi-grid panels | composition | P1 | ROADMAP |
| compose.facets | Grouped independent charts | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| compose.timeline | Frames and timeline | composition | P1 | ROADMAP |
| compose.calendar_scatter | Calendar scatter/heatmap | composition | P1 | ROADMAP |
| compose.matrix_panels | Matrix coordinate combinations | composition | P1 | ROADMAP |
| compose.dual_custom | Native custom series with encode | composition | P1 | ROADMAP |
| interaction.tooltip | Tooltip and axis pointer | composition | P0 | ROADMAP |
| interaction.legend | Legend selection/highlight | composition | P0 | ROADMAP |
| interaction.zoom | Inside and slider zoom | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| interaction.brush | Brush selection | composition | P1 | ROADMAP |
| interaction.toolbox | Native toolbox | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| interaction.accessible_controls | Named keyboard/touch controls | composition | P0 | ROADMAP |
| interaction.click | Click and queried events | composition | P1 | ROADMAP |
| interaction.roam | Geo/graph pan and zoom | composition | P1 | ROADMAP |
| interaction.drilldown | Hierarchy expand/drilldown | composition | P1 | ROADMAP |
| interaction.linked | Linked charts | composition | P1 | ROADMAP |
| interaction.dispatch | Programmatic actions | composition | P1 | ROADMAP |
| interaction.streaming | Live updates/append data | composition | P1 | ROADMAP |
| interaction.loading | Loading/async state | composition | P1 | ROADMAP |
| interaction.drag | Drag/edit graphics | composition | P1 | ROADMAP |
| interaction.animation | Transitions and universal transition | composition | P1 | ROADMAP |
| interaction.frame_controls | Timeline playback/step | composition | P1 | ROADMAP |
| config.axes | Axis types,ticks,labels,limits | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| config.grid | Grid and panel geometry | composition | P0 | ROADMAP |
| config.visualmap | Continuous/piecewise color and size | composition | P0 | ROADMAP |
| config.labels | Labels,label lines and overlap | composition | P0 | ROADMAP |
| config.rich_text | Rich text and fragments | composition | P1 | ROADMAP |
| config.title | Title,subtitle and credits | composition | P0 | ROADMAP |
| config.marks | Mark points,lines and areas | composition | P1 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| config.graphics | Free annotations and images | composition | P1 | ROADMAP |
| config.theme | Theme registration and styling | composition | P0 | IMPLEMENTED_NATIVE_OPTION_AUTHORING |
| config.palette | Categorical palettes | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| config.continuous_palette | Sequential/diverging palettes | composition | P1 | ROADMAP |
| config.decal | Decals and noncolor encoding | composition | P1 | ROADMAP |
| config.aria | ARIA description | composition | P1 | ROADMAP |
| config.renderer | Canvas/SVG renderer selection | composition | P0 | ROADMAP |
| config.sizing | Resize and responsive/media | composition | P1 | ROADMAP |
| config.legend_layout | Legend layout and scroll | composition | P1 | ROADMAP |
| config.series_style | Line/bar/symbol/area styles | composition | P1 | ROADMAP |
| config.encode | Dataset dimensions and encode | composition | P0 | ROADMAP |
| config.transforms | Dataset transforms | native_option | P1 | ROADMAP |
| config.performance | Large/progressive/sampling options | native_option | P1 | ROADMAP |
| config.export | PNG/SVG/HTML delivery | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| config.layout | Independent grid/tab/section layouts | composition | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| config.raw | Native option extensibility | native_option | P0 | ROADMAP |
| analytical.density | Density | analytical_adapter | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| analytical.probabilityplot | ProbabilityPlot | analytical_adapter | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| analytical.histogram | Histogram | analytical_adapter | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| analytical.acf | ACF | analytical_adapter | P1 | ROADMAP |
| analytical.pacf | PACF | analytical_adapter | P1 | ROADMAP |
| analytical.corrmatrix | CorrMatrix | analytical_adapter | P1 | ROADMAP |
| analytical.copula | Copula | analytical_adapter | P1 | ROADMAP |
| analytical.copula3d | Copula3D | analytical_adapter | P1 | ROADMAP |
| analytical.residuals_histogram | Residuals.Histogram | analytical_adapter | P1 | ROADMAP |
| analytical.residuals_scatter | Residuals.Scatter | analytical_adapter | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| analytical.calibration_line | Calibration.Line | analytical_adapter | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| analytical.calibration_box | Calibration.Box | analytical_adapter | P1 | ROADMAP |
| analytical.partialdependence_line | PartialDependence.Line | analytical_adapter | P1 | ROADMAP |
| analytical.partialdependence_box | PartialDependence.Box | analytical_adapter | P1 | ROADMAP |
| analytical.partialdependence_heatmap | PartialDependence.HeatMap | analytical_adapter | P1 | ROADMAP |
| analytical.variableimportance | VariableImportance | analytical_adapter | P0 | ROADMAP |
| analytical.roc | ROC | analytical_adapter | P0 | IMPLEMENTED_SCOPED_ENGINEERING_OBSERVED |
| analytical.confusionmatrix | ConfusionMatrix | analytical_adapter | P0 | ROADMAP |
| analytical.lift | Lift | analytical_adapter | P1 | ROADMAP |
| analytical.gains | Gains | analytical_adapter | P1 | ROADMAP |
| analytical.binarymetricsplot | BinaryMetricsPlot | analytical_adapter | P1 | ROADMAP |
| analytical.shapimportance | ShapImportance | analytical_adapter | P1 | ROADMAP |
| analytical.importancepareto | ImportancePareto | analytical_adapter | P0 | ROADMAP |
| analytical.plot_forecast | Plot.Forecast | analytical_adapter | P0 | ROADMAP |
| analytical.plot_forecastbacktest | Plot.ForecastBacktest | analytical_adapter | P1 | ROADMAP |
| analytical.plot_forecastreconciliation | Plot.ForecastReconciliation | analytical_adapter | P1 | ROADMAP |
| analytical.plot_forecastcalibration | Plot.ForecastCalibration | analytical_adapter | P1 | ROADMAP |
| analytical.plot_forecastcombination | Plot.ForecastCombination | analytical_adapter | P1 | ROADMAP |
| analytical.plot_forecastdecomposition | Plot.ForecastDecomposition | analytical_adapter | P1 | ROADMAP |
| analytical.plot_clusterembedding | Plot.ClusterEmbedding | analytical_adapter | P1 | ROADMAP |
| analytical.plot_explainedvariance | Plot.ExplainedVariance | analytical_adapter | P1 | ROADMAP |
| analytical.plot_clustersizes | Plot.ClusterSizes | analytical_adapter | P1 | ROADMAP |
| analytical.plot_anomalyscores | Plot.AnomalyScores | analytical_adapter | P1 | ROADMAP |
| analytical.plot_neighbordistances | Plot.NeighborDistances | analytical_adapter | P1 | ROADMAP |
| analytical.plot_missingnessrates | Plot.MissingnessRates | analytical_adapter | P1 | ROADMAP |
| analytical.plot_temporalevents | Plot.TemporalEvents | analytical_adapter | P1 | ROADMAP |
| evidence.admitted | Strict admitted-evidence realization | analytical_adapter | P0 | ROADMAP |
| roadmap.wordCloud | Word cloud extension | constructor_candidate | P2 | EXTENSION_DEFERRED |
| analytical.violin | Supplied violin distribution | analytical_adapter | P1 | ROADMAP |
| disposition.data_helpers | Data helpers and simulation disposition | external_owner | P1 | ROADMAP |

## Maintenance

Edit the versioned JSON, run `python dev/tools/codex-refresh-catalog.py`, then `Rscript dev/tools/codex-cache-catalog.R`. Run package tests. The installed reader verifies the JSON/cache checksum. Source snapshots and crosswalks preserve historical evidence; qualified subset evidence does not qualify the entire gallery. No Workstation integration is included.


Current discovery is `Discover()` in R and Python. It lists exported families,
operations, and themes. `Discover("Lines")` returns that constructor's parameter
names, required names, and data roles. It does not search this historical catalog
by phrase, read observations, guess mappings, or select a scientific method.

Python retained charts now expose `Chart.evolve()` through the existing supplied
frame/spec lifecycle, including interval views and explicitly referenced network
tables. Common named customization includes legend placement, scatter size and
tooltip column fields. Boards/tabs/sections support retained `update()` with one
common table or explicit existing external references. These operations are not
live-update receipts or independent readiness acceptance.
