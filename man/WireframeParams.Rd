\encoding{UTF-8}
\name{WireframeParams}
\alias{WireframeParams}
\title{WireframeParams typed configuration}
\description{WireframeParams authors native wireframe configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{WireframeParams(`show` = .pe_missing, `LineStyleParams` = .pe_missing)}
\arguments{
\item{show}{Whether to display wireframe. Default is Display. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: boolean. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.wireframe.}
\item{LineStyleParams}{One LineStyleParams value. The style of the wireframe. Raw configuration dictionaries and a different Params type refuse. Native declaration: Object. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.wireframe.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{WireframeParams(show=TRUE)}
\seealso{\code{Update}, \code{Lines}}
