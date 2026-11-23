\encoding{UTF-8}
\name{AddToDocument}
\alias{AddToDocument}
\title{Add one chart to a Word document}
\description{
Places one chart in a .docx file. A chart with a native Office type is a chart part plus an embedded workbook, built by the same writer as AddToSlide. Any other chart is a high-resolution SVG, and the manifest names that fallback.
}
\usage{AddToDocument(component, DocumentParams, DocumentExportParams=NULL)}
\arguments{
\item{component}{A retained chart, or a path to a PlotEngine archive Python can open.}
\item{DocumentParams}{DocumentParams(...).}
\item{DocumentExportParams}{Optional document options. NULL uses the defaults.}
}
\value{A documents/1 manifest. executor is python. acceptance records LibreOffice evidence only.}
\details{
R validates the arguments and runs python -m plotengine.documents. Native charts need plotengine[slides] because they reuse that chart writer. The manifest does not claim Microsoft Word or Windows acceptance.
}
\seealso{\code{DocumentParams}, \code{SavePDF}}
