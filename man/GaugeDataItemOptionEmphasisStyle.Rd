\name{GaugeDataItemOptionEmphasisStyle}
\alias{GaugeDataItemOptionEmphasisStyle}
\title{GaugeDataItemOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for GaugeDataItemOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{GaugeDataItemOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `focus` = .pe_missing, `itemStyle` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of GaugeDataItemOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of GaugeDataItemOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focus}{Controls the native focus setting of GaugeDataItemOption.emphasis. Native path: focus. Native declaration: DefaultEmphasisFocus. Literal alternatives: \{"string": ["none", "self", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of GaugeDataItemOption.emphasis. Native path: itemStyle. Native declaration: ItemStyleOption<(CallbackDataParams)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
