Historical note from Human and Agent Experience 1.0. This file is not current product guidance. Current charts and themes are in the repository README and THEMES.md. `vi-dark` is not a registered theme name. The current acceptance register is ACCEPTANCE_LEDGER_6_0.md.

[Human Experience 2.0](HUMAN_EXPERIENCE_2.md) extends these interfaces with direct families, consistent native customization, profile modification and one-call evolution.

# Human and agent experience 1.0

`Bars(dt, XVar, YVar)`, `Lines()`, `Areas()` and `Points()` are one-call retained charts that display automatically. They expose familiar column mappings and named axes, limits, labels, legends, colors, tooltips, padding, typography and mixed `layers`. `Forest()`, `Ternary()` and `Surface3D()` share the exact scientific owner's parameters. Existing `vi_*` APIs are retained.

```r
Bars(quarters, XVar="quarter", YVar=c("actual","planned"), title="Actual and planned")
Bars(quarters,"quarter","actual",
     layers=list(vi_layer("rate",type="line",axis="right")),secondary_label="Conversion")
```

Use ordinary `vi_layer`, `group` and `display`, `vi_evolution`, `vi_board`, `vi_tabs` and `vi_sections`. There is no second composition grammar or separate renderer. Retained charts remain usable by `vi_customize`, `vi_selection`, `vi_update` and portable export. Printing supplies the widget automatically; explicit widget construction is unnecessary.

## Semantic design and portable registration

```r
look <- vi_design(mode="dark",colors="#38bdf8",harmony="analogous",style="presentation")
chart <- vi_design_apply(Bars(quarters,"quarter","actual"),look)
r <- vi_design_register(vi_design_registry(),"team",settings=list(mode="dark",font_size=16))
chart <- vi_design_apply(chart,"team",r)
copy <- vi_design_import(vi_design_export(r))
```

Settings include preferred, monochromatic, analogous, complementary and contrasting palettes, flat/gradient color, minimal/professional/presentation/scientific styles, typography, contrast, spacing, label density and interaction preference. They are presentation choices, not a claim of audited accessibility. Native scientific colors and glyph-specific styles can intentionally override global palettes. Role patches reuse the owner resolver; they do not rewrite scientific geometry. `vi` and `vi-dark` remain the base registered renderer themes. Theme-kind entries use existing `registerTheme`; style/preset/project/user entries reuse identical semantic settings. Registry values are explicitly passed and returned: no hidden mutable session registry. Duplicate registration refuses unless replace=TRUE. Versioned JSON export is deterministic and refuses existing files. Import never evaluates R code.

Retained-chart explicit configuration/native options win semantic defaults; the final `native=` argument wins both. Applying a design to an already materialized native chart is an explicit presentation operation. Build evolution after applying the design so every registered frame uses it. Applying to an already-bound onRender/player widget refuses rather than quietly styling only its first frame. Ordinary boards/tabs/sections can be styled recursively through the same public operation.

## Dataset-external specifications

```r
s <- vi_spec("Bars",data="quarters",mapping=list(XVar="quarter",YVar="actual"),
             args=list(title="Actual"),style=list(mode="dark"))
vi_spec_render(s,data=list(quarters=quarters))
```

Contract `visualizationintelligence.spec`, version `1.0`; structural schema: `schema/visualization-spec-1.0.json`. A spec contains no table. Constructor names are an explicit allowlist; stable catalog IDs resolve only when discovery metadata declares one unambiguous executable route. Validation inspects structure, supported arguments, required roles and column existence. It does not scan observations, estimate quantities or certify analytical validity.

`children` holds nested specs for family `board`, `tabs` or `sections`; their `args` are existing composition parameters. `layers` contains existing `vi_layer` argument objects. `frames=list(data_ref="states",time="time",keys="id",scenario="scenario")` delegates supplied evolution. Exact singleton `{data_ref: "name"}` argument objects reference additional external supplied structures. Named scientific chart lists use `vi_board`. `design="team"` resolves against the explicitly passed designs registry. Child style overrides parent style. Declarative native ECharts options stay available, including extension settings. Installed extension availability is unchanged.

