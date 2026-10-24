# Headless Edge qualification for VisualizationIntelligence configuration 0.3.0.
# Run with the package already on .libPaths.

suppressPackageStartupMessages(library(VisualizationIntelligence))
suppressPackageStartupMessages(library(htmlwidgets))
suppressPackageStartupMessages(library(jsonlite))

args <- commandArgs(trailingOnly = TRUE)
out_root <- if (length(args) >= 1L) args[[1]] else file.path(tempdir(), "vi-0.3.0-config")
dir.create(out_root, recursive = TRUE, showWarnings = FALSE)
source(system.file("examples", "configuration-0.3.0.R", package = "VisualizationIntelligence"), local = TRUE)
examples <- vi_configuration_examples()

browsers <- c(
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
  "C:/Program Files/Microsoft/Edge/Application/msedge.exe"
)
browser <- browsers[file.exists(browsers)][1]
if (is.na(browser)) stop("Microsoft Edge was not found.", call. = FALSE)

probe_js <- '(function () {
  function writeProbe() {
    var charts = [];
    document.querySelectorAll("div").forEach(function (el) {
      if (!window.echarts || !echarts.getInstanceByDom) return;
      var chart = echarts.getInstanceByDom(el);
      if (!chart) return;
      var opt = chart.getOption() || {};
      var series = opt.series || [];
      var legend = opt.legend && opt.legend[0] ? opt.legend[0] : {};
      var tooltip = opt.tooltip && opt.tooltip[0] ? opt.tooltip[0] : {};
      var xAxis = opt.xAxis && opt.xAxis[0] ? opt.xAxis[0] : {};
      var aria = opt.aria || {};
      charts.push({
        id: el.id || "",
        width: chart.getWidth(),
        height: chart.getHeight(),
        background: opt.backgroundColor || null,
        series: series.map(function (s) {
          return {
            type: s.type || null,
            name: s.name || null,
            yAxisIndex: s.yAxisIndex == null ? null : s.yAxisIndex,
            itemColor: s.itemStyle && s.itemStyle.color ? s.itemStyle.color : null,
            lineWidth: s.lineStyle && s.lineStyle.width != null ? s.lineStyle.width : null,
            lineType: s.lineStyle && s.lineStyle.type ? s.lineStyle.type : null,
            area: !!(s.areaStyle) && !Array.isArray(s.areaStyle),
            focus: s.emphasis && s.emphasis.focus ? s.emphasis.focus : null
          };
        }),
        yAxisCount: Array.isArray(opt.yAxis) ? opt.yAxis.length : (opt.yAxis ? 1 : 0),
        tooltipTrigger: tooltip.trigger || null,
        pointer: tooltip.axisPointer && tooltip.axisPointer.type ? tooltip.axisPointer.type : null,
        legendLeft: legend.left == null ? null : String(legend.left),
        legendShow: legend.show !== false,
        xTick: xAxis.axisTick ? xAxis.axisTick.show !== false : null,
        save: !!(opt.toolbox && opt.toolbox[0] && opt.toolbox[0].feature && opt.toolbox[0].feature.saveAsImage),
        decal: !!(aria.decal && (aria.decal.show || (aria.decal.decals && aria.decal.decals.length))),
        title: (opt.title && opt.title[0] && opt.title[0].text) ? String(opt.title[0].text) : "",
        dataZoom: (opt.dataZoom || []).map(function (z) {
          return z && z.xAxisIndex != null ? z.xAxisIndex : null;
        })
      });
    });
    var pre = document.createElement("pre");
    pre.id = "probe";
    pre.style.cssText = "position:absolute;width:1px;height:1px;overflow:hidden;";
    pre.textContent = JSON.stringify(charts);
    document.body.appendChild(pre);
  }
  setTimeout(writeProbe, 1200);
})();'

save_page <- function(name, widget) {
  directory <- file.path(out_root, name)
  dir.create(directory, recursive = TRUE, showWarnings = FALSE)
  path <- file.path(directory, "index.html")
  htmlwidgets::saveWidget(widget, path, selfcontained = FALSE)
  html <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  if (!grepl('id="probe"', html, fixed = TRUE)) {
    html <- sub("</body>", paste0("<script>", probe_js, "</script>\n</body>"), html, fixed = TRUE)
    writeLines(html, path, useBytes = TRUE)
  }
  path
}

