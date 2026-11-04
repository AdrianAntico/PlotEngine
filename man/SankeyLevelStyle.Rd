\name{SankeyLevelStyle}
\alias{SankeyLevelStyle}
\title{SankeyLevelStyle native ECharts configuration}
\description{Typed configuration for SankeyLevelOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SankeyLevelStyle(`depth` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{depth}{Controls the native depth setting of SankeyLevelOption. Native path: depth. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of SankeyLevelOption. Native path: itemStyle. Native declaration: ItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of SankeyLevelOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of SankeyLevelOption. Native path: lineStyle. Native declaration: SankeyEdgeStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
