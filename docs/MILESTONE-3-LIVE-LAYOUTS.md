> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Milestone 3 integration completion

Built on Grok's combined M2/M3/M5 commit `3a67f1ba0965f2b9ee44159eef57c25d706f77c2`. Grok owns main integration. This branch adds layout-only transport, not chart-family, theme, scientific, or renderer changes.

## Public calls

Python:
```python
board = vi.Display(
    main=vi.Lines(data=data, x="x", y=["y", "context"]),
    support=vi.Display(
        points=vi.Points(data=data, x="x", y="y"),
        bars=vi.Bars(data=data, x="id", y="y"),
        columns=2,
    ),
    columns=2,
)
live = board.serve()
# Open live.url, then:
receipt = live.relayout(
    layout=["main main support"],
)
nested_receipt = live.relayout(
    view="support",
    columns=1,
)
live.customize(
    view=("support", "points"),
    title="Revised explanation",
)
live.snapshot().save("composition.vi")
```

R:
```r
board <- Display(
  main = Lines(data = data, x = "x", y = c("y", "context")),
  support = Display(
    points = Points(data = data, x = "x", y = "y"),
    bars = Bars(data = data, x = "id", y = "y"),
    columns = 2
  ),
  columns = 2
)
# In an existing Shiny server, after mounting vi_board_html(board):
board <- vi_relayout(
  display = board,
  layout = "main main support",
  session = session
)
board <- vi_relayout(
  display = board,
  view = "support",
  columns = 1,
  session = session
)
vi_layout_inspect(board, session = session)
vi_save(board, "composition.rds")
```

Ordinary retained `board.relayout(...)` / `vi_relayout(board,...)` still return new placement recipes without browser I/O. Static charts, grouped charts, observed free facets, automatic grids, bento and nested boards consume the existing simplified constructors directly. R specialized constructors retain their existing `design=` option where `theme=` is not a documented argument.

## Completion and preservation contract

The small shared `vi-layout.js` adapter replaces only scoped placement CSS. It never replaces chart DOM, resends data/options, calls setOption/init/dispose, modifies native chart revisions, or manufactures native completion. It calls the EXISTING `PlotEngine.instance(el).resize()` host interface, which retains renderer-owned header/camera sizing. A visible changed chart must emit its actual native `finished` event at its current host dimensions. The timeout only refuses completion. Receipts distinguish `native-finished`, `not-required` for unchanged geometry, and `deferred-hidden`; hidden charts are not claimed painted.

Python uses its existing HTTP queue/admission/ACK lifecycle and retains successful placement even for late acknowledgments. Failed verification refuses a subsequent snapshot until a verified retry. R uses the existing Shiny custom-message/input mechanism; `vi_layout_inspect(board, session)` reads the asynchronous layout receipt. The returned R board is authored placement, not proof of browser success: check the receipt before treating a live change as verified. Chart proxy revisions/selection remain owned by the existing VI bridge.

## Boundaries

- Same composition topology and panel identities only. Replacing children, moving charts between parents, or adding/removing aspect wrappers requires an explicit remount. Breakpoints, asymmetric spans, column counts, weights and gaps are updated in place.
- Existing identity groups and native controls continue to own interaction. No merged legend, master playback controller, implicit links, or second interaction authority is added.
- Python optional `snapshot(capture_position=True)` remains the existing sequential observed-state capture. R static save persists authored layout/charts; it does not capture later browser selection/camera changes. Existing player snapshot contracts are unchanged.
- Fixed caller-owned aspect viewports are preserved; no new scientific equal-axis policy or inferred mathematical relationships.
- No cross-platform, general performance, accessibility, production or readiness claim.

## Integration seams

Layout-only files: R/board.R, R/composition_layout.R, Python display.py/live.py and the NEW bilingual vi-layout.js. The only existing JavaScript bridge edit is Python `python-mount.js`: dispatch the layout operation and await its result. No canonical native renderer/player/selection code changes. Copy the new adapter through the existing Python package asset mechanism and retain its entry in shared-assets.json. Merge these small changes rather than replacing Grok/Dots files wholesale.
