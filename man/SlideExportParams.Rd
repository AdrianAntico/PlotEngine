\encoding{UTF-8}
\name{SlideExportParams}
\alias{SlideExportParams}
\title{SlideExportParams slide options}
\description{Picture fallback, title, caption, alt text, data-label values, and the native sidecar.}
\usage{SlideExportParams(fallback="picture", picture=NULL, title=FALSE, caption=FALSE, alt_text=NULL, values="display", sidecar=TRUE)}
\arguments{
\item{fallback}{picture or refuse.}
\item{picture}{PNG path used when the chart has no native PowerPoint chart.}
\item{title}{Draw the chart title inside the frame.}
\item{caption}{Draw the chart caption inside the frame.}
\item{alt_text}{Accessible description. NULL keeps the chart title or family.}
\item{values}{display or exact data labels.}
\item{sidecar}{Embed the native chart document when TRUE. The manifest always carries its digest.}
}
\value{A typed SlideExportParams value.}
\seealso{\code{PptxFrameParams}, \code{Export}}
