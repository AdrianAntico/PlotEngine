# Milestone 3 — composition without ceremony

Historical candidate note. Not current product guidance. The public `Facet` call described later in this file was removed. Current composition is `group` and `display` on a constructor, and `Display`, tabs, and sections for charts you already built. See the README.

Candidate branch: codex/vi-milestone-3, based on architecture checkpoint c9e6ca3fe34945311722aaa6177e1460753f0789. Not merged into main. Grok owns chart families/Evolution; Dots owns themes/tokens. This milestone consumes both public interfaces.

## Start small

Python and R: Display(a, b, c, d, columns=2).

Omit columns (Python use columns=None) for minimum-width automatic tracks. Each chart keeps its native options, legend, controls and axes. Share presentation with board.customize(theme="nocturne") / vi_customize(board, theme="nocturne"), or edit a named child. No observations are transformed.

## Named diagrams, spans and bento layouts

Repeated names form rectangular row/column spans. A dot is an empty cell. Every child must occur in each supplied diagram. Unknown/missing names, nonrectangular areas and malformed sizing refuse VI_LAYOUT.

~~~python
board = vi.Display(
    main=trend,
    support=vi.Display(
        relationship=relationship,
        categories=categories,
        columns=1,
    ),
    cells=intensity,
    layout=[
        "main main support",
        "cells cells support",
    ],
    widths=[1, 1, 1],
    breakpoints={
        1000: [
            "main main",
            "cells support",
        ],
    },
    row_height=220,
)
~~~

~~~r
board <- Display(
  main=trend,
  support=Display(
    relationship=relationship,
    categories=categories,
    columns=1
  ),
  cells=intensity,
  layout=c(
    "main main support",
    "cells cells support"
  ),
  widths=c(1, 1, 1),
  breakpoints=list(
    "1000"=c(
      "main main",
      "cells support"
    )
  ),
  row_height=220
)
~~~

Widths are relative track weights, not percentages. Breakpoints use container pixels, including nested containers. Smaller maximum-width rules override larger ones. At560 container pixels or below, panels stack in supplied order and clear spans. Every chart remains mounted; existing VI ResizeObserver/native rendering owns resize.

Ordinary height="auto" respects declared child heights; layout can also use already-compiled native categorical cardinality / 3D envelope structure for space, without scanning observations. Explicit common height supplies fixed panel space. row_height is a minimum track height, not an instruction to stretch scientific axes. Existing chart-owned geometric proportions and navigation remain authoritative. Layout does not implement ternary projection, equal-axis mathematics or camera handling.

## Edit, inspect, retain

~~~python
edited = board.edit_view(
    ("support", "relationship"),
    title="Unit relationship — reviewed",
)
reflow = edited.relayout(
    layout=["main main cells", "support support support"],
    widths=None,
)
print(reflow.inspect()["layout"])
reflow.save("experience.vi")
reopened = vi.open_chart("experience.vi")
~~~

~~~r
edited <- vi_edit_view(
  board,
  list("support", "relationship"),
  title="Unit relationship — reviewed"
)
reflow <- vi_relayout(
  edited,
  layout=c("main main cells", "support support support"),
  widths=NULL
)
vi_layout_inspect(reflow)
vi_save(reflow, "experience.rds")
reopened <- vi_open("experience.rds")
~~~

Panel IDs are distinct from editable titles. Positional IDs default to view_1, view_2, etc. Named selectors take priority; existing title/numeric APIs remain. Python indices are zero-based; R legacy numeric indices traverse leaves one-based. Explicit nested paths select immediate children.

Relayout copies placement/recipe structures and retains scientific child/table objects. Targeted edits retain unaffected children. These are retained operations: no browser application is implied. Existing Python LiveSession.customize(view=(...)) and R vi_update on mounted child proxies apply chart changes with expected-context/ACK/native-paint semantics.

**Live DOM relayout/reordering is not implemented.** Export or mount the new retained layout. A coordinated structural transport interface is needed before in-place reordering can be added safely. No silent chart reconstruction/data resend substitutes for placement.

Nested Display, Tabs and Sections reuse existing compositions. R boards now retain the original chart alongside the derived widget for continued named editing. Saved state remains the existing archive authority, not a new sidecar.

