\name{colorStops}
\alias{colorStops}
\title{colorStops native ECharts configuration}
\description{Typed configuration for PlotEngineField\_colorStops. Omission inherits existing values; explicit NULL clears a value.}
\usage{colorStops(`color` = .pe_missing, `offset` = .pe_missing)}
\arguments{
\item{color}{Controls the native color setting of PlotEngineField_colorStops. Native path: color. Native declaration: string. Applicable native nodes: GradientColorStop. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{offset}{Controls the native offset setting of PlotEngineField_colorStops. Native path: offset. Native declaration: number. Applicable native nodes: GradientColorStop. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
