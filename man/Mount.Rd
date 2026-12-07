\name{Mount}
\alias{Mount}
\title{Build a host-page mount record}
\description{
Return the record a host page passes to \code{VIR.mount}. The chart is mounted
in the host document. \code{Export} remains the standalone htmlwidget page.
}
\usage{Mount(chart, options_only = FALSE)}
\arguments{
\item{options_only}{If TRUE, return the list of mounted options in leaf order, including supplied datasets.}
\item{chart}{A retained chart, PlotEngine widget, board, tabs, sections, or layout.}
}
\value{
A list of class \code{vi_mount}. \code{markup} is host HTML. \code{charts}
holds one payload per leaf. \code{json} is the same record without the
\code{json} field, using the widget numeric contract.
}
\details{
Ordinary arguments keep short names. Load \code{Assets(path)} first. Insert
\code{markup}, call \code{VIR.install(host)}, then
\code{VIR.mount(element, chart)} for each leaf. A later edit calls
\code{VIR.apply} with \code{op="chart"} and the value from
\code{Mount(Update(...))}. The supplied data.table is not copied. Toolbox,
zoom, selection, theme, playback, and the resize frame stay available. A host
that sets \code{data-vi-sizing="host"} or \code{data-vi-resize="off"} fills
that box without a handle.
}
\seealso{\code{Assets}, \code{Export}, \code{Update}, \code{Display}}
