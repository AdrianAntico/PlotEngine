\name{vi_edit_view}
\alias{vi_edit_view}
\title{Edit one existing display view without reconstructing other panels}
\usage{vi_edit_view(display, view, ..., frames = NULL)}
\arguments{\item{display}{An existing board, tabs, sections or chart layout.}
\item{view}{One-based leaf index, or a list path of one-based child indices or unique immediate view titles.}
\item{...}{Named vi_customize settings.}
\item{frames}{Optional supplied replacement states for the targeted player.}}
\value{The same display class with only the targeted view revised.}
\description{Uses the ordinary retained chart, frame and presentation lifecycle. Does not capture browser state or apply a live update.}
