# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Visual maturity 8.0. Shared dark ink, scientific readings, narrow composition,
# and a dark 3D theme. The numbers below are supplied demonstration values.
# They are not new estimates from the Intelligence packages.
library(PlotEngine)

ready_orders_data <- data.frame(
  region = c("North", "Central", "South"),
  orders = c(42, 53, 68)
)
ready_orders <- Bars(
  ready_orders_data, "region", "orders",
  TitleParams = TitleParams(text = "Orders and conversion"), y_label = "orders",
  background = "#0f172a"
)
ready_midnight <- Bars(
  ready_orders_data, "region", "orders",
  TitleParams = TitleParams(text = "Midnight names"), y_label = "orders",
  theme = "midnight"
)
ready_light <- Bars(
  ready_orders_data, "region", "orders",
  TitleParams = TitleParams(text = "Orders and conversion"), y_label = "orders"
)

ready_rank <- Bars(
  data.frame(option = c("A", "B", "C"), score = c(2.4, 1.05, 0.95)),
  "option", "score",
  TitleParams = TitleParams(text = "Supplied ranking scores"), y_label = "score",
  background = "#0f172a", legend = "none"
)
ready_chance <- Bars(
  data.frame(case = c("First", "Second", "Third"), probability = c(0.1659, 0.2326, 0.6015)),
  "case", "probability",
  TitleParams = TitleParams(text = "Supplied probabilities"), y_label = "probability",
  background = "#0f172a", legend = "none",
  metadata = list(units = list(list(ref = vi_ref("probability"), unit = "probability")))
)
ready_money <- Bars(
  data.frame(contract = c("Call", "Put"), value = c(10.45058, 5.573526)),
  "contract", "value",
  TitleParams = TitleParams(text = "Supplied terminal prices"), y_label = "USD",
  background = "#0f172a", legend = "none",
  metadata = list(units = list(list(ref = vi_ref("value"), unit = "USD")))
)
ready_forecast <- Lines(
  data.frame(x = c(0, 1), sigma = c(0.01207444, 0.01207502)),
  "x", "sigma",
  TitleParams = TitleParams(text = "Supplied quiet forecast"), y_label = "sigma",
  background = "#0f172a", legend = "none"
)
ready_share <- Bars(
  data.frame(group = c("A", "B"), share = c(12.5, 40)),
  "group", "share",
  TitleParams = TitleParams(text = "Supplied shares"), y_label = "percent",
  legend = "none",
  metadata = list(units = list(list(ref = vi_ref("share"), unit = "%")))
)
ready_board <- vi_board(
  list(
    vi_panel(ready_rank, height = "300px"),
    vi_panel(ready_chance, height = "300px"),
    vi_panel(ready_money, height = "300px"),
    vi_panel(ready_forecast, height = "300px")
  ),
  columns = 2
)

ready_stages <- data.frame(
  stage = c(
    "Calibration window", "Held out sample", "Quiet regime",
    "Reported total", "Decision point", "Reserve case"
  ),
  value = c(3.2, 2.8, 2.1, 4.4, 1.6, 3.9)
)
ready_narrow <- Bars(
  ready_stages, "stage", "value",
  TitleParams = TitleParams(text = "Supplied stage totals"), x_label = "Stage name", y_label = "Value",
  background = "#0f172a", legend = "none"
)

ready_xs <- seq(0, 1, length.out = 6)
ready_ys <- seq(0, 1, length.out = 6)
ready_grid <- expand.grid(x = ready_xs, y = ready_ys)
ready_grid$z <- 0.01207444 + 5.8e-7 * ready_grid$x
ready_surface <- vi_surface_3d(
  ready_grid, "x", "y", "z",
  title = "Supplied quiet surface",
  x_label = "x", y_label = "y", z_label = "z",
  controls = vi_controls(theme = "vi-dark")
)

ready_frame_rows <- data.frame(
  t = rep(1:2, each = 3),
  region = rep(c("North", "Central", "South"), 2),
  orders = c(42, 53, 68, 48, 51, 70)
)
ready_frames <- vi_prepare_frames(ready_frame_rows, "t", "region")
ready_player <- vi_evolution(
  Bars(
    vi_frame_data(ready_frames, 1), "region", "orders",
    TitleParams = TitleParams(text = "Supplied frames"), y_label = "orders", background = "#0f172a"
  ),
  ready_frames, show_controls = TRUE, autoplay = FALSE,
  width = "720px", height = "480px"
)

ready_save_path <- tempfile(fileext = ".rds")
vi_save(ready_orders, ready_save_path)
ready_reopened <- vi_open(ready_save_path)
