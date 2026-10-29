\name{vi_world}
\alias{vi_world}
\title{Construct an editable linked world from supplied scientific states}
\usage{vi_world(data, ..., time, keys, scenario = NULL, columns = 2L,
 interval = 1000, loop = FALSE, autoplay = FALSE, show_controls = TRUE,
 index = 1L, frame_order = "time", playback_group = NULL,
 selection_group = NULL, linked_selection = TRUE, height = 640, metadata = list(), caption = NULL)}
\arguments{
\item{data}{Supplied prepared state table.}
\item{...}{Retained mapped chart templates.}
\item{time, keys, scenario}{Supplied coordinate, persistent identities and branch columns.}
\item{columns, height}{Display layout.}
\item{interval, loop, autoplay, show_controls, index, frame_order}{Existing player settings.}
\item{playback_group, selection_group}{Explicit coordination names or isolated defaults.}
\item{linked_selection}{Link existing supplied identity selection.}
\item{metadata}{Supplied provenance and scientific meaning.}
\item{caption}{Visible scope text in chart subtitles; explicit native overrides win.}}
\value{The existing vi_board containing editable supplied-frame players.}
\description{Uses vi_prepare_frames, vi_evolution, vi_selection and vi_board. No estimation, new rendering model or browser-state capture occurs. Save/open/edit use the ordinary public lifecycle.}
