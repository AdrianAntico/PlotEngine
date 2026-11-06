\encoding{UTF-8}
\name{TargetParams}
\alias{TargetParams}
\title{TargetParams typed configuration}
\description{TargetParams authors native target configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{TargetParams(`InRangeParams` = .pe_missing, `OutOfRangeParams` = .pe_missing)}
\arguments{
\item{InRangeParams}{One InRangeParams value. Authors the native inRange property. Raw configuration dictionaries and a different Params type refuse. Native declaration: VisualOptionBase. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: VisualMapOption.target.}
\item{OutOfRangeParams}{One OutOfRangeParams value. Authors the native outOfRange property. Raw configuration dictionaries and a different Params type refuse. Native declaration: VisualOptionBase. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: VisualMapOption.target.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{TargetParams()}
\seealso{\code{Update}, \code{Lines}}
