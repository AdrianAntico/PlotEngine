\name{composition-layout}
\alias{vi_relayout}
\alias{vi_layout_inspect}
\alias{Facet}
\title{Named responsive composition and observed facets}
\usage{
vi_relayout(display, layout = NULL, widths = NULL,
  breakpoints = NULL, columns = NULL, aspects = NULL, session = NULL,
  view = NULL, gap = NULL, min_column = NULL, row_height = NULL)
vi_layout_inspect(display, session = NULL)
Facet(chart, by, columns = NULL, height = "400px", ...)
}
\arguments{
\item{session}{Optional existing Shiny session. Live relayout is asynchronous; inspect its native completion receipt.}\item{view}{Optional stable nested board id/path.}\item{gap,min_column,row_height}{Optional numeric pixel placement settings.}\item{display}{Existing named Display or vi_board.}
\item{layout}{Character row diagrams. Repeated names form rectangular spans.}
\item{aspects}{Named width/height ratios for leaf chart viewports; no axis settings change.}
\item{widths}{Positive relative column weights matching the diagram.}
\item{breakpoints}{Named maximum container-pixel widths mapped to full diagrams.}
\item{columns}{Optional maximum automatic column count.}
\item{chart}{Existing retained chart.}
\item{by}{Explicit supplied facet columns.}
\item{height}{Panel height.}
\item{...}{Existing vi_facet arguments.}}
\description{Live placement is available through Python LiveSession.relayout and R vi_relayout with a Shiny session. See docs/MILESTONE-3-LIVE-LAYOUTS.md for receipts and preservation boundaries. Extends existing boards and partitions. Omitted relayout arguments preserve; NULL clears. Phones stack panels in supplied order. No estimator or separate persistence authority.}
\value{A retained vi_board, or a detached inspection list.}
\details{Named Display accepts layout, widths, breakpoints, ids, min_column and row_height. Existing vi_edit_view accepts stable panel ids and paths. Without session, relayout changes only the retained recipe. With session, existing chart instances are resized in place. Facet uses observed partitions and free scales. See docs/MILESTONE-3-LAYOUTS.md.}
