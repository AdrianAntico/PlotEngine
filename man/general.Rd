\name{general}
\alias{general}
\title{general native ECharts configuration}
\description{Typed configuration for PlotEngineField\_general. Omission inherits existing values; explicit NULL clears a value.}
\usage{general(`withTitle` = .pe_missing, `withoutTitle` = .pe_missing)}
\arguments{
\item{withTitle}{Controls the native with title setting of PlotEngineField_general. Native path: withTitle. Native declaration: string. Applicable native nodes: AriaLabelOption.general. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{withoutTitle}{Controls the native without title setting of PlotEngineField_general. Native path: withoutTitle. Native declaration: string. Applicable native nodes: AriaLabelOption.general. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
