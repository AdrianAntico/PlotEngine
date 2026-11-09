> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Live customization and identity-only links

Implementation: `a5a3048` (integrated main `e87531a611293b9e7ecd2550adcca5ed841add80`).

```r
shiny::runApp(system.file("examples/live-aesthetics-app.R", package="PlotEngine"))
source(system.file("examples/identity-only-links.R", package="PlotEngine"))
```

`vi_update(proxy, color_by="region", size_by="mass", label_by="id", size_range=c(10,36))`
uses the existing retained compiler, not a separate live configuration grammar. Explicit NULL removes mappings. `native=` retains full option/callback customization. Queued R changes require browser acknowledgement; changing an R object alone is not a live update.

Use `vi_controls(group="observations", connect=FALSE)` on identity-enabled charts to share supplied identities while keeping native positional tooltip/zoom actions local. This matters when peer tables have different row orders or coordinates. `connect=TRUE` retains native ECharts action linking for compatible positional displays. A board `link=` enables native linking; omit it for identity-only panels.

`vi_render()` now accepts retained charts by forwarding to the existing `vi_widget()` compiler. An extra payload refuses because the retained chart already owns its supplied data.

Installed adapter, live mapping, existing live-public and builder suites pass with zero failures/warnings/skips. Actual Chromium: six Shiny checks (named mappings, column transport, callback-compatible object rows, binary64/signed zero, physical callback, refusal recovery, explicit clearing) and five portable identity checks (paint, disconnected native groups, physical reordered-entity selection, local tooltip, same-instance update). JSON receipts and CLI scripts are alongside this overview. The camera reproduction confirms native GL retained supplied camera action state through one frame seek; this is not a comprehensive camera/projection audit.

Limitations: automatic callback compatibility intentionally uses object rows; explicit column transport remains available for native array callbacks. Native linked tooltips remain positional when connect=TRUE. Full keyboard, screen reader, GL tooltip and cross-browser accessibility qualification remains open.

Named composition increment: `a91941d12576f0650b05936436b7c6dd85bf19df`. Boards, tabs, sections and facets accept `link="observations", link_mode="selection"`. Default `link_mode="all"` preserves native positional action linking. The second browser receipt adds four physical tab/section checks, including hidden peer selection and collapse/reveal without remount. 21 new installed link-mode expectations plus existing composition/facet checks pass.

Keyboard tab increment `ae084d6`, integrated main `9cf0900a1df141574390a460b38be4c27d12d479`: named tablist label, paired ARIA tab/panel references, one roving tab stop, ArrowLeft/Right wrap, Home/End activation and Tab to the visible panel. Eight installed semantic expectations plus six actual keyboard browser checks pass. This closes scoped tab navigation, not general chart accessibility.

Accessible description increment `17eb4b4f5aadce5e8a0aee8c70630eca2cfeaf3c`: `vi_customize(chart,description="...")` and `vi_update(proxy,description="...")` expose native authored chart descriptions. Twelve installed expectations and three actual DOM/browser checks pass. Explicit NULL restores native automatic generation; caller native options keep precedence. Scientific values/metadata and chart identity stay unchanged. Automatic internal-key/NaN descriptions and broad accessibility remain open.
