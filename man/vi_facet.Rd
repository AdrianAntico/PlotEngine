\name{vi_facet}
\alias{vi_facet}
\title{Generate comparable supplied-data chart panels}
\usage{vi_facet(chart, by, columns = NULL,
 scales = c("fixed", "free", "free_x", "free_y"), height = "360px",
 titles = NULL, link = NULL, transport = "auto", gap = "16px", data = NULL, metadata = list(),
 link_mode = c("all", "selection"))}
\arguments{
\item{link_mode}{all shares native positional actions and supplied-identity selection. selection shares only identities, suitable for differently ordered or differently coordinated tables.}
\item{chart}{A retained ordinary/grouped Cartesian chart or R builder receiving one owned supplied partition and returning a normal retained/native VI chart.}
\item{by}{Supplied primary-table facet columns; typed tuples identify panels.}
\item{data}{Supplied table or prepared envelope when chart is a function.}
\item{metadata}{Optional supplied metadata for raw input.}
\item{columns}{Optional board column count.}
\item{scales}{fixed, free, free_x or free_y. Explicit native and typed bounds retain priority.}
\item{height, gap}{Existing board CSS panel height and spacing.}
\item{titles}{Optional readable title per observed facet.}
\item{link}{Optional existing board interaction group.}
\item{transport}{auto, columns or callback-compatible rows.}
}
\description{Partitions supplied rows with the owned typed data helper and renders normal charts on the existing board. No estimates, aggregation or normalization are performed. Fixed display ranges include supplied interval endpoints and explicit signed-stack extents; scientific values remain unchanged.}
\details{First-occurrence panel order and within-panel row order are preserved. Known frame source/identity rows are remapped by the owned partition helper. Native NULL, clear, replacement, callbacks and explicit bounds keep their configuration priority. Unsupported relational/row-indexed geometry and missing facet keys refuse rather than silently drop observations. Only observed facet groups are created. Function builders permit direct plotting without a global preparation envelope or an otherwise ambiguous unpartitioned chart. Native builders use scales="free" and retain their explicit native axis settings.}
\value{An ordinary vi_board. facets$keys and facets$ids retain typed panel identities; facets$charts is a named list of ordinary native VI charts suitable for vi_update_many. Align live outputs by those identities when panel order changes. Customize the source chart before faceting.}
