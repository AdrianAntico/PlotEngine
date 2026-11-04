\name{GraphGLSeriesOptionLinksStyle}
\alias{GraphGLSeriesOptionLinksStyle}
\title{GraphGLSeriesOptionLinksStyle native ECharts configuration}
\description{Typed configuration for GraphGLSeriesOption.links. Omission inherits existing values; explicit NULL clears a value.}
\usage{GraphGLSeriesOptionLinksStyle(`lineStyle` = .pe_missing, `source` = .pe_missing, `target` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{lineStyle}{The style of a single edge. Native path: lineStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{source}{A string of source node names for edges also supports the use of numbers to represent the index of the source node. Native path: source. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{target}{A string of the target node name for the edge, which also supports the use of numbers to represent the index of the source node. Native path: target. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{The value of the edge. Native path: value. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
