# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# One supplied scenario/time state drives six views.
# The tables are built here. The charts draw those rows.
# This example explicitly opts into visual-only matched-vertex motion.
# During a glide, native model/callback coordinates may be transient paint,
# so that mode is not qualified for supplied-value readback. Ordinary charts snap.
# The frame option remains the supplied coordinates.
library(PlotEngine)
library(data.table)

registry <- data.table(
  scenario = rep(c("baseline", "alternative"), each = 3),
  time = as.integer(rep(1:3, 2))
)
labels <- c(
  "Baseline, time 1", "Baseline, time 2", "Baseline, time 3",
  "Alternative, time 1", "Alternative, time 2", "Alternative, time 3"
)
play <- function(chart, frames, id, show_controls = FALSE) {
  vi_evolution(
    chart, frames, labels = labels, interval = 2000, loop = FALSE, autoplay = FALSE,
    show_controls = show_controls, playback_group = "supplied-motion", elementId = id
  )
}
# 2000 ms leaves the 1500 ms vertex glide time to finish on the committed frame.

xs <- seq(-2, 2, length.out = 17)
ys <- seq(-2, 2, length.out = 17)
peaks <- data.table(
  scenario = rep(c("baseline", "alternative"), each = 3),
  time = as.integer(rep(1:3, 2)),
  cx = c(0, 0.7, -0.45, -0.85, -0.15, 0.55),
  cy = c(0, -0.5, 0.65, 0.4, -0.7, 0.2),
  spread = c(0.9, 0.55, 0.72, 0.62, 0.42, 0.95),
  height = c(1, 0.88, 0.74, 0.8, 1.05, 0.66)
)
surface_dt <- CJ(
  scenario = c("baseline", "alternative"), time = 1:3,
  ix = seq_along(xs), iy = seq_along(ys), sorted = FALSE
)
surface_dt[, time := as.integer(time)]
surface_dt[, `:=`(x = xs[ix], y = ys[iy])]
surface_dt <- peaks[surface_dt, on = c("scenario", "time")]
surface_dt[, z := height * exp(-((x - cx)^2 + (y - cy)^2) / spread)]
surface_frames <- vi_prepare_frames(
  surface_dt, "time", c("ix", "iy"), scenario = "scenario", frame_registry = registry
)
surface_widget <- play(function(frame) {
  vi_surface_3d(
    frame, "x", "y", "z",
    title = "Supplied density", x_label = "x", y_label = "y", z_label = "Density",
    xlim = c(-2, 2), ylim = c(-2, 2), zlim = c(0, 1.35),
    native = list(viVisualMotion = "matched-vertices",
      visualMap = list(min = 0, max = 1.35),
      grid3D = list(viewControl = list(distance = 168))
    )
  )
}, surface_frames, "motion-surface", TRUE)

gx <- seq(-1.5, 1.5, length.out = 5)
gy <- seq(-1.5, 1.5, length.out = 5)
turns <- data.table(
  scenario = rep(c("baseline", "alternative"), each = 3),
  time = as.integer(rep(1:3, 2)),
  turn = c(0, pi / 2, pi, pi / 5, pi, 1.2),
  rise = c(0, 0.25, 0.5, 0.1, 0.35, 0.15)
)
field <- CJ(
  scenario = c("baseline", "alternative"), time = 1:3,
  ix = seq_along(gx), iy = seq_along(gy), sorted = FALSE
)
field[, time := as.integer(time)]
field[, `:=`(id = paste0("g", ix, "x", iy), x = gx[ix], y = gy[iy], z = 0)]
field[ix == 3L & iy == 3L, id := "mark"]
field <- turns[field, on = c("scenario", "time")]
field[, `:=`(xe = x + 0.5 * cos(turn), ye = y + 0.5 * sin(turn), ze = rise)]
field_frames <- vi_prepare_frames(
  field, "time", "id", scenario = "scenario", frame_registry = registry
)
field_widget <- play(function(frame) {
  vi_vectors_3d(
    frame, "x", "y", "z", "xe", "ye", "ze", id = "id",
    title = "Supplied field", x_label = "x", y_label = "y", z_label = "z",
    xlim = c(-2.4, 2.4), ylim = c(-2.4, 2.4), zlim = c(-2.4, 2.4),
    native = list(viVisualMotion = "matched-vertices", grid3D = list(viewControl = list(distance = 168)))
  )
}, field_frames, "motion-field")

