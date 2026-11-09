> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Trusted inputs and direct plotting - 0.3.0 candidate

Supply data and variable names directly:

```r
library(PlotEngine)
d <- data.frame(period=c("Q1","Q2","Q3"), sales=c(12,18,16), rate=c(.2,.3,.25))
vi_bar(d,"period","sales",x_label="Quarter",y_label="Sales",labels=TRUE)
vi_area(d,"period","sales",smooth=TRUE,opacity=.35,legend="bottom")
vi_scatter(d,"sales","rate",symbol_size=10)
vi_create(d,"period",c("sales","rate"),type=c("bar","line"),y_axis=c(0L,1L))
vi_create(d,"period",components=list(vi_series("sales","bar"),vi_series("rate","line",axis=1L)))
```

The named constructors plus existing reusable components are the leading hybrid candidate. This does not permanently select a final grammar. Ordinary settings have genuine R formals for autocomplete; deeper styling uses `series_options`, `native`, existing `vi_configure`, and the complete native `vi_chart`/`vi_render` route. JavaScript callbacks, custom series and dependencies remain owned by the existing renderer.

## Trust boundary

Upstream packages/consumers own data quality, statistical correctness and analytical preparation. Ordinary constructors use Dots' `vi_data_snapshot` and `vi_validate_data_structure`: one isolated retained snapshot, structural/table/reference/storage guards, no repeated scientific shape/interval/domain/order scans. Supplied order, values, missingness, units, source and other metadata remain unchanged. No known-unit declaration or preparation object is required for ordinary multi-series plots. Explicit numeric time means native Unix epoch milliseconds; Date/POSIXct keep their existing transport behavior.

VI still checks mapped columns, valid component/axis references, unambiguous grouping/cell identity, compatible native stack structures, actual transport types and nonfinite JSON numbers. An explicit upstream refusal remains a refusal. A constructor cannot silently omit declared intervals on mapped targets. Existing opt-in analytical preparation/aggregation APIs retain their legacy contracts; they are not called by the ordinary retain path. Specialized graph/hierarchy/layout adapters still require their structural mapping contracts. No new estimator is introduced.

Public derivation APIs retain caller isolation. A new returned chart owns its snapshot; widgets own only the transported column vectors. Internal composition no longer constructs, copies and compiles temporary interval charts. Initial themes and ordinary creation compile once; no mutable-data cache or validation bypass flag is exposed.

## Efficient transport with callback compatibility

`vi_widget(chart,transport="auto")` sends ordinary tabular workloads as named column arrays through the unchanged native payload/renderer and17-digit htmlwidgets createPayload path. Only encoded columns are sent for ordinary callback-free charts. Callback and explicit legacy-row routes retain all columns, including fields used only in callback text. Singleton and empty columns remain JSON arrays; factor levels reach the category axis without observation sorting. Inline specialized series no longer attach an unused copy of the whole primary dataset.

Existing callbacks can depend on object-row `params.value.column`. Automatic mode therefore retains the legacy row-object path when JavaScript callbacks are present. This compatibility path remains slower for large tables. Use `transport="columns"` explicitly for native array-valued callback data, or `transport="rows"` to request the legacy representation. Full native option lists are never silently rewritten. The existing low-level raw-frame vi_payload path is unchanged; efficient ordinary plotting uses the high-level path.

The reproduced singleton keyed-column defect is repaired by the smallest generated-schema correction: keyed source columns must serialize as arrays. Bare scalar keyed columns refuse; explicit vi_array/list columns work. The schema is regenerated from pinned ECharts6.1.0 shared.d.ts, with exactly one semantic metadata flag changed. Grok's resolver implementation, merge/precedence, widget and numerical wire remain unchanged. This integration correction was documented on PR12 for configuration-owner review.

## Scope and qualification

This is a practical engineering increment. Historical comparison scores and all previous failed trials remain intact; no new competitive evaluation campaign or8+ score is declared. Focused/installed tests, exact-source browser checks and a small staged build/wire benchmark are published with the implementation receipt. Human usability, production performance, broader grouped/composition convenience and independent owner acceptance remain explicit Product-Ready8+ gaps.

[VI-UPDATE-1.0, issue13](https://github.com/AdrianAntico/PlotEngine/issues/13) remains a permanent scheduled requirement. These R specification/transport improvements are not a new live-browser Update API and do not qualify incremental updates. Plot Studio is unchanged and must not implement missing VI renderer capabilities.

## Exact installed result

Checked source `64c445c444e36ca223ddfa6c46a358f0b090faa4`: R CMD check0errors/0warnings,1382 passing expectations, one inherited LICENSE note. Eleven actual Edge cases pass, including real extra-field callback hover/click in both compatible rows and explicit columns, supplied endpoint/band geometry, singleton refusal/recovery, factor positions, exact doubles, time and empty inputs. Saved/readback data and metadata pass.

At100000 rows, the focused single-sample public vi_create/vi_widget/createPayload pilot changed total R time22.63s to1.73s, wire serialization19.30s to0.17s and R widget object size47.23MB to1.23MB. This measures R staging/object size, not peak memory, browser latency or production performance. Constructor and widget compilation each still cost about0.78s. The measured265efba runtime is byte-identical to checked64c445c; the latter fixes only an error-condition test.

[Machine-readable source-bound results and remaining8+ gaps](TRUSTED_INPUT_0_3_0_RESULTS.json). Historical evidence is not overwritten. Explicit analytical helper APIs retain their existing opt-in semantics; unsupported storage and specialized inline/native transport costs remain. Independent owner acceptance, human/production evidence, final API selection and Issue13 qualification remain outstanding.
