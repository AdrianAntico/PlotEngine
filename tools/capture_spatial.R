# Screenshots and browser timings for the cartesian 3D gallery.
# Run after installing this source tree. Headless Chrome must keep the GPU:
# chromote's default --disable-gpu flag drops WebGL.
local({
  suppressPackageStartupMessages({
    library(VisualizationIntelligence)
    library(htmlwidgets)
    library(data.table)
    library(chromote)
    library(jsonlite)
  })
  set_chrome_args(c(
    setdiff(default_chrome_args(), "--disable-gpu"),
    "--enable-webgl", "--ignore-gpu-blocklist", "--allow-file-access-from-files"
  ))
  root <- normalizePath(file.path(tempdir(), "vi-spatial-capture"), winslash = "/", mustWork = FALSE)
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  fig <- normalizePath("man/figures", winslash = "/", mustWork = TRUE)
  perf_path <- "C:/Users/Bizon/AppData/Local/Temp/vi-spatial-perf.json"

  xs <- seq(-3, 3, length.out = 41)
  ys <- seq(-3, 3, length.out = 41)
  response <- CJ(x = xs, y = ys, sorted = FALSE)
  response[, z := exp(-((x - 1)^2 + (y + 0.4)^2) / 0.8) +
    0.65 * exp(-((x + 1.1)^2 + (y - 0.9)^2) / 1.1)]
  surface <- vi_surface_3d(response, "x", "y", "z",
    title = "Supplied response", x_label = "Parameter 1", y_label = "Parameter 2", z_label = "Response")
  surface_dark <- vi_surface_3d(response, "x", "y", "z",
    title = "Supplied response", x_label = "Parameter 1", y_label = "Parameter 2", z_label = "Response",
    controls = vi_controls(theme = "vi-dark"))

  k <- seq_len(280)
  ang <- k * 0.41
  rad <- (k %% 40) / 40
  cloud <- data.table(
    x = c(1 + rad * cos(ang), -1.1 + rad * 0.85 * cos(ang * 1.2)),
    y = c(-0.4 + rad * sin(ang), 0.9 + rad * 0.85 * sin(ang * 1.2)),
    z = c(0.15 + ((k * 17) %% 100) / 100, 0.2 + ((k * 13) %% 100) / 120)
  )
  cloud[, density := exp(-((x - 1)^2 + (y + 0.4)^2)) + 0.7 * exp(-((x + 1.1)^2 + (y - 0.9)^2))]
  points <- vi_points_3d(cloud, "x", "y", "z", color = "density", size = "density",
    title = "Supplied sample", x_label = "Parameter 1", y_label = "Parameter 2", z_label = "Draw",
    point_size = 8, size_range = c(5, 16))

  t <- seq(0, 4 * pi, length.out = 72)
  orbits <- data.table(
    path = rep(c("orbit", "lift"), each = length(t)),
    x = c(sin(t), 0.45 * sin(t)),
    y = c(cos(t), 0.45 * cos(t)),
    z = c(t / (4 * pi), t / (2 * pi))
  )
  paths <- vi_path_3d(orbits, "x", "y", "z", "path",
    title = "Supplied state paths", x_label = "State 1", y_label = "State 2", z_label = "State 3")

  field <- CJ(x = seq(-2, 2, length.out = 6), y = seq(-2, 2, length.out = 6), sorted = FALSE)
  field[, `:=`(z = 0, xe = x - 0.45 * y, ye = y + 0.45 * x, ze = 0.35 * sin(x))]
  vectors <- vi_vectors_3d(field, "x", "y", "z", "xe", "ye", "ze",
    title = "Supplied dynamical field", x_label = "State 1", y_label = "State 2", z_label = "State 3",
    xlim = c(-3, 3), ylim = c(-3, 3), zlim = c(-3, 3))

  bin <- seq(-2, 2, length.out = 15)
  horizon <- 1:8
  density <- CJ(outcome = bin, horizon = horizon, sorted = FALSE)
  frames_dt <- rbindlist(lapply(c(1L, 2L), function(step) {
    part <- copy(density)
    part[, `:=`(
      scenario = "baseline", time = step,
      mass = dnorm(outcome, mean = 0.15 * horizon, sd = 0.35 + 0.12 * step)
    )]
    part
  }))
  alt <- copy(density)
  alt[, `:=`(scenario = "alternative", time = 1L, mass = dnorm(outcome, mean = -0.35, sd = 0.55))]
  frames_dt <- rbind(frames_dt, alt)
  frames_dt[, `:=`(id = paste(scenario, time, outcome, horizon, sep = "|"), time = as.integer(time))]
  registry <- data.table(scenario = c("baseline", "baseline", "baseline", "alternative"), time = c(1L, 2L, 3L, 1L))
  frames <- vi_prepare_frames(frames_dt, "time", "id", scenario = "scenario", frame_registry = registry)
  evolving <- vi_evolution(
    function(frame) vi_surface_3d(frame, "outcome", "horizon", "mass",
      title = "Supplied forecast density", x_label = "Outcome", y_label = "Horizon", z_label = "Density"),
    frames, labels = c("Baseline, time 1", "Baseline, time 2", "Baseline, empty time 3", "Alternative, time 1"),
    interval = 700, width = 960, height = 560, elementId = "density"
  )

  nodes <- data.frame(
    time = c(1L, 1L, 1L, 2L, 2L),
    id = c("data", "fit", "report", "data", "report"),
    x = c(150, 330, 510, 180, 470),
    y = c(160, 160, 160, 168, 108),
    width = 100, height = 42,
    label = c("Data", "Fit", "Report", "Data", "Report"),
    stringsAsFactors = FALSE
  )
  links <- data.frame(
    time = c(1L, 1L, 2L),
    id = c("data-fit", "fit-report", "data-report"),
    from = c("data", "fit", "data"),
    to = c("fit", "report", "report"),
    stringsAsFactors = FALSE
  )
  node_frames <- vi_prepare_frames(nodes, "time", "id")
  link_frames <- vi_prepare_frames(links, "time", "id", frame_registry = data.frame(time = 1:2))
  related <- vi_prepare_relationship_frames(node_frames, link_frames, "from", "to")
  network <- vi_evolution(
    vi_process_scene(related, x = "x", y = "y", width = "width", height = "height", label = "label",
      transition = FALSE, title = "Supplied relationships", x_range = c(40, 620), y_range = c(40, 280)),
    related, labels = c("Three supplied roles", "Fit absent"),
    interval = 700, width = 960, height = 480, elementId = "network"
  )

  pages <- list(
    surface = vi_render(surface, width = 960, height = 640, elementId = "surface"),
    "surface-dark" = vi_render(surface_dark, width = 960, height = 640, elementId = "surface-dark"),
    points = vi_render(points, width = 960, height = 640, elementId = "points"),
    paths = vi_render(paths, width = 960, height = 640, elementId = "paths"),
    vectors = vi_render(vectors, width = 960, height = 640, elementId = "vectors"),
    "evolution-3d" = evolving,
    "network-evolution" = network
  )

  b <- ChromoteSession$new()
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  b$Page$enable()
  b$Runtime$enable()
  b$Page$addScriptToEvaluateOnNewDocument(source = "window.__viErrors=[];window.addEventListener('error',function(e){window.__viErrors.push(String(e.message||e.error));});")
  b$Emulation$setDeviceMetricsOverride(width = 1040, height = 820, deviceScaleFactor = 1, mobile = FALSE)

  # GL canvases keep their drawing buffer. A 2D scene has no WebGL canvas.
  paint <- "(() => {
    var canvases = document.querySelectorAll('canvas');
    if (!canvases.length) return 0;
    function colored(px) { return px[3] > 8 && (px[0] < 242 || px[1] < 242 || px[2] < 242); }
    var hits = 0, foundGl = false;
    for (var i = 0; i < canvases.length; i++) {
      var gl = canvases[i].getContext('webgl2') || canvases[i].getContext('webgl');
      if (!gl) continue;
      foundGl = true;
      var px = new Uint8Array(4), w = canvases[i].width, h = canvases[i].height;
      var sx = Math.max(24, Math.floor(w / 22)), sy = Math.max(24, Math.floor(h / 18));
      for (var y = Math.floor(h * 0.15); y < h * 0.85; y += sy) {
        for (var x = Math.floor(w * 0.12); x < w * 0.88; x += sx) {
          gl.readPixels(x, y, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px);
          if (colored(px)) hits++;
        }
      }
    }
    if (foundGl) return hits;
    for (var j = 0; j < canvases.length; j++) {
      var ctx = canvases[j].getContext('2d');
      if (!ctx) continue;
      var ww = canvases[j].width, hh = canvases[j].height;
      var dx = Math.max(20, Math.floor(ww / 18)), dy = Math.max(20, Math.floor(hh / 16));
      for (var y2 = Math.floor(hh * 0.12); y2 < hh * 0.88; y2 += dy) {
        for (var x2 = Math.floor(ww * 0.08); x2 < ww * 0.92; x2 += dx) {
          if (colored(ctx.getImageData(x2, y2, 1, 1).data)) hits++;
        }
      }
    }
    return hits;
  })()"

  page_errors <- function() {
    info <- b$Runtime$evaluate("JSON.stringify(window.__viErrors || [])", returnByValue = TRUE)
    if (is.null(info$result$value)) "[]" else info$result$value
  }

  shoot <- function(name, widget, file) {
    directory <- file.path(root, name)
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    html <- file.path(directory, "index.html")
    saveWidget(widget, html, selfcontained = FALSE)
    b$Page$navigate(paste0("file:///", normalizePath(html, winslash = "/")), wait_ = FALSE)
    b$Page$loadEventFired(wait_ = TRUE, timeout_ = 30)
    hits <- 0
    for (i in 1:25) {
      Sys.sleep(0.35)
      info <- b$Runtime$evaluate(paint, returnByValue = TRUE)
      hits <- info$result$value
      if (is.numeric(hits) && hits >= 8) break
    }
    errs <- page_errors()
    selector <- if (grepl("evolution|network", name)) c(".vi-frame-controls", ".visualizationintelligence") else ".visualizationintelligence"
    b$screenshot(file, selector = selector)
    if (!file.exists(file) || file.info(file)$size < 8000) stop(sprintf("%s screenshot is empty", name), call. = FALSE)
    message(name, " ", file.info(file)$size, " bytes, samples ", hits, " errors ", errs)
    if (!is.numeric(hits) || hits < 8 || grepl("TypeError|Error", errs)) {
      stop(sprintf("%s painted %s samples with errors %s", name, hits, errs), call. = FALSE)
    }
    invisible(hits)
  }

  shoot("vi-surface-3d", pages$surface, file.path(fig, "vi-surface-3d.png"))
  shoot("vi-surface-3d-dark", pages[["surface-dark"]], file.path(fig, "vi-surface-3d-dark.png"))
  shoot("vi-points-3d", pages$points, file.path(fig, "vi-points-3d.png"))
  shoot("vi-paths-3d", pages$paths, file.path(fig, "vi-paths-3d.png"))
  shoot("vi-vectors-3d", pages$vectors, file.path(fig, "vi-vectors-3d.png"))
  shoot("vi-evolution-3d", pages[["evolution-3d"]], file.path(fig, "vi-evolution-3d.png"))
  b$Runtime$evaluate("document.querySelector('.vi-frame-controls button[aria-label=\"Next supplied frame\"]').click()")
  Sys.sleep(1.2)
  b$screenshot(file.path(fig, "vi-evolution-3d-next.png"), selector = c(".vi-frame-controls", ".visualizationintelligence"))
  held <- b$Runtime$evaluate("
    var el = document.getElementById('density');
    var chart = HTMLWidgets.getInstance(el).getChart();
    var grid = chart.getModel().getComponent('grid3D', 0);
    grid.option.viewControl.alpha = 61;
    document.querySelector('.vi-frame-controls button[aria-label=\"Previous supplied frame\"]').click();
    'armed';
  ")
  Sys.sleep(1.2)
  pose <- b$Runtime$evaluate("
    var chart = HTMLWidgets.getInstance(document.getElementById('density')).getChart();
    var view = chart.getModel().getComponent('grid3D', 0).option.viewControl;
    JSON.stringify({alpha: view.alpha, beta: view.beta, distance: view.distance});
  ", returnByValue = TRUE)
  shoot("vi-network-evolution", pages[["network-evolution"]], file.path(fig, "vi-network-evolution.png"))

  n <- 20000
  i <- seq_len(n)
  workload <- data.table(
    x = sin(i * 0.013) * (0.2 + (i %% 100) / 100),
    y = cos(i * 0.017) * (0.2 + ((i * 3) %% 100) / 100),
    z = ((i * 7) %% 1000) / 1000
  )
  t0 <- proc.time()[["elapsed"]]
  point_widget <- vi_render(vi_points_3d(workload, "x", "y", "z", point_size = 4,
    title = "20,000 supplied points"), width = 960, height = 640, elementId = "cloud")
  built <- proc.time()[["elapsed"]] - t0
  gx <- seq(-1, 1, length.out = 60)
  gy <- seq(-1, 1, length.out = 60)
  grid <- CJ(x = gx, y = gy, sorted = FALSE)
  grid[, z := sin(3 * x) * cos(2 * y)]
  t1 <- proc.time()[["elapsed"]]
  surface_widget <- vi_render(vi_surface_3d(grid, "x", "y", "z",
    title = "3,600 supplied nodes"), width = 960, height = 640, elementId = "grid")
  built_surface <- proc.time()[["elapsed"]] - t1

  time_page <- function(name, widget) {
    directory <- file.path(root, name)
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    html <- file.path(directory, "index.html")
    saveWidget(widget, html, selfcontained = FALSE)
    b$Page$navigate(paste0("file:///", normalizePath(html, winslash = "/")), wait_ = FALSE)
    b$Page$loadEventFired(wait_ = TRUE, timeout_ = 40)
    ok <- FALSE
    for (step in 1:40) {
      Sys.sleep(0.4)
      info <- b$Runtime$evaluate(paint, returnByValue = TRUE)
      if (is.numeric(info$result$value) && info$result$value >= 8) { ok <- TRUE; break }
    }
    if (!ok) stop(paste(name, "did not paint"), call. = FALSE)
    b$Runtime$evaluate(sprintf("
      var chart = HTMLWidgets.getInstance(document.getElementById('%s')).getChart();
      var option = chart.getOption();
      window.__perf = {copied: performance.now()};
      if (performance.memory) window.__perf.heapBefore = performance.memory.usedJSHeapSize;
      chart.on('finished', function(){
        window.__perf.finished = performance.now();
        if (performance.memory) window.__perf.heapAfter = performance.memory.usedJSHeapSize;
      });
      var mark = performance.now();
      chart.setOption(option, {notMerge: true});
      window.__perf.setOptionReturned = performance.now() - mark;
    ", name))
    result <- NULL
    for (step in 1:40) {
      Sys.sleep(0.25)
      info <- b$Runtime$evaluate("window.__perf && window.__perf.finished ? JSON.stringify(window.__perf) : ''", returnByValue = TRUE)
      if (is.character(info$result$value) && nzchar(info$result$value)) { result <- fromJSON(info$result$value); break }
    }
    if (is.null(result)) stop(paste(name, "timed out"), call. = FALSE)
    b$Runtime$evaluate("
      var chart = HTMLWidgets.getInstance(document.querySelector('.visualizationintelligence')).getChart();
      window.__turn = {};
      var mark = performance.now();
      chart.on('finished', function(){ window.__turn.finished = performance.now() - mark; });
      chart.setOption({grid3D:{viewControl:{alpha:48, beta:18, distance:120}}});
    ")
    turn <- NULL
    for (step in 1:30) {
      Sys.sleep(0.2)
      info <- b$Runtime$evaluate("window.__turn && window.__turn.finished ? JSON.stringify(window.__turn) : ''", returnByValue = TRUE)
      if (is.character(info$result$value) && nzchar(info$result$value)) { turn <- fromJSON(info$result$value); break }
    }
    list(setOptionMs = unname(result$setOptionReturned), paintMs = unname(result$finished - result$copied),
      turnMs = if (is.null(turn)) NA_real_ else unname(turn$finished),
      heapBefore = result$heapBefore, heapAfter = result$heapAfter)
  }

  point_time <- time_page("cloud", point_widget)
  surface_time <- time_page("grid", surface_widget)
  report <- list(
    points = c(list(rows = n, buildSec = built), point_time),
    surface = c(list(rows = 3600L, buildSec = built_surface), surface_time),
    camera = pose$result$value,
    held = held$result$value
  )
  writeLines(toJSON(report, auto_unbox = TRUE, pretty = TRUE), perf_path)
  cat(toJSON(report, auto_unbox = TRUE, pretty = TRUE), "\n")
})
