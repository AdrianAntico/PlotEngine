\name{vi_prepare_relationship_frames}
\alias{vi_prepare_relationship_frames}
\alias{vi_relationship_frame}
\title{Resolve supplied relationships within analytical frames}
\usage{
vi_prepare_relationship_frames(nodes, links, source, target)
vi_relationship_frame(x, index)
}
\arguments{
\item{nodes, links}{Containers from \code{vi_prepare_frames}. They must use the
same frame and scenario column names, with matching identity storage/classes.
Nodes use entity keys; links use explicitly supplied relationship keys.}
\item{source, target}{Column names in links corresponding, in order, to node key
columns. Endpoint tuples resolve against nodes in the same scenario/time frame.}
\item{x}{A \code{vi_relationship_frames} container.}
\item{index}{One-based position in the nodes' first-occurrence frame order.}
}
\description{Preserves supplied nodes, links, values and separate metadata while
mapping endpoints for native graph consumers. No probabilities, transitions,
layouts, statistics, missing nodes or future states are calculated.}
\details{Each input container is captured once for ownership isolation. Indexes
are built once; retrieval materializes only the requested node/link rows. Node
frames without relationships return an empty link table. A relationship frame
without nodes, or an endpoint absent in that frame, refuses ambiguous rendering;
an entity present only in another frame is not implicitly inserted. Self-links,
parallel relationships with distinct keys, supplied weights and cycles are kept.
Origins and scenario identities retain the supplied frame contracts. There is no
branch alignment, interpolation or state-kind inference. Keep containers intact;
recreate them after changing data or identity mappings.
Metadata references are local to each returned prepared envelope. In the mapping,
source/target references address \code{links}; node_keys address \code{nodes}.
Local source_index/target_index are zero-based positions in the selected node
table. Persistent source_entity_index/target_entity_index and
relationship_entity_index use their original frame-container identity spaces;
cross-container persistence requires the same explicit registries.
This is a data structure, not a chart constructor or playback mechanism.}
\value{Preparation returns a \code{vi_relationship_frames} container. Retrieval
returns separate isolated \code{nodes} and \code{links} prepared envelopes,
a typed \code{frame_key} and endpoint/identity \code{mapping}. Empty link frames
retain their common metadata and have empty mapping vectors.}
\examples{
n <- data.frame(time=c(1,1,3,3), id=c("a","b","b","a"), value=c(2,4,5,3))
e <- data.frame(time=c(1,3), edge=c("ab","ab"), from=c("a","a"),
                to=c("b","b"), supplied_weight=c(.25,.75))
nodes <- vi_prepare_frames(n, "time", "id")
links <- vi_prepare_frames(e, "time", "edge")
network <- vi_prepare_relationship_frames(nodes, links, "from", "to")
state <- vi_relationship_frame(network, 2)
state$mapping$source_index # 1: a is the second supplied node in this frame
state$links$data$supplied_weight
}
