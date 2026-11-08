\encoding{UTF-8}
\name{VParams}
\alias{VParams}
\title{VParams typed configuration}
\description{VParams authors native v configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{VParams(`min` = .pe_missing, `max` = .pe_missing, `step` = .pe_missing)}
\arguments{
\item{min}{The minimum value of v. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.parametricEquation.v.}
\item{max}{The maximum value of v. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.parametricEquation.v.}
\item{step}{The step size of v. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.parametricEquation.v.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{VParams(max=1)}
\seealso{\code{Update}, \code{Lines}}
