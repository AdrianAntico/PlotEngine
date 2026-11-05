\name{groundPlane}
\alias{groundPlane}
\title{groundPlane native ECharts configuration}
\description{Typed configuration for PlotEngineField\_groundPlane. Omission inherits existing values; explicit NULL clears a value.}
\usage{groundPlane(`color` = .pe_missing, `show` = .pe_missing)}
\arguments{
\item{color}{The color of the ground. Native path: color. Native declaration: string. Applicable native nodes: Geo3DOption.groundPlane, Map3DSeriesOption.groundPlane. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display the ground. Native path: show. Native declaration: boolean. Applicable native nodes: Geo3DOption.groundPlane, Map3DSeriesOption.groundPlane. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
