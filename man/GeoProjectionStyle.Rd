\name{GeoProjectionStyle}
\alias{GeoProjectionStyle}
\title{GeoProjectionStyle native ECharts configuration}
\description{Typed configuration for GeoProjection. Omission inherits existing values; explicit NULL clears a value.}
\usage{GeoProjectionStyle(`project` = .pe_missing, `stream` = .pe_missing, `unproject` = .pe_missing)}
\arguments{
\item{project}{Controls the native project setting of GeoProjection. Native path: project. Native declaration: (point: number[]) => number[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stream}{Controls the native stream setting of GeoProjection. Native path: stream. Native declaration: (outStream: ProjectionStream) => ProjectionStream. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{unproject}{Controls the native unproject setting of GeoProjection. Native path: unproject. Native declaration: (point: number[]) => number[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
