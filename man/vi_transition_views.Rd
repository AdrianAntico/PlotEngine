\name{vi_transition_views}
\alias{vi_transition_views}
\title{Explore a Supplied Transition System Across Coordinated Views}
\usage{
vi_transition_views(states, transitions, holding = NULL, populations = NULL,
  focus = NULL, value_label = "Supplied transition value",
  holding_label = "Supplied holding-time value",
  population_label = "Supplied population", time_label = "Supplied time",
  value_limits = NULL, metadata = list(), controls = NULL)
}
\arguments{
\item{states}{Table with unique nonmissing typed id and display label columns, in desired registry order. Duplicate labels are allowed.}
\item{transitions}{Table with from, to and numeric value columns. Keys match the registry storage/classes. Supply at most one record per ordered pair; no aggregation or normalization is inferred.}
\item{holding}{Optional supplied state, duration, value table, with optional scenario column. Values may be owner-supplied density, survival, counts or another declared quantity; label accordingly.}
\item{populations}{Optional supplied state, time, value table, with optional scenario column. Time coordinates are plain numeric and may be irregular. No future observations are generated.}
\item{focus}{Optional single typed registry id. Highlights that matrix row/outgoing network edges and selects that state's holding/population curves. NULL includes all states.}
\item{value_label, holding_label, population_label, time_label}{Explicit display descriptions of supplied quantities.}
\item{value_limits}{Optional matrix color bounds. NULL uses finite supplied value extents for display only.}
\item{metadata}{Owner source/meaning metadata copied into each chart.}
\item{controls}{Existing vi_controls.}
}
\description{Creates a coherent transition-system exploration workflow using existing native heatmap, directed graph and line primitives. All values are supplied: VI does not calculate probabilities, holding distributions or simulated populations.}
\value{An ordinary named list of vi_chart objects: matrix, network, and optional holding/population. Use vi_board for static composition or vi_update_many for public live replacement. No new chart class or analytical graph model.}
\details{Matrix columns are destination states and rows are source states in registry order. Absent pairs remain absent; explicit zeros are retained. Duplicate pairs refuse rather than overplot or aggregate. Network edge width is fixed, not an inferred probability scale. Diagonal transitions remain in the matrix; the graph explicitly omits them and records their input rows in metadata. Curve vertices preserve supplied row order, including irregular time coordinates; connections are visual only. Missing curve values use native gaps, not zero or interpolation. Empty focused observations yield an empty chart with an explicit message. Native graph zoom/drag does not imply general identity-linked selection. The installed example uses public state/scenario selectors to coordinate replacement of all views, preserving identity metadata and chart instances through the existing live bridge.}
\examples{
s <- data.frame(id=c("working","done"),label=c("Working","Done"))
t <- data.frame(from=c("working","working","done"),
  to=c("working","done","done"),value=c(.7,.3,1))
v <- vi_transition_views(s,t,focus="working",value_label="Supplied probability")
vi_board(v,columns=2)
}
