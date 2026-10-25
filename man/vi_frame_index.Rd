\name{vi_frame_index}
\alias{vi_frame_index}
\title{Find supplied frames by exact time and scenario keys}
\usage{vi_frame_index(x, frame_key)}
\arguments{
\item{x}{A supplied frame or relationship-frame container. Relationship frames
use their node frame registry.}
\item{frame_key}{A data.frame or data.table with the frame and all scenario key
columns. Storage and classes must match the registry. Other columns are ignored.}}
\description{Resolves supplied frame identity without materializing observations.
Use the resulting one-based positions with existing frame getters, navigation,
or coordinated updates. No nearest-time lookup, interpolation or state inference
is performed.}
\details{Results follow query row order, including repeated queries. Missing
values are literal tuple members. Unknown tuples and mismatched key types are
explicit errors. An empty query returns integer(0). An explicitly registered
empty state is a known frame and resolves normally. Inputs are not mutated.}
\value{A plain integer vector of one-based frame positions.}
\examples{
d <- data.frame(branch = c("base", "alternative"), time = c(0, 2.5),
                id = "a", value = c(4, 7))
registry <- data.frame(branch = c("base", "base", "alternative"),
                       time = c(0, 1.25, 2.5))
frames <- vi_prepare_frames(d, "time", "id", scenario = "branch",
                            frame_registry = registry)
i <- vi_frame_index(frames, data.frame(branch = c("alternative", "base"),
                                      time = c(2.5, 1.25)))
i
vi_frame_data(frames, i[2])$data # known empty state
}
