\name{Lines3DSeriesOptionDataStyle}
\alias{Lines3DSeriesOptionDataStyle}
\title{Lines3DSeriesOptionDataStyle native ECharts configuration}
\description{Typed configuration for Lines3DSeriesOption.data. Omission inherits existing values; explicit NULL clears a value.}
\usage{Lines3DSeriesOptionDataStyle(`coords` = .pe_missing, `lineStyle` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{coords}{An array of two or more latitude and longitude coordinates. When [polyline](option-gl.series-lines3D.md#polyline) is set to `true`, support more than two coordinates. Native path: coords. Native declaration: Array. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Style setting for single data (single line). Native path: lineStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{The value of data. Native path: value. Native declaration: Array|number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
