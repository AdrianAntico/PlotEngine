\name{Mapbox3DOptionLightAmbientCubemapStyle}
\alias{Mapbox3DOptionLightAmbientCubemapStyle}
\title{Mapbox3DOptionLightAmbientCubemapStyle native ECharts configuration}
\description{Typed configuration for Mapbox3DOption.light.ambientCubemap. Omission inherits existing values; explicit NULL clears a value.}
\usage{Mapbox3DOptionLightAmbientCubemapStyle(`diffuseIntensity` = .pe_missing, `specularIntensity` = .pe_missing, `texture` = .pe_missing)}
\arguments{
\item{diffuseIntensity}{The intensity of diffuse. Native path: diffuseIntensity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{specularIntensity}{The intensity of specular. Native path: specularIntensity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{texture}{The URL of the ambient cubemap supports HDR images in the `.hdr` format. You can obtained the resources for `.hdr` from [http://www.hdrlabs.com/sibl/archive.html](http://www.hdrlabs.com/sibl/archive.html) and other websites.

Example：

```
ambientCubemap: \{
    texture: 'pisa.hdr',
    // The exposure value used when analytic hdr
    exposure: 1.0
\}
``` Native path: texture. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
