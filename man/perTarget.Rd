\name{perTarget}
\alias{perTarget}
\title{Explicit target assignments for native array or object values}
\description{Disambiguate values whose native ECharts meaning is an array or object. Use only inside a multiple-target \code{series(target=c(...))} configuration.}
\usage{perTarget(values)}
\arguments{\item{values}{A complete positional vector/list, or a selectively named vector/list of native values. Names must exactly match declared targets. A named list entry containing NULL explicitly clears that target alone.}}
\details{Ordinary native arrays retain their meaning. For example symbolSize=c(8,12) is one two-dimensional size broadcast to selected series; symbolSize=perTarget(values=list(c(8,12),c(9,13))) assigns distinct native sizes to two targets. No recycling, inferred values or observation scans occur. Omitted targets inherit. Unknown or duplicated names refuse. Native field validity and family applicability remain enforced.}
\value{An immutable by-value target assignment, resolved before native update admission.}
\seealso{\code{series},\code{Update},\code{lineStyle}}
