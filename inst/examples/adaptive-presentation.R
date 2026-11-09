# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Adaptive presentation from a minimal specification.
# The series below are supplied display fixtures, not fitted results.
# Close loadings, a quiet sigma window, long stage names, and a declared USD
# unit show the default reading. The axis pad on sigma is visual.
library(PlotEngine)

adaptive_close <- data.frame(
  item = c("x2 strong", "x2 mild", "x3 strong", "x3 mild"),
  loading = c(1.0005, 1.0015, 0.90505, 0.90515)
)
adaptive_close_chart <- vi_bar(
  adaptive_close, "item", "loading",
  title = "Supplied loadings that differ in the fifth digit",
  x_label = "Indicator", y_label = "Loading",
  tooltip_digits = 6L, legend = "none"
)

adaptive_quiet <- data.frame(
  horizon = factor(1:4, levels = 1:4),
  sigma = c(0.01207444, 0.01207490, 0.01207502, 0.01207470)
)
adaptive_quiet_lo <- min(adaptive_quiet$sigma)
adaptive_quiet_hi <- max(adaptive_quiet$sigma)
adaptive_quiet_span <- adaptive_quiet_hi - adaptive_quiet_lo
adaptive_quiet_pad <- if (adaptive_quiet_span == 0) max(abs(adaptive_quiet_lo) * 0.04, 1e-4) else max(adaptive_quiet_span * 0.35, 1e-4)
adaptive_quiet_chart <- vi_line(
  adaptive_quiet, "horizon", "sigma",
  title = "Supplied sigma. The axis pad is visual.",
  x_label = "Horizon", y_label = "Sigma",
  y_min = adaptive_quiet_lo - adaptive_quiet_pad,
  y_max = adaptive_quiet_hi + adaptive_quiet_pad,
  show_symbol = TRUE, legend = "none"
)

adaptive_names <- data.frame(
  stage = c(
    "Necessary condition for the claim",
    "Realized path under the model",
    "Repair that restores feasibility",
    "Result recorded for review"
  ),
  count = c(4, 7, 5, 6)
)
adaptive_names_chart <- vi_bar(
  adaptive_names, "stage", "count",
  title = "Long stage names",
  x_label = "Stage", y_label = "Count",
  legend = "none"
)

adaptive_money <- data.frame(
  contract = c("Call", "Put", "Forward"),
  value = c(10.45058, 5.573526, 4.877058)
)
adaptive_money_chart <- vi_bar(
  adaptive_money, "contract", "value",
  title = "Supplied prices with a declared USD unit",
  x_label = "Contract", y_label = "Value",
  tooltip_digits = 6L, legend = "none",
  metadata = list(units = list(list(ref = vi_ref("value"), unit = "USD")))
)

adaptive_scene <- vi_scene(
  list(
    list(id = "Need", label = "Need", x = 8, y = 40, width = 28, height = 16, fill = "#1d4e89"),
    list(id = "Claim", label = "Claim", x = 70, y = 70, width = 28, height = 16, fill = "#0e8f7a"),
    list(id = "Repair", label = "Repair", x = 70, y = 10, width = 28, height = 16, fill = "#c4962c"),
    list(id = "Result", label = "Result", x = 130, y = 40, width = 28, height = 16, fill = "#c43b52")
  ),
  edges = list(
    list(id = "n", source = "Need", target = "Result", label = "NECESSARY_FOR_THE_CLAIM"),
    list(id = "c", source = "Claim", target = "Result", label = "REALIZES"),
    list(id = "r", source = "Repair", target = "Result", label = "REPAIRS")
  ),
  annotations = list(list(id = "key", text = "Navy needs, teal realizes, gold repairs", x = 8, y = -8)),
  title = "Relationship labels"
)

adaptive_xs <- seq(0, 1, length.out = 12)
adaptive_ys <- seq(0, 1, length.out = 12)
adaptive_surface_grid <- expand.grid(x = adaptive_xs, y = adaptive_ys)
adaptive_surface_grid$z <- with(adaptive_surface_grid, sin(pi * x) * cos(pi * y))
adaptive_surface <- vi_surface_3d(
  adaptive_surface_grid, "x", "y", "z",
  title = "Supplied surface",
  x_label = "x", y_label = "y", z_label = "z"
)

adaptive_board <- vi_board(list(
  vi_panel(adaptive_close_chart, height = "420px"),
  vi_panel(adaptive_names_chart, height = "420px"),
  vi_panel(adaptive_money_chart, height = "420px"),
  vi_panel(adaptive_quiet_chart, height = "420px")
), columns = 2L)
