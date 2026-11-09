# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Visual product checks from a minimal specification.
# The series are supplied fixtures. Designs come from vi_design().
library(PlotEngine)

product_names <- data.frame(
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
product_names_chart <- vi_design_apply(
  vi_bar(
    product_names, "stage", "value",
    title = "Supplied stage totals with names that need room",
    x_label = "Stage name", y_label = "Value",
    legend = "none"
  ),
  vi_design(style = "scientific")
)

product_science <- vi_design_apply(
  vi_line(
    data.frame(step = 1:6, reading = c(0.12, 0.28, 0.31, 0.47, 0.46, 0.62)),
    "step", "reading",
    title = "Supplied series in the scientific design",
    x_label = "Step", y_label = "Reading",
    legend = "none"
  ),
  vi_design(style = "scientific", mode = "light")
)

product_dark <- vi_design_apply(
  vi_bar(
    data.frame(item = c("Call", "Put", "Forward"), price = c(10.45058, 5.573526, 4.877058)),
    "item", "price",
    title = "Supplied closed-form prices",
    x_label = "Claim", y_label = "Price",
    legend = "none"
  ),
  vi_design(style = "professional", mode = "dark")
)

product_xs <- seq(0, 1, length.out = 8)
product_ys <- seq(0, 1, length.out = 8)
product_grid <- expand.grid(x = product_xs, y = product_ys)
product_grid$z <- 0.01207444 + 5.8e-7 * product_grid$x
product_surface <- vi_surface_3d(
  product_grid, "x", "y", "z",
  title = "Supplied quiet surface",
  x_label = "x", y_label = "y", z_label = "z"
)
