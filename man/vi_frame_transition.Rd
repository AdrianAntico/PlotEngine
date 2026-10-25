\name{vi_frame_transition}
\alias{vi_frame_transition}
\alias{vi_relationship_transition}
\title{Compact Correspondence Between Supplied States}
\usage{
vi_frame_transition(x, from, to)
vi_relationship_transition(x, from, to)
}
\arguments{
\item{x}{An existing supplied-frame or relationship-frame container, respectively.}
\item{from, to}{One-based positions in the supplied frame registry.}
}
\description{Matches persistent identities between two supplied states without copying observation tables or generating intermediate states.}
\value{For frames, a list with from/to positions, copied frame keys, an entities data.table, the state-kind column name (or NULL), and order. The table contains zero-based persistent entity_index and one-based from_row/to_row positions into the container's prepared data. NA denotes absence. Rows follow the source state, then arrivals in destination order. For relationships, nodes contains that same result and relationships contains link correspondence plus from/to source/target node identity indexes. relationship_state_kind identifies the supplied link state-kind column.}
\details{Indexes are meaningful only against the original container. Values, annotations, units and provenance remain in that container; this compact result is not a standalone analytical dataset. No probabilities, displacements, interpolation, or changed-value classifications are computed. Endpoint changes expose supplied rewiring. Annotated process containers also return from_group_index/to_group_index in nodes$entities, referring to the existing zero-based group registry. NA can mean ungrouped or absent; the row columns distinguish these cases. Nested parent relationships remain in the original process registry. Empty registered states are supported. Caller-owned containers are not modified, and returned tables can be edited independently.}
\examples{
f <- vi_prepare_frames(data.frame(t=c(1,1,3,3),
  id=c("a","b","b","c"), value=1:4), "t", "id")
vi_frame_transition(f, 1, 2)
}
