\encoding{UTF-8}
\name{AxisParams}
\alias{AxisParams}
\title{Vectorized axis configuration}
\description{AxisParams configures one or more axes in a single call. axis selects the axis types. A repeated type numbers from zero. A scalar applies to every target. A vector has one entry per target and is never recycled. A native array stays one value.}
\usage{AxisParams(axis = c("y", "y", "x"), name = c("Revenue", "Margin", "Month"), position = c("left", "right", "bottom"), nameGap = 25, ...)}
\arguments{
\item{axis}{Axis type or types: x, y, angle, radius, single, parallel, x3D, y3D or z3D.}
\item{index}{Optional zero-based slot for each target. Omission numbers repeated types from zero.}
\item{name}{Axis name. A scalar broadcasts. A vector assigns one name per target.}
\item{position}{Axis position. A scalar broadcasts. A vector assigns one position per target.}
\item{nameGap}{Gap between the axis name and the axis line.}
\item{...}{Remaining fields match the targeted axis role. Every supplied property must be valid for every targeted axis.}
}
\details{Direct XAxisParams, YAxisParams, AngleAxisParams, RadiusAxisParams, SingleAxisParams, ParallelAxisParams, XAxis3DParams, YAxis3DParams and ZAxis3DParams remain chart arguments. One AxisParams call and a direct constructor must not configure the same axis. A value that is both a native array and one entry per axis refuses. Use perTarget(values=...) with one positional value per axis for that case. index is not emitted as a native ECharts property. Supplied ids select an existing axis and are not reordered.}
\value{An immutable typed configuration value.}
\examples{
AxisParams(
  axis = c("y", "y", "x"),
  name = c("Revenue", "Margin", "Month"),
  position = c("left", "right", "bottom"),
  nameGap = 25
)
}
\seealso{\code{Update}, \code{Lines}, \code{XAxisParams}, \code{YAxisParams}}
