\name{target}
\alias{target}
\title{target native ECharts configuration}
\description{Typed configuration for PlotEngineField\_target. Omission inherits existing values; explicit NULL clears a value.}
\usage{target(`inRange` = .pe_missing, `outOfRange` = .pe_missing)}
\arguments{
\item{inRange}{Controls the native in range setting of PlotEngineField_target. Native path: inRange. Native declaration: VisualOptionBase. Applicable native nodes: VisualMapOption.target. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{outOfRange}{Controls the native out of range setting of PlotEngineField_target. Native path: outOfRange. Native declaration: VisualOptionBase. Applicable native nodes: VisualMapOption.target. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
