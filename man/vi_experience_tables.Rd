\name{vi_experience_tables}
\alias{vi_experience_tables}
\alias{print.vi_experience_tables}
\title{Project Intelligence returns into experience tables}
\usage{
vi_experience_tables(experience, results)
\method{print}{vi_experience_tables}(x, ...)
}
\arguments{
\item{experience}{One experience id, such as \code{"experience.ranking"}.}
\item{results}{Named list of package returns and supplied tables required by that experience.}
\item{x}{Experience tables.}
\item{...}{Reserved print arguments.}
}
\description{
Copies fields the caller already received from an installed Intelligence package.
The projection does not call that package, estimate a missing value, or build an
interval from a standard error.
}
\value{
A named list of data.tables. Attributes record the experience id and the limits
of the projection. Draw them with the specification returned by \code{vi_discover()}.
}
\details{
\code{vi_discover()} names the experience, the required inputs, a board
specification, and the workflow example that performs the package call. Pass the
returned tables as the external data of \code{vi_spec_render()}. Change titles,
axes, and themes with \code{vi_spec_modify()} without repeating the analytical call.
A board specification is a composition of existing constructors. It is not a new
chart type, and the experience id is intentionally ambiguous so the returned
specification is the one that renders.
}
\seealso{\code{\link{vi_discover}}, \code{\link{vi_spec_render}}}
