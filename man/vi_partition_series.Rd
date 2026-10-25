\name{vi_partition_series}
\alias{vi_partition_series}
\title{Partition prepared supplied results into independent series}
\usage{vi_partition_series(data, by, retain_groups = FALSE)}
\arguments{
\item{data}{Prepared vi_prepared_data envelope. Secondary tables are supported for supplied box geometry with indexed outliers.}
\item{by}{Nonempty distinct primary-table key columns including every declared group role unless retain_groups is TRUE.}
\item{retain_groups}{For ordinary chart faceting, preserve supplied plotted-series roles independently of panel keys and use structural trust checks only. Default FALSE retains the existing explicit single-series preparation behavior.}
}
\description{Partitions by typed tuples without concatenating labels, aggregating,
sorting, interpolating, or dropping observations. Group order is first occurrence;
row order within each group is unchanged. Each child retains source, units,
uncertainty, types and metadata, with table-qualified group roles and partition
provenance (typed key values and original row indexes). Input and returned children
are independently mutable. No chart or layout is created.}
\details{Missing or nonfinite keys refuse rather than being omitted or relabelled.
Empty data returns an empty named list. The default explicit preparation path validates supplied distribution shapes again after partitioning. The retain_groups=TRUE chart path trusts upstream analytical validity, keeps existing group roles and uncertainty references, and performs no scientific revalidation. Known supplied-frame entity indexes and original input-row references are subset alongside the rows; the frame key remains unchanged. Supplied box geometry uses structural checks only: outliers are selected in their original order and category indexes remapped to local box rows. Supplied summaries and point values are never recomputed. Original point rows are retained in metadata$partition$outlier_input_rows. Other secondary tables, network, hierarchy and Pareto shapes,
opaque groups metadata, or an existing partition record refuse because their
relationships cannot safely be partitioned without additional semantics.
Numeric or temporal x ordering required by an eventual constructor is not repaired.
Use the returned objects with existing constructors and explicit panel composition.}
\value{A list named series_1, series_2, and so on. Names are deterministic for the
same input order, not persistent IDs across reordered inputs or concatenated
display labels; metadata$partition$key retains the actual tuple.}
\examples{
d <- data.frame(group = c("A", "B", "A", "B"), x = c(1, 1, 2, 2),
  estimate = c(10, 20, 11, 21), lo = c(1, 4, 2, NA), hi = c(3, 8, 4, NA))
p <- vi_prepare_interval(d, "estimate", "lo", "hi", "prediction",
  level = .8, by = "group", source = list(id = "supplied-results"))
parts <- vi_partition_series(p, "group")
plots <- lapply(parts, function(z) vi_uncertainty(z, "x", "estimate", "interval"))
panels <- vi_layout(plots)
}
