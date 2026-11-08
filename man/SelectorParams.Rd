\encoding{UTF-8}
\name{SelectorParams}
\alias{SelectorParams}
\title{SelectorParams typed configuration}
\description{SelectorParams authors native selector configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{SelectorParams(`type` = .pe_missing, `title` = .pe_missing, `TitleParams` = .pe_missing)}
\arguments{
\item{type}{Authors the native type property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: SelectorType. Declared literal alternatives: \{"string": ["all", "inverse"]\}. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: LegendSelectorButtonOption.}
\item{title}{Authors the native title property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: LegendSelectorButtonOption.}
\item{TitleParams}{One TitleParams value. Authors the native title property. Raw configuration dictionaries and a different Params type refuse. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: LegendSelectorButtonOption.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{SelectorParams(type="all")}
\seealso{\code{Update}, \code{Lines}}
