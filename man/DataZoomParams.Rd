\encoding{UTF-8}
\name{DataZoomParams}
\alias{DataZoomParams}
\title{DataZoomParams typed configuration}
\description{DataZoomParams authors native dataZoom configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{DataZoomParams(`inside` = .pe_missing, `slider` = .pe_missing, `ComponentsParams` = .pe_missing)}
\arguments{
\item{inside}{Typed InsideZoomParams child. Native mode is fixed by the constructor, not a memorized type string.}
\item{slider}{Typed SliderZoomParams child. Native mode is fixed by the constructor, not a memorized type string.}
\item{ComponentsParams}{ComponentsParams(...) of additional InsideZoomParams and SliderZoomParams values, in exact argument order. Native ids remain authored; duplicate ids refuse.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{DataZoomParams(inside=InsideZoomParams(filterMode="none"), slider=SliderZoomParams(bottom=38))}
\seealso{\code{Update}, \code{Lines}}
