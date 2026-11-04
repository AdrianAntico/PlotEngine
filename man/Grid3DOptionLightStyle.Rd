\name{Grid3DOptionLightStyle}
\alias{Grid3DOptionLightStyle}
\title{Grid3DOptionLightStyle native ECharts configuration}
\description{Typed configuration for Grid3DOption.light. Omission inherits existing values; explicit NULL clears a value.}
\usage{Grid3DOptionLightStyle(`ambient` = .pe_missing, `ambientCubemap` = .pe_missing, `main` = .pe_missing)}
\arguments{
\item{ambient}{Global ambient light settings. Native path: ambient. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{ambientCubemap}{The ambientCubemap uses texture as the source of ambient light, which provides diffuse and specular for objects. The diffuse and specular can be set separately by [diffuseIntensity](option-gl.grid3D.md#light.ambientCubemap.diffuseIntensity) and [specularIntensity](option-gl.grid3D.md#light.ambientCubemap.specularIntensity). Native path: ambientCubemap. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{main}{The setting of the main light source of the scene. In the [globe](option-gl.globe.md) component is the sun. Native path: main. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
