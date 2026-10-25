# Screenshots of the analytical boards, plus a mid-glide proof that visual paint
# stays distinct from the supplied frame. Install this source tree first.
# Headless Chrome must keep the GPU.
local({
  suppressPackageStartupMessages({
    library(VisualizationIntelligence)
    library(htmltools)
    library(chromote)
    library(jsonlite)
  })
  set_chrome_args(c(
    setdiff(default_chrome_args(), "--disable-gpu"),
    "--enable-webgl", "--ignore-gpu-blocklist", "--allow-file-access-from-files"
  ))
  root <- normalizePath(file.path(tempdir(), "vi-experience-capture"), winslash = "/", mustWork = FALSE)
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  fig <- normalizePath("man/figures", winslash = "/", mustWork = TRUE)
  report_path <- "C:/Users/Bizon/AppData/Local/Temp/vi-experience-report.json"
  log_path <- "C:/Users/Bizon/AppData/Local/Temp/vi-experience-log.txt"
  writeLines("start", log_path)
  note <- function(...) {
    line <- paste0(...)
    message(line)
    cat(line, "\n", file = log_path, append = TRUE)
  }
  load_example <- function(file) {
    env <- new.env(parent = globalenv())
    sys.source(file.path("inst", "examples", file), env)
    env
  }
  save_page <- function(board, name) {
    directory <- file.path(root, name)
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    html <- file.path(directory, "index.html")
    save_html(vi_board_html(board), html)
    normalizePath(html, winslash = "/")
  }

  note("source inquiry")
  scope <- load_example("inquiry-scope.R")
  note("source network")
  network <- load_example("network-diffusion.R")
  note("source probability")
  probability <- load_example("probability-geometry.R")
  note("source forecast")
  forecast <- load_example("regime-forecast.R")
  note("source math")
  math <- load_example("mathematical-structure.R")
  note("source frontier")
  frontier <- load_example("decision-frontier.R")
  note("source ranking")
  ranking <- load_example("ranking-stability.R")
  note("source measurement")
  measurement <- load_example("measurement-architecture.R")
  note("source structural")
  structural <- load_example("structural-decomposition.R")
  note("source survey")
  survey <- load_example("survey-population.R")
  note("source financial")
  financial <- load_example("financial-claim.R")
  note("source motion")
  motion <- load_example("mathematical-evolution.R")

  pages <- list(
    inquiry = save_page(scope$scope_board, "inquiry"),
    network = save_page(network$network_board, "network"),
    probability = save_page(probability$probability_board, "probability"),
    forecast = save_page(forecast$forecast_board, "forecast"),
    math = save_page(math$math_board, "math"),
    frontier = save_page(frontier$frontier_board, "frontier"),
    ranking = save_page(ranking$ranking_board, "ranking"),
    measurement = save_page(measurement$measurement_board, "measurement"),
    structural = save_page(structural$structural_board, "structural"),
    survey = save_page(survey$survey_board, "survey"),
    financial = save_page(financial$financial_board, "financial"),
    motion = save_page(motion$motion_board, "motion")
  )

  b <- ChromoteSession$new()
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  b$Page$enable()
  b$Runtime$enable()
  b$Page$addScriptToEvaluateOnNewDocument(source = "window.__viErrors=[];window.addEventListener('error',function(e){window.__viErrors.push(String(e.message||e.error));});")

  pull <- function(expr) {
    js <- sprintf(
      "(function(){ try { return eval(%s); } catch (e) { return {__viError: String(e && (e.stack || e.message || e))}; } })()",
      jsonlite::toJSON(expr, auto_unbox = TRUE)
    )
    info <- b$Runtime$evaluate(js, returnByValue = TRUE)
    if (!is.null(info$exceptionDetails)) {
      stop(paste("js exception:", info$exceptionDetails$text), call. = FALSE)
    }
    value <- info$result$value
    if (is.list(value) && !is.null(value$`__viError`)) stop(value$`__viError`, call. = FALSE)
    value
  }
  json_pull <- function(expr) fromJSON(pull(sprintf("JSON.stringify(%s)", expr)), simplifyVector = TRUE)

  open_page <- function(html, height) {
    b$Emulation$setDeviceMetricsOverride(width = 1400, height = height, deviceScaleFactor = 1, mobile = FALSE)
    b$Page$navigate(paste0("file:///", html), wait_ = FALSE)
    b$Page$loadEventFired(wait_ = TRUE, timeout_ = 60)
    ready <- 0
    for (i in 1:40) {
      Sys.sleep(0.25)
      ready <- pull("(function(){ if (!window.HTMLWidgets || !HTMLWidgets.getInstance) return 0; var nodes = document.querySelectorAll('.html-widget'); var n = 0; for (var i = 0; i < nodes.length; i++) { var inst = HTMLWidgets.getInstance(nodes[i]); if (inst && inst.getChart && inst.getChart()) n++; } return n; })()")
      if (is.numeric(ready) && ready > 0) break
    }
    Sys.sleep(0.6)
    ready
  }
  pixels <- function() {
    pull("(() => { try { var canvases = document.querySelectorAll('canvas'); function colored(px) { return px[3] > 8 && (px[0] < 242 || px[1] < 242 || px[2] < 242); } var hits = 0, foundGl = false; for (var i = 0; i < canvases.length; i++) { var gl = canvases[i].getContext('webgl2') || canvases[i].getContext('webgl'); if (!gl) continue; foundGl = true; var px = new Uint8Array(4), w = canvases[i].width, h = canvases[i].height; var sx = Math.max(24, Math.floor(w / 18)), sy = Math.max(24, Math.floor(h / 14)); for (var y = Math.floor(h * 0.18); y < h * 0.82; y += sy) { for (var x = Math.floor(w * 0.14); x < w * 0.86; x += sx) { gl.readPixels(x, y, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px); if (colored(px)) hits++; } } } return foundGl ? hits : 0; } catch (e) { return -1; } })()")
  }
  shot <- function(name) {
    path <- file.path(fig, name)
    b$screenshot(path, selector = ".vi-board-frame")
    path
  }
  state_expr <- function(id) {
    sprintf("(function(){ var el = document.getElementById('%s'); var chart = HTMLWidgets.getInstance(el).getChart(); var option = chart.getOption(); var blob = ''; try { blob = JSON.stringify(option.graphic || null); } catch (e) { blob = ''; } var series = option.series || []; var surfaceArray = null; var lineVisual = null; var lineSupplied = null; var linePaint = null; for (var i = 0; i < series.length; i++) { var row = series[i].data && series[i].data[0]; if (!row) continue; var visual = Array.isArray(row) ? [row[0], row[1], row[2]] : (row.value ? [row.value[0], row.value[1], row.value[2]] : null); if (series[i].type === 'surface' && surfaceArray === null) surfaceArray = Array.isArray(row); if ((series[i].type === 'line3D' || series[i].type === 'scatter3D') && lineVisual === null) { lineVisual = visual; lineSupplied = row.supplied || null; linePaint = row.viPaint || null; } } var status = el.previousElementSibling ? el.previousElementSibling.querySelector('[role=status]') : null; var rows = el.__viSuppliedRows; return {phase: el.__viMotionPhase || null, t: (typeof el.__viMotionT === 'number' ? el.__viMotionT : null), caption: blob.indexOf('Visual paint') >= 0, surfaceArray: surfaceArray, lineVisual: lineVisual, lineSupplied: lineSupplied, linePaint: linePaint, suppliedRows: (rows && rows.length) ? rows.length : 0, label: status ? status.textContent : null, errors: (window.__viErrors || []).slice(0, 6)}; })()", id)
  }
  click_next <- function(id) {
    pull(sprintf("document.getElementById('%s').previousElementSibling.querySelectorAll('button')[2].click(); 'clicked'", id))
  }
  install_hold <- function() {
    pull("(function(){ if (window.__viHoldMotion) return 'hold-ready'; var native = window.requestAnimationFrame.bind(window); var hold = false; var queue = []; window.requestAnimationFrame = function(fn) { if (hold) { queue.push(fn); return 0; } return native(fn); }; window.__viHoldMotion = function(on) { hold = !!on; if (!hold) { var pending = queue; queue = []; for (var i = 0; i < pending.length; i++) native(pending[i]); } return hold; }; return 'hold-ready'; })()")
  }
  prove <- function(id, also = character()) {
    install_hold()
    before <- json_pull(state_expr(id))
    pull("window.__viHoldMotion(true)")
    click_next(id)
    Sys.sleep(0.15)
    mid <- json_pull(state_expr(id))
    extra <- lapply(also, function(other) json_pull(state_expr(other)))
    names(extra) <- also
    list(before = before, mid = mid, extra = extra)
  }
  finish <- function(id, supplied) {
    pull("window.__viHoldMotion(false)")
    landed <- NULL
    for (i in 1:50) {
      Sys.sleep(0.08)
      landed <- json_pull(state_expr(id))
      if (identical(landed$phase, "supplied")) break
    }
    list(landed = landed, supplied = supplied)
  }

  report <- list()
  note("open inquiry")
  report$inquiry_ready <- open_page(pages$inquiry, 1600)
  shot("vi-inquiry-scope.png")
  click_next("scope-scene")
  Sys.sleep(0.7)
  shot("vi-inquiry-scope-infeasible.png")

  note("open network")
  report$network_ready <- open_page(pages$network, 1900)
  shot("vi-network-diffusion.png")
  click_next("network-state")
  Sys.sleep(0.7)
  shot("vi-network-diffusion-step.png")

  note("open probability")
  report$probability_ready <- open_page(pages$probability, 1900)
  Sys.sleep(0.8)
  report$probability_pixels <- pixels()
  shot("vi-probability-geometry.png")
  proved <- prove("probability-motion")
  report$probability_before <- proved$before
  report$probability_mid <- proved$mid
  report$probability_mid_pixels <- pixels()
  shot("vi-probability-motion-mid.png")
  done <- finish("probability-motion", proved$mid$lineSupplied)
  report$probability_landed <- done$landed
  pull("(function(){ window.__viMatchMedia = window.matchMedia; window.matchMedia = function(query) { return {matches: String(query).indexOf('reduce') >= 0, media: String(query), addListener: function(){}, removeListener: function(){}, addEventListener: function(){}, removeEventListener: function(){}}; }; return 'reduced'; })()")
  click_next("probability-motion")
  Sys.sleep(0.2)
  report$probability_reduced <- json_pull(state_expr("probability-motion"))
  pull("window.matchMedia = window.__viMatchMedia; 'restored'")

  note("open forecast")
  report$forecast_ready <- open_page(pages$forecast, 1400)
  shot("vi-regime-forecast.png")
  click_next("forecast-series")
  Sys.sleep(0.5)
  shot("vi-regime-forecast-quiet.png")

  note("open math")
  report$math_ready <- open_page(pages$math, 1700)
  shot("vi-mathematical-structure.png")

  note("open frontier")
  report$frontier_ready <- open_page(pages$frontier, 1400)
  shot("vi-decision-frontier.png")

  note("open ranking")
  report$ranking_ready <- open_page(pages$ranking, 1700)
  report$ranking_elapsed <- ranking$ranking_elapsed
  shot("vi-ranking-stability.png")

  note("open measurement")
  report$measurement_ready <- open_page(pages$measurement, 1400)
  report$measurement_elapsed <- measurement$measurement_elapsed
  shot("vi-measurement-architecture.png")

  note("open structural")
  report$structural_ready <- open_page(pages$structural, 1400)
  report$structural_elapsed <- structural$structural_elapsed
  shot("vi-structural-decomposition.png")

  note("open survey")
  report$survey_ready <- open_page(pages$survey, 1400)
  report$survey_elapsed <- survey$survey_elapsed
  shot("vi-survey-population.png")

  note("open financial")
  report$financial_ready <- open_page(pages$financial, 1800)
  report$financial_elapsed <- financial$financial_elapsed
  report$financial_heap <- pull("(performance && performance.memory) ? performance.memory.usedJSHeapSize : null")
  shot("vi-financial-claim.png")

  note("open motion")
  report$motion_ready <- open_page(pages$motion, 1900)
  Sys.sleep(1)
  report$motion_pixels <- pixels()
  proved_motion <- prove("motion-surface", c("motion-path", "motion-field"))
  report$motion_before <- proved_motion$before
  report$motion_mid <- proved_motion$mid
  report$motion_path_mid <- proved_motion$extra[["motion-path"]]
  report$motion_field_mid <- proved_motion$extra[["motion-field"]]
  report$motion_mid_pixels <- pixels()
  mid_path <- file.path(tempdir(), "vi-motion-board-mid-new.png")
  b$screenshot(mid_path, selector = ".vi-board-frame")
  done_motion <- finish("motion-surface", proved_motion$mid$lineSupplied)
  report$motion_landed <- done_motion$landed
  report$motion_mid_file <- mid_path

  names <- c(
    "vi-inquiry-scope.png", "vi-inquiry-scope-infeasible.png",
    "vi-network-diffusion.png", "vi-network-diffusion-step.png",
    "vi-probability-geometry.png", "vi-probability-motion-mid.png",
    "vi-regime-forecast.png", "vi-regime-forecast-quiet.png",
    "vi-mathematical-structure.png", "vi-decision-frontier.png",
    "vi-ranking-stability.png", "vi-measurement-architecture.png",
    "vi-structural-decomposition.png", "vi-survey-population.png",
    "vi-financial-claim.png"
  )
  report$figures <- file.info(file.path(fig, names))$size
  names(report$figures) <- names
  report$motion_mid_bytes <- file.info(mid_path)$size
  writeLines(toJSON(report, auto_unbox = TRUE, pretty = TRUE, null = "null", digits = 8), report_path)
  note("wrote report")

  fail <- c()
  moved <- function(visual, supplied) {
    visual <- as.numeric(unlist(visual))
    supplied <- as.numeric(unlist(supplied))
    length(visual) == 3L && length(supplied) == 3L && any(abs(visual - supplied) > 1e-8)
  }
  ready_names <- c(
    "inquiry_ready", "network_ready", "probability_ready", "forecast_ready",
    "math_ready", "frontier_ready", "ranking_ready", "measurement_ready",
    "structural_ready", "survey_ready", "financial_ready", "motion_ready"
  )
  if (any(vapply(report[ready_names], function(x) !is.numeric(x) || x < 1, logical(1)))) {
    fail <- c(fail, "widgets")
  }
  if (any(!is.finite(report$figures)) || any(report$figures < 20000)) fail <- c(fail, "screenshot size")
  if (!is.numeric(report$probability_pixels) || report$probability_pixels < 1) fail <- c(fail, "probability webgl")
  if (!identical(report$probability_mid$phase, "visual")) fail <- c(fail, "probability phase")
  if (!isTRUE(report$probability_mid$caption)) fail <- c(fail, "probability caption")
  if (!moved(report$probability_mid$lineVisual, report$probability_mid$lineSupplied)) fail <- c(fail, "probability supplied")
  if (!identical(report$probability_mid$linePaint, "visual")) fail <- c(fail, "probability paint")
  if (!is.numeric(report$probability_mid$suppliedRows) || report$probability_mid$suppliedRows < 1) fail <- c(fail, "probability supplied rows")
  if (!is.numeric(report$probability_landed$suppliedRows) || report$probability_landed$suppliedRows != 0) fail <- c(fail, "probability landed rows")
  if (!identical(report$probability_landed$phase, "supplied")) fail <- c(fail, "probability landed phase")
  if (isTRUE(report$probability_landed$caption)) fail <- c(fail, "probability landed caption")
  landed_visual <- as.numeric(unlist(report$probability_landed$lineVisual))
  landed_target <- as.numeric(unlist(report$probability_mid$lineSupplied))
  if (length(landed_visual) != 3L || any(abs(landed_visual - landed_target) > 1e-6)) fail <- c(fail, "probability landed coordinates")
  if (!identical(report$probability_reduced$phase, "supplied")) fail <- c(fail, "probability reduced")
  if (isTRUE(report$probability_reduced$caption)) fail <- c(fail, "probability reduced caption")
  if (!identical(report$motion_mid$phase, "visual") || !isTRUE(report$motion_mid$caption)) fail <- c(fail, "motion caption")
  if (!is.numeric(report$motion_mid$suppliedRows) || report$motion_mid$suppliedRows < 1) fail <- c(fail, "motion supplied rows")
  if (!is.numeric(report$motion_mid_pixels) || report$motion_mid_pixels < 1) fail <- c(fail, "motion webgl")
  if (!identical(report$motion_landed$phase, "supplied") || isTRUE(report$motion_landed$caption)) fail <- c(fail, "motion landed")
  if (!isTRUE(report$motion_mid$surfaceArray)) fail <- c(fail, "surface array")
  if (!identical(report$motion_path_mid$phase, "visual") || !isTRUE(report$motion_path_mid$caption)) fail <- c(fail, "path phase")
  if (!moved(report$motion_path_mid$lineVisual, report$motion_path_mid$lineSupplied)) fail <- c(fail, "path supplied")
  if (!identical(report$motion_path_mid$linePaint, "visual")) fail <- c(fail, "path paint")
  if (length(fail)) stop(paste("experience checks failed:", paste(fail, collapse = ", ")), call. = FALSE)
  file.copy(mid_path, file.path(fig, "vi-motion-board-mid.png"), overwrite = TRUE)
  note("copied motion mid")
})
