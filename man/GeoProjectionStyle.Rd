\name{GeoProjectionStyle}
\alias{GeoProjectionStyle}
\title{GeoProjectionStyle native ECharts configuration}
\description{Typed configuration for GeoProjection. Omission inherits existing values; explicit NULL clears a value.}
\usage{GeoProjectionStyle(`outStream` = .pe_missing, `point` = .pe_missing)}
\arguments{
\item{outStream}{Controls the native out stream setting of GeoProjection. Native path: outStream. Native declaration: ProjectionStream): ProjectionStream. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{point}{Controls the native point setting of GeoProjection. Native path: point. Native declaration: number[]): number[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
