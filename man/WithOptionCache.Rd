\name{WithOptionCache}
\alias{WithOptionCache}
\title{Reuse identical native option resolutions during a publication}
\usage{WithOptionCache(expr)}
\arguments{\item{expr}{An R expression that builds or inspects plots.}}
\description{Reuses exact, value-semantic native option resolutions while the expression runs. Updates with different data or settings evaluate independently. Cached snapshots are bounded and discarded when execution returns or raises an error.}
\value{The value of the expression.}
