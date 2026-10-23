\name{vi_data_helpers}
\alias{vi_group_statistics}
\alias{vi_order_categories}
\alias{vi_calendar_groups}
\alias{vi_missing_indicators}
\alias{vi_column_info}
\alias{vi_prepare_series}
\title{Explicit visualization data preparation}
\description{Native data.table helpers for descriptive summaries, category order, calendar labels, missingness, schema inspection and long series. No inferential estimation or implicit imputation.}
\usage{
vi_group_statistics(data, by, statistics, missing, units = NULL, source = NULL)
vi_order_categories(x, column, levels = NULL, unknown = "reject")
vi_calendar_groups(x, column, unit, name, tz = NULL, week_start = 1L)
vi_missing_indicators(x, columns, suffix = "_missing")
vi_column_info(data)
vi_prepare_series(data, id, measure, names_to = "series", values_to = "value",
                  units = NULL, metadata = list())
}
\arguments{
\item{data}{A raw data.frame or data.table. Column inspection also accepts a prepared envelope.}
\item{x}{A raw table or prepared envelope. Inputs are not mutated.}
\item{by}{Grouping column names; character() denotes one overall group. NA keys form distinct groups.}
\item{statistics}{Named output specifications, each a list(column=..., method=...). Methods: sum, mean, min, max, n_observed, n_missing.}
\item{missing}{Explicit reject, propagate or omit policy. Counts always describe observed/missing rows after admission; all-missing numeric summaries are NA, not zero.}
\item{units}{Named character units for every source measure, or NULL. Long series require identical units.}
\item{source}{Optional supplied provenance retained without upgrading authority.}
\item{column, columns}{Selected column name(s).}
\item{levels}{Explicit distinct category labels; NULL uses first observed nonmissing order. Unused explicit levels are retained.}
\item{unknown}{Reject observed labels outside levels, or append them in first appearance order.}
\item{unit}{Calendar day, week, month, quarter or year.}
\item{name}{New Date bucket column.}
\item{tz}{Explicit Olson timezone required for POSIXct; NULL for Date.}
\item{week_start}{ISO weekday 1 (Monday) through 7 (Sunday).}
\item{suffix}{Nonempty suffix for new logical missingness columns.}
\item{id}{Columns uniquely identifying each wide row.}
\item{measure}{Columns to reshape, with identical types and attributes.}
\item{names_to, values_to}{New long-series column names.}
\item{metadata}{Metadata referencing the output long schema; series grouping is explicit.}
}
\value{Group statistics and series preparation return vi_prepared_data with a data.table and operation metadata. Category/calendar/missingness helpers return the same raw-versus-prepared form as input. Column inspection returns a data.table with class/level list columns.}
\details{Group summaries are unweighted descriptive operations on raw data only. No SD, confidence interval, fit or owner-result aggregation is performed. Nonfinite measures/results refuse. No correctly rounded cancellation guarantee is made. All rows and NA observations are retained by ordering and reshape; duplicate series keys refuse. Calendar labels retain original instants and add Date labels, not durations or exposure. No automatic timezone, parsing, interpolation or zero filling is performed. Prepared metadata and secondary tables are retained and revalidated. Errors use vi_data_error. See installed DATA_HELPERS_0_2_0.md for scope and maintained AutoPlots dispositions.}
\examples{
d <- data.table::data.table(group=c("B","A","B"), value=c(2,NA,4))
p <- vi_group_statistics(d, "group",
  list(total=list(column="value", method="sum")), "omit")
p$data
vi_missing_indicators(d, "value")
}
