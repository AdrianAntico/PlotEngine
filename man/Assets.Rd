\name{Assets}
\alias{Assets}
\title{Copy the browser runtime for a host page}
\description{
Copy the PlotEngine browser scripts into a directory a host page can serve.
\code{VIR.mount} uses those scripts. \code{Export} still writes a standalone page.
}
\usage{Assets(path = NULL, overwrite = FALSE)}
\arguments{
\item{path}{Omit to obtain installed source paths in the named \code{sources} vector without copying. Directory for the runtime. Missing parents are created.}
\item{overwrite}{Replace an existing file whose bytes differ. Identical files stay.}
}
\value{Invisible list with \code{path}, \code{scripts} in load order, and \code{files}.}
\details{
Load \code{scripts} in the returned order, then insert \code{Mount(chart)$markup}
and call \code{VIR.mount}. ECharts GL is included so a later 3D chart can mount
without a second copy. Supplied observations are not part of this copy.
}
\seealso{\code{Mount}, \code{Export}, \code{Discover}}
