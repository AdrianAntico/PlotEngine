\encoding{UTF-8}
\name{SlideCapabilities}
\alias{SlideCapabilities}
\title{Editability of each PlotEngine chart on a slide}
\description{Returns one record per family, and per kind where kinds differ. The same table decides the PowerPoint export.}
\usage{SlideCapabilities(family=NULL, kind=NULL)}
\arguments{
\item{family}{Optional family, layer, Display, or PlotOption name.}
\item{kind}{Optional kind, such as a Distribution or Diagnostics kind.}
}
\value{A list of records with family, kind, editability_class, representation, fallback_kind, reason, and conditions.}
\details{R validates the names and runs python -m plotengine.slides capabilities. There is no configuration object. Install plotengine[slides]. Set PLOTENGINE_PYTHON when python3 is not on PATH.}
\seealso{\code{Discover}, \code{AddToSlide}}
