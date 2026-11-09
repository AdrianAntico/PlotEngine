> Historical record. Not current instructions. Current calls are `Discover()`, the exported constructors, typed `*Params`, `Update()`, `Display()`, `World()`, `Save()`, `Open()`, and `Export()`. This file is not an active example.

# Data and analytical helpers 0.2.0

Six additive helpers consume native data.table/data.frame and preserve the prepared schema0.1.0. They do not change rendering or analytical ownership. Installed examples: examples/data-helpers-0.2.0.R. Package use is library(PlotEngine), never sourcing implementation files.

- vi_group_statistics computes explicitly named unweighted descriptive outputs in one grouped traversal. Sum/mean/min/max and observed/missing counts have explicit policies and per-output units. First-seen groups, including NA, remain distinct. All-missing numerical summaries are NA. Empty input yields zero rows. Counts denote source observations, never precision or exposure. Prepared analytical envelopes refuse aggregation.
- vi_order_categories assigns an ordered factor without reordering rows or losing labels. Explicit unused levels remain. Unknown values refuse or append explicitly. NULL levels means observed first-seen labels, not preservation of unused input levels.
- vi_calendar_groups adds Date calendar labels while retaining original typed Date/POSIXct values. Explicit timestamp timezone; Monday/Sunday etc configurable weeks; month/quarter/year boundaries. Calendar labels are not elapsed intervals, exposure or timezone conversion of retained evidence.
- vi_missing_indicators adds logical NA masks, retaining values. NaN/Inf refuse rather than becoming ordinary gaps. No imputation.
- vi_column_info returns named storage/class/ordered-level and missing/nonfinite counts without coercion. n_missing includes NaN as R is.na does; n_nan distinguishes it. Inspection does not confer renderer admission.
- vi_prepare_series uses the existing strict pivot, returns an envelope with output-schema metadata and explicit series group role. Duplicate id/series keys, unlike types/units and conflicting group mappings refuse. Retained wide inputs and vi_pivot_wider allow roundtrip without automatic aggregation or fill.

Category/calendar/indicator operations copy the table once through the existing transformation boundary and retain/revalidate scientific metadata and secondary tables. Summaries copy raw input once and use one grouped traversal. Series preparation reuses the existing pivot and envelope admission, with their defensive ownership copies; no claim of zero-copy performance.

## Maintained AutoPlots comparison and dispositions

Reference fd94ec27898eaadb01b1351044cb1fab1591bae3, AccessoryFunctions.R and modern PlotFunctions_NEW.R; legacy PlotFunctions.R excluded. Existing source inventory is reused, not relabeled full parity.

SummaryFunction uses implicit na.rm=TRUE and combines statistics with log/absolute transforms. This lane preserves the useful descriptive sum/mean/count use case and adds named multi-method outputs, per-output units, explicit missing policy and all-missing truthfulness. Median/SD/skewness/kurtosis/CV and log/absolute transformed summaries are deferred to analytical/general transformation owners; their absence is explicit, not silent replacement.

ColTypes and Numeric/Character/Factor/Logical/DateColNames return differing vector/list shapes; ColNameFilter overwrites prior type selections. vi_column_info supplies a stable named profile preserving full classes/levels and distinguishing NA/NaN/Inf. It is not an automatic coercion selector.

Modern constructors repeatedly setorderv and sometimes as.Date their inputs. Existing vi_order_rows and new category/calendar helpers make ordering and calendar grouping explicit without changing original timestamp evidence. Existing strict long/wide pivots remain the transformation implementation; new series preparation adds unit/key/group metadata admission. CharNull/NumNull/CEP-style string/code coercion and fake-data/scientific generators are not ported: no hidden missing-value dropping or code-generation grammar.

Supplied intervals, group statistics, model diagnostics and distribution coordinates use existing owner-supplied data contracts and public constructors. This lane never invents fits, uncertainty, inference, exposure or authority. Constructor support for grouped long outputs remains an explicit consumer decision.

No blanket claim of superiority, full AutoPlots parity, extreme-axis arithmetic or performance advantage is made. Focused examples demonstrate explicit missingness, typed refusal and metadata advantages for the selected tasks.
