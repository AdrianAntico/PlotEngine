\name{DataItemStyle}
\alias{DataItemStyle}
\title{DataItemStyle native ECharts configuration}
\description{Typed configuration for DataItem. Omission inherits existing values; explicit NULL clears a value.}
\usage{DataItemStyle(`formatter` = .pe_missing, `icon` = .pe_missing, `inactiveBorderColor` = .pe_missing, `inactiveBorderWidth` = .pe_missing, `inactiveColor` = .pe_missing, `itemStyle` = .pe_missing, `lineStyle` = .pe_missing, `name` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolRotate` = .pe_missing, `textStyle` = .pe_missing, `tooltip` = .pe_missing)}
\arguments{
\item{formatter}{Legend label formatter Native path: formatter. Native declaration: (string) | ((name: string) => string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{icon}{Controls the native icon setting of DataItem. Native path: icon. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{inactiveBorderColor}{Border color when legend item is not selected Native path: inactiveBorderColor. Native declaration: ColorString. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{inactiveBorderWidth}{Border color when legend item is not selected Native path: inactiveBorderWidth. Native declaration: (number) | ('auto'). Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{inactiveColor}{Color when legend item is not selected Native path: inactiveColor. Native declaration: ColorString. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of DataItem. Native path: itemStyle. Native declaration: LegendItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of DataItem. Native path: lineStyle. Native declaration: LegendLineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of DataItem. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{@deprecated Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of DataItem. Native path: symbolRotate. Native declaration: (number) | ('inherit'). Literal alternatives: \{"string": ["inherit"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textStyle}{Controls the native text style setting of DataItem. Native path: textStyle. Native declaration: LabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of DataItem. Native path: tooltip. Native declaration: unknown. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
