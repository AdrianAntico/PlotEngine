\name{vi_selection}
\alias{vi_selection}
\title{Link Cartesian charts by supplied entity identities}
\usage{vi_selection(chart, keys = NULL, kind = c("node", "relationship"),
  mode = c("multiple", "single", "none"), scope = c("row", "entity"))}
\arguments{
\item{chart}{A retained ordinary/grouped Cartesian chart or process scene.}
\item{keys}{Identity column names, including composite keys.}
\item{kind}{Entity role shared with process scenes.}
\item{mode}{Multiple, single or disabled selection.}
\item{scope}{row requires unique row identities; entity allows repeated supplied identities and selects all their marks.}
}
\description{Adds typed identity mapping without row-object transport. Labels and row order do not define identity. Repeated entity selection is explicit. Direct primary-table series can share selection with grouped marks and process scenes; interval connection glyphs are not entity marks.}
\value{A retained chart; use vi_widget or vi_update to render it.}
