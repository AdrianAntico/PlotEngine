\encoding{UTF-8}
\name{DataZoomParams}
\alias{DataZoomParams}
\title{DataZoomParams typed configuration}
\description{DataZoomParams combines inside and slider zoom. Named children match their constructors.}
\usage{DataZoomParams(`InsideZoomParams` = .pe_missing, `SliderZoomParams` = .pe_missing, `ComponentsParams` = .pe_missing)}
\arguments{
\item{InsideZoomParams}{One InsideZoomParams value. Native mode is fixed by the constructor.}
\item{SliderZoomParams}{One SliderZoomParams value. Native mode is fixed by the constructor.}
\item{ComponentsParams}{Additional InsideZoomParams or SliderZoomParams values, in argument order. Duplicate ids refuse.}
}
\details{Named children occur inside then slider. An empty parent retires zoom.}
\value{An immutable typed configuration value.}
\examples{
DataZoomParams(
  InsideZoomParams = InsideZoomParams(filterMode = "none"),
  SliderZoomParams = SliderZoomParams(filterMode = "none", bottom = 38)
)
}
\seealso{\code{Update}, \code{Lines}}
