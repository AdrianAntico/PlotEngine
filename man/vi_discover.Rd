\name{vi_discover}
\alias{vi_discover}
\alias{print.vi_discovery}
\title{Discover capabilities through declared analytical intent}
\usage{
vi_discover(intent, limit = 5L, include_unavailable = FALSE)
\method{print}{vi_discovery}(x, ...)
}
\arguments{
\item{intent}{A nonempty analytical question or intent phrase.}
\item{limit}{Maximum number of results, a positive integer.}
\item{include_unavailable}{Include roadmap and deferred catalog records.}
\item{x}{Discovery results.}
\item{...}{Reserved print arguments.}
}
\description{Matches declared phrases and tokens in the authoritative capability catalog. Does not infer scientific meaning or input roles from column names.}
\value{A compact list of capability records with required inputs, constructor-specific shared specifications, workflow references and explicit limitations. Printing returns the input invisibly.}
\details{Templates name example columns and external data references. Modify them explicitly for your supplied inputs and pass them to \code{vi_spec_render}. A workflow-only match is not a standalone constructor. Matching is deterministic lexical retrieval, not a language model or a scientific recommendation. Existing evidence remains bound to its original source.}
\examples{
vi_discover("compare supplied effect intervals")
vi_discover("joint posterior")
}
