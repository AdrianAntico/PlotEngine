\name{SunburstSeriesNodeItemOptionEmphasisStyle}
\alias{SunburstSeriesNodeItemOptionEmphasisStyle}
\title{SunburstSeriesNodeItemOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for SunburstSeriesNodeItemOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{SunburstSeriesNodeItemOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `focus` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of SunburstSeriesNodeItemOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of SunburstSeriesNodeItemOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focus}{Controls the native focus setting of SunburstSeriesNodeItemOption.emphasis. Native path: focus. Native declaration: (DefaultEmphasisFocus) | ('descendant') | ('ancestor') | ('relative'). Literal alternatives: \{"string": ["none", "self", "series", "descendant", "ancestor", "relative"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of SunburstSeriesNodeItemOption.emphasis. Native path: itemStyle. Native declaration: SunburstItemStyleOption<(SunburstDataParams)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of SunburstSeriesNodeItemOption.emphasis. Native path: label. Native declaration: SunburstLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
