\name{universalTransition}
\alias{universalTransition}
\title{universalTransition native ECharts configuration}
\description{Typed configuration for PlotEngineField\_universalTransition. Omission inherits existing values; explicit NULL clears a value.}
\usage{universalTransition(`delay` = .pe_missing, `divideShape` = .pe_missing, `enabled` = .pe_missing, `seriesKey` = .pe_missing)}
\arguments{
\item{delay}{Animation delay of each divided element Native path: delay. Native declaration: (index: number, count: number) => number. Applicable native nodes: UniversalTransitionOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{divideShape}{How to divide the shape in combine and split animation. Native path: divideShape. Native declaration: ('clone') | ('split'). Literal alternatives: \{"string": ["clone", "split"]\}. Other declared type alternatives remain available. Applicable native nodes: UniversalTransitionOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{enabled}{Controls the native enabled setting of PlotEngineField_universalTransition. Native path: enabled. Native declaration: boolean. Applicable native nodes: UniversalTransitionOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesKey}{Series will have transition between if they have same seriesKey. Usually it is a string. It can also be an array, which means it can be transition from or to multiple series with each key in this array item. Note: If two series have both array seriesKey. They will be compared after concated to a string(which is order independent) Transition between string key has higher priority. Default to use series id. Native path: seriesKey. Native declaration: (string) | (string[]). Applicable native nodes: UniversalTransitionOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
