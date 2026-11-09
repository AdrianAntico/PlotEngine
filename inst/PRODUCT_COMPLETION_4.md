> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Product Completion 4.0: complete a prepared-data workflow

Run a clean R session with the installed package:

```r
source(system.file("examples", "product-completion-4.R",
                   package = "PlotEngine"))
views <- product_completion_4("my-analysis")
```

This constructs a mixed bar/line view with a second axis, registers and applies a
reusable scientific design, adds irregular supplied-time playback, draws a nested
process with feedback and a self relationship, and combines those with a 3D
surface in a keyboard-operable tabbed report. The example writes an editable RDS
and offline local-asset exports. Its data are illustrative supplied values.

## Create and describe in one call

```r
Bars(prepared, "region", "orders", title = "Supplied orders",
     y_formatter = "{value} orders", font_family = "Georgia",
     description = "Supplied orders by region")
```

`Bars`, `Lines`, `Areas` and `Points` accept the same named accessible description
as scientific views and `vi_customize()`. Complete native ECharts/GL options remain
available through `native`; no preparation envelope or explicit widget is needed.
This aligns the familiar data/variable workflow with maintained AutoPlots while
retaining mixed layers and the native option surface. It is not a universal
comparative-superiority assessment.

## Edit a player without retransmitting its collection

```r
player <- Evolution(states, "id", "value", time = "time", keys = "id")
player <- vi_customize(player, title = "Updated heading",
                       font_family = "Georgia", y_formatter = "{value} units")
vi_save(player, "editable.rds")
player <- vi_customize(vi_open("editable.rds"), background = "#f8fafc")
```

For supported uniform chart-family presentation edits, VI retains the original
frame wire and uses small lazy presentation overlays. Repeated edits replace
previous overrides at the same paths. Datasets and metadata remain unchanged.
Structural edits, event binding changes and data-dependent scene styling continue
through the complete existing binding path. Old saved players remain supported.
Registered designs retain a small authored recipe. When supplied groups or
category domains change, frame compilation, direct data updates and live series
recomposition refresh presentation through the same design interface; old series
names are not mistaken for new analytical mappings. Explicit native intent remains
separate and the mapping safeguard remains active.

RDS preserves the authored R visualization, not an active Shiny session or browser
interaction checkpoint. Use shared-spec JSON with external data references for
portable construction descriptions.

## Live and coordinated

```r
shiny::runApp(system.file("examples", "product-completion-4-live-app.R",
                         package = "PlotEngine"))
```

The example applies named edits to two live players without changing chart or
collection identities, seeks supplied scenario/time keys, retains selection and
callbacks, and refuses an invalid label width. `vi_ready()` acknowledges model
application; it does not assert animation completion.

Frame controls are native keyboard-operable buttons, selects and a slider. Focus
the surrounding frame-navigation group to use Left/Right to step, Home/End to seek
within the current scenario, and Space to play/pause. Child controls retain their
normal browser keys. When no explicit accessible description is supplied, the renderer summarizes the
authored title and series names/families instead of speaking private selection
keys or transport dimensions. Caller-authored descriptions and explicit native
ARIA disabling retain precedence. Visible focus rings, wrapping labels and bounded-width fields
support narrow displays. High-level Cartesian defaults use ECharts 6 containment
for both axis names and tick labels; explicit native grid choices remain effective
at responsive breakpoints. This is scoped control accessibility, not a complete
screen-reader, contrast or point-by-point chart navigation audit.

## Process tables and portability

Single missing optional scene text values, including root-group `parent=NA` and
omitted node labels/groups, now mean omission just as in list records. Required
identities, references and group-cycle checks remain strict. No label or analytical
value is estimated. The source and installed rendering-contract copies are equal.

Dense label collision avoidance, globally optimized graph layout, production
concurrency and sustained GPU/heap stability remain material limitations.
