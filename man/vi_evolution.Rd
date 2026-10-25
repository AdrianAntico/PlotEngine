\name{vi_evolution}
\alias{vi_evolution}\alias{vi_bind_frames}\alias{vi_seek}\alias{vi_play}\alias{vi_pause}
\title{Navigate and play supplied analytical frames}
\usage{
vi_evolution(chart, frames, index = 1L, labels = NULL, interval = 1000,
  loop = FALSE, autoplay = FALSE, show_controls = TRUE, playback_group = NULL,
  transport = "auto", width = NULL, height = NULL, elementId = NULL)
vi_bind_frames(proxy, frames, chart = NULL, index = 1L, labels = NULL,
  interval = 1000, loop = FALSE, autoplay = FALSE, show_controls = TRUE,
  playback_group = NULL, transport = "auto")
vi_seek(proxy, index = NULL, frame_key = NULL)
vi_play(proxy, interval = NULL, loop = NULL)
vi_pause(proxy)
}
\arguments{
\item{chart}{Retained chart or process scene.}
\item{frames}{Existing supplied or relationship/process frames.}
\item{index}{One-based supplied frame position.}
\item{labels}{Optional readable label per registered frame.}
\item{interval}{Playback milliseconds, at least16.}
\item{loop, autoplay, show_controls}{Logical playback and keyboard-control settings.}
\item{playback_group}{Shared playback name; views align typed frame keys, not row positions.}
\item{transport}{auto, columns or rows.}
\item{width, height, elementId}{Standard widget placement.}
\item{proxy}{A VI proxy; optional frames in vi_proxy synchronize R templates lazily.}
\item{frame_key}{One exact supplied key table, instead of index.}
}
\description{Uses existing native options, metadata and live updates. Playback selects supplied states only, including registered empty states; no interpolation or scientific inference.}
\value{vi_evolution returns a normal htmlwidget; Shiny commands return their proxy invisibly. Observe vi_state for actual browser application and playback state.}
\details{Frame options are preloaded. Common renderer controls are shared; no historical playback cache is accumulated. Presentation is captured at registration; rebind to change every frame. Explicit motion defaults are off. Use public JavaScript registerFrames, seek, play, pause and frameState for external consumers.}
