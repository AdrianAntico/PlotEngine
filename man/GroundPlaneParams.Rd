\encoding{UTF-8}
\name{GroundPlaneParams}
\alias{GroundPlaneParams}
\title{GroundPlaneParams typed configuration}
\description{GroundPlaneParams authors native groundPlane configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{GroundPlaneParams(`show` = .pe_missing, `color` = .pe_missing, `ColorParams` = .pe_missing)}
\arguments{
\item{show}{Whether to display the ground. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: boolean. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: Geo3DOption.groundPlane, Map3DSeriesOption.groundPlane.}
\item{color}{The color of the ground. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: Geo3DOption.groundPlane, Map3DSeriesOption.groundPlane.}
\item{ColorParams}{One ColorParams value. The color of the ground. Raw configuration dictionaries and a different Params type refuse. Native declaration: string. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: Geo3DOption.groundPlane, Map3DSeriesOption.groundPlane.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{GroundPlaneParams(show=TRUE)}
\seealso{\code{Update}, \code{Lines}}