## Trust

`vi_config(trust = TRUE)` permits executable JavaScript callbacks and custom executable renderers for the active session. Use it only when the developer trusts the code source. The default is refusal. A `{javascript:}` node, including one that carries `"trust": true` or `"trust": "host"`, raises `SPEC_CALLBACK` until that session opts in. `htmlwidgets::JS()`, `vi_on()`, and `vi_customize(on_click=)` are the same gate. One session does not change another. Inside Shiny, call `vi_config(trust = TRUE)` in the server function so the setting stays on that request. A script with no session uses one script value. Saved configuration and saved specifications do not store the setting. A chart admitted while the session is trusted still renders after the session returns to `FALSE`.

```r
VisualizationIntelligence::vi_config(trust = TRUE)
native <- vi_chart(
  list(tooltip = list(formatter = htmlwidgets::JS("function(p){return p.value;}"))),
  vi_controls(on = list(vi_on("click", "function(p){window.viHit = p.name;}")))
)
```

Option strings are not walked. There is no R expression evaluator. Python uses `vi.configure(trust=True)` for the same boolean. `"trust":"host"` in saved HTML records that the host already admitted the function. It is not a sandbox.

`vi_spec_inspect`, `vi_spec_modify`, `vi_spec_validate` and `vi_spec_render(render=FALSE)` inspect/modify/compile R objects. These alone do not update a browser. `interactions=list(selection=list(keys="id",scope="entity"))` uses the same supplied-identity selection lifecycle. Event records accept explicit JavaScript nodes through existing vi_controls. Semantic style updates preserve the chart initialization controls; explicitly changing initialization-only native themes still requires a remount.

`vi_spec_update(proxy,spec,data)` delegates to the supported `vi_update` acknowledgement lifecycle. Displays use existing `vi_update_many`; a spec does not create a new application state manager.

## Installed runnable demonstrations

Run `Rscript <installed examples/human-agent-experience.R> <new-output-directory>` to export ten real pages: bars, lines, mixed dual axes, light/dark semantic choices, registered theme, scientific forest/ternary, supplied-frame playback, native JavaScript, compiled agent chart and tabbed agent workspace. The script returns its chart list when sourced without arguments. Export includes registry/spec/readback artifacts and local assets.

## Usability scope and limitations

Maintained AutoPlots benchmark is `R/PlotFunctions_NEW.R` plus maintained helpers; legacy PlotFunctions.R is excluded. Its Bar/Line common workflow is one call, often with aggregation policy and many dotted native parameters. VI now matches one-call construction with direct prepared tables, automatic printing, autocomplete on named common settings and same-object layers/native updates. No blanket user-study or cross-package visual-superiority score is claimed. Existing scientific owner structural/transport restrictions remain. Full chart keyboard/contrast qualification, broad production concurrency and sustained browser/GPU memory qualification remain open under VI-UPDATE-1.0.

## Analytical intent discovery

[Capability Intelligence](CAPABILITY_INTELLIGENCE.md) documents Dots' declared-intent discovery against the same authoritative catalog. `vi_discover("compare supplied effect intervals")` returns required roles, executable shared-spec templates and actual workflows; it does not infer scientific meaning from columns. There are executable templates and curated intent families, including supplied scientific structures and all 16 scientific sprint workflows. Eleven ecosystem experiences are `COMPOSED_SPEC` boards over copied Intelligence returns. [Installed intent demonstration](examples/intent-discovery.R), [upstream output demonstration](examples/ecosystem-discovery.R), and [ecosystem agent demonstration](examples/ecosystem-agent.R) compile through this same specification API. Historical owner source identities and browser receipts remain distinct from later integration sources.
