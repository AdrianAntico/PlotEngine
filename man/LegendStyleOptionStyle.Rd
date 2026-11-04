\name{LegendStyleOptionStyle}
\alias{LegendStyleOptionStyle}
\title{LegendStyleOptionStyle native ECharts configuration}
\description{Typed configuration for LegendStyleOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{LegendStyleOptionStyle(`formatter` = .pe_missing, `icon` = .pe_missing, `inactiveBorderColor` = .pe_missing, `inactiveBorderWidth` = .pe_missing, `inactiveColor` = .pe_missing, `itemStyle` = .pe_missing, `lineStyle` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolRotate` = .pe_missing, `textStyle` = .pe_missing)}
\arguments{
\item{formatter}{Legend label formatter Native path: formatter. Native declaration: (string) | ((name: string) => string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{icon}{Icon of the legend items. @default 'roundRect' Native path: icon. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{inactiveBorderColor}{Border color when legend item is not selected Native path: inactiveBorderColor. Native declaration: ColorString. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{inactiveBorderWidth}{Border color when legend item is not selected Native path: inactiveBorderWidth. Native declaration: (number) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{inactiveColor}{Color when legend item is not selected Native path: inactiveColor. Native declaration: ColorString. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of LegendStyleOption. Native path: itemStyle. Native declaration: LegendItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of LegendStyleOption. Native path: lineStyle. Native declaration: LegendLineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{@deprecated Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of LegendStyleOption. Native path: symbolRotate. Native declaration: (number) | ('inherit'). Literal alternatives: \{"string": ["inherit"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textStyle}{Controls the native text style setting of LegendStyleOption. Native path: textStyle. Native declaration: LabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
