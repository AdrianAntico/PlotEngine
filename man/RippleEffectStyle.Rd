\name{RippleEffectStyle}
\alias{RippleEffectStyle}
\title{RippleEffectStyle native ECharts configuration}
\description{Typed configuration for RippleEffectOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{RippleEffectStyle(`brushType` = .pe_missing, `color` = .pe_missing, `number` = .pe_missing, `period` = .pe_missing, `scale` = .pe_missing)}
\arguments{
\item{brushType}{Controls the native brush type setting of RippleEffectOption. Native path: brushType. Native declaration: ('fill') | ('stroke'). Literal alternatives: \{"string": ["fill", "stroke"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of RippleEffectOption. Native path: color. Native declaration: ZRColor. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{number}{ripple number Native path: number. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{period}{Controls the native period setting of RippleEffectOption. Native path: period. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{scale}{Scale of ripple Native path: scale. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
