\name{Display}
\alias{Display}
\title{Compose independent retained charts with stable identities, responsive placement and nesting.}
\description{Compose independent retained charts with stable identities, responsive placement and nesting.}
\usage{Display(charts, columns = NULL, layout = NULL, widths = NULL, breakpoints = NULL,
    ids = NULL, gap = 18, min_column = 280, row_height = 220, aspects = NULL, theme = NULL,
    height = "auto", kind = c("board", "tabs", "sections"), titles = NULL, link_by = NULL, link_aggregate = NULL, link_selection = "single", link_marks = NULL) }
\arguments{
\item{charts}{A list of charts, nested displays, or native objects from TableEngine, TextEngine and DiagramEngine.
Each companion uses its own installed renderer and theme. Diagrams open in reader mode.
Use HTML export for mixed displays. Readers need only a browser.}
\item{columns}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{layout}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{widths}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{breakpoints}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{ids}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{gap}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{min_column}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{row_height}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{aspects}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{theme}{Built-in theme name or immutable Theme value.}
\item{height}{Existing native panel/host size. Scientific geometry is not distorted to fill space.}
\item{kind}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
\item{link_marks}{Optional list with one slot per plot, excluding companion panels. Use NULL for automatic matching or list(Store=labels) with one text key per mark in series order.}
\item{link_selection}{Use "multiple" to toggle categories independently. The first chart for each field keeps all categories and, with aggregation, applies filters on the other fields. Click the axis label to select an empty category. The default is "single".}
\item{link_aggregate}{Recompute each category from filtered rows with sum, count, mean, min or max. Omit to retain authored totals for matching categories.}
\item{link_by}{One or more text columns (many table rows per chart category) shared by one TableEngine table and the chart datasets. Filtering updates the display. Clicking a mark toggles its key filter.}
\item{titles}{Explicit host, representation or supplied-state option. Uses the existing lifecycle; omission preserves its documented default.}
}
\value{An existing retained representation, file receipt or host-specific live result. Only actual native rendering establishes browser completion.}
\details{PlotEngine preserves supplied scientific values, identities, explicit native intent and callback admission. R live operations are asynchronous. Save/reopen does not grant execution permission.

Responsive breakpoint/aspect configuration uses matching DisplayBreakpointParams / DisplayAspectParams values or ComponentsParams. World supplied-column guides use GuideParams. Anonymous configuration lists refuse.}
\seealso{\code{Lines}, \code{Update}, \code{TitleStyle}}
