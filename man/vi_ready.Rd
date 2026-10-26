\name{vi_ready}
\alias{vi_ready}
\title{Check actual browser acknowledgement of the latest request}
\usage{vi_ready(proxy)}
\arguments{\item{proxy}{A vi_proxy; receipt reads are reactive in Shiny.}}
\value{FALSE while queued, refused or failed; TRUE after model/binding acknowledgement.}
\description{Uses vi_state() and existing request/collection identities, including linked-player receipts. It does not claim animation completion, analytical correctness or full multi-output atomicity.}
