\name{JS}
\alias{JS}
\title{Construct explicitly authorized native JavaScript; ordinary strings are never executed.}
\description{Construct explicitly authorized native JavaScript; ordinary strings are never executed.}
\usage{JS(code) }
\arguments{
\item{code}{Caller-authored JavaScript expression requiring explicit Trust permission.}
}
\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}
\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.}
\seealso{\code{Lines}, \code{Update}, \code{TitleStyle}}
