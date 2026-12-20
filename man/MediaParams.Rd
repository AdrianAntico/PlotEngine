\encoding{UTF-8}
\name{MediaParams}
\alias{MediaParams}
\title{MediaParams typed configuration}
\description{MediaParams authors native media configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{MediaParams(`OptionParams` = .pe_missing, `QueryParams` = .pe_missing, `ComponentsParams` = .pe_missing)}
\arguments{
\item{OptionParams}{One OptionParams value. Authors the native option property. Raw configuration dictionaries and a different Params type refuse. Native declaration: ECUnitOption. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: MediaUnit.}
\item{QueryParams}{One QueryParams value. Authors the native query property. Raw configuration dictionaries and a different Params type refuse. Native declaration: MediaQuery. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: MediaUnit.}
\item{ComponentsParams}{ComponentsParams(...) groups matching typed items. Supply this argument alone. Do not mix collection and scalar settings.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{MediaParams()}
\seealso{\code{Update}, \code{Lines}}