## Facets and identities

Python Facet(chart, by="cohort", columns=2) and R Facet(chart, by="cohort", columns=2) form observed partitions and independent display scales. They reuse native table partitioning and existing chart compilation, without aggregation/estimation/smoothing. Empty input refuses. Existing R vi_facet retains fixed/free_x/free_y contracts; this candidate does not duplicate its analytical range logic in Python. Shared scales beyond explicit native bounds are not a new parity claim.

Facet panels save facet_1... IDs in observed group order; separately rebuilding from changed group order may change those ordinals. Scientific row identities/selection keys remain distinct.

Link supplied entities through existing chart selection/group APIs. R Display(link=...,link_mode="selection") forwards existing identity coordination. Python consumes existing shared-spec interactions/group declarations; examples use that route. Do not link native positional actions across differently coordinated tables as though they were entity identity. Legends/controls remain chart-owned; no merged legend/master playback controller is introduced.

## Installed examples and evidence

Run inst/examples/milestone-3/layouts.py or layouts.R with installed public packages and a new external output directory. They create automatic grids, mixed-family dominant-view bento, nested relationships/categories, tabs, observed facets, retained edits/reflow and all six existing themes.

The fixtures are explicit illustrative rows: missing values, signed zero and a one-ULP value remain supplied. No scientific estimates, forecasts, uncertainty or score are invented. Actual native-browser screenshots accompany the handoff; no handcrafted demonstration HTML is used. Timing samples measure construction and retained relayout, not broad renderer throughput, resource qualification or causal superiority.

## Implementation / coordinated integration

Python: experience.py extends Composition/Display recipe args; _layout.py validates placement and emits scoped CSS; display.py uses the existing DOM/mount lifecycle; live.py retains placement in signatures/snapshots. R: board.R stores placement and retained chart fields; composition_layout.R emits placement CSS; composition.R recurses existing containers; public_families.R forwards Display settings. Existing vi_edit_view in world.R has a narrow layout-board dispatch only; no Evolution calculations change. highlevel_customize.R forwards board settings through existing child customization. Theme resolution remains Dots-owned.

No native engine/player/selection JS, analytical mathematics or theme registry/token changes. Discovery adds guidance to existing public cards; no competing catalog. Integrate only after coordinated authorization. Review small shared-file seams against later Grok/Dots commits; never replace their files wholesale.

Remaining limits include live DOM relayout, merged legends/controllers, fixed-scale Python facet parity, arbitrary extreme/dense layout optimization and universal aspect/collision/accessibility qualification. Existing native header, tooltip, GL export and other source-specific limits remain separate; this milestone does not claim to repair them.

## Scientific viewport proportions

Use aspects=DisplayAspectParams(id="triangle", ratio=1) in both languages to keep a leaf viewport square. The value is width/height, not a scientific scale. It adds a CSS viewport around the existing chart, preserving native axes, coordinates and renderer lifecycle; it does not infer geometric projection. Nested compositions refuse aspect assignment: apply it to the intended leaf. Existing child heights remain minimum spatial requirements. An aspect-constrained viewport may leave quiet unused card space instead of stretching the scientific geometry.

The scientific-layout examples consume explicitly labeled fixture coordinates and supplied interval endpoints through existing Surface3D, Forest and R Ternary constructors. Python Ternary is unavailable at the accepted checkpoint; no Milestone2 family is invented here.

## Actual installed layouts

![Six existing themes in the same composition](../../../man/figures/milestone-3/six-themes.jpg)

![Installed desktop bento](../../../man/figures/milestone-3/desktop.png)

| Phone reflow | Installed R tablet |
|---|---|
| ![Phone](../../../man/figures/milestone-3/phone.png) | ![R tablet](../../../man/figures/milestone-3/r-tablet.png) |

![Existing scientific families in an asymmetric layout](../../../man/figures/milestone-3/scientific.png)

All marks are actual installed native output. The contact sheet only labels/scales those screenshots. Fixtures are explicitly illustrative, not estimated optimization or uncertainty results. The square viewport preserves its authored CSS proportion; chart-owner native axis geometry remains separate.
