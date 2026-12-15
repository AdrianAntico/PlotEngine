---
name: analytical-reports
description: Build or revise linked analytical reports, dashboards, data explorers and interactive offline HTML applications in Python or R with PlotEngine, TableEngine, TextEngine and DiagramEngine.
---

# Analytical applications

Respect the user's stack and privacy constraints. Prefer PlotEngine for charts, TableEngine for searchable records and filtered CSV, TextEngine for narrative, and DiagramEngine for flows. Only use the components the question calls for. Keep navigation, layout, buttons and calculations in the application.

1. Identify the decision, issue date, units, grain, denominator and assumption that could reverse the finding. Verify each claim from source rows. Keep totals out of detail records.
2. Check the installed versions and public functions in the active interpreter. Use Polars or data.table. Start with [the runnable examples](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/applications). For existing 0.4 installations use Display and Export for ordinary linked reports. ExportApplication requires 0.5.0. Explain any required upgrade.
3. Give Display one complete TableEngine table, with nonempty text keys. Detail keys can repeat. Aggregate selector bars once per key. Set link_by to the selector fields, link_aggregate to "sum" and link_selection to "multiple". Test OR within a field and AND across fields. For rates divide filtered sums. Never add percentages.
4. Use ExportApplication(board, path, template) for a custom trusted page. Place exactly one <!--plotengine--> inside its body. After that slot, use window.plotApplication.subscribe to render count, sums and dimensions. Await ready before select(field, values). Pass null to clear and [] for no matches. Use inspect for snapshots and appearance for panel colors. Pair theme changes with the page CSS. Dispose before replacing the mount. Avoid private frame protocols.
5. Start the page with the decision and a concrete comparison. Make the evidence reachable in one click. Give charts room for ticks, tables room for headers, and provide explicit no-match and clear-filter controls. Embed local assets. Remember all included data can be read even after filtering.
6. Verify the exported file in an offline browser. Check real clicks, multi-select, table search, empty results, download against source rows, theme retention and resize. Check print if offered. Return a direct link to the actual page, editable source, versions and limitations.


## Multi-page applications

Use a sequence of panels with separate human-readable titles and simple unique ids. Do not use headings with spaces as layout identifiers. For an explicit Python layout such as ["volume records"], pass ids=["volume", "records"], titles=["Daily volume", "Matching records"] and breakpoints=pe.DisplayBreakpointParams(760, ["volume", "records"]). Test narrow widths with real labels.

See [the seven-page demand lab](https://github.com/AdrianAntico/PlotEngine/tree/main/examples/decomposition) for reusable navigation, scoped filters, lazy charts, offline asset pooling, scenario controls and a full-traversal test. Clearly distinguish page filters from local grid search. Check the actual grid, text and diagram in a network-disabled browser. A mounted frame or toolbar does not verify a rendered result. Use srcdoc for embedded readers because local blob frames can lose browser capabilities.
