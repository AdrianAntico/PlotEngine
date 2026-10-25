\name{vi_scientific_geometry}
\alias{vi_vector_field}
\alias{vi_contour_geometry}
\title{Visualize Supplied Vector Fields and Joint Contour Geometry}
\usage{
vi_vector_field(data, x, y, xend, yend, id = NULL, title = NULL,
  x_label = x, y_label = y, color = "#1d4e89", width = 1.5,
  arrow_size = 8, xlim = NULL, ylim = NULL, native = list(),
  controls = NULL, metadata = list())
vi_contour_geometry(data, x, y, path, level, title = NULL,
  x_label = x, y_label = y,
  colors = c("#1d4e89", "#e07a2f", "#0e8f7a", "#6b46c1"),
  width = 2, xlim = NULL, ylim = NULL, native = list(),
  controls = NULL, metadata = list(), points = NULL, point_x = x,
  point_y = y, point_id = NULL, kind = NULL, point_size = 5,
  point_color = "#475569")
}
\arguments{
\item{data}{A supplied data.frame/data.table or prepared envelope.}
\item{x, y, xend, yend}{Plain numeric coordinate column names. Vectors use supplied start and end coordinates, never estimated derivatives.}
\item{id}{Optional supplied vector identity column retained in metadata and displayed as the item name.}
\item{path}{One or more typed columns identifying each supplied contour path within its level.}
\item{level}{A separate supplied contour-level or interval label column. No probability interpretation is inferred.}
\item{title, x_label, y_label}{Display text.}
\item{color, colors, width, arrow_size}{Native display styling.}
\item{xlim, ylim}{Optional display bounds. NULL uses supplied coordinate extents; no normalization.}
\item{native}{Named native ECharts option overrides, merged as explicit native option replacements.}
\item{controls}{Existing vi_controls value.}
\item{points}{Optional supplied point table or existing prepared object overlaid without pairing or containment inference.}
\item{point_x,point_y,point_id}{Point coordinate columns and optional supplied identity.}
\item{kind}{Optional description attached to supplied level labels; no mass or coverage interpretation is inferred.}
\item{point_size,point_color}{Native point styling.}
\item{metadata}{Upstream metadata for raw tables. Prepared envelopes retain their metadata.}
}
\description{Creates native vi_chart objects for directed scientific fields and supplied multivariate contour paths. Render with vi_render. These adapters do not fit models, compute contours, estimate probabilities, integrate trajectories, or generate analytical states.}
\details{Vector endpoints retain source order. Contours group by typed level/path tuples and preserve vertex order; repeat the first vertex explicitly if closure is intended. Multiple disconnected paths at the same level remain separate. Lines between vertices are visual connections, not supplied intermediate states. Missing coordinates refuse rather than becoming zero or silently joining across a gap; provide separate complete paths. Nonfinite wire values retain the renderer's refusal. Metadata and row mappings are retained on the generic chart metadata field. Native overrides are deliberate caller changes; they can replace supplied geometry. Examples in inst/examples/scientific-geometry.R include exported supplied fixtures, save/reopen, phase-trajectory overlays and joint credible contours.}
\value{A native vi_chart with supplied metadata and geometry-to-input mappings. No separate scientific chart class or compiler.}
\examples{
v <- data.frame(id=c("a","b"),x=c(0,1),y=c(0,1),xe=c(.5,1.2),ye=c(.2,.6))
w <- vi_render(vi_vector_field(v,"x","y","xe","ye",id="id"))
c <- data.frame(path=c(1,1,1,1),level="supplied boundary",
  x=c(0,1,.5,0),y=c(0,0,1,0))
vi_render(vi_contour_geometry(c,"x","y","path","level"))
}
