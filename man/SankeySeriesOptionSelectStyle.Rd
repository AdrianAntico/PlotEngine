\name{SankeySeriesOptionSelectStyle}
\alias{SankeySeriesOptionSelectStyle}
\title{SankeySeriesOptionSelectStyle native ECharts configuration}
\description{Typed configuration for SankeySeriesOption.select. Omission inherits existing values; explicit NULL clears a value.}
\usage{SankeySeriesOptionSelectStyle(`disabled` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{disabled}{Controls the native disabled setting of SankeySeriesOption.select. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of SankeySeriesOption.select. Native path: itemStyle. Native declaration: ItemStyleOption<((CallbackDataParams))>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of SankeySeriesOption.select. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of SankeySeriesOption.select. Native path: lineStyle. Native declaration: SankeyEdgeStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
