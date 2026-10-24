\name{vi_data_settings}
\alias{vi_data_settings}
\alias{vi_prepare_plot_data}
\title{Explicit Analytical Data Preparation Settings}
\usage{
vi_data_settings(mode = "retain", by = NULL, statistics = NULL,
  missing = NULL, category_order = NULL)
vi_prepare_plot_data(data, x, y, series = NULL, mode = "retain",
  by = NULL, statistics = NULL, missing = NULL, category_order = NULL,
  metadata = list(), settings = NULL)
}
\arguments{
\item{data}{A raw data.frame/data.table or retained vi_prepared_data.}
\item{x, y, series}{Distinct primary-table mappings. y names aggregate outputs when aggregating. series is a single explicit plotted-series column.}
\item{mode}{retain preserves observations; aggregate requires explicit controls.}
\item{by}{Exactly x plus series when aggregating. No hidden grouping keys.}
\item{statistics}{Named column/method output specifications accepted by vi_group_statistics.}
\item{missing}{Explicit reject, omit or propagate for aggregation. Retain preserves missing values.}
\item{category_order}{Named lists of ordered levels for x or series, without row sorting.}
\item{metadata}{Raw-input metadata. Aggregation admits only source and input units. Prepared metadata cannot be replaced.}
\item{settings}{Reusable vi_data_settings. Do not combine with explicit policy arguments; resolve overrides before preparation.}
}
\value{vi_data_settings returns copied, validated settings. vi_prepare_plot_data returns a copied prepared envelope.}
\description{Composes existing native data.table helpers with explicit aggregation, missingness and series semantics. All nested settings are revalidated at consumption. No estimators, intervals, implicit sorting or time buckets are invented.}
\details{Prepared envelopes cannot be aggregated. Retain preserves metadata and secondary tables; mapped analytical roles cannot be overwritten. Duplicate coordinates are retained, with representation-specific admission left to chart constructors. Specialized graph/hierarchy secondary-table mappings use their existing preparation APIs. Source identities are retained claims, not authenticated scientific authority. See vi_calendar_groups for explicit timezone-aware calendar labels.}
\examples{
d <- data.frame(x = c(1, 1, 2), value = c(2, 4, 8))
s <- vi_data_settings("aggregate", by = "x",
  statistics = list(total = list(column = "value", method = "sum")),
  missing = "reject")
p <- vi_prepare_plot_data(d, "x", "total", settings = s)
stopifnot(identical(p$data$total, c(6, 8)))
}
