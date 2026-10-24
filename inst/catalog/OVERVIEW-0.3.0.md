# VisualizationIntelligence parameter management 0.3.0

Development status: typed user settings and the owner-backed data-to-chart core are implemented; final presentation integration and release qualification remain pending. The catalog retains all 146 capability records from 0.2.0. Parameter management is one shared system, not new chart-family counts. Historical catalogs are unchanged.

The provisional choice is a small hybrid interface backed by reusable typed settings. All three working designs support the same eight tasks, with 24 successful recipes, 67 R oracles and 27 saved/readback browser charts. See `inst/api-design-0.3.0/COMPARISON_RESULTS.md` for tradeoffs, measured burden, independent review and limitations. No human preference or usability superiority is established.

`vi_config()` and its axis, legend, tooltip, label and named series-style components have discoverable named arguments and installed help. `vi_config_update()` derives validated replacements without modifying earlier configurations. Nested saved fields are reconstructed, malformed display containers refuse, and unknown rendered series-style targets have a useful error boundary. These checks do not by themselves establish rendered application.

Dots' qualified `vi_data_settings()` and `vi_prepare_plot_data()` control explicit retain/aggregate behavior, keys, statistics, missingness, roles and category levels. The internal chart core delegates grouping/composition to existing constructors. Scientific preparation and rendering remain owned by Dots and Grok. Prepared specialized families continue their existing admission; links-table weights are not relabeled as primary-table y coordinates.

Existing 0.2 chart constructors, themes, layouts, interactions, analytical metadata and raw native access remain available. Configuration applicability and remaining integration work are machine-readable in the catalog's `parameter_management` object. Final source receipts, independent combined review, browser qualification and canonical publication remain separate requirements.
