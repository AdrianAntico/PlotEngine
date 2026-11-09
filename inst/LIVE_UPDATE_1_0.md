> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Simple plotting and public live updates

The selected API is hybrid: familiar named charts, composable layers and complete native access. Data and estimates are prepared upstream; VI maps and transmits supplied values without fitting or rechecking statistical correctness.

```r
chart <- vi_bar(data, "month", "sales", layers=list(vi_layer("rate", "line", axis=1L)),
  secondary_label="Rate", legend="bottom", tooltip_digits=2, x_rotate=30)
chart <- vi_customize(chart, title="Monthly results", background="#ffffff", font_size=15)
```

Ordinary settings have real R formals for autocomplete. `tooltip_formatter` accepts an explicit JavaScript function. A named constructor plus layers handles mixed types; `vi_chart_layers` and `vi_create(layers=...)` share the same representation. Complete native ECharts customization remains available through `native`, `vi_chart`, `vi_render` and `vi_patch` when explicitly chosen.

## Shiny consumer

```r
# In ui:
plotengineOutput("plot")
# In server(input, output, session):
p <- vi_proxy("plot", session, chart=chart)
output$plot <- renderVisualizationintelligence(vi_widget(chart))
# Inside the consumer's existing reactive handlers:
vi_update(p, data=new_data, metadata=list(source=list(id="upstream-v2")),
          title="Updated results", theme="midnight", legend="bottom")
vi_add_series(p, "another_measure", type="line", axis=1L)
vi_remove_series(p, "sales")
vi_events(p, click=htmlwidgets::JS("function(p){ console.log(p.value); }"))
vi_events(p)                    # remove VI event handlers; external handlers survive
vi_readback(p)                  # request actual current option/metadata
# In a reactive output/observer:
vi_state(p)                     # actual browser acknowledgement, not the R send result
```

Use one proxy per output, and a module-local output id inside a Shiny module. Shiny is an optional suggested host, not a core import. Native widgets can opt into initial metadata with `vi_live(vi_render(...), metadata=...)`; ordinary `vi_widget` attaches it automatically. The bridge uses the exact existing htmlwidgets17-digit serializer and explicit JS evaluation-path mechanism. The resulting JSON is sent as a string so Shiny cannot round its doubles again.

`vi_update` also accepts a complete chart, including specialized/annotated plots; direct data/style updates use the retained R template. `vi_update_frame(p, frames, index)` displays one supplied one-based frame, preserving scenario/time/state-origin/entity metadata, with no prediction/interpolation. Add/remove series targets display names (column names by default), retains native axis identity, and preserves annotations for surviving variables. Removing all series clears the queued R template: supply a complete chart to resume. Raw replacement data defaults to unspecified metadata rather than retaining old scientific claims. `metadata=` alone can replace metadata without copying observations.

Sending returns the proxy invisibly and queues work. Browser state reports request token/sequence, monotonic model revision, chart id, status and metadata status. `model_applied` is distinct from `render_finished`. Metadata is unavailable as `updating` during synchronous mutation, is committed after successful model application, and becomes `uncertain` after a renderer exception; it is never silently paired with a partly changed model. A full known chart can recover. Preflight refusals preserve the last good model/metadata. R templates follow acknowledgements; latest queued/applied templates are bounded rather than retaining an update history. If a burst's intermediate template is no longer known after failure, require an explicit complete chart instead of reconstructing analytical data.

Metadata/readback preserve signed zero with JSON `-0.0`, preventing both JavaScript stringify and R integer-zero coercion from losing its sign. Readback functions are text descriptors, not executable replacements. Full R prepared tables/secondary tables remain in the retained R result; readback supplies current native options and upstream metadata, not a reconstructed scientific result.

## Native mechanisms and state policy

Complete chart updates use Grok's in-place model reset: the chart instance survives, old series/callback fields cannot linger, and VI renderer events are rebound through the owner. Compatible percentage zoom and surviving legend-name selections are restored unless `reset=TRUE` or `preserve=FALSE`. Explicit supplied legend selection wins. Incompatible axis types reset zoom. Per-point selections reset on full model replacement and this policy is reported; native patches/actions preserve native state semantics. Initialization renderer/theme/init changes refuse explicitly; an explicit ordinary widget remount is the existing supported route. Preset themes use option styling and update in place.

Advanced R routes are `vi_patch`, `vi_action` and `vi_append`; public JavaScript routes are `PlotEngine.update`, `append`, `action`, `apply` and `state`. `setOption` patches can add/remove native components using `replaceMerge`; `appendData` supports inline scatter/lines only, as constrained by ECharts. Dataset-backed append refuses; ordinary tables use `vi_update(data=...)`. Data-changing native patches/append without supplied metadata mark metadata unknown. External listeners remain consumer-owned; VI only removes its own registered event handlers. JavaScript callbacks remain explicit functions; arbitrary option strings are not evaluated.

The bridge queues requests briefly if the output has not mounted, refuses duplicate/out-of-order requests for a proxy token and reports target timeouts. Native engine errors remain visible. The htmlwidgets serializer entry point is internal (`htmlwidgets:::toJSON`), so supported-runtime tests and a check NOTE disclose that coupling. No serializer is replaced globally.

## Qualification scope

Installed and actual Shiny/Edge controls, source identities and performance evidence accompany this increment. Existing independent acceptance documents are preserved unchanged in requirements/incremental-update-1.0; their NOT_RUN fields remain independent-owner statements. Builder implementation/browser evidence does not rewrite Dots' independent disposition. General Product-Ready8+, first-use/accessibility, production performance and independent acceptance remain separate. AnalyticsWorkstation and AutoPlots are unchanged.


Full R data-only updates reuse guarded presentation for plain numeric x and
plain-character category x. Required ordered category labels remain part of
presentation identity; changed labels, schema, precision, units or configuration
recompile. Grouped, data-colored, interval, factor and temporal cases retain the
existing full compilation path. Current data, metadata, numerical serialization
and the existing ACK lifecycle are still sent; reuse is not an applied/paint claim.
