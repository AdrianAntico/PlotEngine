\name{vi_prepare_interval}
\alias{vi_prepare_interval}
\title{Prepare supplied interval values without estimating uncertainty}
\usage{
vi_prepare_interval(data, target, lower, upper, kind, level = NULL,
  id = "interval", unit = NULL, source = NULL, by = character())
}
\arguments{
\item{data}{Raw data.frame or data.table. All columns are retained in an independent copy.}
\item{target, lower, upper}{Distinct names of plain numeric estimate and endpoint columns.}
\item{kind}{Explicit confidence, prediction, credible or owner_supplied interpretation.}
\item{level}{Supplied probability level strictly between zero and one; NULL leaves unknown.}
\item{id}{Unique nonempty interval identifier.}
\item{unit}{Common supplied unit for target and endpoints, or NULL for unknown. No conversion.}
\item{source}{Optional owner provenance list, retained unchanged.}
\item{by}{Optional distinct series key column names, retained as table-qualified group roles.}
}
\description{Builds the existing prepared-data uncertainty contract from supplied values.
No interval, variance, coverage, model or estimate is calculated. Endpoints must be
ordered where both are present, but need not contain or centre on the target.
NA estimates and endpoints remain NA; NaN and infinities refuse.}
\details{This convenience helper admits raw tables. Use vi_prepare_data() for
advanced owner records such as explicitly detached uncertainty targets or multiple
intervals. Already prepared envelopes are refused rather than replacing their
metadata; pass those directly to vi_partition_series() when appropriate.}
\value{A caller-isolated vi_prepared_data envelope. Multiple groups require explicit
partitioning before constructors that support only a single series.}
\examples{
d <- data.frame(x = c(1, 2), estimate = c(10, 20), lo = c(1, 4), hi = c(3, 8))
p <- vi_prepare_interval(d, "estimate", "lo", "hi", "prediction",
  level = .8, unit = "kg", source = list(id = "owner-output"))
chart <- vi_uncertainty(p, "x", "estimate", "interval")
}
