\name{vi_data}
\alias{vi_ref}
\alias{vi_prepare_data}
\alias{vi_validate_data}
\alias{vi_data_payload}
\alias{vi_select_columns}
\alias{vi_order_rows}
\alias{vi_pivot_longer}
\alias{vi_pivot_wider}
\alias{vi_group_summary}
\alias{vi_prepare_distribution}
\alias{vi_prepare_network}
\alias{vi_prepare_hierarchy}
\alias{vi_prepare_pareto}
\title{Native table preparation and supplied scientific result admission}
\description{Copy-based data.table transformations and explicit semantic metadata. Scientific packages calculate results; these helpers prepare supplied results for visualization. No estimator, variance, density or fitted model is computed.}
\usage{
vi_ref(column, table = "data")
vi_prepare_data(data, metadata = list(), tables = NULL)
vi_validate_data(x)
vi_data_payload(x, id = NULL, table = "data", na = c("gap", "reject"))
vi_select_columns(x, columns)
vi_order_rows(x, columns, decreasing = FALSE, na.last = TRUE)
vi_pivot_longer(data, id, measure, names_to = "measure", values_to = "value", units = NULL)
vi_pivot_wider(data, id, names_from = "measure", values_from = "value")
vi_group_summary(data, by, measure = NULL, method, missing)
vi_prepare_distribution(data, kind, metadata = list(), tables = NULL)
vi_prepare_network(nodes, links, metadata = list())
vi_prepare_hierarchy(nodes, roots, additive, metadata = list())
vi_prepare_pareto(data, score, top_n, denominator, metadata = list())
}
\arguments{
\item{data,nodes,links}{A data.table or data.frame. Inputs are copied. Nodes use unique character id; links use source and target ids.}
\item{x}{A prepared envelope; select/order also accept raw tables.}
\item{column,columns,measure,by,score}{Explicit column names. Empty by means an ungrouped summary.}
\item{table}{Primary table name data or a named secondary table.}
\item{metadata}{Named list of table-qualified roles, units, uncertainty and opaque owner provenance. See installed DATA_CONTRACT.md for the exact records.}
\item{tables}{Optional named secondary tables; data is reserved.}
\item{id}{Payload dataset id, or identifier column names for reshaping.}
\item{na}{Renderer admission policy: explicit NA gaps or refusal. NaN/Inf and integer64 numeric transmission always refuse.}
\item{decreasing}{One logical sort direction or one per column.}
\item{na.last}{Place missing sort values last when TRUE.}
\item{names_to,values_to,names_from,values_from}{Reshape output/input column names.}
\item{units}{Optional named units for measure columns; incompatible units refuse.}
\item{method}{Explicit count, sum or mean. Count counts rows.}
\item{missing}{Explicit measure policy reject, propagate or omit. All-missing sum/mean remains NA even with omit. Missing group keys form groups.}
\item{kind}{Supplied histogram, density, qq, box, correlation or violin shape. No scientific calculations are performed.}
\item{roots}{Explicit character ids of parentless hierarchy nodes.}
\item{additive}{Explicit logical declaration of hierarchy value semantics. All parent values must be supplied.}
\item{top_n}{Positive integer number of Pareto rows retained after stable absolute-score ordering.}
\item{denominator}{Must explicitly be absolute. Full absolute-score mass is computed before TopN; signed scores remain unchanged.}
}
\details{Prepared objects contain schema_version, data, metadata and optional tables. All references use vi_ref(column, table). Uncertainty target and endpoints must have compatible declared units and meanings. Unknown metadata is not scientific qualification. Returned data.tables are mutable; vi_validate_data rechecks references and supplied shape invariants before consumption. Raw reshaping and summaries refuse prepared envelopes rather than silently stripping scientific metadata. Select/order preserve and revalidate metadata. Numeric sums use R double arithmetic; no correctly-rounded cancellation guarantee is made.

The renderer receives only an admitted table plus opaque roles. Its widget does not retain the full scientific envelope. Keep the prepared object alongside the widget; HTML alone is not the scientific result. The normative preparation contract is available with system.file("DATA_CONTRACT.md", package="VisualizationIntelligence").}
\value{vi_ref returns a table-qualified reference. Preparation returns a vi_prepared_data envelope; validation returns it invisibly or raises a vi_data_error with code, field and reason. vi_data_payload returns the existing renderer vi_payload. Raw transformations return data.table; select/order preserve envelope form when given an envelope.}
\examples{
library(data.table)
d <- data.table(category = c("A", "B"), value = c(2, 4))
p <- vi_prepare_data(d, metadata = list(
  roles = list(x = vi_ref("category"), y = vi_ref("value")),
  units = list(list(ref = vi_ref("value"), unit = "USD")),
  source = list(id = "supplied-example")))
vi_validate_data(p)
vi_data_payload(p, id = "example")
vi_group_summary(data.table(g = c("a", "a", "b"), v = c(1, 3, 2)),
                 by = "g", measure = "v", method = "sum", missing = "reject")
long <- vi_pivot_longer(data.table(id=1:2, A=c(1,2), B=c(3,4)), "id", c("A","B"))
vi_pivot_wider(long, "id")
vi_prepare_pareto(data.table(label=c("A","B","C"), score=c(6,-3,1)),
                  score="score", top_n=2, denominator="absolute")
}
