\name{vi_data_snapshot}
\alias{vi_data_snapshot}
\alias{vi_validate_data_structure}
\title{Own supplied data once and check chart structure without analytical scans}
\usage{
vi_data_snapshot(data, metadata = list(), tables = NULL)
vi_validate_data_structure(x)
}
\arguments{
\item{data}{Raw data.frame/data.table or an existing vi_prepared_data envelope.}
\item{metadata}{Metadata for raw inputs. Existing prepared metadata is retained, not replaced.}
\item{tables}{Optional named secondary tables for raw inputs.}
\item{x}{A prepared envelope to check without copying it.}
}
\description{The ordinary-chart consumer seam: one isolated owned snapshot,
then inexpensive envelope/table/column-reference/storage checks on read or render.
No statistical validity, shape traversal, numeric ordering, interval-level,
containment, estimand or unit-agreement checks are performed. No observation
values are scanned. Scientific meaning remains upstream-owned.}
\details{Supported storage includes plain numeric, character, logical, factor,
Date and POSIXct columns. Unsupported list/matrix/complex/integer64 transport
columns refuse without scanning values. Known role, unit and uncertainty records
must still refer to existing tables and columns, so consumers can map them safely.
Metadata and supplied values are retained without coercion.

Nonfinite values are not scanned here: the existing renderer's representational
checks remain required at transmission. Legacy vi_validate_data() and explicit
analytical preparation helpers remain available, but are not required by this
lightweight seam. This is not a new mandatory public preparation step; high-level
constructors may call the helper internally. No renderer payload ownership or
serialization behavior is changed.}
\value{vi_data_snapshot returns a caller-isolated vi_prepared_data. The validator
returns x invisibly, without copying its tables.}
\examples{
d <- data.frame(x = 1:2, y = c(3, 4))
p <- vi_data_snapshot(d, metadata = list(source = list(id = "owner")))
vi_validate_data_structure(p)
}
