\encoding{UTF-8}
\name{LightParams}
\alias{LightParams}
\title{LightParams typed configuration}
\description{LightParams authors native light configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{LightParams(`AmbientCubemapParams` = .pe_missing, `AmbientParams` = .pe_missing, `MainParams` = .pe_missing)}
\arguments{
\item{AmbientCubemapParams}{One AmbientCubemapParams value. The ambientCubemap uses texture as the source of ambient light, which provides diffuse and specular for objects. The diffuse and specular can be set separately by [diffuseIntensity](option-gl.globe.md#light.ambientCubemap.diffuseIntensity) and [specularIntensity](option-gl.globe.md#light.ambientCubemap.specularIntensity). Raw configuration dictionaries and a different Params type refuse. Native declaration: Object. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.light, Grid3DOption.light, Mapbox3DOption.light, componentLightMixinOption.light.}
\item{AmbientParams}{One AmbientParams value. Global ambient light settings. Raw configuration dictionaries and a different Params type refuse. Native declaration: Object. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.light, Grid3DOption.light, Mapbox3DOption.light, componentLightMixinOption.light.}
\item{MainParams}{One MainParams value. The setting of the main light source of the scene. In the [globe](option-gl.globe.md) component is the sun. Raw configuration dictionaries and a different Params type refuse. Native declaration: Object. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.light, Grid3DOption.light, Mapbox3DOption.light, Maptalks3DOption.light, componentLightMixinOption.light.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{LightParams()}
\seealso{\code{Update}, \code{Lines}}
