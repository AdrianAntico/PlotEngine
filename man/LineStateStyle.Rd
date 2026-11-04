\name{LineStateStyle}
\alias{LineStateStyle}
\title{LineStateStyle native ECharts configuration}
\description{Typed configuration for LineStateOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{LineStateStyle(`endLabel` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{endLabel}{Controls the native end label setting of LineStateOption. Native path: endLabel. Native declaration: LineEndLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of LineStateOption. Native path: itemStyle. Native declaration: ItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of LineStateOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
