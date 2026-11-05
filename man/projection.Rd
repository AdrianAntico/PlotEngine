\name{projection}
\alias{projection}
\title{projection native ECharts configuration}
\description{Typed configuration for PlotEngineField\_projection. Omission inherits existing values; explicit NULL clears a value.}
\usage{projection(`project` = .pe_missing, `stream` = .pe_missing, `unproject` = .pe_missing)}
\arguments{
\item{project}{Controls the native project setting of PlotEngineField_projection. Native path: project. Native declaration: (point: number[]) => number[]. Applicable native nodes: GeoProjection. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stream}{Controls the native stream setting of PlotEngineField_projection. Native path: stream. Native declaration: (outStream: ProjectionStream) => ProjectionStream. Applicable native nodes: GeoProjection. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{unproject}{Controls the native unproject setting of PlotEngineField_projection. Native path: unproject. Native declaration: (point: number[]) => number[]. Applicable native nodes: GeoProjection. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
