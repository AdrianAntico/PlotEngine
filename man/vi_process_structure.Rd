\name{vi_process_structure}
\alias{vi_process_structure}
\title{Annotate supplied process relationships and nested groups}
\usage{
vi_process_structure(x, node_type = NULL, node_label = NULL,
  relationship_type = NULL, group = NULL, groups = NULL,
  group_id = "id", parent = "parent", metadata = list())
}
\arguments{
\item{x}{A container from \code{vi_prepare_relationship_frames}.}
\item{node_type, node_label}{Optional node columns containing supplied semantic
roles and display labels. No role vocabulary is imposed or inferred.}
\item{relationship_type}{Optional link column describing supplied relationships.}
\item{group}{Optional node column of immediate group membership; NA is ungrouped.
Membership can differ across supplied frames/scenarios.}
\item{groups}{Optional tabular group registry, in supplied order, retained with
all its labels/metadata columns. Group definitions are common to all frames.}
\item{group_id}{One unique nonmissing group identity column.}
\item{parent}{One parent-group identity column; NA denotes a root. NULL permits
a flat registry. Parent/membership storage and classes must match group IDs.}
\item{metadata}{Named list of supplied process-level metadata/provenance.}
}
\description{Adds semantic references and optional group nesting to the existing
supplied relationship-frame structure. It does not infer a workflow from code or
compute analytical stages, estimates, topology, layout or future states.}
\details{The graph is captured once for ownership isolation. Only group identity,
membership and nesting are indexed. The existing linear parent traversal checks
group nesting cycles; cycles in the analytical relationship graph remain allowed.
Each node has at most one immediate group, with nested membership represented by
parent links. Multiple relationship types and parallel supplied relationships
remain separate rows with their original identities.
\code{vi_relationship_frame} retains an additive \code{process} field, including
the owned group registry, zero-based \code{parent_index} aligned with group rows,
and \code{node_group_index} aligned with selected node rows. NA indexes denote
roots or ungrouped nodes. Semantic references explicitly address \code{nodes},
\code{links} or \code{groups}. These namespaces are distinct from the local
metadata namespaces inside each prepared node/link envelope.
Stable existing entity indexes remain available for linking selections across
views. No display, interaction or metadata-inspection UI is implemented here.
Group order defines group indexes; use the same registry order across structures
when coordinating them. Recreate annotations after changing indexed data.}
\value{The same \code{vi_relationship_frames} class, with isolated owned data and
an additive \code{process} annotation. Existing relationship mappings are unchanged.}
\examples{
n <- data.frame(t=1, id=c("input","fit","report"),
  role=c("dataset","statistical model","report"), label=c("Data","Model","Report"),
  group=c("analysis","modeling","analysis"))
e <- data.frame(t=1, id=c("data-to-model","model-to-report"),
  from=c("input","fit"), to=c("fit","report"), relation=c("input","output"))
g <- data.frame(id=c("analysis","modeling"), parent=c(NA,"analysis"))
x <- vi_prepare_relationship_frames(vi_prepare_frames(n,"t","id"),
  vi_prepare_frames(e,"t","id"),"from","to")
x <- vi_process_structure(x,"role","label","relation","group",g)
vi_relationship_frame(x,1)$process$node_group_index
}
