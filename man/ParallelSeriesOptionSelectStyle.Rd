\name{ParallelSeriesOptionSelectStyle}
\alias{ParallelSeriesOptionSelectStyle}
\title{ParallelSeriesOptionSelectStyle native ECharts configuration}
\description{Typed configuration for ParallelSeriesOption.select. Omission inherits existing values; explicit NULL clears a value.}
\usage{ParallelSeriesOptionSelectStyle(`disabled` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{disabled}{Controls the native disabled setting of ParallelSeriesOption.select. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of ParallelSeriesOption.select. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of ParallelSeriesOption.select. Native path: lineStyle. Native declaration: LineStyleOption<((CallbackDataParams) extends never ? never : (params: (CallbackDataParams)) => ZRColor) | ZRColor>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
