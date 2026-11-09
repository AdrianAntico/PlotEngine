\name{Discover}
\alias{Discover}
\title{Discover exported families or one constructor}
\description{
\code{Discover()} lists chart families, operations and themes.
\code{Discover("Lines")} returns that constructor's parameter names, required names, data roles and one example.
}
\usage{Discover(name = NULL)}
\arguments{
\item{name}{Optional exported constructor or operation. Omit it for the index.}
}
\value{A list. The index contains families, operations, themes and an example call. A named call contains parameters, required, roles and example.}
\details{
This is the current discovery operation. It reads the exported public API and does not return documentation pages.
}
\seealso{\code{Lines}, \code{Update}, \code{Save}, \code{Open}, \code{Export}, \code{Display}}
