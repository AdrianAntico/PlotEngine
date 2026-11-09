> Archived record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`.

# Analytical data parameter semantics 0.3.0

The data owner supplies vi_data_settings() and vi_prepare_plot_data(); these do not select the winning public chart API or implement presentation configuration merging. Existing 0.2.0 APIs remain supported. Prepared schema remains 0.1.0.

Retain is the default. It preserves every row, including duplicate x observations and missing y values, without sorting or aggregation. Shape-specific readiness remains the constructor's decision. Explicit aggregation controls conflict with retain. Existing prepared metadata and secondary tables remain intact; declared x/y/group roles must agree with explicit mappings and cannot be overwritten. Raw retain attaches missing mapping roles. Explicit category ordering changes factor levels only and records a transformation; it never reorders rows.

Aggregate requires raw inputs, exactly x plus explicit series keys, named statistics output specifications and a missing policy. y refers to ordered output names, not necessarily input columns. Existing vi_group_statistics performs the unweighted descriptive calculation. All-missing numerical outputs are NA; observed/missing counts are explicit and use count units. Only source and input-unit metadata are admitted; unknown analytical metadata, roles or uncertainty refuse rather than disappear. Prepared analytical envelopes cannot be reaggregated. No uncertainty or exposure is computed.

Reusable settings are copied and fully revalidated at consumption. Supplying settings with explicit policy arguments, even explicit NULL, refuses so the caller must resolve precedence deliberately. Unknown/missing settings fields and malformed nested statistics/categories refuse. metadata is always a uniquely named list; NULL is not a sentinel.

Calendar grouping remains explicit vi_calendar_groups with timestamp timezone. Shared-axis unit admission remains constructor-owned. Specialized graph/hierarchy tables use existing qualified preparation and family admission, not primary x/y coordinate mapping.

Maintained AutoPlots PreAgg comparison at fd94ec2: TRUE bypasses aggregation but sequence preparation sorts; FALSE aggregates with SummaryFunction, whose missingness is implicit. This adapter preserves that useful retain/aggregate choice while making keys, series identity, methods and missingness explicit. No full AutoPlots parity claim.

Owned implementation: R/data_parameters_030.R. Public examples: examples/data-semantics-0.3.0.R. No constructor, renderer, Workstation or estimator changes.
