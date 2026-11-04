\name{BarSeriesOptionSelectStyle}
\alias{BarSeriesOptionSelectStyle}
\title{BarSeriesOptionSelectStyle native ECharts configuration}
\description{Typed configuration for BarSeriesOption.select. Omission inherits existing values; explicit NULL clears a value.}
\usage{BarSeriesOptionSelectStyle(`disabled` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{disabled}{Controls the native disabled setting of BarSeriesOption.select. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of BarSeriesOption.select. Native path: itemStyle. Native declaration: BarItemStyleOption<(CallbackDataParams)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of BarSeriesOption.select. Native path: label. Native declaration: BarSeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
