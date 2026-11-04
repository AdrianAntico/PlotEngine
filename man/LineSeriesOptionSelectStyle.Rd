\name{LineSeriesOptionSelectStyle}
\alias{LineSeriesOptionSelectStyle}
\title{LineSeriesOptionSelectStyle native ECharts configuration}
\description{Typed configuration for LineSeriesOption.select. Omission inherits existing values; explicit NULL clears a value.}
\usage{LineSeriesOptionSelectStyle(`disabled` = .pe_missing, `endLabel` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{disabled}{Controls the native disabled setting of LineSeriesOption.select. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{endLabel}{Controls the native end label setting of LineSeriesOption.select. Native path: endLabel. Native declaration: LineEndLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of LineSeriesOption.select. Native path: itemStyle. Native declaration: ItemStyleOption<(CallbackDataParams)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of LineSeriesOption.select. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
