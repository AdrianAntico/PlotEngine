\name{SunburstSeriesOptionEmphasisStyle}
\alias{SunburstSeriesOptionEmphasisStyle}
\title{SunburstSeriesOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for SunburstSeriesOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{SunburstSeriesOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `focus` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of SunburstSeriesOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of SunburstSeriesOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focus}{Controls the native focus setting of SunburstSeriesOption.emphasis. Native path: focus. Native declaration: (DefaultEmphasisFocus) | ('descendant') | ('ancestor') | ('relative'). Literal alternatives: \{"string": ["none", "self", "series", "descendant", "ancestor", "relative"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of SunburstSeriesOption.emphasis. Native path: itemStyle. Native declaration: SunburstItemStyleOption<(SunburstDataParams)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of SunburstSeriesOption.emphasis. Native path: label. Native declaration: SunburstLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
