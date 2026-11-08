\encoding{UTF-8}
\name{AmbientParams}
\alias{AmbientParams}
\title{AmbientParams typed configuration}
\description{AmbientParams authors native ambient configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{AmbientParams(`color` = .pe_missing, `intensity` = .pe_missing, `ColorParams` = .pe_missing)}
\arguments{
\item{color}{The color of ambient light. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.light.ambient, Grid3DOption.light.ambient, Mapbox3DOption.light.ambient, componentLightMixinOption.light.ambient.}
\item{intensity}{The intensity of ambient light. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.light.ambient, Grid3DOption.light.ambient, Mapbox3DOption.light.ambient, componentLightMixinOption.light.ambient.}
\item{ColorParams}{One ColorParams value. The color of ambient light. Raw configuration dictionaries and a different Params type refuse. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.light.ambient, Grid3DOption.light.ambient, Mapbox3DOption.light.ambient, componentLightMixinOption.light.ambient.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{AmbientParams(color="#4E9EFF")}
\seealso{\code{Update}, \code{Lines}}
