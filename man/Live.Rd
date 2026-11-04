\name{Live}
\alias{Live}
\title{Bind an existing R Shiny output and retained chart to the asynchronous update lifecycle.}
\description{Bind an existing R Shiny output and retained chart to the asynchronous update lifecycle.}
\usage{Live(id, session, chart = NULL) }
\arguments{
\item{id}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{session}{Existing Shiny session; isolation and current acknowledgement rules remain authoritative.}
\item{chart}{Existing retained chart or host-specific live handle.}
}
\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}
\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.}
\seealso{\code{Lines}, \code{Update}, \code{TitleStyle}}
