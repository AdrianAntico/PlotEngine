> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Product Completion integration candidate

This candidate integrates Grok scene/composition 37b20ca7b32248914c012a4539c93e038e0dd1cf plus layout/connector successor 075582960076831d1fb436a30775d4793b38d300 and its named-painter prerequisite f2a263b, on PR11 source 16e8c7ff0f88f5b135bc361e868ce2a3255a687f. Dots' supplied relationship/process/frame implementations remain unchanged, including aaa52d27.

```r
nodes <- data.frame(t=c(1,1,2,2), id=c("a","b","b","c"),
                    x=c(10,40,45,70), y=c(20,20,25,25),
                    label=c("A","B","B","C"))
links <- data.frame(t=1, id="ab", from="a", to="b")
frames <- vi_prepare_relationship_frames(
  vi_prepare_frames(nodes,"t","id"),
  vi_prepare_frames(links,"t","id"), "from", "to")
frames <- vi_process_structure(frames,node_label="label")
scene <- vi_process_scene(frames, title="Supplied process", node_fill="#245878",
                          x_range=c(0,90), y_range=c(0,50))
vi_widget(scene)                       # same renderer as ordinary charts
# Omit x/y columns to use owned visual placement of the supplied graph.
# vi_process_scene(frames_without_positions,route="orthogonal")
vi_tabs(list(Process=scene, Values=vi_bar(nodes,"id","x")))
vi_sections(list(Analysis=list(scene, vi_line(nodes,"t","x"))))
# In a Shiny consumer, target a rendered output or an explicit composition id:
# p <- vi_proxy("scene",session,scene)
# vi_update_frame(p,frames,2)            # existing browser instance, full scene reset
# vi_events(p,click="function(p){console.log(p.data.id);}")
# vi_update(p,title="Current frame")
# vi_update(p,data=vi_relationship_frame(frames,1))
# vi_readback(p); vi_state(p)            # actual browser acknowledgment
```

Ordinary named constructors, layers and native ECharts access remain the selected hybrid API. `vi_widget(...,elementId="scene")` makes stable live targets explicit for both ordinary charts and scenes. `vi_customize()` supports direct title/colors/typography/axis bounds/JavaScript tooltip overrides on native charts and scenes, plus `native` for complete options. Unsupported native shortcuts refuse; they are not silently ignored. Existing ordinary theme/configuration APIs are unchanged.

The adapter consumes Dots' structures without a second public graph model. Zero-based persistent entity indexes generate renderer ids; typed identity tuples remain in metadata. Selected frame, local endpoint mapping, scenario refs, per-row supplied origin labels, semantic refs, full group registry and process metadata remain available. Groups with descendant geometry draw padded enclosing boxes. Inactive registry groups remain in metadata without invented geometry. Only selected geometry and small presentation intent are retained; full frame containers are not cached by the chart/proxy. Callers own analytical preparation. Optional coordinates are preserved; when absent, Grok's renderer places the supplied topology without estimating any analytical result.

Scenes use Grok's registered custom painters, payload contract 0.1.1 and the existing reset lifecycle. Native scene configuration uses the existing resolver, with a reproducible schema correction for registered renderItem names supported by ECharts 6.1 runtime. No painter source strings are implicitly executed. `vi_patch`, `vi_action`, `vi_events`, acknowledgments and metadata invalidation retain their existing protocol. Placement-injected group/connect survives subsequent template updates.

## Supported limits and remaining readiness gaps

- Positions may be supplied or placed visually by the owned renderer. VI does not infer relationships or estimate frames.
- Current scenes refuse self-links and empty node scenes. Routed arrows, supplied relationship labels and nested groups are supported; curved feedback edges and group selection remain open. General supplied cycles with distinct endpoints remain supported. Nested boxes and layered placement are presentation, not a workflow execution model. Name-linked selection requires corresponding unambiguous display names; it is not a general cross-chart entity join.
- Scene series reset in place; compatible ordinary zoom and legend state survive according to VI-UPDATE-1.0. Point selection resets on full model replacement. Scene transition interpolation is engine presentation, not scientific interpolation.
- A live bridge command is queued until browser acknowledgment. Connected native actions coordinate charts; multi-output R updates are separate messages, not an atomic transaction.
- Dataset append remains unsupported; use complete live data updates. Native inline scatter/lines append retains its documented engine limits.
- Native scene `series`/`dataset` overrides conservatively clear supplied-source metadata (including presentation-only series patches); an explicit later metadata replacement is consumer-owned.
- Renderer/init-theme changes need explicit remount. Ordinary chart theme/config customization remains available without remount. Scene native shortcuts cover only documented arguments; full native options remain available.
- Numerical transport retains 17-digit doubles and signed-zero metadata readback. POSIXct precision and int64 limitations remain as previously documented; no universal engine-arithmetic fidelity claim.
- Browser memory/timing samples are scoped observations, not broad performance certification. Accessibility, concurrency/timeout coverage, cross-browser coverage and independent acceptance of this new exact candidate remain open. No blanket Product-Ready 8+ claim.

AnalyticsWorkstation, AutoPlots and canonical release pins are unchanged. Historical independent assessments are preserved; Dots' 34 passing live checks on 16e8c7ff are evidence for that earlier source only.
