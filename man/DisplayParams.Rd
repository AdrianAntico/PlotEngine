\name{DisplayParams}
\alias{DisplayParams}
\alias{DisplayBreakpointParams}
\alias{DisplayAspectParams}
\title{Typed grouped-chart display configuration}
\description{Configure display inside a supported chart constructor using a named, validated value. Standalone Display composes charts that already exist. No observations are estimated or aggregated.}
\usage{
DisplayParams(type="single", columns=NULL, layout=NULL, widths=NULL,
  breakpoints=NULL, ids=NULL, gap=NULL, min_column=NULL, row_height=NULL,
  aspects=NULL, height=NULL, label=NULL)
DisplayBreakpointParams(max_width, layout)
DisplayAspectParams(id, ratio)
}
\arguments{
\item{type}{single keeps grouped series on one chart where supported; grid creates independent panels; tabs and sections create alternate arrangements.}
\item{columns}{Positive grid column count; omitted uses existing automatic sizing.}
\item{layout}{Character vector of rectangular panel-id row strings; a dot is an empty cell.}
\item{widths}{Positive relative grid column weights, matching the diagram.}
\item{breakpoints}{DisplayBreakpointParams value or list of those values. Raw named configuration lists refuse.}
\item{ids}{Unique letter-led stable panel ids; defaults derive from group values.}
\item{gap,min_column,row_height}{Finite grid pixel dimensions.}
\item{aspects}{DisplayAspectParams value or list of those values. Ratios affect panel space, not scientific coordinates.}
\item{height}{Positive panel pixels, px string, or auto.}
\item{label}{Nonempty accessible tab-strip name; supported only by tabs.}
\item{max_width}{Integer maximum container width in 240--10000 pixels.}
\item{id}{Stable panel id receiving an aspect constraint.}
\item{ratio}{Positive width/height ratio.}
}
\details{Spatial fields require grid. single accepts no panel sizing. Omission inherits existing layout defaults. Unknown arguments, invalid types, unsupported family partitioning and incompatible combinations refuse. Constructor configuration uses DisplayParams=DisplayParams(...); display strings/lists are obsolete. Native scientific layouts, standalone Display, and Update remain their existing independent operations.}
\value{A detached typed host configuration, resolved by the existing grouping/display engine.}
\examples{
d <- data.table::data.table(x=rep(1:2,2), y=c(1,2,3,4), g=rep(c("a","b"),each=2))
chart <- Areas(data=d, x="x", y="y", group="g",
  DisplayParams=DisplayParams(type="grid", columns=1, gap=12))
}
