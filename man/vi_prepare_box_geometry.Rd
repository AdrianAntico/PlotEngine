\name{vi_prepare_box_geometry}
\alias{vi_prepare_box_geometry}
\title{Map supplied box summaries and outliers without statistical validation}
\usage{
vi_prepare_box_geometry(data, keys, lower = "lower_whisker", q1 = "q1",
  median = "median", q3 = "q3", upper = "upper_whisker", outliers = NULL,
  outlier_keys = keys, outlier_value = "value", metadata = list())
}
\arguments{
\item{data}{Raw data.frame or data.table containing supplied box coordinates. All columns are retained.}
\item{keys}{Column names forming a unique typed tuple per box, in supplied row order.}
\item{lower, q1, median, q3, upper}{Names of plain numeric coordinate columns in native boxplot order. Columns may be reused; no new values are calculated.}
\item{outliers}{Optional table of supplied points, retained in original order. The helper does not decide which observations are outliers.}
\item{outlier_keys}{Key columns in the points table, corresponding positionally to keys.}
\item{outlier_value}{Plain numeric point-coordinate column.}
\item{metadata}{Upstream metadata, including units, provenance and scientific claims, preserved as supplied. The geometry field is reserved.}
}
\description{Prepares an unambiguous mapping for native boxplot and scatter layers.
It does not compute quartiles, whiskers or outliers, check ordering/containment,
normalize values, or validate scientific claims. Only table, column, storage and
key-mapping requirements are checked.}
\details{Categories follow input row order; tuple keys are never concatenated.
Every supplied point must match one supplied box. Duplicate box keys, unmatched
points or incompatible join keys refuse rather than changing the mapping.
Repeated points and matching missing key tuples are retained. NA coordinates are
unchanged. No numeric-value scan is performed here; the renderer's representational
limits still apply at transmission. No statistical plausibility guarantee is made.

The metadata geometry record contains type = boxplot, table-qualified key
references, an ordered summary list (lower, q1, median, q3, upper), and optional
outlier key/value references with a zero-based category_index vector aligned to
the original outlier rows. These indexes identify box rows, not persistent entity
IDs across reordered inputs. The data and outliers table are independent copies.
Consumers should use this mapping directly, without invoking legacy scientific
shape validation. Chart construction and layer styling remain separate.}
\value{A vi_prepared_data envelope retaining original data, optional tables$outliers,
and metadata$geometry. It does not create a chart or ECharts option.}
\examples{
boxes <- data.frame(group = c("B", "A"),
  lower_whisker = c(1, 10), q1 = c(2, 11), median = c(3, 12),
  q3 = c(4, 13), upper_whisker = c(5, 14))
points <- data.frame(group = c("A", "B", "A"), value = c(20, -2, 21))
g <- vi_prepare_box_geometry(boxes, "group", outliers = points,
  metadata = list(source = list(id = "supplied-box-results")))
g$metadata$geometry$outliers$category_index # 1, 0, 1
g$tables$outliers$value                    # unchanged: 20, -2, 21
}
