\name{vi_prepare_frames}
\alias{vi_prepare_frames}
\alias{vi_frame_data}
\title{Index supplied analytical frames without estimating transitions}
\usage{
vi_prepare_frames(data, frame, keys, metadata = list(), scenario = character(),
                  state_kind = NULL, entities = NULL, frame_registry = NULL)
vi_frame_data(x, index)
}
\arguments{
\item{data}{A data.frame or data.table of supplied states.}
\item{frame}{One column identifying supplied frames.}
\item{keys}{Entity identity columns, separate from the frame column.}
\item{scenario}{Optional branch identity columns, separate from frame and entity
columns. Frame identity is the typed tuple of scenario columns and frame value.}
\item{state_kind}{Optional separate column of supplied labels: \code{observed},
\code{simulated}, or \code{visual_interpolation}. These labels are preserved per
row; their scientific truth is not verified. NULL leaves origin unspecified.}
\item{entities}{Optional data.frame or data.table registry of entity key tuples.
Only key columns are retained. Their storage and classes must match the supplied
data. Registry order defines persistent zero-based indexes across containers that
use the same registry; unused entries are retained and unknown identities refuse.
Append new identities to a shared registry to preserve existing indexes.}
\item{metadata}{Common metadata using the prepared-data reference convention.
The name \code{frame} is reserved. Metadata must apply unchanged to each subset;
row-aligned geometry or secondary-table mappings are not partitioned.}
\item{frame_registry}{Optional data.frame or data.table of frame/scenario key
tuples, in the desired frame order. Only those columns are retained, with storage
and classes matching data. Unique registered frames may have no observations;
all supplied rows must map to a registered frame. NULL uses observed tuples in
first-occurrence order, as before. No time points or states are inferred.}
\item{x}{A \code{vi_supplied_frames} object.}
\item{index}{One-based position in supplied registry order, or first-occurrence
frame order when no frame registry is supplied.}
}
\description{Owns one supplied table and indexes typed frame/entity tuples.
Materializes a single frame on request. No aggregation, interpolation, estimation,
state prediction or playback is performed. Supplied analytical validity belongs upstream.}
\details{Frame and entity keys retain their types and supplied registry order
when present, otherwise first-occurrence order.
Rows within each frame retain input order. Missing key values are literal tuple
members. A duplicate frame/entity tuple is refused because its identity mapping is
ambiguous. Absent entities are not filled with zeros or carried forward.
Without a registry, entity indexes are stable only across this container. They
and the returned frame index are zero-based for native consumers;
\code{input_rows} are one-based R positions. No scientific-value scans are added.
The input is copied once, and each extracted frame owns its table and metadata.
The container's indexes are derived: recreate it after changing its data or keys.
Only primary tabular states and common metadata are supported. This helper does
not partition graph links, box outlier mappings or arbitrary row-aligned metadata.
Irregular time coordinates retain their supplied types, precision and order;
there is no regularization, chronological sorting or missing-time insertion.
An explicitly registered empty frame returns a zero-row table with the original
column types and common metadata, its supplied frame key, and empty entity/row
indexes. It is distinct from an unregistered time point. Relationship frames can
use the same registry to represent empty topology without fabricated nodes or links.
Scenario tuples identify independent supplied branches, not a generated branch
tree. State-kind labels may differ between entities in a frame. Purely visual
interpolation is never created by these helpers or relabeled as observation.}
\value{\code{vi_prepare_frames} returns a \code{vi_supplied_frames} list with
\code{prepared} (one owned prepared snapshot), \code{frame}, \code{keys}, typed
\code{frame_keys} and \code{entity_keys} tables, \code{rows} (one-based row indexes
per frame) and a row-aligned zero-based \code{entity_index} vector.
\code{vi_frame_data} returns an independent \code{vi_prepared_data} envelope with
common metadata and \code{metadata$frame} identity mappings.}
\examples{
states <- data.frame(time = c(2, 1, 2, 1), id = c("b", "a", "a", "b"),
                     estimate = c(8, 3, 4, 7), lower = c(6, 1, 2, 5),
                     upper = c(9, 5, 6, 8))
frames <- vi_prepare_frames(states, "time", "id", metadata = list(
  source = list(id = "supplied-state-results"),
  uncertainty = list(list(id = "band", target = vi_ref("estimate"),
    lower = vi_ref("lower"), upper = vi_ref("upper"), kind = "supplied"))))
first <- vi_frame_data(frames, 1)
first$data
first$metadata$frame$entity_index
branched <- data.frame(branch = c("baseline", "alternative", "alternative"),
  time = c(0, 0, 2.75), id = c("a", "a", "b"),
  origin = c("observed", "simulated", "visual_interpolation"), value = c(3, 4, 5))
registry <- data.frame(id = c("a", "b", "not-yet-present"))
frames <- vi_prepare_frames(branched, "time", "id", scenario = "branch",
  state_kind = "origin", entities = registry)
vi_frame_data(frames, 3)$metadata$frame
schedule <- data.frame(time = c(2, 1.5, 1))
frames <- vi_prepare_frames(states, "time", "id", frame_registry = schedule)
vi_frame_data(frames, 2)$data # explicitly supplied empty state
}
