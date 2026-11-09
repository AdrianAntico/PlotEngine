# Scorecard

Commit `6b409c9eabcbc7275b4ad13de6090e5ca5077815`. Tree `db4cd5ea302b8843ac9baf56590c8becf6d864c8`.

**Decision: B. Product-ready with targeted closure.**

| Area | /10 | Why this score |
| --- | ---: | --- |
| Functional completeness | 9 | 33 families, 12 domain variants, 32 themes, Display, Save/Open, and Update do what they claim. Date defaults and calendar cell size do not. |
| Human usability | 8 | Column-first constructors, strong defaults, and themes that read cleanly. Grouped-line names collide. R’s missing-column error is terse. Signatures are long because every native field is a keyword. |
| API design and discoverability | 8 | One constructor per family, typed `*Params`, one `Update`. Pie has no stack control. Line style agrees between construct and update. Core arguments lead the signature. |
| Visual excellence | 8 | Themes, ordinary heatmaps, forests, pies, and 3D examples are strong in both languages. Endpoint labels and dense category windows are the visible misses. |
| Scientific correctness | 9 | Supplied numbers, nulls, category order, and forest intervals are kept. Python preserves signed zero and a long float through Save/Open. Default date spacing differs by language. |
| R/Python parity | 7 | The same families and themes render. Date axis type, endpoint gutter, and the missing-column message differ. |
| Displays, resizing, and interactions | 9 | Resize, dividers, phone stacking, tabs, host, and iframe behave as specified and keep the chart instance. Arrow keys do not move a resize handle. |
| Agent usability | 7 | The README discovery path works. The installed agent essays still call an unexported function. |
| Agent effectiveness | 6 | Eight direct API tasks completed, including a bad column and a bad theme, then recovery. No model was run. Older three-task agent evidence is not a qualification of this commit. |
| Performance | 8 | Python: 20,000-point line in 0.18s, 6,400-cell heatmap in 0.18s, six-chart Display HTML shares one script bundle. R was not re-timed. |
| Reliability | 8 | 162 of 163 gallery pages reached a ready canvas with no console error. The iframe page is ready inside the frame. The test suites fail on stale cases. |
| Integration readiness | 8 | `to_html(host=True)`, iframe, `capture_size` / `CaptureSize`, `Update(view=...)`, and Save/Open are public. ReportIntelligence was not imported in this run. |
| Documentation | 8 | The generated README covers construction, themes, Displays, resize, and save. It is long and it is the current guide. Installed agent markdown contradicts it. |

Closure list: PE-END-01, PE-DATE-01, PE-CAL-01, PE-AGENT-01. Details in `REVIEW.md`.
