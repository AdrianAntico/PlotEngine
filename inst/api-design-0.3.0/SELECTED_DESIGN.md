# Selected API design: C with B's typed configuration core

All three disposable candidates executed the same eight tasks against the same
backend/data/theme fixtures;27 saved charts/readbacks painted without browser
errors. None was rejected for inability to create these charts. This is an
engineering comparison, not measured human task time or a preference study.

A makes common settings visible directly, but33 formals and parallel per-series
vectors expand the vocabulary and require target alignment. Reusable named-list
arguments work; A is not falsely marked incapable of reuse. Asymmetric axis
control and structured multi-series settings are less convenient.

B's8-formal prototype has a small entry point and typed nested controls; it also
creates a three-argument chart. It exposes asymmetric axes and named styles
coherently. Ordinary local title/theme changes require creating/updating the
configuration object. Its preserved mutable trial-data bypass is a prototype
validation defect, not an inherent disadvantage of structured syntax. The final
production data helper rejects that mutation.

C's17-formal prototype uses the same structured settings for advanced controls
and exposes common title/theme/palette/label changes directly. All specialized
native tasks remain available. This adds two presentation input routes, so the
production adapter makes argument presence authoritative (including NULL),
revalidates nested components, distinguishes profile replacement from update,
and refuses conflicting data-policy routes. Those costs are explicit and tested.

The selected implementation refines C around B's reusable typed core rather than
expanding A's argument list or maintaining duplicate independent configurations.
It has no piping grammar and no alternate renderer merger or data transformer.
Ordinary Cartesian creation uses vi_create(); existing specialized constructors
are adopted with vi_configure(). Unknown series names refuse with available
names; native future fields are retained/reported, not assumed supported.

Comparison by requested criterion:

| Criterion | Observed result and selection implication |
| --- | --- |
| Task success | All3 complete8 tasks; success alone does not select a winner. |
| Burden | A direct calls help simple settings; B/C avoid parallel vectors for richer styles; C eases repeated common local changes. No human timing claim. |
| Discovery | A exposes more constructor arguments; B/C typed helpers expose semantic controls. Installed public help/formals verified. |
| Consistency | B/C share typed components; C needs explicit presence/NULL precedence, now tested. |
| Completeness | All same backend tasks; B/C asymmetric axis/reuse controls avoid duplicating many scalar arguments. Native route shared. |
| Error recovery | Preserved prototype failures motivate production nested validation and target-name refusals. No syntax wins from incidental bugs. |
| Extensibility | B/C reusable components/native options add controls without enlarging constructor for each leaf. |
| Complexity | C costs argument-presence and legacy-profile adaptation; single owner resolution prevents competing merge semantics. B remains the simpler credible alternative. |

Evidence: historical COMPARISON_RESULTS.json/md, TASK_CONTRACTS.json and working
candidate/task scripts remain unchanged. New real public API implementation and
its source-bound evidence are preserved under integration-candidate/. It remains
pending qualified Grok integration; selecting an API does not qualify a release.
Maintained AutoPlots comparisons exclude legacy PlotFunctions.R. Median
aggregation convenience remains a VI gap. The AP light.js asset failure leaves
theme superiority inconclusive. No general superiority over all packages is
inferred from these tasks.
