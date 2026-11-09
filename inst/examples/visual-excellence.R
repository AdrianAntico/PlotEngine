# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Visual excellence from a minimal specification.
# These series are supplied display fixtures, not fitted results.
# The digit pair differs past eight significant digits. The surface
# range is a quiet supplied height. The title is long on purpose.
library(PlotEngine)

excellence_digits <- data.frame(
  item = c("A", "B"),
  reading = c(1.234567891, 1.234567899)
)
excellence_digits_chart <- vi_bar(
  excellence_digits, "item", "reading",
  title = "Supplied readings that differ past eight digits",
  x_label = "Item", y_label = "Reading",
  legend = "none"
)

excellence_title_chart <- vi_bar(
  data.frame(item = c("Strong", "Mild"), loading = c(0.6994252916263269, 0.24949630119201216)),
  "item", "loading",
  title = "Supplied comparison of returned loadings across the two identified scenarios",
  x_label = "Scenario", y_label = "Loading",
  legend = "none"
)

excellence_dense <- data.frame(item = sprintf("s%02d", 1:18), value = 18:1)
excellence_dense_chart <- vi_bar(
  excellence_dense, "item", "value",
  title = "Eighteen supplied scores",
  x_label = "Score", y_label = "Value",
  legend = "none"
)

excellence_scene <- vi_scene(
  list(
    list(id = "Need", label = "Need", x = 8, y = 36, width = 26, height = 14, fill = "#1d4e89"),
    list(id = "Claim", label = "Claim", x = 78, y = 64, width = 26, height = 14, fill = "#0e8f7a"),
    list(id = "Result", label = "Result", x = 140, y = 36, width = 28, height = 14, fill = "#c43b52")
  ),
  edges = list(
    list(id = "n", source = "Need", target = "Result", label = "Necessary condition for the claim"),
    list(id = "c", source = "Claim", target = "Result", label = "Realized path under the model")
  ),
  annotations = list(list(
    id = "note",
    text = "Supplied note: the full relationship stays available when the painted line wraps inside the frame.",
    x = 8, y = 4
  )),
  title = "Supplied relationship wording"
)

excellence_xs <- seq(0, 1, length.out = 10)
excellence_ys <- seq(0, 1, length.out = 10)
excellence_grid <- expand.grid(x = excellence_xs, y = excellence_ys)
excellence_grid$z <- 0.01207444 + 5.8e-7 * excellence_grid$x
excellence_surface <- vi_surface_3d(
  excellence_grid, "x", "y", "z",
  title = "Supplied quiet surface",
  x_label = "x", y_label = "y", z_label = "z"
)

excellence_board <- vi_board(list(
  vi_panel(excellence_title_chart, height = "420px"),
  vi_panel(excellence_digits_chart, height = "420px")
), columns = 2L)

excellence_scientific <- vi_design_apply(
  vi_line(
    data.frame(step = 1:6, reading = c(0.12, 0.28, 0.31, 0.47, 0.46, 0.62)),
    "step", "reading",
    title = "Supplied series in the scientific design",
    x_label = "Step", y_label = "Reading",
    legend = "none"
  ),
  vi_design(style = "scientific")
)
