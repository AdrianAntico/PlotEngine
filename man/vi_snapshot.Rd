\name{vi_snapshot}
\alias{vi_snapshot}
\title{Capture an acknowledged live scientific player}
\usage{vi_snapshot(x, columns = 2L, linked_selection = TRUE)}
\arguments{
\item{x}{A live \code{vi_proxy} initialized from a retained player, or a nonempty list of proxies.}
\item{columns}{Column count of a captured multi-view board.}
\item{linked_selection}{Add a shared selection link, reusing an existing group. FALSE retains existing links without adding one.}
}
\description{Capture the latest observed paused native paint, exact supplied position, cadence and selected identity roots into an ordinary editable player or board.}
\details{Initialize with \code{vi_proxy("plot", session, chart = player, frames = supplied_frames)}. Pause and observe \code{vi_state()}; use \code{vi_readback()} when a fresh observation is required. Capture refuses unpainted, playing, pending, unknown or mismatched state. This operation does not block R or provide an atomic browser snapshot. Camera, zoom and unretained native edits are not captured. Data-changing/native edits require a fresh supported frame binding. Existing scientific tables, player wire and archive remain authoritative.}
\value{An ordinary editable VI player or board, ready for \code{vi_save()} and \code{vi_open()}.}
\seealso{\code{\link{vi_proxy}}, \code{\link{vi_save}}, \code{\link{vi_evolution}}}
