\encoding{UTF-8}
\name{AtmosphereParams}
\alias{AtmosphereParams}
\title{AtmosphereParams typed configuration}
\description{AtmosphereParams authors native atmosphere configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{AtmosphereParams(`show` = .pe_missing, `offset` = .pe_missing, `color` = .pe_missing, `glowPower` = .pe_missing, `innerGlowPower` = .pe_missing, `ColorParams` = .pe_missing)}
\arguments{
\item{show}{Whether to display the outer atmosphere, not displayed by default. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: boolean. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.atmosphere.}
\item{offset}{The offset of the outer atmosphere from the default position. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.atmosphere.}
\item{color}{The color of the outer atmosphere. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.atmosphere.}
\item{glowPower}{The outer atmosphere luminous power. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.atmosphere.}
\item{innerGlowPower}{Luminous power in the outer atmosphere. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.atmosphere.}
\item{ColorParams}{One ColorParams value. The color of the outer atmosphere. Raw configuration dictionaries and a different Params type refuse. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GlobeOption.atmosphere.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{AtmosphereParams(show=TRUE)}
\seealso{\code{Update}, \code{Lines}}
