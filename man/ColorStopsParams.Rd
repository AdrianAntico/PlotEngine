\encoding{UTF-8}
\name{ColorStopsParams}
\alias{ColorStopsParams}
\title{ColorStopsParams typed configuration}
\description{ColorStopsParams authors native colorStops configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{ColorStopsParams(`offset` = .pe_missing, `color` = .pe_missing, `ColorParams` = .pe_missing, `ComponentsParams` = .pe_missing)}
\arguments{
\item{offset}{Authors the native offset property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GradientColorStop.}
\item{color}{Authors the native color property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GradientColorStop.}
\item{ColorParams}{One ColorParams value. Authors the native color property. Raw configuration dictionaries and a different Params type refuse. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GradientColorStop.}
\item{ComponentsParams}{ComponentsParams(...) groups matching typed items. Supply this argument alone. Do not mix collection and scalar settings.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{ColorStopsParams(color="#4E9EFF")}
\seealso{\code{Update}, \code{Lines}}
