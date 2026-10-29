\name{vi_evolution}
\alias{vi_evolution}\alias{vi_bind_frames}\alias{vi_seek}\alias{vi_play}\alias{vi_pause}
\title{Navigate and play supplied analytical frames}
\usage{
vi_evolution(chart, frames = NULL, index = 1L, labels = NULL, interval = 1000,
  loop = FALSE, autoplay = FALSE, show_controls = TRUE, playback_group = NULL,
  transport = "auto", width = NULL, height = NULL, elementId = NULL,
  navigation = "auto", frame_order = "time",
  time = NULL, keys = NULL, scenario = NULL, frame_registry = NULL, metadata = list(), guide = NULL)
vi_bind_frames(proxy, frames, chart = NULL, index = 1L, labels = NULL,
  interval = 1000, loop = FALSE, autoplay = FALSE, show_controls = TRUE,
  playback_group = NULL, transport = "auto",
  navigation = "auto", frame_order = "time",
  time = NULL, keys = NULL, scenario = NULL, frame_registry = NULL, metadata = list(), guide = NULL)
vi_seek(proxy, index = NULL, frame_key = NULL, time = NULL, scenario = NULL)
vi_play(proxy, interval = NULL, loop = NULL)
vi_pause(proxy)
}
\arguments{
\item{guide}{Optional named list mapping heading/text to prepared character columns and xlim/ylim to two prepared numeric columns. Optional point names three prepared columns: numeric x, numeric y, and literal text, for a reversible Cartesian annotation. A fully missing triple omits the cue; partial or nonfinite coordinates refuse. Only the first supplied observation in each state provides presentation cues. Cues rewind with supplied states; no scientific results or temporal interpolation are calculated. Explanatory text fits the current panel width unless an explicit native subtextStyle width is supplied. Explicit native customization remains available.}

\item{keys}{Identity column names for a raw table.}
\item{frame_registry}{Optional explicit raw-table registry, including empty supplied states.}
\item{metadata}{Optional supplied raw-table metadata. Role arguments must be omitted for existing frame containers.}
\item{chart}{Existing player/display for editing, retained chart/process scene, or a deterministic function receiving one existing selected supplied frame and returning a normal vi_visualization or vi_chart.}
\item{frames}{NULL for timing-only edits, replacement supplied states for saved players, or existing supplied or relationship/process frames, or a raw supplied table with named roles.}
\item{index}{One-based supplied frame position.}
\item{labels}{Optional readable label per registered frame.}
\item{interval}{Playback milliseconds, at least16.}
\item{loop, autoplay, show_controls}{Logical playback and keyboard-control settings.}
\item{playback_group}{Shared playback name; views align typed frame keys, not row positions.}
\item{transport}{auto, columns or rows.}
\item{navigation}{auto provides scenario-scoped time navigation; frames retains a flat frame list.}
\item{frame_order}{time orders the supplied time keys within each scenario; supplied keeps registry order.}
\item{width, height, elementId}{Standard widget placement.}
\item{proxy}{A VI proxy; optional frames in vi_proxy synchronize R templates lazily.}
\item{frame_key}{One exact supplied key table, instead of index.}
\item{time}{For raw-table construction/binding, the supplied time column name. In vi_seek, one exact supplied time value retaining its R storage and class.}
\item{scenario}{For raw-table construction/binding, optional supplied scenario column names. In vi_seek, one value for a single scenario role, or a named list of supplied scenario values. Omitted roles use the acknowledged browser frame. Await its receipt before partial-key commands; unavailable exact keys are refused.}
}
\description{Uses existing native options, metadata and live updates. Playback selects supplied states only, including registered empty states; no interpolation or scientific inference.}
\value{vi_evolution returns a normal htmlwidget; Shiny commands return their proxy invisibly. Observe vi_state for actual browser application and playback state.}
\details{For Shiny \code{vi_bind_frames}, the default \code{index=1} starts at the first supplied state. Set
\code{index=NULL} to preserve the last acknowledged paused, genuinely painted
typed state in a replacement registry. Await pending sends. An absent state
refuses before admission; choose an explicit index to recover. This is last
observed readback, not an atomic browser capture.

Reopened players can be edited with the same call: \code{vi_evolution(player, interval=500)} changes timing; \code{vi_evolution(player, revised_data)} inherits the saved mappings and unchanged settings. When replacement frames are supplied without an explicit index, the retained typed supplied frame key is preserved even when its registry ordinal changes. If that key is absent, VI_UPDATE_POSITION refuses; supply index explicitly to choose a caller-declared state. Raw tables retain the recipe frame_registry unless explicitly replaced, including deliberately declared empty states. This does not capture a moving browser or choose a nearest state. Static panels in displays remain unchanged. Mapped players retain only a first-frame chart and compact role facts, not a second full observation collection. Process-player replacements use existing supplied node/relationship frame structures, preserving topology and scientific semantics. Legacy or function-built players support timing edits but need the original chart recipe for data replacement. Authored initial index edits do not capture the current live browser position. These are retained edits; explicitly update a live consumer to apply them. Scenario changes retain an exactly matching supplied time when available; otherwise they choose the first supplied state in the selected scenario. Playback and stepping stay within that scenario. Irregular times are shown exactly as supplied; interval controls display cadence, without interpolating states or implying proportional elapsed time. Function builders run in R once per registered frame during vi_evolution construction; no R function is evaluated in the browser. Keep their captured presentation settings stable while bound; rebind after changing them. A native chart without supplied metadata retains unknown metadata status. Frame options are preloaded. Common renderer controls are shared; no historical playback cache is accumulated. Supported presentation edits use compact overlays on the registered collection; structural edits retain the complete rebinding path. Explicit motion defaults are off. Reduced-motion preferences suppress autoplay and pause active playback when enabled; explicit Play remains available. Replacing frame controls retains focus on the corresponding control when available. Use public JavaScript registerFrames, seek, play, pause and frameState for external consumers.}
