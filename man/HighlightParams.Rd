\encoding{UTF-8}
\name{HighlightParams}
\alias{HighlightParams}
\title{HighlightParams typed configuration}
\description{HighlightParams authors native highlight configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{HighlightParams(`ItemStyleParams` = .pe_missing, `LabelParams` = .pe_missing)}
\arguments{
\item{ItemStyleParams}{One ItemStyleParams value. Authors the native itemStyle property. Raw configuration dictionaries and a different Params type refuse. Native declaration: SunburstItemStyleOption. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SunburstSeriesLevelOption.highlight.}
\item{LabelParams}{One LabelParams value. Authors the native label property. Raw configuration dictionaries and a different Params type refuse. Native declaration: SunburstLabelOption. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SunburstSeriesLevelOption.highlight.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{HighlightParams()}
\seealso{\code{Update}, \code{Lines}}
