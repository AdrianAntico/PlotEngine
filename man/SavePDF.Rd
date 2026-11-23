\encoding{UTF-8}
\name{SavePDF}
\alias{SavePDF}
\title{Write one chart as a vector PDF}
\description{Writes the chart with PDF path operators. The file is not a raster screenshot.}
\usage{SavePDF(component, PDFParams)}
\arguments{
\item{component}{A retained chart, or a path to a PlotEngine archive Python can open.}
\item{PDFParams}{PDFParams(...).}
}
\value{A pdf/1 manifest. acceptance records LibreOffice evidence only.}
\details{R validates the arguments and runs python -m plotengine.documents pdf. The manifest does not claim Microsoft Office or Windows acceptance.}
\seealso{\code{PDFParams}, \code{AddToDocument}}
