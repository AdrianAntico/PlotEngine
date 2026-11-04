\name{Render}
\alias{Render}
\title{Render a retained chart through the existing R Shiny widget binding.}
\description{Render a retained chart through the existing R Shiny widget binding.}
\usage{Render(expr, env = parent.frame(), quoted = FALSE) }
\arguments{
\item{expr}{Retained chart expression; evaluated by the existing Shiny binding.}
\item{env}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{quoted}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
}
\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}
\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.}
\seealso{\code{Lines}, \code{Update}, \code{TitleStyle}}
