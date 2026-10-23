# Headless Edge qualification for the VisualizationIntelligence 0.1.1
# rendering contract. Run with VisualizationIntelligence already on .libPaths.

local({
  message("library")
})

suppressPackageStartupMessages(library(VisualizationIntelligence))
suppressPackageStartupMessages(library(htmlwidgets))
suppressPackageStartupMessages(library(jsonlite))

args <- commandArgs(trailingOnly = TRUE)
out_root <- if (length(args) >= 1L) args[[1]] else file.path(tempdir(), "vi-0.1.1-qualify")
dir.create(out_root, recursive = TRUE, showWarnings = FALSE)

browsers <- c(
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
  "C:/Program Files/Microsoft/Edge/Application/msedge.exe"
)
browser <- browsers[file.exists(browsers)][1]
if (is.na(browser)) {
  stop("Microsoft Edge was not found.", call. = FALSE)
}

probe_js <- '(function () {
  function writeProbe() {
    var charts = [];
    if (!window.echarts || !echarts.getInstanceByDom) {
      charts.push({ error: "echarts missing" });
    } else {
      document.querySelectorAll("div").forEach(function (el) {
        var chart = echarts.getInstanceByDom(el);
        if (!chart) return;
        var opt = chart.getOption() || {};
        var svg = el.querySelector("svg");
        var svgText = svg ? svg.innerHTML : "";
        var handlers = chart._$handlers && chart._$handlers.click ? chart._$handlers.click.length : 0;
        charts.push({
          id: el.id || "",
          width: chart.getWidth(),
          height: chart.getHeight(),
          series: (opt.series || []).map(function (s) {
            return { type: s.type || null, name: s.name || null, yAxisIndex: s.yAxisIndex == null ? null : s.yAxisIndex };
          }),
          yAxis: (opt.yAxis || []).map(function (axis) {
            return { type: axis.type || null, name: axis.name || null };
          }),
          background: opt.backgroundColor || null,
          color: opt.color || null,
          pathCount: el.querySelectorAll("path").length,
          circleCount: el.querySelectorAll("circle").length,
          ellipseCount: el.querySelectorAll("ellipse").length,
          svgHasMark: svgText.indexOf("c3107a") >= 0 || svgText.indexOf("195,16,122") >= 0 || svgText.indexOf("195, 16, 122") >= 0,
          datasetDimensions: opt.dataset && opt.dataset[0] ? opt.dataset[0].dimensions || null : null,
          datasetId: opt.dataset && opt.dataset[0] ? opt.dataset[0].id || null : null,
          clickHandlers: handlers,
          viHandlers: el.getAttribute("data-vi-handlers"),
          viRenderer: el.getAttribute("data-vi-renderer"),
          viTheme: el.getAttribute("data-vi-theme"),
          text: (el.innerText || "").replace(/\\s+/g, " ").slice(0, 500)
        });
      });
    }
    function hexNum(n) {
      if (n === null || n === undefined) return "null";
      var buf = new ArrayBuffer(8);
      var view = new Float64Array(buf);
      var bytes = new Uint8Array(buf);
      view[0] = n;
      var hex = "";
      for (var i = 0; i < 8; i++) hex += ("0" + bytes[i].toString(16)).slice(-2);
      if (Object.is(n, -0)) return "neg0:" + hex;
      if (n === Infinity) return "Inf:" + hex;
      if (n === -Infinity) return "-Inf:" + hex;
      return hex;
    }
    charts.forEach(function (chart) {
      if (chart.id === "transmission") {
        var script = document.querySelector("script[data-for=\\"transmission\\"]");
        var parsed = JSON.parse(script.textContent);
        var rows = parsed.x.option.dataset.source;
        chart.wireHex = rows.map(function (row) { return hexNum(row.y); });
        var live = echarts.getInstanceByDom(document.getElementById("transmission"));
        var source = live && live.getOption().dataset && live.getOption().dataset[0]
          ? live.getOption().dataset[0].source : null;
        chart.optionHex = source ? source.map(function (row) { return hexNum(row.y); }) : null;
      }
      if (chart.id === "recovery") {
        try {
          var inst = HTMLWidgets.find("#recovery");
          var before = inst.getChart();
          var raw = JSON.parse(document.querySelector("script[data-for=\\"recovery\\"]").textContent);
          inst.renderValue(raw.x);
          var after = inst.getChart();
          chart.recovered = !!(after && after !== before && after.getWidth() > 0 && after.getOption().series[0].type === "bar");
        } catch (err) {
          chart.recovered = false;
          chart.recoveryError = String(err);
        }
      }
    });
    var pre = document.createElement("pre");
    pre.id = "probe";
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
    probe_tag <- paste0("<script>", probe_js, "</script>")
    html <- sub("</body>", paste0(probe_tag, "\n</body>"), html, fixed = TRUE)
    writeLines(html, path, useBytes = TRUE)
  }
  path
}

