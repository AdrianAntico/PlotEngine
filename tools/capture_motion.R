# Browser proof for matched-vertex motion on the supplied mathematical scene.
# Install this source tree first. Headless Chrome must keep the GPU.
local({
  suppressPackageStartupMessages({
    library(VisualizationIntelligence)
    library(htmltools)
    library(htmlwidgets)
    library(data.table)
    library(chromote)
    library(jsonlite)
  })
  set_chrome_args(c(
    setdiff(default_chrome_args(), "--disable-gpu"),
    "--enable-webgl", "--ignore-gpu-blocklist", "--allow-file-access-from-files"
  ))
  root <- normalizePath(file.path(tempdir(), "vi-motion-capture"), winslash = "/", mustWork = FALSE)
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  fig <- normalizePath("man/figures", winslash = "/", mustWork = TRUE)
  report_path <- "C:/Users/Bizon/AppData/Local/Temp/vi-motion-report.json"
  source("inst/examples/mathematical-evolution.R", local = TRUE)

  page <- tagList(vi_board_html(motion_board), snap_widget, hold_widget)
  directory <- file.path(root, "scene")
  dir.create(directory, recursive = TRUE, showWarnings = FALSE)
  html <- file.path(directory, "index.html")
  save_html(page, html)

  log_path <- "C:/Users/Bizon/AppData/Local/Temp/vi-motion-log.txt"
  writeLines("start", log_path)
  note <- function(...) {
    line <- paste0(...)
    message(line)
    cat(line, "\n", file = log_path, append = TRUE)
  }
  b <- ChromoteSession$new()
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  b$Page$enable()
  b$Runtime$enable()
  b$Console$enable()
  b$Runtime$exceptionThrown(callback = function(msg) {
    note("exception-event")
    try(note("exception ", jsonlite::toJSON(msg, auto_unbox = TRUE, null = "null")), silent = TRUE)
  })
  b$Console$messageAdded(callback = function(msg) {
    note("console-event")
    try(note("console ", jsonlite::toJSON(msg, auto_unbox = TRUE, null = "null")), silent = TRUE)
  })
  b$Page$addScriptToEvaluateOnNewDocument(source = "window.__viErrors=[];window.addEventListener('error',function(e){window.__viErrors.push(String(e.message||e.error));});")
  b$Emulation$setDeviceMetricsOverride(width = 1320, height = 1760, deviceScaleFactor = 1, mobile = FALSE)
  note("navigate")
  tryCatch({
    b$Page$navigate(paste0("file:///", normalizePath(html, winslash = "/")), wait_ = FALSE)
    b$Page$loadEventFired(wait_ = TRUE, timeout_ = 40)
    note("loaded")
  }, error = function(e) note("load error ", conditionMessage(e)))
  err_now <- tryCatch(
    b$Runtime$evaluate("JSON.stringify(window.__viErrors||[])", returnByValue = TRUE)$result$value,
    error = function(e) conditionMessage(e)
  )
  note("errors ", err_now)

  paint <- "(() => { try {
    var canvases = document.querySelectorAll('canvas');
    function colored(px) { return px[3] > 8 && (px[0] < 242 || px[1] < 242 || px[2] < 242); }
    var hits = 0, foundGl = false;
    for (var i = 0; i < canvases.length; i++) {
      var gl = canvases[i].getContext('webgl2') || canvases[i].getContext('webgl');
      if (!gl) continue;
      foundGl = true;
      var px = new Uint8Array(4), w = canvases[i].width, h = canvases[i].height;
      var sx = Math.max(24, Math.floor(w / 18)), sy = Math.max(24, Math.floor(h / 14));
      for (var y = Math.floor(h * 0.18); y < h * 0.82; y += sy) {
        for (var x = Math.floor(w * 0.14); x < w * 0.86; x += sx) {
          gl.readPixels(x, y, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px);
          if (colored(px)) hits++;
        }
      }
    }
    return foundGl ? hits : 0;
  } catch (e) { return 'ERR ' + (e && e.message ? e.message : e); } })()"
  hits <- 0
  for (i in 1:40) {
    Sys.sleep(0.4)
    info <- tryCatch(b$Runtime$evaluate(paint, returnByValue = TRUE), error = function(e) {
      note("paint throw ", conditionMessage(e))
      e
    })
    if (inherits(info, "error")) break
    hits <- info$result$value
    note("paint ", i, " ", paste(hits, collapse = ","))
    if (is.numeric(hits) && hits >= 8) break
  }
  if (!is.numeric(hits) || hits < 8) stop(sprintf("scene painted %s samples", hits), call. = FALSE)

  read_scene <- "(() => {
    function chart(id) { return HTMLWidgets.getInstance(document.getElementById(id)).getChart(); }
    function rows(data) {
      if (!data) return [];
      return data.map(function(item) { return item && item.value ? item.value : item; });
    }
    function seriesBy(id, key) {
      var list = chart(id).getOption().series || [];
      for (var i = 0; i < list.length; i++) if (list[i] && list[i].id === key) return list[i];
      return null;
    }
    function corner(option) {
      var list = option.series || [];
      for (var i = 0; i < list.length; i++) {
        if (!list[i] || list[i].type !== 'surface') continue;
        var data = rows(list[i].data);
        for (var j = 0; j < data.length; j++) {
          if (data[j] && data[j][0] === 0 && data[j][1] === 0) return data[j][2];
        }
      }
      return null;
    }
    function endPoint(id) {
      var series = seriesBy(id, 'vector:mark');
      var data = rows(series && series.data);
      return data[1] ? [data[1][0], data[1][1], data[1][2]] : null;
    }
    function orbit(id) {
      var series = seriesBy(id, 'path:orbit');
      var data = rows(series && series.data);
      return data[0] ? [data[0][0], data[0][1], data[0][2]] : null;
    }
    function heatRest() {
      var data = rows((chart('motion-heat').getOption().series || [])[0] && chart('motion-heat').getOption().series[0].data);
      for (var i = 0; i < data.length; i++) if (data[i] && data[i][0] === 0 && data[i][1] === 0) return data[i][2];
      return null;
    }
    function lineFirst() {
      var data = ((chart('motion-line').getOption().series || [])[0] || {}).data || [];
      var row = data[0] && data[0].value ? data[0].value : data[0];
      return row ? row[1] : null;
    }
    function framePoint(id, key, index) {
      var frame = document.getElementById(id).__viSuppliedFrame;
      var list = frame && frame.series || [];
      var series = null;
      for (var i = 0; i < list.length; i++) if (list[i] && list[i].id === key) series = list[i];
      var data = rows(series && series.data);
      var row = data[index];
      return row ? [row[0], row[1], row[2]] : null;
    }
    function pose() {
      var view = chart('motion-surface').getModel().getComponent('grid3D', 0).option.viewControl;
      return {alpha: view.alpha, beta: view.beta, distance: view.distance};
    }
    function pathLength(id) {
      var list = chart(id).getOption().series || [];
      for (var i = 0; i < list.length; i++) if (list[i] && String(list[i].id || '').indexOf('path:') === 0) return (list[i].data || []).length;
      return null;
    }
    function player(id) {
      var state = window.VIPlayer.state(document.getElementById(id));
      return {index: state.index, playing: state.playing, label: state.label};
    }
    window.__motion = {
      corner: function() { return corner(chart('motion-surface').getOption()); },
      suppliedCorner: function() {
        var frame = document.getElementById('motion-surface').__viSuppliedFrame;
        return frame ? corner(frame) : null;
      },
      heat: heatRest, lineFirst: lineFirst, pose: pose, endPoint: endPoint, orbit: orbit,
      suppliedEnd: function() { return framePoint('motion-field', 'vector:mark', 1); },
      suppliedOrbit: function() { return framePoint('motion-path', 'path:orbit', 0); },
      pathLength: pathLength, player: player,
      errors: function() { return window.__viErrors || []; },
      heap: function() { return performance.memory ? performance.memory.usedJSHeapSize : null; }
    };
    return 'ready';
  })()"
  probe <- tryCatch(b$Runtime$evaluate("1+1", returnByValue = TRUE), error = function(e) e)
  note("arith ", if (inherits(probe, "error")) conditionMessage(probe) else probe$result$value)
  ready <- tryCatch(b$Runtime$evaluate(paste0("try { ", read_scene, " } catch (e) { 'ERR ' + e.message }"), returnByValue = TRUE), error = function(e) e)
  note("probe ", if (inherits(ready, "error")) conditionMessage(ready) else ready$result$value)
  if (inherits(ready, "error") || !identical(ready$result$value, "ready")) stop("motion probe did not install", call. = FALSE)

  pull <- function(expr) {
    js <- sprintf(
      "(function(){ try { return eval(%s); } catch (e) { return {__viError: String(e && (e.stack || e.message || e))}; } })()",
      jsonlite::toJSON(expr, auto_unbox = TRUE)
    )
    info <- tryCatch(
      b$Runtime$evaluate(js, returnByValue = TRUE),
      error = function(e) e
    )
    if (inherits(info, "error")) stop(paste("evaluate failed:", conditionMessage(info)), call. = FALSE)
    if (!is.null(info$exceptionDetails)) {
      detail <- tryCatch(jsonlite::toJSON(info, auto_unbox = TRUE, null = "null", force = TRUE), error = function(e) conditionMessage(e))
      stop(paste("js exception:", info$exceptionDetails$text, detail), call. = FALSE)
    }
    value <- info$result$value
    if (is.list(value) && !is.null(value$`__viError`)) stop(paste(substr(js, 1, 240), value$`__viError`), call. = FALSE)
    value
  }
  json_pull <- function(expr) fromJSON(pull(sprintf("JSON.stringify(%s)", expr)), simplifyVector = TRUE)

  raw <- tryCatch(
    b$Runtime$evaluate("(function(){ try { return window.__motion.corner(); } catch (e) { return 'ERR ' + e.stack; } })()", returnByValue = TRUE),
    error = function(e) e
  )
  note("raw ", if (inherits(raw, "error")) conditionMessage(raw) else jsonlite::toJSON(raw, auto_unbox = TRUE, null = "null", force = TRUE))
  step <- function(name, expr, as_json = FALSE) {
    note("step ", name)
    value <- if (as_json) json_pull(expr) else pull(expr)
    note("step ", name, " ok")
    value
  }
  before <- list(
    corner = step("corner", "window.__motion.corner()"),
    heat = step("heat", "window.__motion.heat()"),
    orbit = step("orbit", "window.__motion.orbit('motion-path')", TRUE),
    endPoint = step("end", "window.__motion.endPoint('motion-field')", TRUE),
    pose = step("pose", "window.__motion.pose()", TRUE),
    lineFirst = step("line", "window.__motion.lineFirst()"),
    heap = step("heap", "window.__motion.heap()"),
    player = step("player", "window.__motion.player('motion-surface')", TRUE)
  )
  b$screenshot(file.path(fig, "vi-motion-board.png"), selector = ".vi-board-frame")

  pull("(function(){ var native = window.requestAnimationFrame.bind(window); var hold = false; var queue = []; window.requestAnimationFrame = function(fn) { if (hold) { queue.push(fn); return 0; } return native(fn); }; window.__viHoldMotion = function(on) { hold = !!on; if (!hold) { var pending = queue; queue = []; for (var i = 0; i < pending.length; i++) native(pending[i]); } return hold; }; return 'hold-ready'; })()")
  immediate <- json_pull("(function(){ var mark = performance.now(); document.getElementById('motion-surface').previousElementSibling.querySelectorAll('button')[2].click(); return {elapsed: performance.now() - mark, corner: window.__motion.corner(), supplied: window.__motion.suppliedCorner(), heat: window.__motion.heat(), orbit: window.__motion.orbit('motion-path'), endPoint: window.__motion.endPoint('motion-field'), suppliedOrbit: window.__motion.suppliedOrbit(), suppliedEnd: window.__motion.suppliedEnd(), pose: window.__motion.pose(), lineFirst: window.__motion.lineFirst()}; })()")
  Sys.sleep(0.62)
  mid <- json_pull("({corner: window.__motion.corner(), supplied: window.__motion.suppliedCorner(), heat: window.__motion.heat(), orbit: window.__motion.orbit('motion-path'), endPoint: window.__motion.endPoint('motion-field'), pose: window.__motion.pose()})")
  pull("window.__viHoldMotion(true)")
  Sys.sleep(0.35)
  b$screenshot(file.path(fig, "vi-motion-board-mid.png"), selector = ".vi-board-frame")
  mid_after <- pull("window.__motion.corner()")
  pull("window.__viHoldMotion(false)")
  landed <- NULL
  for (wait_i in 1:40) {
    Sys.sleep(0.08)
    landed <- json_pull("({corner: window.__motion.corner(), supplied: window.__motion.suppliedCorner(), pose: window.__motion.pose(), heap: window.__motion.heap(), player: window.__motion.player('motion-surface')})")
    if (is.numeric(landed$corner) && is.numeric(landed$supplied) && abs(landed$corner - landed$supplied) < 1e-12) break
  }
  Sys.sleep(0.4)
  b$screenshot(file.path(fig, "vi-motion-board-landed.png"), selector = ".vi-board-frame")

  reduced <- json_pull("(function(){ window.matchMedia = function(query) { return {matches: String(query).indexOf('reduce') >= 0, addListener: function(){}, removeListener: function(){}}; }; document.getElementById('motion-surface').previousElementSibling.querySelectorAll('button')[0].click(); return {corner: window.__motion.corner(), supplied: window.__motion.suppliedCorner(), pose: window.__motion.pose()}; })()")
  pull("(function(){ window.matchMedia = function() { return {matches: false, addListener: function(){}, removeListener: function(){}}; }; return 'restored'; })()")
  pull("document.getElementById('motion-surface').previousElementSibling.querySelectorAll('button')[1].click();")
  Sys.sleep(2.3)
  playing <- json_pull("window.__motion.player('motion-surface')")
  pull("document.getElementById('motion-surface').previousElementSibling.querySelectorAll('button')[1].click();")
  Sys.sleep(2.3)
  paused <- json_pull("window.__motion.player('motion-surface')")

  pull("HTMLWidgets.getInstance(document.getElementById('motion-surface')).getChart().getModel().getComponent('grid3D', 0).option.viewControl.alpha = 61")
  pull("document.getElementById('motion-surface').previousElementSibling.querySelectorAll('button')[2].click();")
  turned <- NULL
  for (wait_turn in 1:40) {
    Sys.sleep(0.08)
    turned <- json_pull("({corner: window.__motion.corner(), supplied: window.__motion.suppliedCorner(), pose: window.__motion.pose()})")
    if (is.numeric(turned$corner) && is.numeric(turned$supplied) && abs(turned$corner - turned$supplied) < 1e-12) break
  }

  snap <- json_pull("(function(){ var el = document.getElementById('motion-snap'); el.previousElementSibling.querySelectorAll('button')[2].click(); var supplied = (el.__viSuppliedFrame.series || []).filter(function(s){ return String(s.id || '').indexOf('path:') === 0; }).map(function(s){ return (s.data || []).length; })[0]; return {length: window.__motion.pathLength('motion-snap'), supplied: supplied}; })()")
  hold <- json_pull("(function(){ var el = document.getElementById('motion-hold'); el.previousElementSibling.querySelectorAll('button')[2].click(); var list = HTMLWidgets.getInstance(el).getChart().getOption().series || []; var z = null; for (var i = 0; i < list.length; i++) { if (String(list[i].id || '').indexOf('path:') !== 0) continue; var row = list[i].data[0]; z = row && row.value ? row.value[2] : row[2]; } return {z: z, supplied: el.__viSuppliedFrame ? true : false}; })()")
  errors <- pull("JSON.stringify(window.__motion.errors())")

  report <- list(
    samples = hits,
    before = before,
    immediate = immediate,
    mid = mid,
    midAfterScreenshot = mid_after,
    landed = landed,
    reduced = reduced,
    playing = playing,
    paused = paused,
    turned = turned,
    snap = snap,
    hold = hold,
    errors = errors,
    figures = file.info(file.path(fig, c("vi-motion-board.png", "vi-motion-board-mid.png", "vi-motion-board-landed.png")))$size
  )
  writeLines(toJSON(report, auto_unbox = TRUE, pretty = TRUE, null = "null"), report_path)
  cat(toJSON(report, auto_unbox = TRUE, pretty = TRUE, null = "null"), "\n")

  fail <- c()
  near <- function(value, target) is.numeric(value) && length(value) == 1L && is.finite(value) && abs(value - target) < 1e-12
  between <- function(value, a, b) is.numeric(value) && length(value) == 1L && is.finite(value) && value > min(a, b) && value < max(a, b)
  same3 <- function(a, b) length(a) == 3L && length(b) == 3L && all(mapply(near, a, b))
  moved3 <- function(a, b) length(a) == 3L && length(b) == 3L && any(mapply(function(x, y) !near(x, y), a, b))
  between3 <- function(value, a, b) {
    length(value) == 3L && all(mapply(function(v, x, y) near(x, y) || between(v, x, y), value, a, b))
  }
  if (!near(before$corner, 1)) fail <- c(fail, "start corner")
  if (!near(before$heat, 0.5)) fail <- c(fail, "heat start")
  if (!near(immediate$corner, before$corner)) fail <- c(fail, "immediate paint")
  if (near(immediate$supplied, before$corner)) fail <- c(fail, "supplied did not change")
  if (!near(immediate$heat, 1)) fail <- c(fail, "heat sync")
  if (near(immediate$lineFirst, before$lineFirst)) fail <- c(fail, "line sync")
  if (!same3(immediate$endPoint, before$endPoint)) fail <- c(fail, "vector immediate")
  if (!same3(immediate$orbit, before$orbit)) fail <- c(fail, "orbit immediate")
  if (!moved3(immediate$suppliedEnd, before$endPoint) || !moved3(immediate$suppliedOrbit, before$orbit)) fail <- c(fail, "supplied geometry")
  if (!between(mid$corner, before$corner, immediate$supplied)) fail <- c(fail, "mid glide")
  if (!between(mid_after, before$corner, immediate$supplied)) fail <- c(fail, "mid photograph")
  if (!near(mid$supplied, immediate$supplied)) fail <- c(fail, "mid supplied")
  if (!between3(mid$endPoint, before$endPoint, immediate$suppliedEnd)) fail <- c(fail, "vector mid")
  if (!between3(mid$orbit, before$orbit, immediate$suppliedOrbit)) fail <- c(fail, "orbit mid")
  if (!near(landed$corner, immediate$supplied)) fail <- c(fail, "landed corner")
  if (!near(landed$supplied, immediate$supplied)) fail <- c(fail, "landed supplied")
  if (!isTRUE(all.equal(immediate$pose$alpha, before$pose$alpha))) fail <- c(fail, "camera immediate")
  if (!isTRUE(all.equal(landed$pose$alpha, before$pose$alpha))) fail <- c(fail, "camera landed")
  if (!isTRUE(all.equal(turned$pose$alpha, 61))) fail <- c(fail, "camera held")
  if (!near(turned$corner, turned$supplied) || near(turned$corner, landed$corner)) fail <- c(fail, "camera seek")
  if (!near(reduced$corner, before$corner)) fail <- c(fail, "reduced snap")
  if (!isTRUE(playing$playing) || !isTRUE(all.equal(playing$index, 2))) fail <- c(fail, "play")
  if (!isTRUE(all.equal(paused$playing, FALSE)) || !isTRUE(all.equal(paused$index, playing$index))) fail <- c(fail, "pause")
  if (!isTRUE(all.equal(snap$length, 5))) fail <- c(fail, "topology snap")
  if (!near(hold$z, 1)) fail <- c(fail, "motion off")
  if (grepl("TypeError|Error", errors)) fail <- c(fail, "page errors")
  if (any(report$figures < 8000)) fail <- c(fail, "screenshot size")
  if (length(fail)) stop(paste("motion checks failed:", paste(fail, collapse = ", ")), call. = FALSE)
})
