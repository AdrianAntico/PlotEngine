\name{ParallelSeriesVariant1EmphasisStyle}
\alias{ParallelSeriesVariant1EmphasisStyle}
\title{ParallelSeriesVariant1EmphasisStyle native ECharts configuration}
\description{Typed configuration for ParallelSeriesOption$1.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{ParallelSeriesVariant1EmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `focus` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of ParallelSeriesOption$1.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of ParallelSeriesOption$1.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focus}{Controls the native focus setting of ParallelSeriesOption$1.emphasis. Native path: focus. Native declaration: DefaultEmphasisFocus. Literal alternatives: \{"string": ["none", "self", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of ParallelSeriesOption$1.emphasis. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of ParallelSeriesOption$1.emphasis. Native path: lineStyle. Native declaration: LineStyleOption<((CallbackDataParams) extends never ? never : (params: (CallbackDataParams)) => ZRColor) | ZRColor>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
