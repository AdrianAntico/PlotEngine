# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Visual maturity checks from a minimal specification.
# The series are supplied fixtures. Designs come from vi_design().
library(PlotEngine)

maturity_stages <- data.frame(
  stage = c(
    "Calibration window",
    "Held out sample",
    "Quiet regime",
    "Reported total",
    "Decision point",
    "Reserve case"
  ),
  value = c(3.2, 2.8, 2.1, 4.4, 1.6, 3.9)
)

maturity_names <- vi_design_apply(
  vi_bar(
    maturity_stages, "stage", "value",
    title = "Supplied stage totals with names that need room",
    x_label = "Stage name", y_label = "Value",
    legend = "none"
  ),
  vi_design(style = "scientific")
)

maturity_horizontal <- vi_design_apply(
  Bars(
    maturity_stages, "stage", "value",
    TitleParams = TitleParams(text = "Supplied stage totals, names on the left"),
    legend = "none",
    orientation = "horizontal"
  ),
  vi_design(style = "scientific")
)

maturity_xs <- seq(0, 1, length.out = 8)
maturity_ys <- seq(0, 1, length.out = 8)
maturity_grid <- expand.grid(x = maturity_xs, y = maturity_ys)
maturity_grid$z <- 0.01207444 + 5.8e-7 * maturity_grid$x
maturity_surface <- vi_surface_3d(
  maturity_grid, "x", "y", "z",
  title = "Supplied quiet surface",
  x_label = "x", y_label = "y", z_label = "z"
)

maturity_network <- vi_network(
  vi_prepare_network(
    data.frame(
      id = c("a", "b", "c", "d"),
      label = c("Alpha source", "Beta source", "Shared target", "Later step")
    ),
    data.frame(
      source = c("a", "b", "c"),
      target = c("c", "c", "d"),
      flow = c(4, 7, 3)
    )
  ),
  label = "label", weight = "flow", layout = "circular",
  title = "Supplied edges that share a target"
)
