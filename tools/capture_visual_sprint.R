# Capture installed-widget screenshots for the visual gallery.
# Run after the package on .libPaths includes this source tree.
local({
  suppressPackageStartupMessages({
    library(VisualizationIntelligence)
    library(htmlwidgets)
    library(htmltools)
    library(data.table)
  })
  browsers <- c(
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "C:/Program Files/Microsoft/Edge/Application/msedge.exe"
  )
  browser <- browsers[file.exists(browsers)][1]
  if (is.na(browser)) stop("Microsoft Edge was not found.", call. = FALSE)
  root <- normalizePath(file.path(tempdir(), "vi-visual-sprint"), winslash = "/", mustWork = FALSE)
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  fig <- normalizePath("man/figures", winslash = "/", mustWork = TRUE)

  shoot <- function(name, widget, viewport) {
    directory <- file.path(root, name)
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    html <- file.path(directory, "index.html")
    if (inherits(widget, "htmlwidget")) {
      htmlwidgets::saveWidget(widget, html, selfcontained = FALSE)
    } else {
      htmltools::save_html(widget, html)
    }
    png <- file.path(directory, "shot.png")
    profile <- file.path(root, "profiles", name)
    dir.create(profile, recursive = TRUE, showWarnings = FALSE)
    status <- system2(browser, c(
      "--headless=new", "--disable-gpu", "--no-first-run", "--disable-extensions",
      "--hide-scrollbars", "--allow-file-access-from-files",
      paste0("--user-data-dir=", normalizePath(profile, winslash = "/")),
      paste0("--window-size=", viewport),
      "--virtual-time-budget=8000",
      paste0("--screenshot=", normalizePath(png, winslash = "/", mustWork = FALSE)),
      paste0("file:///", normalizePath(html, winslash = "/"))
    ), stdout = FALSE, stderr = FALSE, wait = TRUE)
    dest <- file.path(fig, paste0(name, ".png"))
    if (!file.exists(png) || file.info(png)$size < 1000) {
      stop(sprintf("screenshot failed for %s (status %s)", name, status), call. = FALSE)
    }
    file.copy(png, dest, overwrite = TRUE)
    message(name, " ", file.info(dest)$size, " bytes")
  }

  nodes <- data.table(
    id = c("orders", "customers", "join", "clean", "score", "dashboard"),
    label = c("Orders", "Customers", "Join", "Clean", "Score", "Dashboard"),
    group = c("sources", "sources", "prepare", "prepare", "model", "publish")
  )
  edges <- data.table(
    id = c("orders-join", "customers-join", "join-clean", "clean-score", "score-dashboard"),
    source = c("orders", "customers", "join", "clean", "score"),
    target = c("join", "join", "clean", "score", "dashboard"),
    route = "orthogonal",
    label = c("extract", "extract", "fit", "train", "publish")
  )
  groups <- data.table(
    id = c("sources", "prepare", "model", "publish"),
    label = c("Sources", "Prepare", "Model", "Publish")
  )
  shoot("vi-scene", vi_render(vi_scene(
    nodes, edges, groups, layout = "layered", title = "Scoring pipeline",
    transition = FALSE, style = list(route = "orthogonal")
  ), width = 960, height = 560), "1000,640")

  fixtures <- system.file("examples", "transition-system", package = "VisualizationIntelligence")
  states <- fread(file.path(fixtures, "states.csv"))
  transitions <- fread(file.path(fixtures, "transitions.csv"))
  holding <- fread(file.path(fixtures, "holding.csv"))
  populations <- fread(file.path(fixtures, "populations.csv"))
  views <- vi_transition_views(
    states, transitions[scenario == "baseline"], holding[scenario == "baseline"],
    populations[scenario == "baseline"], focus = states$id[1],
    value_label = "Supplied interval probability / baseline",
    holding_label = "Supplied density", time_label = "Elapsed days",
    value_limits = c(0, 1),
    metadata = list(source = list(id = "illustrative upstream transition-system export"))
  )
  page <- vi_board_html(vi_board(views, columns = 2))
  shoot("vi-transitions", page, "1100,860")

  radar <- vi_chart(list(
    title = list(text = "Supplied review scores"),
    legend = list(top = 36),
    radar = list(
      center = c("50%", "58%"), radius = "78%",
      indicator = lapply(c("Clarity", "Coverage", "Stability", "Speed", "Fit"), function(name) {
        list(name = name, max = 100)
      })
    ),
    series = list(list(
      type = "radar", symbolSize = 7,
      lineStyle = list(width = 2),
      areaStyle = list(opacity = 0.16),
      data = list(
        list(value = c(82, 74, 91, 68, 88), name = "Release A"),
        list(value = c(70, 86, 77, 80, 73), name = "Release B")
      )
    ))
  ))
  shoot("vi-radar", vi_render(radar, width = 720, height = 460), "780,520")

  box <- vi_chart(list(
    title = list(text = "Supplied batch spreads"),
    grid = list(left = 48, right = 24, top = 72, bottom = 40),
    xAxis = list(type = "category", data = list("North", "Central", "South")),
    yAxis = list(type = "value", name = "Minutes"),
    series = list(list(
      type = "boxplot",
      data = list(
        c(12, 18, 24, 31, 44),
        c(9, 16, 22, 29, 40),
        c(14, 21, 27, 36, 52)
      )
    ))
  ))
  shoot("vi-boxplot", vi_render(box, width = 720, height = 480), "780,540")

  days <- as.Date("2026-01-01") + 0:30
  cal <- vi_chart(list(
    title = list(text = "Supplied January counts"),
    visualMap = list(min = 0, max = 12, calculable = FALSE, orient = "horizontal", left = "center", bottom = 8,
      inRange = list(color = c("#e8eef6", "#1d4e89"))),
    calendar = list(range = "2026-01", top = 64, left = 64, right = 20, bottom = 52,
      cellSize = list("auto", 28), yearLabel = list(margin = 40)),
    series = list(list(type = "heatmap", coordinateSystem = "calendar", data = lapply(seq_along(days), function(i) {
      list(as.character(days[[i]]), as.integer((i * 3) %% 13))
    })))
  ))
  shoot("vi-calendar", vi_render(cal, width = 760, height = 360), "820,420")

  tree <- vi_chart(list(
    title = list(text = "Supplied method tree"),
    series = list(list(
      type = "tree", left = 108, right = 120, top = 64, bottom = 28,
      symbol = "circle", symbolSize = 12, orient = "LR", expandAndCollapse = FALSE,
      label = list(position = "left", verticalAlign = "middle", align = "right", distance = 10),
      leaves = list(label = list(position = "right", verticalAlign = "middle", align = "left", distance = 10)),
      data = list(list(name = "Model", children = list(
        list(name = "Linear", children = list(list(name = "OLS"), list(name = "Ridge"))),
        list(name = "Tree", children = list(list(name = "Boosted"), list(name = "Bagged")))
      )))
    ))
  ))
  shoot("vi-tree", vi_render(tree, width = 720, height = 420), "780,480")

  ensemble <- data.table(
    draw = sprintf("d%02d", 1:8),
    cohort = rep(c("A", "B"), each = 4),
    alpha = c(0.2, 0.4, 0.55, 0.7, 0.35, 0.5, 0.62, 0.8),
    beta = c(1.1, 0.9, 1.4, 1.2, 0.7, 0.85, 1.05, 0.6),
    gamma = c(3, 4, 3.5, 5, 2.5, 3.2, 4.4, 3.8)
  )
  parallel <- vi_parallel(
    ensemble, c("alpha", "beta", "gamma"), id = "draw", group = "cohort",
    title = "Supplied parameter ensemble",
    labels = c("alpha", "beta", "gamma")
  )
  shoot("vi-parallel", vi_render(parallel, width = 760, height = 460), "820,520")

  states_ev <- data.frame(
    time = c(1L, 1L, 3L, 3L), id = c("A", "B", "A", "C"), value = c(2, 4, 6, 8)
  )
  frames <- vi_prepare_frames(states_ev, "time", "id", frame_registry = data.frame(time = 1:3))
  evolved <- vi_evolution(
    vi_selection(vi_bar(
      vi_frame_data(frames, 1), "id", "value",
      title = "Supplied states", x_label = "State", y_label = "Value"
    ), "id"),
    frames,
    labels = c("Initial", "Empty supplied state", "Recovery"),
    interval = 800, width = 720, height = 440
  )
  shoot("vi-evolution", evolved, "780,540")

  field <- data.table(
    rate = c(0.1, 0.2, 0.3, 0.4, 0.5, 0.1, 0.2, 0.3, 0.4, 0.5, 0.1, 0.2, 0.4, 0.5,
      0.1, 0.2, 0.3, 0.4, 0.5, 0.1, 0.2, 0.3, 0.4, 0.5),
    shift = c(-2, -2, -2, -2, -2, -1, -1, -1, -1, -1, 0, 0, 0, 0,
      1, 1, 1, 1, 1, 2, 2, 2, 2, 2),
    value = c(0, 0.02, 0.04, 0.03, 0, NA, 0.15, 0.32, 0.18, 0.04, 0.06, 0.28, 0.36, 0.08,
      0.02, 0.12, 0.27, 0.2, 0.06, 0, 0.01, 0.05, 0.04, 0.01)
  )
  surface <- vi_surface_views(
    field, "rate", "shift", "value",
    x_values = c(0.1, 0.2, 0.3, 0.4, 0.5), y_values = c(-2, -1, 0, 1, 2),
    at_x = 0.3, at_y = 0,
    x_label = "Supplied rate", y_label = "Supplied shift",
    value_label = "Supplied joint density", domain = c(0, 0.6),
    palette = c("#f1f5f9", "#60a5fa", "#172554")
  )
  shoot("vi-surface", vi_board_html(vi_board(surface, columns = 1)), "900,1280")

  band <- data.table(
    time = c(0, 0.5, 2, 5, 9),
    estimate = c(10, 12, 16, 21, 25),
    lower90 = c(7, 8, 9, 10, 8),
    upper90 = c(14, 17, 24, 35, 44),
    lower50 = c(9, 10, 13, 16, 18),
    upper50 = c(12, 14, 20, 28, 34)
  )
  paths <- data.table(
    draw = rep(c("draw-1", "draw-2", "draw-3"), each = 5),
    time = rep(c(0, 0.5, 2, 5, 9), 3),
    value = c(10, 11, 14, 17, 20, 10, 13, 18, 24, 32, 10, 12, 17, 22, 27)
  )
  interval <- function(id, lo, hi, level) {
    list(id = id, target = vi_ref("estimate"), lower = vi_ref(lo), upper = vi_ref(hi),
      kind = "prediction", level = level)
  }
  prepared <- vi_prepare_data(band, list(
    source = list(id = "illustrative supplied scenario results"),
    uncertainty = list(interval("outer", "lower90", "upper90", 0.9), interval("central", "lower50", "upper50", 0.5))
  ))
  fan <- vi_interval_fan(
    prepared, "time", "estimate", c("outer", "central"),
    title = "Supplied predictive intervals",
    palette = c("#64748b", "#2563eb"),
    native = list(xAxis = list(name = "Supplied time (days)", min = 0, max = 9), yAxis = list(min = 0, max = 45))
  )
  trajectories <- vi_line(
    paths, "time", "value", group = "draw",
    title = "Supplied simulation trajectories",
    x_label = "Supplied time (days)", y_label = "Supplied value (units)",
    x_min = 0, x_max = 9, y_min = 0, y_max = 45
  )
  shoot("vi-fan", vi_board_html(vi_board(list(fan = fan, trajectories = trajectories), columns = 1)), "900,1100")
})
