\name{v}
\alias{v}
\title{v native ECharts configuration}
\description{Typed configuration for PlotEngineField\_v. Omission inherits existing values; explicit NULL clears a value.}
\usage{v(`max` = .pe_missing, `min` = .pe_missing, `step` = .pe_missing)}
\arguments{
\item{max}{The maximum value of v. Native path: max. Native declaration: number. Applicable native nodes: SurfaceSeriesOption.parametricEquation.v. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{min}{The minimum value of v. Native path: min. Native declaration: number. Applicable native nodes: SurfaceSeriesOption.parametricEquation.v. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{step}{The step size of v. Native path: step. Native declaration: number. Applicable native nodes: SurfaceSeriesOption.parametricEquation.v. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
