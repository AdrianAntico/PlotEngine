\encoding{UTF-8}
\name{DocumentExportParams}
\alias{DocumentExportParams}
\title{DocumentExportParams Word options}
\description{Fallback, title, caption, alt text, value labels, and the chart sidecar.}
\usage{DocumentExportParams(fallback="vector", title=FALSE, caption=FALSE, alt_text=NULL, values="display", sidecar=TRUE)}
\arguments{
\item{fallback}{vector or refuse. vector writes an SVG when the chart has no native Office chart.}
\item{title}{Draw the chart title. FALSE leaves the title to the host.}
\item{caption}{Draw the chart caption under the drawing.}
\item{alt_text}{Description stored on the drawing.}
\item{values}{display or exact. exact writes round-trip data-label text.}
\item{sidecar}{Embed the chart document in a custom XML part.}
}
\value{A typed DocumentExportParams value.}
\seealso{\code{AddToDocument}}
