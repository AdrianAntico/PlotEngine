\name{separator}
\alias{separator}
\title{separator native ECharts configuration}
\description{Typed configuration for PlotEngineField\_separator. Omission inherits existing values; explicit NULL clears a value.}
\usage{separator(`end` = .pe_missing, `middle` = .pe_missing)}
\arguments{
\item{end}{Controls the native end setting of PlotEngineField_separator. Native path: end. Native declaration: string. Applicable native nodes: AriaLabelOption.data.separator, AriaLabelOption.series.multiple.separator. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{middle}{Controls the native middle setting of PlotEngineField_separator. Native path: middle. Native declaration: string. Applicable native nodes: AriaLabelOption.data.separator, AriaLabelOption.series.multiple.separator. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