render_page <- function(name, viewport = "1000,720") {
  directory <- file.path(out_root, name)
  html_path <- normalizePath(file.path(directory, "index.html"), winslash = "/")
  png <- file.path(directory, "shot.png")
  dom <- file.path(directory, "dom.html")
  err <- file.path(directory, "browser.err")
  profile <- file.path(out_root, "profiles", name)
  dir.create(profile, recursive = TRUE, showWarnings = FALSE)
  status <- system2(browser, c(
    "--headless=new",
    "--disable-gpu",
    "--no-first-run",
    "--disable-extensions",
    "--hide-scrollbars",
    "--allow-file-access-from-files",
    paste0("--user-data-dir=", normalizePath(profile, winslash = "/")),
    paste0("--window-size=", viewport),
    "--virtual-time-budget=7000",
    "--dump-dom",
    paste0("--screenshot=", normalizePath(png, winslash = "/", mustWork = FALSE)),
    paste0("file:///", html_path)
  ), stdout = dom, stderr = err, wait = TRUE)
  raw <- paste(readLines(dom, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  probe <- NULL
  start <- regexpr('id="probe"', raw, fixed = TRUE)
  if (start[[1]] > 0L) {
    rest <- substr(raw, start[[1]], nchar(raw))
    gt <- regexpr(">", rest, fixed = TRUE)
    rest <- substr(rest, gt[[1]] + 1L, nchar(rest))
    end <- regexpr("</pre>", rest, fixed = TRUE)
    if (end[[1]] > 0L) {
      probe <- jsonlite::fromJSON(gsub("\n", "", substr(rest, 1, end[[1]] - 1), fixed = TRUE), simplifyVector = FALSE)
    }
  }
  list(status = status, png = png, probe = probe, png_bytes = if (file.exists(png)) file.info(png)$size else NA_real_)
}

failures <- character()
check <- function(name, ok, detail = "") {
  if (!isTRUE(ok)) failures[[length(failures) + 1L]] <<- paste0(name, ": ", detail)
}

pages <- list(
  simple = list(id = "simple", viewport = "1000,720"),
  mixed = list(id = "mixed", viewport = "1000,720"),
  midnight = list(id = "midnight", viewport = "1000,720"),
  paper = list(id = "paper", viewport = "1000,720"),
  series_override = list(id = "series", viewport = "1000,720"),
  legend_tooltip = list(id = "legend", viewport = "1000,720"),
  advanced = list(id = "advanced", viewport = "1000,720"),
  advanced_narrow = list(id = "advanced", viewport = "480,640", example = "advanced"),
  reused = list(id = "reused", viewport = "1000,720")
)

for (page_name in names(pages)) {
  spec <- pages[[page_name]]
  example_name <- if (!is.null(spec$example)) spec$example else page_name
  resolved <- examples[[example_name]]
  check(paste0(page_name, "-resolved"), length(resolved$report$invalid) == 0, paste(length(resolved$report$invalid)))
  widget <- vi_render(resolved$option, width = "100%", height = "640px", elementId = spec$id)
  save_page(page_name, widget)
  rendered <- render_page(page_name, spec$viewport)
  chart <- if (is.null(rendered$probe) || !length(rendered$probe)) NULL else rendered$probe[[1]]
  check(paste0(page_name, "-probe"), !is.null(chart), paste("status", rendered$status))
  check(paste0(page_name, "-png"), is.finite(rendered$png_bytes) && rendered$png_bytes > 5000, paste(rendered$png_bytes))
  if (is.null(chart)) next
  check(paste0(page_name, "-size"), isTRUE(chart$width > 200 && chart$height > 200), paste(chart$width, chart$height))
  check(paste0(page_name, "-series"), length(chart$series) == length(resolved$option$series), paste(length(chart$series)))
  if (identical(page_name, "simple")) {
    check("simple-type", identical(chart$series[[1]]$type, "bar"), chart$series[[1]]$type)
    check("simple-title", identical(chart$title, "Supplied actual"), chart$title)
  }
  if (identical(page_name, "mixed")) {
    types <- vapply(chart$series, function(s) as.character(s$type), character(1))
    check("mixed-types", identical(types, c("bar", "line", "line")), paste(types, collapse = ","))
    check("mixed-axes", identical(as.integer(chart$yAxisCount), 2L), as.character(chart$yAxisCount))
    check("mixed-area", isTRUE(chart$series[[3]]$area), "")
    check("mixed-trigger", identical(chart$tooltipTrigger, "axis"), as.character(chart$tooltipTrigger))
  }
  if (identical(page_name, "midnight")) check("midnight-bg", identical(chart$background, "#111827"), as.character(chart$background))
  if (identical(page_name, "paper")) check("paper-bg", identical(chart$background, "#fffdf8"), as.character(chart$background))
  if (identical(page_name, "series_override")) {
    check("series-color", identical(tolower(as.character(chart$series[[1]]$itemColor)), "#b33d53"), as.character(chart$series[[1]]$itemColor))
    check("series-dash", identical(as.character(chart$series[[2]]$lineType), "dashed"), as.character(chart$series[[2]]$lineType))
  }
  if (identical(page_name, "legend_tooltip")) {
    check("legend-left", identical(chart$legendLeft, "12"), as.character(chart$legendLeft))
    check("legend-trigger", identical(chart$tooltipTrigger, "item"), as.character(chart$tooltipTrigger))
  }
  if (identical(page_name, "advanced")) {
    check("advanced-focus", identical(as.character(chart$series[[1]]$focus), "series"), as.character(chart$series[[1]]$focus))
    check("advanced-pointer", identical(as.character(chart$pointer), "cross"), as.character(chart$pointer))
    check("advanced-legend", isTRUE(chart$legendShow), "")
  }
  if (identical(page_name, "advanced_narrow")) {
    check("narrow-legend", identical(chart$legendShow, FALSE), as.character(chart$legendShow))
  }
  if (identical(page_name, "reused")) {
    check("reused-tick", identical(chart$xTick, FALSE), as.character(chart$xTick))
    check("reused-save", isTRUE(chart$save), "")
  }
}

zoom_user <- vi_zoom_options(axes = c(0L, 1L))
zoom_user$xAxis <- list(
  list(type = "category", data = c("Q1", "Q2", "Q3", "Q4")),
  list(type = "category", data = c("Q1", "Q2", "Q3", "Q4"))
)
zoom_user$yAxis <- list(type = "value")
zoom_user$series <- list(
  list(type = "bar", name = "Actual", data = c(80, 110, 128, 105), xAxisIndex = 0L),
  list(type = "line", name = "Planned", data = c(90, 100, 120, 115), xAxisIndex = 1L)
)
zoom_resolved <- vi_resolve_config(family = "cartesian", user = zoom_user, defaults = FALSE)
check("zoom-resolved", length(zoom_resolved$report$invalid) == 0, paste(length(zoom_resolved$report$invalid)))
check(
  "zoom-shape",
  identical(zoom_resolved$option$dataZoom[[1]]$xAxisIndex, list(0L, 1L)),
  paste(unlist(zoom_resolved$option$dataZoom[[1]]$xAxisIndex), collapse = ",")
)
save_page("zoom_index", vi_render(zoom_resolved$option, width = "100%", height = "640px", elementId = "zoom"))
zoom_rendered <- render_page("zoom_index", "1000,720")
zoom_chart <- if (is.null(zoom_rendered$probe) || !length(zoom_rendered$probe)) NULL else zoom_rendered$probe[[1]]
check("zoom-probe", !is.null(zoom_chart), paste("status", zoom_rendered$status))
check("zoom-png", is.finite(zoom_rendered$png_bytes) && zoom_rendered$png_bytes > 5000, paste(zoom_rendered$png_bytes))
if (!is.null(zoom_chart)) {
  check("zoom-series", length(zoom_chart$series) == 2L, paste(length(zoom_chart$series)))
  indexes <- unlist(zoom_chart$dataZoom)
  check("zoom-indexes", identical(sort(unique(as.integer(indexes))), c(0L, 1L)), paste(indexes, collapse = ","))
}
bad_font <- tryCatch(
  vi_resolve_config(
    user = list(textStyle = list(fontSize = list(bad = 12))),
    allow_unknown = TRUE,
    defaults = FALSE
  ),
  error = function(e) e
)
check(
  "numeric-object-refused",
  inherits(bad_font, "error") && grepl("textStyle.fontSize", bad_font$message, fixed = TRUE),
  if (inherits(bad_font, "error")) bad_font$message else "resolved"
)

writeLines(if (length(failures)) failures else "OK", file.path(out_root, "failures.txt"))
cat(paste0("CONFIG_BROWSER ", if (length(failures)) "FAIL" else "OK", " ", length(failures), "\n"))
if (length(failures)) {
  cat(paste(failures, collapse = "\n"), "\n")
  quit(status = 1)
}
