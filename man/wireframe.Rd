\name{wireframe}
\alias{wireframe}
\title{wireframe native ECharts configuration}
\description{Typed configuration for PlotEngineField\_wireframe. Omission inherits existing values; explicit NULL clears a value.}
\usage{wireframe(`lineStyle` = .pe_missing, `show` = .pe_missing)}
\arguments{
\item{lineStyle}{The style of the wireframe. Native path: lineStyle. Native declaration: Object. Applicable native nodes: SurfaceSeriesOption.wireframe. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display wireframe. Default is Display. Native path: show. Native declaration: boolean. Applicable native nodes: SurfaceSeriesOption.wireframe. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
