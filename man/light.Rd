\name{light}
\alias{light}
\title{light native ECharts configuration}
\description{Typed configuration for PlotEngineField\_light. Omission inherits existing values; explicit NULL clears a value.}
\usage{light(`ambient` = .pe_missing, `ambientCubemap` = .pe_missing, `main` = .pe_missing)}
\arguments{
\item{ambient}{Global ambient light settings. Native path: ambient. Native declaration: Object. Applicable native nodes: GlobeOption.light, Grid3DOption.light, Mapbox3DOption.light, componentLightMixinOption.light. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{ambientCubemap}{The ambientCubemap uses texture as the source of ambient light, which provides diffuse and specular for objects. The diffuse and specular can be set separately by [diffuseIntensity](option-gl.globe.md#light.ambientCubemap.diffuseIntensity) and [specularIntensity](option-gl.globe.md#light.ambientCubemap.specularIntensity). Native path: ambientCubemap. Native declaration: Object. Applicable native nodes: GlobeOption.light, Grid3DOption.light, Mapbox3DOption.light, componentLightMixinOption.light. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{main}{The setting of the main light source of the scene. In the [globe](option-gl.globe.md) component is the sun. Native path: main. Native declaration: Object. Applicable native nodes: GlobeOption.light, Grid3DOption.light, Mapbox3DOption.light, Maptalks3DOption.light, componentLightMixinOption.light. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