theta <- seq(0, 2 * pi, length.out = 48)
phases <- data.table(
  scenario = rep(c("baseline", "alternative"), each = 3),
  time = as.integer(rep(1:3, 2)),
  phase = c(0, 0.9, 1.6, 0.4, 1.2, 2),
  lift = c(0.2, 0.55, 0.85, 0.15, 0.4, 0.7)
)
path_dt <- CJ(
  scenario = c("baseline", "alternative"), time = 1:3,
  path = c("orbit", "guide"), vertex = seq_along(theta), sorted = FALSE
)
path_dt[, `:=`(time = as.integer(time), vertex = as.integer(vertex))]
path_dt <- phases[path_dt, on = c("scenario", "time")]
path_dt[, radius := fifelse(path == "orbit", 1, 0.55)]
path_dt[, `:=`(
  x = radius * cos(theta[vertex] + phase),
  y = radius * sin(theta[vertex] + phase),
  z = lift * sin(2 * theta[vertex]) + fifelse(path == "guide", 0.15, 0)
)]
path_frames <- vi_prepare_frames(
  path_dt, "time", c("path", "vertex"), scenario = "scenario", frame_registry = registry
)
path_widget <- play(function(frame) {
  vi_path_3d(
    frame, "x", "y", "z", "path",
    title = "Supplied trajectories", x_label = "x", y_label = "y", z_label = "z",
    xlim = c(-1.6, 1.6), ylim = c(-1.6, 1.6), zlim = c(-0.3, 1.15),
    native = list(viVisualMotion = "matched-vertices", grid3D = list(viewControl = list(distance = 168)))
  )
}, path_frames, "motion-path")

states <- c("Rest", "Drift", "Jump", "Return")
nodes <- CJ(
  scenario = c("baseline", "alternative"), time = 1:3, id = states, sorted = FALSE
)
nodes[, time := as.integer(time)]
nodes[, slot := match(id, states)]
nodes[, `:=`(
  width = 108, height = 40, label = id,
  x = 60 + (slot - 1) * 155 + (time - 1) * fifelse(scenario == "baseline", 16, -8),
  y = 88 + (slot %% 2) * 36 + (time - 1) * fifelse(scenario == "alternative", 22, 8)
)]
node_frames <- vi_prepare_frames(
  nodes, "time", "id", scenario = "scenario", frame_registry = registry
)
links <- rbindlist(list(
  data.table(scenario = "baseline", time = 1L, from = c("Rest", "Drift", "Jump"), to = c("Drift", "Jump", "Return")),
  data.table(scenario = "baseline", time = 2L, from = c("Rest", "Drift", "Jump"), to = c("Drift", "Return", "Return")),
  data.table(scenario = "baseline", time = 3L, from = c("Rest", "Drift", "Return"), to = c("Jump", "Jump", "Rest")),
  data.table(scenario = "alternative", time = 1L, from = c("Rest", "Rest", "Jump"), to = c("Jump", "Return", "Return")),
  data.table(scenario = "alternative", time = 2L, from = c("Drift", "Jump", "Return"), to = c("Jump", "Return", "Rest")),
  data.table(scenario = "alternative", time = 3L, from = c("Rest", "Drift", "Jump", "Return"), to = c("Drift", "Rest", "Drift", "Jump"))
))
links[, `:=`(time = as.integer(time), id = paste(from, to, sep = "-"))]
link_frames <- vi_prepare_frames(
  links, "time", "id", scenario = "scenario", frame_registry = registry
)
related <- vi_prepare_relationship_frames(node_frames, link_frames, "from", "to")
process_widget <- play(
  vi_process_scene(
    related, x = "x", y = "y", width = "width", height = "height", label = "label",
    transition = FALSE, title = "Supplied states",
    x_range = c(20, 760), y_range = c(20, 280)
  ),
  related, "motion-process"
)

