\name{FlowGLSeriesOptionItemStyle}
\alias{FlowGLSeriesOptionItemStyle}
\title{FlowGLSeriesOptionItemStyle native ECharts configuration}
\description{Typed configuration for FlowGLSeriesOption.itemStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{FlowGLSeriesOptionItemStyle(`color` = .pe_missing, `opacity` = .pe_missing)}
\arguments{
\item{color}{The color of the vector field trace. More is to encode the size of the vector through the `visualMap` component as demonstrated in the figure above. Native path: color. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{opacity}{Transparency of vector field traces. Native path: opacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
