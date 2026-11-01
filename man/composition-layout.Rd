\name{composition-layout}
\alias{vi_relayout}
\alias{vi_layout_inspect}
\alias{Facet}
\title{Named responsive composition and observed facets}
\usage{
vi_relayout(display, layout = NULL, widths = NULL,
  breakpoints = NULL, columns = NULL, aspects = NULL)
vi_layout_inspect(display)
Facet(chart, by, columns = NULL, height = "400px", ...)
}
\arguments{
\item{display}{Existing named Display or vi_board.}
\item{layout}{Character row diagrams. Repeated names form rectangular spans.}
\item{aspects}{Named width/height ratios for leaf chart viewports; no axis settings change.}
\item{widths}{Positive relative column weights matching the diagram.}
\item{breakpoints}{Named maximum container-pixel widths mapped to full diagrams.}
\item{columns}{Optional maximum automatic column count.}
\item{chart}{Existing retained chart.}
\item{by}{Explicit supplied facet columns.}
\item{height}{Panel height.}
\item{...}{Existing vi_facet arguments.}}
\description{Extends existing boards and partitions. Omitted relayout arguments preserve; NULL clears. Phones stack panels in supplied order. No estimator or separate persistence authority.}
\value{A retained vi_board, or a detached inspection list.}
\details{Named Display accepts layout, widths, breakpoints, ids, min_column and row_height. Existing vi_edit_view accepts stable panel ids and paths. Retained relayout does not imply live DOM restructuring. Facet uses observed partitions and free scales. See docs/MILESTONE-3-LAYOUTS.md.}