render_page <- function(name) {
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
    "--window-size=1000,720",
    "--virtual-time-budget=7000",
    "--dump-dom",
    paste0("--screenshot=", normalizePath(png, winslash = "/", mustWork = FALSE)),
    paste0("file:///", html_path)
  ), stdout = dom, stderr = err, wait = TRUE)
  raw <- paste(readLines(dom, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  start <- regexpr('<pre id="probe">', raw, fixed = TRUE)
  probe <- NULL
  if (start[[1]] > 0L) {
    rest <- substr(raw, start[[1]] + nchar('<pre id="probe">'), nchar(raw))
    end <- regexpr("</pre>", rest, fixed = TRUE)
    if (end[[1]] > 0L) {
      text <- gsub("\n", "", substr(rest, 1, end[[1]] - 1), fixed = TRUE)
      probe <- jsonlite::fromJSON(text, simplifyVector = FALSE)
    }
  }
  list(status = status, png = png, probe = probe, png_bytes = if (file.exists(png)) file.info(png)$size else NA_real_)
}

failures <- character()
check <- function(name, ok, detail) {
  if (!isTRUE(ok)) {
    failures[[length(failures) + 1L]] <<- paste0(name, ": ", detail)
  }
}

color_has <- function(colors, hex) {
  if (is.null(colors)) return(FALSE)
  any(vapply(colors, function(value) identical(tolower(as.character(value)), tolower(hex)), logical(1)))
}

background_is <- function(value, hex) {
  if (is.null(value)) return(FALSE)
  text <- tolower(as.character(value))
  if (identical(text, tolower(hex))) return(TRUE)
  rgb <- switch(tolower(hex),
    "#1b1e2b" = c("rgb(27,30,43)", "rgb(27, 30, 43)"),
    "#102030" = c("rgb(16,32,48)", "rgb(16, 32, 48)"),
    character()
  )
  text %in% rgb
}

first_chart <- function(rendered) {
  probe <- rendered$probe
  if (is.null(probe) || length(probe) < 1L) return(NULL)
  probe[[1]]
}

results <- list()

mixed <- list(
  title = list(text = "Mixed bar and line", left = "center"),
  xAxis = list(type = "category", data = list("Jan", "1+2", "true", "Apr")),
  yAxis = list(
    list(type = "value", name = "Water"),
    list(type = "value", name = "Temp")
  ),
  series = list(
    list(
      name = "Rain", type = "bar", data = c(10, 20, 30, 40),
      label = list(show = TRUE, formatter = "function(p){return 'X'+p.value;}")
    ),
    list(name = "Evap", type = "bar", data = c(5, 15, 25, 35)),
    list(name = "Temp", type = "line", yAxisIndex = 1L, data = c(2, 4, 6, 8))
  )
)
mixed_widget <- vi_render(
  vi_chart(mixed, vi_controls(renderer = "svg")),
  width = 960, height = 560, elementId = "mixed"
)
check("mixed-r", identical(mixed_widget$x$option$series[[3]]$yAxisIndex, 1L), "R yAxisIndex")
save_page("mixed", mixed_widget)

sankey <- list(
  title = list(text = "Sankey", left = "center"),
  series = list(list(
    type = "sankey",
    layout = "none",
    data = lapply(c("a", "b", "a1", "a2", "b1", "c"), function(name) list(name = name)),
    links = list(
      list(source = "a", target = "a1", value = 5),
      list(source = "a", target = "a2", value = 3),
      list(source = "b", target = "b1", value = 8),
      list(source = "a", target = "b1", value = 3),
      list(source = "b1", target = "a1", value = 1),
      list(source = "b1", target = "c", value = 2)
    )
  ))
)
save_page("sankey", vi_render(
  vi_chart(sankey, vi_controls(renderer = "svg")),
  width = 960, height = 560, elementId = "sankey"
))

theme_option <- list(
  backgroundColor = "#1b1e2b",
  color = list("#e8a838", "#7eb6d9"),
  title = list(text = "Theme option", left = "center"),
  xAxis = list(type = "category", data = list("Mon", "Tue", "Wed", "Thu")),
  yAxis = list(list(type = "value")),
  series = list(
    list(name = "Alpha", type = "bar", data = c(12, 18, 9, 15)),
    list(name = "Beta", type = "line", data = c(8, 11, 14, 10))
  )
)
save_page("theme-option", vi_render(
  vi_chart(theme_option, vi_controls(renderer = "svg")),
  width = 960, height = 560, elementId = "theme-option"
))

theme_base <- list(
  title = list(text = "Registered theme", left = "center"),
  xAxis = list(type = "category", data = list("Mon", "Tue", "Wed")),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", data = c(4, 8, 3)))
)
save_page("theme-register", vi_render(
  vi_chart(theme_base, vi_controls(
    renderer = "svg",
    theme = "viLab",
    register_theme = list(name = "viLab", theme = list(backgroundColor = "#102030", color = list("#abcdef")))
  )),
  width = 960, height = 560, elementId = "theme-register"
))

dark_option <- list(
  title = list(text = "Built-in dark", left = "center"),
  xAxis = list(type = "category", data = list("Mon", "Tue")),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", data = c(2, 5)))
)
save_page("theme-dark", vi_render(
  vi_chart(dark_option, vi_controls(renderer = "svg", theme = "dark")),
  width = 960, height = 560, elementId = "theme-dark"
))

events <- list(
  title = list(text = "Events", left = "center"),
  tooltip = list(trigger = "axis"),
  xAxis = list(type = "category", data = list("Jan", "Feb", "Mar", "Apr")),
  yAxis = list(type = "value"),
  series = list(list(name = "Rain", type = "bar", data = c(10, 22, 28, 43)))
)
save_page("events", vi_render(
  vi_chart(events, vi_controls(
    renderer = "svg",
    on = vi_on("click", "function(params){return params.name;}")
  )),
  width = 960, height = 560, elementId = "events"
))

custom <- list(
  title = list(text = "Custom series", left = "center"),
  xAxis = list(type = "value", min = 0, max = 100),
  yAxis = list(type = "value", min = 0, max = 100),
  series = list(list(
    type = "custom",
    name = "marks",
    data = list(list(10, 20), list(40, 60), list(70, 30)),
    renderItem = htmlwidgets::JS("function(params, api) { var p = api.coord([api.value(0), api.value(1)]); return {type:'circle', shape:{cx:p[0], cy:p[1], r:14}, style: api.style({fill:'#c3107a'})}; }")
  ))
)
save_page("custom", vi_render(
  vi_chart(custom, vi_controls(renderer = "svg")),
  width = 960, height = 560, elementId = "custom"
))

payload_option <- list(
  title = list(text = "Payload dataset", left = "center"),
  xAxis = list(type = "category"),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", name = "amount", encode = list(x = "product", y = "amount")))
)
payload_frame <- data.frame(
  product = c("Matcha", "Walnut"),
  amount = c(43.3, 72.4),
  stringsAsFactors = FALSE
)
save_page("payload", vi_render(
  vi_chart(payload_option, vi_controls(renderer = "svg")),
  vi_payload(payload_frame, id = "products"),
  width = 960, height = 560, elementId = "payload"
))

transmission_y <- c(
  1 + 2^-52,
  .Machine$double.xmin,
  .Machine$double.xmax,
  -42.5,
  NA_real_,
  0.1,
  pi
)
transmission <- list(
  title = list(text = "Transmission", left = "center"),
  xAxis = list(type = "category", data = list("a", "b", "c")),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", data = c(1, 2, 3))),
  dataset = list(source = lapply(transmission_y, function(value) list(y = value)))
)
save_page("transmission", vi_render(
  vi_chart(transmission, vi_controls(renderer = "svg")),
  width = 960, height = 560, elementId = "transmission"
))

recovery <- list(
  title = list(text = "Recovery", left = "center"),
  xAxis = list(type = "category", data = list("a", "b")),
  yAxis = list(type = "value"),
  series = list(list(type = "bar", data = c(4, 9)))
)
save_page("recovery", vi_render(
  vi_chart(recovery, vi_controls(renderer = "svg")),
  width = 960, height = 560, elementId = "recovery"
))

mixed_html <- paste(readLines(file.path(out_root, "mixed", "index.html"), warn = FALSE), collapse = "\n")
check(
  "offline-bundle",
  grepl("echarts.min.js", mixed_html, fixed = TRUE) &&
    !grepl("https?://", mixed_html) &&
    length(list.files(file.path(out_root, "mixed"), pattern = "echarts.min.js", recursive = TRUE)) == 1L,
  "local echarts bundle"
)

pages <- c(
  "mixed", "sankey", "theme-option", "theme-register", "theme-dark",
  "events", "custom", "payload", "transmission", "recovery"
)
for (name in pages) {
  message("render ", name)
  rendered <- render_page(name)
  chart <- first_chart(rendered)
  results[[name]] <- list(
    browser_status = rendered$status,
    png_bytes = rendered$png_bytes,
    probe = rendered$probe
  )
  check(paste0(name, "-browser"), identical(rendered$status, 0L), paste("status", rendered$status))
  check(paste0(name, "-shot"), isTRUE(rendered$png_bytes > 1000), paste("png", rendered$png_bytes))
  check(paste0(name, "-probe"), !is.null(chart), "probe missing")
  if (is.null(chart)) next
  check(paste0(name, "-size"), isTRUE(chart$width > 400 && chart$height > 200), paste(chart$width, chart$height))
  check(paste0(name, "-svg"), identical(chart$viRenderer, "svg"), paste("renderer", chart$viRenderer))
}

chart_of <- function(name) {
  probe <- results[[name]]$probe
  if (is.null(probe) || length(probe) < 1L) return(NULL)
  probe[[1]]
}

mixed_chart <- chart_of("mixed")
if (!is.null(mixed_chart)) {
  temp <- NULL
  for (series in mixed_chart$series) {
    if (identical(series$name, "Temp")) temp <- series
  }
  check("mixed-index", !is.null(temp) && isTRUE(temp$yAxisIndex == 1), "Temp yAxisIndex")
  check("mixed-axes", length(mixed_chart$yAxis) == 2L, "yAxis count")
  check("mixed-scale", grepl("2 4 6 8", mixed_chart$text, fixed = TRUE), mixed_chart$text)
  check("mixed-string", grepl("function(p)", mixed_chart$text, fixed = TRUE), "formatter painted as text")
}

sankey_chart <- chart_of("sankey")
if (!is.null(sankey_chart)) {
  check("sankey-type", identical(sankey_chart$series[[1]]$type, "sankey"), "series type")
  check("sankey-paths", isTRUE(sankey_chart$pathCount > 0), paste("paths", sankey_chart$pathCount))
  check("sankey-title", grepl("Sankey", sankey_chart$text, fixed = TRUE), sankey_chart$text)
}

theme_chart <- chart_of("theme-option")
if (!is.null(theme_chart)) {
  check("theme-background", background_is(theme_chart$background, "#1b1e2b"), paste(theme_chart$background))
  check("theme-color", color_has(theme_chart$color, "#e8a838"), paste(unlist(theme_chart$color), collapse = ","))
}

register_chart <- chart_of("theme-register")
if (!is.null(register_chart)) {
  check("register-theme", identical(register_chart$viTheme, "viLab"), paste(register_chart$viTheme))
  check("register-background", background_is(register_chart$background, "#102030"), paste(register_chart$background))
}

dark_chart <- chart_of("theme-dark")
if (!is.null(dark_chart)) {
  check("dark-theme", identical(dark_chart$viTheme, "dark"), paste(dark_chart$viTheme))
  background <- if (is.null(dark_chart$background)) "" else tolower(as.character(dark_chart$background))
  check(
    "dark-background",
    nzchar(background) && !background %in% c("#fff", "#ffffff", "transparent", "rgb(255,255,255)", "rgb(255, 255, 255)"),
    background
  )
}

events_chart <- chart_of("events")
if (!is.null(events_chart)) {
  check("events-attribute", identical(events_chart$viHandlers, "1"), paste(events_chart$viHandlers))
  check("events-bound", isTRUE(events_chart$clickHandlers >= 1), paste(events_chart$clickHandlers))
}

custom_chart <- chart_of("custom")
if (!is.null(custom_chart)) {
  check("custom-type", identical(custom_chart$series[[1]]$type, "custom"), "series type")
  check("custom-mark", isTRUE(custom_chart$svgHasMark), "svg fill #c3107a")
}

payload_chart <- chart_of("payload")
if (!is.null(payload_chart)) {
  dims <- unlist(payload_chart$datasetDimensions)
  check("payload-dims", all(c("product", "amount") %in% dims), paste(dims, collapse = ","))
  check("payload-id", identical(payload_chart$datasetId, "products"), paste(payload_chart$datasetId))
  check("payload-label", grepl("Matcha", payload_chart$text, fixed = TRUE), payload_chart$text)
}

r_hex <- function(value) {
  if (is.na(value) && !is.nan(value)) return("null")
  con <- rawConnection(raw(0), "wb")
  on.exit(close(con), add = TRUE)
  writeBin(as.numeric(value), con, endian = "little")
  paste(sprintf("%02x", as.integer(rawConnectionValue(con))), collapse = "")
}
expected_hex <- vapply(transmission_y, r_hex, "")
transmission_chart <- chart_of("transmission")
if (!is.null(transmission_chart)) {
  wire <- unlist(transmission_chart$wireHex)
  option_hex <- unlist(transmission_chart$optionHex)
  check("transmission-wire", identical(wire, expected_hex), paste(wire, collapse = ","))
  check("transmission-option", identical(option_hex, expected_hex), paste(option_hex, collapse = ","))
}

recovery_chart <- chart_of("recovery")
if (!is.null(recovery_chart)) {
  check("recovery-rerender", isTRUE(recovery_chart$recovered), paste(recovery_chart$recoveryError))
}

receipt <- list(
  package = as.character(utils::packageVersion("VisualizationIntelligence")),
  echarts_sha256 = "126BA5A6CF814A91BB1C93274EF7AEEF4A0889F74D4BF423FEB6204EC2EFBD57",
  browser = browser,
  failures = failures,
  pages = results
)
jsonlite::write_json(receipt, file.path(out_root, "qualification.json"), auto_unbox = TRUE, pretty = TRUE, null = "null")
message("failures ", length(failures))
if (length(failures)) {
  message(paste(failures, collapse = "\n"))
  quit(save = "no", status = 1)
}
message("qualification passed")
