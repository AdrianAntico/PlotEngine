# Human Experience 2.0

The [Product Experience 3.0 guide](PRODUCT_EXPERIENCE_3.md) describes the current extensions, including post-binding restyling and cycle-safe automatic layout. The examples and limitations below describe the 2.0 baseline.

The public names accept prepared tables and explicit variables. Charts render automatically when printed; the retained/native object remains usable by existing composition, export, callbacks and live updates.

```r
Bars(dt, "region", c("actual","planned"), orientation="horizontal",
     x_label="Orders", y_label="Region", legend="bottom", height=500)
Display(Bars(dt,"region","actual"), Lines(dt,"region","planned"), columns=2)
```

## Common workflows closed

| User task | Public call / improvement |
|---|---|
| Horizontal grouped/stacked/mixed bars | `Bars(...,orientation="horizontal")`; physical axis labels/limits, secondary axes, identity mapping and categorical zoom use existing series/transport |
| Pie, donut, rose | `Pie(dt,LabelVar,ValueVar,hole=45,rose=FALSE)`; supplied values, no hidden aggregation |
| Heatmap, candles, funnel, multiple gauges | `Heatmap`, `Candles`, `Funnel`, `Gauge`; multiple gauge rows become ordinary independent panels |
| Supplied histogram and boxes/outliers | `Histogram` consumes explicit bin endpoints/counts; `Boxes` consumes five-number summaries and optional supplied points, mapped through Dots' typed identity helper |
| Diagnostics and geometry | `Diagnostics`, `Vectors`, `Surface3D`, `SurfaceViews`; supplied coordinates/results remain unchanged |
| Process scenes and transition systems | `Scene(nodes,relationships)` or `Scene(process)`; `Transitions(states,transitions)` returns an ordinary board/tabs |
| Supplied evolution | `Evolution(dt,XVar,YVar,time,keys,scenario=...)` provides timeline, stepping, playback, optional linked players and identity selection in one call |
| Layout and sizing | `Display(a,b,columns=2,height=450)`; public constructors accept `width`/`height`, so explicit widgets are unnecessary |
| Native/scientific presentation | Common legend, labels, font, padding, tooltip precision, palette and event arguments; `vi_customize()` and `vi_update()` use the same named shortcuts |

Maintained AutoPlots comparison uses `R/PlotFunctions_NEW.R`, themes and helpers; legacy `PlotFunctions.R` is excluded. Common ordinary tasks remain one call, matching AutoPlots' call count. VI adds horizontal mixed composition, direct registry reuse and advanced supplied-result experiences without preparation/widget steps. This is implemented task coverage, not a new blanket competitive score. AutoPlots' estimators and transformations remain upstream analytical responsibilities: VI does not compute histogram bins, quartiles, confidence intervals, residuals or model states.

## Reusable designs that can change

```r
r <- vi_design_register(vi_design_registry(),"project",list(mode="dark"),kind="project")
r <- vi_design_register(r,"reader",list(font_size=18),kind="user")
look <- vi_design_combine(r,c("project","reader"))
updated <- vi_design_update(r,"reader",settings=list(font_size=20),version="2")
look2 <- vi_design_modify(look,colors="#38bdf8",harmony="analogous")
Bars(dt,"region","actual",design="project",registry=r)
```

Registry updates return new values. Existing definitions, unrelated settings and caller data remain unchanged. Import accepts JSON text or `path=`; export remains deterministic and refuses existing output files. Earlier-first profile combination is explicit. Reapplying a changed design replaces prior semantic defaults while retaining explicitly named/native overrides. Native series and retained charts share this behavior. `native=` remains the final override. A design uses Grok's themes/registered painters rather than another renderer.

Semantic mode, palettes, flat/gradient marks, typography, spacing, contrast, labels and interaction preferences now reach native scientific marks, mapped 3D color ramps and scene payloads. Scene label visibility changes a painter flag, preserving the original label values. Process recipes retain presentation-only fields across frame updates; old data is not cached in the style recipe. Authored matrix geometry and extension types remain opaque to the 2D configuration schema, preserving their exact objects and owner transport.

## Agent operations

`vi_spec_patch(spec,args=list(title="New"),style=list(mode="dark"))` merges small object patches while preserving unrelated required constructor choices; `vi_spec_modify` retains its existing whole-field replacement semantics. External dataset references, JavaScript nodes, supplied frames, selection and native access use the same existing specification/compiler. [Compact discovery](AGENT_USABILITY.md) declares roles/input kinds/interactions and executable routes without guessing analytical meaning. No MCP server or Python implementation is introduced.

## Runnable results

Run `Rscript <installed-package>/examples/human-experience-2.R NEW_OUTPUT_DIRECTORY` for ten offline exports, versioned profiles, a shared spec and RDS readback. Run `shiny::runApp(system.file("examples","human-experience-2-live-app.R",package="VisualizationIntelligence"))` for ordinary, scene, forest and 3D updates through the public bridge.

## Limits

Heatmap is a supplied categorical-cell view; use supplied surface/grid geometry for numeric spatial cells. Histogram/Boxes represent supplied summaries, not raw-data estimators. Anonymous static scene edges receive display IDs based on row order; provide stable IDs for evolving relationships. Styles should be chosen before binding a preloaded player; post-bound player restyling remains an explicit refusal. Horizontal orientation supports Cartesian bar/line/scatter layers; native custom scientific painters have their own coordinate contracts. Initialization-only renderer/theme changes still require an explicit remount, while semantic/native named presentation themes use options. Full accessibility, general sustained GPU/heap stability and broad production concurrency qualification remain open. Current source-tree and installed contract copies retain a pre-existing historical-prefix difference; neither historical contract is rewritten by this assignment.

Automatic layered placement of feedback cycles can create excessive horizontal gaps; supply x/y coordinates for compact cyclic diagrams, as in the runnable process example. `Scene()` retains those coordinates and supplied identities. `Surface3D()` starts at camera distance 180, the same display distance as the other Cartesian 3D charts. A narrower frame steps the camera back. `camera_distance` and explicit native view controls remain available. This is a display default, not a change to geometry.
