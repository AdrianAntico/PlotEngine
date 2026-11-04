\name{Geo3DOptionRegionsStyle}
\alias{Geo3DOptionRegionsStyle}
\title{Geo3DOptionRegionsStyle native ECharts configuration}
\description{Typed configuration for Geo3DOption.regions. Omission inherits existing values; explicit NULL clears a value.}
\usage{Geo3DOptionRegionsStyle(`emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `regionHeight` = .pe_missing)}
\arguments{
\item{emphasis}{Setting the highlight for labels and styles for a single area. Native path: emphasis. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Style settings for a single area. Native path: itemStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Label settings for a single area. Native path: label. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{The name of the corresponding map area, such as `'Guangdong'`, `'Zhejiang'`. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{regionHeight}{The height of the area. Different heights can be set to express the size of the data. When GeoJSON is the data of the building, this value can also be used to represent the approximate height. As shown below：

![](../../documents/asset/gl/img/city-region-height.jpg) Native path: regionHeight. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
