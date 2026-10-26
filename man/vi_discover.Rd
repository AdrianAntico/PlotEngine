\name{vi_discover}
\alias{vi_discover}
\alias{print.vi_discovery}
\title{Discover capabilities through declared analytical intent}
\usage{
vi_discover(intent = NULL, limit = 5L, include_unavailable = FALSE,
  compact = FALSE, roles = NULL, interactions = NULL,
  executable = FALSE, input_kind = NULL, data_refs = NULL)
\method{print}{vi_discovery}(x, ...)
}
\arguments{
\item{intent}{A nonempty analytical intent, or NULL for a compact start guide.}
\item{limit}{Maximum number of results, a positive integer.}
\item{include_unavailable}{Include roadmap and deferred catalog records.}
\item{compact}{Return small executable cards; full discovery descriptions remain the default.}
\item{roles}{Explicit available primary constructor mapping-role names or declared per-route aliases, not observed column names. All required roles must be available. Returned minimal specifications retain their original mapping names. NULL does not filter.}
\item{interactions}{Required declared interaction IDs: tooltip, multi_view, supplied_frames or identity_selection. Unknown IDs refuse explicitly.}
\item{executable}{Require an implemented shared-spec constructor.}
\item{input_kind}{Explicit primary representation: table, prepared_distribution, prepared_network, prepared_hierarchy or prepared_process. Does not inspect or transform inputs.}
\item{data_refs}{Optional names of available external datasets. Templates are filtered by exact reference names, including nested object references; inputs are never inspected. NULL leaves references unfiltered.}
\item{x}{Discovery results.}
\item{...}{Reserved print arguments.}
}
\description{Matches declared phrases and tokens in the authoritative capability catalog. Does not infer scientific meaning or input roles from column names.}
\value{With no intent, a small named start guide. Otherwise a compact list of capability records with required inputs, constructor-specific shared specifications, workflow references and explicit limitations. Printing returns the input invisibly.}
\details{Templates name example columns and external data references. Modify them explicitly for your supplied inputs and pass them to \code{vi_spec_render}. A workflow-only match is not a standalone constructor. Related capability IDs describe declared complementary views; discovery does not automatically expand or infer analytical relationships. Compatibility filters narrow constructors, while external state/identity requirements remain explicit. Matching is deterministic lexical retrieval, not a language model or a scientific recommendation. Existing evidence remains bound to its original source.}
\examples{
vi_discover()
vi_discover("compare supplied effect intervals")
vi_discover("joint posterior")
}
