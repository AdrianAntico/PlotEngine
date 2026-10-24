\name{vi_update_many}
\alias{vi_update_many}
\title{Update coordinated outputs in one preflighted browser batch}
\usage{vi_update_many(proxies, charts = NULL, frames = NULL, index = 1L, preserve = TRUE, reset = FALSE, transport = "auto")}
\arguments{\item{proxies}{Nonempty list of unique output proxies on one Shiny session.}\item{charts}{Optional complete chart per output.}\item{frames}{Shared frame container or one container per output.}\item{index}{One-based index, recycled or one per output.}\item{preserve}{Preserve compatible state and selection identities.}\item{reset}{Explicitly clear interactive state.}\item{transport}{Auto, columns or rows.}}
\description{Builds and serializes all charts before sending. Browser preflight occurs before any mutation; model application runs synchronously with acknowledgement emission deferred until the batch concludes. Each vi_state contains the common batch id and status. Engine failures after mutation report partial application; arbitrary engine/callback side effects are not rollback atomic. Recover with known complete charts.}
\value{Proxies invisibly.}
