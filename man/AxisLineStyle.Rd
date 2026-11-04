\name{AxisLineStyle}
\alias{AxisLineStyle}
\title{AxisLineStyle native ECharts configuration}
\description{Typed configuration for AxisLineOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{AxisLineStyle(`breakLine` = .pe_missing, `lineStyle` = .pe_missing, `onZero` = .pe_missing, `onZeroAxisIndex` = .pe_missing, `show` = .pe_missing, `symbol` = .pe_missing, `symbolOffset` = .pe_missing, `symbolSize` = .pe_missing)}
\arguments{
\item{breakLine}{Controls the native break line setting of AxisLineOption. Native path: breakLine. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of AxisLineOption. Native path: lineStyle. Native declaration: LineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onZero}{Controls the native on zero setting of AxisLineOption. Native path: onZero. Native declaration: (boolean) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onZeroAxisIndex}{Controls the native on zero axis index setting of AxisLineOption. Native path: onZeroAxisIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Controls the native show setting of AxisLineOption. Native path: show. Native declaration: (boolean) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Controls the native symbol setting of AxisLineOption. Native path: symbol. Native declaration: (string) | ([string, string]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of AxisLineOption. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of AxisLineOption. Native path: symbolSize. Native declaration: number[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
