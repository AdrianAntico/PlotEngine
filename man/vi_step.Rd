\name{vi_step}
\alias{vi_step}
\alias{vi_rewind}
\title{Navigate exact supplied states without interpolation}
\usage{
vi_step(proxy, delta = 1L)
vi_rewind(proxy)
}
\arguments{\item{proxy}{A vi_proxy with a paused, in-sync browser acknowledgement.}\item{delta}{A nonzero integer number of supplied states; no wrapping.}}
\description{Steps or rewinds within the acknowledged current scenario using the existing supplied registry. R/Shiny commands are asynchronous: pause and await vi_state before stepping a playing chart. Pending, unknown or changed collections and unsupported boundaries refuse.}
\value{Proxy invisibly. Observe vi_state for application; sending alone is not a paint acknowledgement.}