heat <- CJ(
  scenario = c("baseline", "alternative"), time = 1:3,
  from = states, to = states, sorted = FALSE
)
heat[, time := as.integer(time)]
heat[, probability := fifelse(from == to, 0.7, 0.1)]
heat[time == 2L, probability := fifelse(from == to, 0.46, 0.18)]
heat[time == 3L, probability := fifelse(from == to, 0.34, 0.22)]
heat[scenario == "baseline" & from == "Rest" & to == "Rest" & time == 1L, probability := 0.5]
heat[scenario == "baseline" & from == "Rest" & to == "Rest" & time == 2L, probability := 1]
heat[scenario == "baseline" & from == "Rest" & to == "Rest" & time == 3L, probability := 0.25]
heat[, `:=`(
  from = factor(from, states),
  to = factor(to, states)
)]
heat_meta <- list(
  source = list(id = "supplied-transitions"),
  currentness = "unknown",
  limitations = "Supplied transition probabilities."
)
heat_frames <- vi_prepare_frames(
  heat, "time", c("from", "to"), scenario = "scenario", frame_registry = registry,
  metadata = heat_meta
)
heat_widget <- play(function(frame) {
  vi_heatmap(
    frame, "from", "to", "probability",
    domain = c(0, 1), colors = c("#d6e4f0", "#1d4e89", "#e07a2f"),
    labels = TRUE, title = "Supplied transitions",
    theme = vi_theme("report"), options = list(animation = FALSE)
  )
}, heat_frames, "motion-heat")

outcomes <- CJ(
  scenario = c("baseline", "alternative"), time = 1:3,
  series = c("mass", "reference"), step = 1:8, sorted = FALSE
)
outcomes[, `:=`(time = as.integer(time), step = as.integer(step))]
outcomes[series == "reference", value := 3 + 0.35 * time]
outcomes[series == "mass", value := 1.6 + 0.28 * time + 0.22 * step]
outcome_frames <- vi_prepare_frames(
  outcomes, "time", c("series", "step"), scenario = "scenario", frame_registry = registry
)
outcome_widget <- play(function(frame) {
  vi_line(
    frame, "step", "value", group = "series", smooth = FALSE,
    title = "Supplied outcomes", x_label = "Step", y_label = "Value",
    x_min = 1, x_max = 8, y_min = 0, y_max = 12, legend = "bottom",
    native = list(animation = FALSE)
  )
}, outcome_frames, "motion-line")

motion_board <- vi_board(list(
  vi_panel(surface_widget, row = 1L, col = 1L, height = "540px"),
  vi_panel(field_widget, row = 1L, col = 2L, height = "540px"),
  vi_panel(path_widget, row = 2L, col = 1L, height = "500px"),
  vi_panel(process_widget, row = 2L, col = 2L, height = "500px"),
  vi_panel(heat_widget, row = 3L, col = 1L, height = "460px"),
  vi_panel(outcome_widget, row = 3L, col = 2L, height = "460px")
), columns = 2L)

# A path whose vertex count changes has no matched glide. The chart snaps.
snap_dt <- rbindlist(lapply(c(8L, 5L), function(n) {
  data.table(
    time = if (n == 8L) 1L else 2L,
    path = "arc",
    vertex = seq_len(n),
    x = seq_len(n), y = seq_len(n) * 0.25, z = seq_len(n) * 0.1
  )
}))
snap_frames <- vi_prepare_frames(snap_dt, "time", "vertex")
snap_widget <- vi_evolution(
  function(frame) vi_path_3d(frame, "x", "y", "z", "path", title = "Changing vertex count"),
  snap_frames, labels = c("Eight vertices", "Five vertices"),
  interval = 800, elementId = "motion-snap", width = 640, height = 320
)

# The same two vertices, with the visual glide turned off, also snap.
hold_dt <- rbindlist(list(
  data.table(time = 1L, path = "segment", vertex = 1:2, x = c(0, 1), y = c(0, 0), z = c(0, 0)),
  data.table(time = 2L, path = "segment", vertex = 1:2, x = c(0, 1), y = c(0, 0), z = c(1, 1))
))
hold_dt[, vertex := as.integer(vertex)]
hold_frames <- vi_prepare_frames(hold_dt, "time", "vertex")
hold_widget <- vi_evolution(
  function(frame) vi_path_3d(
    frame, "x", "y", "z", "path", title = "Motion off",
    native = list(viVisualMotion = FALSE)
  ),
  hold_frames, labels = c("z = 0", "z = 1"),
  interval = 800, elementId = "motion-hold", width = 640, height = 320
)

if (sys.nframe() == 0L) {
  print(vi_board_html(motion_board))
}
