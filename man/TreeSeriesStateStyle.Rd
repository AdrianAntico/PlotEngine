\name{TreeSeriesStateStyle}
\alias{TreeSeriesStateStyle}
\title{TreeSeriesStateStyle native ECharts configuration}
\description{Typed configuration for TreeSeriesStateOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{TreeSeriesStateStyle(`itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{itemStyle}{Controls the native item style setting of TreeSeriesStateOption. Native path: itemStyle. Native declaration: ItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of TreeSeriesStateOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Line style of the edge between node and it's parent. Native path: lineStyle. Native declaration: CurveLineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
