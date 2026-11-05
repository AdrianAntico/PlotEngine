\name{indicator}
\alias{indicator}
\title{indicator native ECharts configuration}
\description{Typed configuration for PlotEngineField\_indicator. Omission inherits existing values; explicit NULL clears a value.}
\usage{indicator(`axisType` = .pe_missing, `color` = .pe_missing, `max` = .pe_missing, `min` = .pe_missing, `name` = .pe_missing, `text` = .pe_missing)}
\arguments{
\item{axisType}{Controls the native axis type setting of PlotEngineField_indicator. Native path: axisType. Native declaration: ('value') | ('log'). Literal alternatives: \{"string": ["value", "log"]\}. Other declared type alternatives remain available. Applicable native nodes: RadarIndicatorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of PlotEngineField_indicator. Native path: color. Native declaration: ColorString. Applicable native nodes: RadarIndicatorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{max}{Controls the native max setting of PlotEngineField_indicator. Native path: max. Native declaration: number. Applicable native nodes: RadarIndicatorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{min}{Controls the native min setting of PlotEngineField_indicator. Native path: min. Native declaration: number. Applicable native nodes: RadarIndicatorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PlotEngineField_indicator. Native path: name. Native declaration: string. Applicable native nodes: RadarIndicatorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{text}{@deprecated Use `name` instead. Native path: text. Native declaration: string. Applicable native nodes: RadarIndicatorOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
