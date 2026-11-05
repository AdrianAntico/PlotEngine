\name{selector}
\alias{selector}
\title{selector native ECharts configuration}
\description{Typed configuration for PlotEngineField\_selector. Omission inherits existing values; explicit NULL clears a value.}
\usage{selector(`title` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{title}{Controls the native title setting of PlotEngineField_selector. Native path: title. Native declaration: string. Applicable native nodes: LegendSelectorButtonOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of PlotEngineField_selector. Native path: type. Native declaration: SelectorType. Literal alternatives: \{"string": ["all", "inverse"]\}. Other declared type alternatives remain available. Applicable native nodes: LegendSelectorButtonOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
