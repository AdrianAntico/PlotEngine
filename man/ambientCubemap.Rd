\name{ambientCubemap}
\alias{ambientCubemap}
\title{ambientCubemap native ECharts configuration}
\description{Typed configuration for PlotEngineField\_ambientCubemap. Omission inherits existing values; explicit NULL clears a value.}
\usage{ambientCubemap(`diffuseIntensity` = .pe_missing, `specularIntensity` = .pe_missing, `texture` = .pe_missing, `exposure` = .pe_missing)}
\arguments{
\item{diffuseIntensity}{The intensity of diffuse. Native path: diffuseIntensity. Native declaration: number. Applicable native nodes: GlobeOption.light.ambientCubemap, Grid3DOption.light.ambientCubemap, Mapbox3DOption.light.ambientCubemap, componentLightMixinOption.light.ambientCubemap. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{specularIntensity}{The intensity of specular. Native path: specularIntensity. Native declaration: number. Applicable native nodes: GlobeOption.light.ambientCubemap, Grid3DOption.light.ambientCubemap, Mapbox3DOption.light.ambientCubemap, componentLightMixinOption.light.ambientCubemap. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{texture}{The URL of the ambient cubemap supports HDR images in the `.hdr` format. You can obtained the resources for `.hdr` from [http://www.hdrlabs.com/sibl/archive.html](http://www.hdrlabs.com/sibl/archive.html) and other websites.

Example：

```
ambientCubemap: \{
    texture: 'pisa.hdr',
    // The exposure value used when analytic hdr
    exposure: 1.0
\}
``` Native path: texture. Native declaration: string. Applicable native nodes: GlobeOption.light.ambientCubemap, Grid3DOption.light.ambientCubemap, Mapbox3DOption.light.ambientCubemap, componentLightMixinOption.light.ambientCubemap. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{exposure}{Controls the native exposure setting of PlotEngineField_ambientCubemap. Native path: exposure. Native declaration: number. Applicable native nodes: componentLightMixinOption.light.ambientCubemap. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
