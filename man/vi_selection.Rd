\name{vi_selection}
\alias{vi_selection}
\title{Link ordinary charts by supplied entity identities}
\usage{vi_selection(chart, keys = NULL, kind = c("node", "relationship"), mode = c("multiple", "single", "none"))}
\arguments{\item{chart}{A retained ungrouped Cartesian chart or process scene.}\item{keys}{Identity column names, including composite keys.}\item{kind}{Entity role shared with process scenes.}\item{mode}{Multiple, single or disabled selection.}}
\description{Adds typed identity mapping without row-object transport. Labels and row order do not define identity. Structural uniqueness is required.}
\value{A retained chart; use vi_widget or vi_update to render it.}
