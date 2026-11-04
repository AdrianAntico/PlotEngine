\name{SeriesOptionEmphasisStyle}
\alias{SeriesOptionEmphasisStyle}
\title{SeriesOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for SeriesOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{SeriesOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of SeriesOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of SeriesOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
