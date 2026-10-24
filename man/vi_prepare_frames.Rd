\name{vi_prepare_frames}
\alias{vi_prepare_frames}
\alias{vi_frame_data}
\title{Index supplied analytical frames without estimating transitions}
\usage{
vi_prepare_frames(data, frame, keys, metadata = list())
vi_frame_data(x, index)
}
\arguments{
\item{data}{A data.frame or data.table of supplied states.}
\item{frame}{One column identifying supplied frames.}
\item{keys}{Entity identity columns, separate from the frame column.}
\item{metadata}{Common metadata using the prepared-data reference convention.
The name \code{frame} is reserved. Metadata must apply unchanged to each subset;
row-aligned geometry or secondary-table mappings are not partitioned.}
\item{x}{A \code{vi_supplied_frames} object.}
\item{index}{One-based position in first-occurrence frame order.}
}
\description{Owns one supplied table and indexes typed frame/entity tuples.
Materializes a single frame on request. No aggregation, interpolation, estimation,
state prediction or playback is performed. Supplied analytical validity belongs upstream.}
\details{Frame and entity keys retain their types and first-occurrence order.
Rows within each frame retain input order. Missing key values are literal tuple
members. A duplicate frame/entity tuple is refused because its identity mapping is
ambiguous. Absent entities are not filled with zeros or carried forward.
Entity indexes are stable across this container, not across separately prepared
containers. They and the returned frame index are zero-based for native consumers;
\code{input_rows} are one-based R positions. No scientific-value scans are added.
The input is copied once, and each extracted frame owns its table and metadata.
The container's indexes are derived: recreate it after changing its data or keys.
Only primary tabular states and common metadata are supported. This helper does
not partition graph links, box outlier mappings or arbitrary row-aligned metadata.}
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
}
