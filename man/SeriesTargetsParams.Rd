\encoding{UTF-8}
\name{SeriesTargetsParams}
\alias{SeriesTargetsParams}
\title{SeriesTargetsParams typed configuration}
\description{SeriesTargetsParams authors native seriesTargets configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{SeriesTargetsParams(`dimension` = .pe_missing, `seriesId` = .pe_missing, `seriesIndex` = .pe_missing, `SeriesIndexParams` = .pe_missing, `ComponentsParams` = .pe_missing)}
\arguments{
\item{dimension}{Authors the native dimension property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: VisualMapOption.seriesTargets.}
\item{seriesId}{Authors the native seriesId property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: OptionId. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: VisualMapOption.seriesTargets.}
\item{seriesIndex}{Authors the native seriesIndex property. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: VisualMapOption.seriesTargets.}
\item{SeriesIndexParams}{One SeriesIndexParams value. Authors the native seriesIndex property. Raw configuration dictionaries and a different Params type refuse. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: VisualMapOption.seriesTargets.}
\item{ComponentsParams}{ComponentsParams(...) groups matching typed items. Supply this argument alone. Do not mix collection and scalar settings.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update keeps omitted settings and clears settings explicitly supplied as null. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{SeriesTargetsParams(dimension=1)}
\seealso{\code{Update}, \code{Lines}}
