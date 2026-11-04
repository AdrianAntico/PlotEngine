\name{Panel}
\alias{Panel}
\title{Specify one child panel and its existing placement constraints.}
\description{Specify one child panel and its existing placement constraints.}
\usage{Panel(chart, row = NULL, col = NULL, rowspan = 1L, colspan = 1L, height = "auto") }
\arguments{
\item{chart}{Existing retained chart or host-specific live handle.}
\item{row}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{col}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{rowspan}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{colspan}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{height}{Existing native panel/host size. Scientific geometry is not distorted to fill space.}
}
\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}
\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.}
\seealso{\code{Lines}, \code{Update}, \code{TitleStyle}}
