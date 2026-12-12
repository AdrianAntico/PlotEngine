> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Portable displays for application consumers

`vi_export(chart_or_display, path, title=...)` writes a new portable directory containing index.html, local assets, retained notices and manifest.json with SHA-256 file hashes. It accepts an ordinary named-constructor chart, native chart, htmlwidget, board, tabs or sections. The existing widget renderer, callbacks, supplied metadata and frame lifecycle are preserved. No SaaS service, live server, CDN or browser reinitialization mechanism is introduced.

```
chart <- vi_scatter(data, "capacity", "loss", label_by="scenario")
vi_export(chart, "new-client-display", title="Supplied scenarios")
```

Serve the directory on an access-controlled static origin or open the local index for an offline review. Embed the same file with the consumer's ordinary iframe: `<iframe src="new-client-display/index.html" title="Supplied scenarios" width="100%" height="640"></iframe>`. Static export runs independently of R after creation. Shiny live proxies still require a Shiny session; exporting does not create one. Authored playback can run locally from supplied preloaded states.

The commercial evaluation example accepts three actual public-demo evaluation receipts and builds a synchronized process/outcome display. It does not read tasks, inputs or answer keys, and rejects private-evaluation receipts. Run `examples/commercial-evaluation-demo.R` with those paths and a new export directory. The three implementations are synthetic controls, not named model/vendor results. Human-required outcomes do not become objective passes.

Exports embed the data and JavaScript the caller supplied. Only export content the recipient may receive; HTML is not data encryption or access control. Source/RDS and later live browser state are not captured. Existing files refuse, and failed writes remain outside the requested final path. Hashes detect byte changes but are not an authenticity signature. Installed package version and asset hashes identify bytes; an exact source/installation qualification receipt remains separate.

Original package and dependency licenses remain applicable. This function grants no new commercial rights and does not alter Apache-2.0 or Apache terms. The optional digest package is used only for export integrity receipts. Comprehensive CSP deployment, hostile callback isolation, access controls and production-browser qualification belong to the integrating deployment; arbitrary JavaScript remains explicitly supported.
