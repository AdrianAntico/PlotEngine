\encoding{UTF-8}
\name{AddToSlide}
\alias{AddToSlide}
\title{Add one chart to an existing PowerPoint slide}
\description{Writes one native chart, or a documented picture, into the frame. Does not add slides or change slide size.}
\usage{AddToSlide(component, slide, PptxFrameParams, SlideExportParams=NULL)}
\arguments{
\item{component}{A retained chart, or a path to a PlotEngine archive Python can open.}
\item{slide}{SlideTargetParams.}
\item{PptxFrameParams}{The component box.}
\item{SlideExportParams}{Optional slide options. NULL uses the defaults.}
}
\value{A slides/1 manifest. executor is python.}
\details{R validates the arguments and runs python -m plotengine.slides. Install plotengine[slides]. Set PLOTENGINE_PYTHON when python3 is not on PATH.}
\seealso{\code{Export}, \code{PptxFrameParams}}
