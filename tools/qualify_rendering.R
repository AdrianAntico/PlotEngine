# Headless Edge qualification for VisualizationIntelligence rendering 0.2.0.
# Run with VisualizationIntelligence already on .libPaths.

local({
  message("library")
})

suppressPackageStartupMessages(library(VisualizationIntelligence))
suppressPackageStartupMessages(library(htmlwidgets))
suppressPackageStartupMessages(library(jsonlite))

args <- commandArgs(trailingOnly = TRUE)
out_root <- if (length(args) >= 1L) args[[1]] else file.path(tempdir(), "vi-0.2.0-qualify")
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
          brushHandlers: chart._$handlers && (chart._$handlers.brushselected || chart._$handlers.brushSelected)
            ? (chart._$handlers.brushselected || chart._$handlers.brushSelected).length : 0,
          gridCount: Array.isArray(opt.grid) ? opt.grid.length : (opt.grid ? 1 : 0),
          xAxisCount: Array.isArray(opt.xAxis) ? opt.xAxis.length : (opt.xAxis ? 1 : 0),
          yAxisCount: Array.isArray(opt.yAxis) ? opt.yAxis.length : (opt.yAxis ? 1 : 0),
          legendCount: opt.legend && opt.legend[0] && opt.legend[0].data ? opt.legend[0].data.length : 0,
          tooltipTrigger: opt.tooltip && opt.tooltip[0] ? (opt.tooltip[0].trigger || null) : null,
          viHandlers: el.getAttribute("data-vi-handlers"),
          viRenderer: el.getAttribute("data-vi-renderer"),
          viTheme: el.getAttribute("data-vi-theme"),
          viGroup: el.getAttribute("data-vi-group"),
          viConnect: el.getAttribute("data-vi-connect"),
          viUpdate: el.getAttribute("data-vi-update"),
          viConnected: el.getAttribute("data-vi-connected"),
          handlerKeys: chart._$handlers ? Object.keys(chart._$handlers).slice(0, 12) : [],
          liveGroup: chart.group || "",
          text: (el.innerText || "").replace(/\\s+/g, " ").slice(0, 800)
        });
      });
    }
    var frame = document.querySelector("[data-vi-board]");
    if (frame) {
      var grid = frame.querySelector(".vi-board");
      var track = grid ? getComputedStyle(grid).gridTemplateColumns : "";
      charts.forEach(function (chart) {
        chart.boardTrack = track;
        chart.boardFrameWidth = frame.clientWidth;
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
      function handlerFn(entry) {
        if (typeof entry === "function") return entry;
        if (entry && typeof entry.h === "function") return entry.h;
        if (entry && typeof entry.handler === "function") return entry.handler;
        return null;
      }
      if (chart.id === "drill") {
        try {
          var drill = echarts.getInstanceByDom(document.getElementById("drill"));
          var clicks = drill._$handlers && drill._$handlers.click ? drill._$handlers.click : [];
          var clickFn = clicks.length ? handlerFn(clicks[0]) : null;
          if (clickFn) clickFn.call(drill, {name: "Apr"});
          var title = drill.getOption().title && drill.getOption().title[0] ? drill.getOption().title[0].text : "";
          chart.drilled = title === "drilled Apr";
          chart.drillTitle = title;
        } catch (err) {
          chart.drilled = false;
          chart.drillError = String(err);
        }
      }
      if (chart.id === "brush") {
        try {
          var brushed = echarts.getInstanceByDom(document.getElementById("brush"));
          var lists = brushed._$handlers || {};
          var brushList = lists.brushselected || lists.brushSelected || [];
          var brushFn = brushList.length ? handlerFn(brushList[0]) : null;
          if (brushFn) brushFn.call(brushed, {batch: [{selected: [{dataIndex: [0]}]}]});
          chart.brushInvoked = brushed.__viBrushBatch === 1;
        } catch (err) {
          chart.brushInvoked = false;
          chart.brushError = String(err);
        }
      }
      if (chart.id === "link-on") {
        try {
          var linked = HTMLWidgets.find("#link-on");
          var beforeLink = linked.getChart();
          var rawLink = JSON.parse(document.querySelector("script[data-for=\\"link-on\\"]").textContent);
          rawLink.x.controls.connect = false;
          rawLink.x.controls.update = "merge";
          linked.renderValue(rawLink.x);
          var afterLink = linked.getChart();
          chart.sameInstance = afterLink === beforeLink;
          chart.liveGroupAfter = afterLink.group || "";
        } catch (err) {
          chart.linkError = String(err);
        }
      }
      if (chart.id === "dynamic-merge" || chart.id === "dynamic-replace") {
        try {
          var dyn = HTMLWidgets.find("#" + chart.id);
          var beforeDyn = dyn.getChart();
          var rawDyn = JSON.parse(document.querySelector("script[data-for=\\"" + chart.id + "\\"]").textContent);
          rawDyn.x.controls.update = chart.id === "dynamic-merge" ? "merge" : "replace";
          rawDyn.x.option.series[0].data = [9, 8, 7];
          rawDyn.x.option.title = {text: chart.id === "dynamic-merge" ? "Merged" : "Replaced"};
          dyn.renderValue(rawDyn.x);
          var afterDyn = dyn.getChart();
          var datum = afterDyn.getOption().series[0].data[0];
          chart.sameInstance = afterDyn === beforeDyn;
          chart.mergedFirst = datum && datum.value != null ? datum.value : datum;
          var dynTitle = afterDyn.getOption().title && afterDyn.getOption().title[0] ? afterDyn.getOption().title[0].text : "";
          chart.dynamicTitle = dynTitle;
          chart.dynamicWidth = afterDyn.getWidth();
        } catch (err) {
          chart.dynamicError = String(err);
        }
      }
    });
    var pre = document.createElement("pre");
    pre.id = "probe";
    pre.setAttribute("aria-hidden", "true");
    pre.style.cssText = "position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0,0,0,0);";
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
  start <- regexpr('id="probe"', raw, fixed = TRUE)
  probe <- NULL
  if (start[[1]] > 0L) {
    rest <- substr(raw, start[[1]], nchar(raw))
    gt <- regexpr(">", rest, fixed = TRUE)
    rest <- substr(rest, gt[[1]] + 1L, nchar(rest))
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

months <- list("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
axes <- list(
  title = list(text = "Axes and series", left = "center"),
  legend = list(data = list("Rain", "Temp", "Note"), bottom = 0),
  tooltip = list(trigger = "axis"),
  grid = list(
    list(left = "8%", right = "54%", top = 56, bottom = 64),
    list(left = "58%", right = "10%", top = 56, bottom = 64)
  ),
  xAxis = list(
    list(type = "category", gridIndex = 0L, data = months),
    list(type = "value", gridIndex = 1L, name = "Note", nameGap = 28)
  ),
  yAxis = list(
    list(type = "value", gridIndex = 0L, name = "Water"),
    list(type = "value", gridIndex = 0L, name = "Temp"),
    list(type = "value", gridIndex = 1L, name = "Count")
  ),
  series = list(
    list(type = "bar", name = "Rain", xAxisIndex = 0L, yAxisIndex = 0L, data = c(12, 18, 9, 15, 11, 8, 6, 7, 10, 14, 16, 13)),
    list(type = "line", name = "Temp", xAxisIndex = 0L, yAxisIndex = 1L, data = c(2.2, 3.1, 4.0, 6.2, 9.4, 12.1, 14.0, 13.2, 10.1, 7.4, 4.8, 2.9)),
    list(type = "scatter", name = "Note", xAxisIndex = 1L, yAxisIndex = 2L, data = list(list(1, 4), list(2, 7), list(3, 5), list(4, 6)))
  )
)
save_page("axes", vi_render(
  vi_chart(axes, vi_controls(renderer = "svg")),
  width = 1100, height = 640, elementId = "axes"
))

save_page("brush", vi_render(
  vi_chart(list(
    title = list(text = "Brush", left = "center"),
    brush = list(toolbox = list("rect", "clear"), xAxisIndex = 0L),
    toolbox = list(feature = list(brush = list(type = list("rect", "clear")))),
    xAxis = list(type = "category", data = list("Jan", "Feb", "Mar", "Apr")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", name = "Rain", data = c(10, 22, 28, 43)))
  ), vi_controls(
    renderer = "svg",
    on = vi_on(
      "brushSelected",
      "function(params){this.__viBrushBatch = params.batch ? params.batch.length : 0;}"
    )
  )),
  width = 960, height = 560, elementId = "brush"
))

save_page("drill", vi_render(
  vi_chart(list(
    title = list(text = "Drill", left = "center"),
    xAxis = list(type = "category", data = list("Jan", "Feb", "Mar", "Apr")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", name = "Rain", data = c(10, 22, 28, 43)))
  ), vi_controls(
    renderer = "svg",
    on = vi_on(
      "click",
      "function(params){this.setOption({title:{text:'drilled '+params.name}},{notMerge:false});}"
    )
  )),
  width = 960, height = 560, elementId = "drill"
))

dynamic_option <- function(title) {
  list(
    title = list(text = title, left = "center"),
    xAxis = list(type = "category", data = list("Jan", "Feb", "Mar")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", name = "Rain", data = c(1, 2, 3)))
  )
}
save_page("dynamic-merge", vi_render(
  vi_chart(dynamic_option("Dynamic merge"), vi_controls(renderer = "svg", update = "merge")),
  width = 960, height = 560, elementId = "dynamic-merge"
))
save_page("dynamic-replace", vi_render(
  vi_chart(dynamic_option("Dynamic replace"), vi_controls(renderer = "svg", update = "replace")),
  width = 960, height = 560, elementId = "dynamic-replace"
))

board_months <- list("Jan", "Feb", "Mar", "Apr")
board <- vi_board(list(
  vi_panel(vi_render(vi_chart(list(
    title = list(text = "Rain", left = "center"),
    legend = list(data = list("Rain", "Evap")),
    tooltip = list(trigger = "axis"),
    xAxis = list(type = "category", data = board_months),
    yAxis = list(type = "value", name = "mm"),
    series = list(
      list(type = "bar", name = "Rain", data = c(12, 18, 9, 15)),
      list(type = "line", name = "Evap", data = c(5, 7, 6, 8))
    )
  ), vi_controls(renderer = "svg")), width = "100%", height = "100%", elementId = "board-rain"),
  row = 1, col = 1, rowspan = 2, height = "560px"),
  vi_panel(vi_render(vi_chart(list(
    title = list(text = "Temp", left = "center"),
    xAxis = list(type = "category", data = board_months),
    yAxis = list(type = "value", name = "C"),
    dataZoom = list(list(type = "inside")),
    series = list(list(type = "line", name = "Temp", data = c(2.2, 3.1, 4.0, 3.4)))
  ), vi_controls(renderer = "svg")), width = "100%", height = "100%", elementId = "board-temp"),
  row = 1, col = 2, height = "270px"),
  vi_panel(vi_render(vi_chart(list(
    title = list(text = "Note", left = "center"),
    xAxis = list(type = "value", name = "x"),
    yAxis = list(type = "value", name = "y"),
    series = list(list(type = "scatter", name = "Note", data = list(list(1, 4), list(2, 7), list(3, 5))))
  ), vi_controls(renderer = "svg")), width = "100%", height = "100%", elementId = "board-note"),
  row = 2, col = 2, height = "270px")
), columns = 2L, link = "board-link")
board_dir <- file.path(out_root, "board")
dir.create(board_dir, recursive = TRUE, showWarnings = FALSE)
board_html_path <- file.path(board_dir, "index.html")
htmltools::save_html(vi_board_html(board), file = board_html_path)
board_html <- paste(readLines(board_html_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
if (!grepl('id="probe"', board_html, fixed = TRUE)) {
  board_html <- sub("</body>", paste0("<script>", probe_js, "</script>\n</body>"), board_html, fixed = TRUE)
  writeLines(board_html, board_html_path, useBytes = TRUE)
}

narrow <- vi_board(list(
  vi_panel(vi_render(vi_chart(list(
    title = list(text = "Narrow left"),
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(4, 9)))
  ), vi_controls(renderer = "svg")), width = "100%", height = "100%", elementId = "narrow-left"),
  row = 1, col = 1, height = "280px"),
  vi_panel(vi_render(vi_chart(list(
    title = list(text = "Narrow right"),
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "line", data = c(2, 5)))
  ), vi_controls(renderer = "svg")), width = "100%", height = "100%", elementId = "narrow-right"),
  row = 1, col = 2, height = "280px")
), columns = 2L, link = "narrow-link")
narrow_dir <- file.path(out_root, "narrow")
dir.create(narrow_dir, recursive = TRUE, showWarnings = FALSE)
narrow_path <- file.path(narrow_dir, "index.html")
htmltools::save_html(vi_board_html(narrow), file = narrow_path)
narrow_html <- paste(readLines(narrow_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
if (!grepl('id="probe"', narrow_html, fixed = TRUE)) {
  narrow_html <- sub("</body>", paste0("<script>", probe_js, "</script>\n</body>"), narrow_html, fixed = TRUE)
  writeLines(narrow_html, narrow_path, useBytes = TRUE)
}

link_dir <- file.path(out_root, "link")
dir.create(link_dir, recursive = TRUE, showWarnings = FALSE)
link_path <- file.path(link_dir, "index.html")
htmltools::save_html(htmltools::tagList(
  vi_render(vi_chart(list(
    title = list(text = "Linked"),
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(3, 6)))
  ), vi_controls(renderer = "svg", group = "shared", connect = TRUE, update = "merge")),
  width = 480, height = 320, elementId = "link-on"),
  vi_render(vi_chart(list(
    title = list(text = "Named only"),
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "line", data = c(1, 4)))
  ), vi_controls(renderer = "svg", group = "shared", connect = FALSE)),
  width = 480, height = 320, elementId = "link-off")
), file = link_path)
link_html <- paste(readLines(link_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
if (!grepl('id="probe"', link_html, fixed = TRUE)) {
  link_html <- sub("</body>", paste0("<script>", probe_js, "</script>\n</body>"), link_html, fixed = TRUE)
  writeLines(link_html, link_path, useBytes = TRUE)
}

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
  "events", "custom", "payload", "transmission", "recovery",
  "axes", "brush", "drill", "dynamic-merge", "dynamic-replace", "board",
  "narrow", "link"
)
viewports <- c(axes = "1200,760", board = "1200,980", narrow = "640,800")
for (name in pages) {
  message("render ", name)
  viewport <- if (name %in% names(viewports)) unname(viewports[[name]]) else "1000,720"
  rendered <- render_page(name, viewport = viewport)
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
  if (requireNamespace("digest", quietly = TRUE) && file.exists(rendered$png)) {
    results[[name]]$png_sha256 <- digest::digest(rendered$png, algo = "sha256", file = TRUE)
  }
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
  check("recovery-update", identical(recovery_chart$viUpdate, "replace"), paste(recovery_chart$viUpdate))
}

if (!is.null(events_chart)) {
  check("events-connect", identical(events_chart$viConnect, "false"), paste(events_chart$viConnect))
  check("events-connected", identical(events_chart$viConnected, "false"), paste(events_chart$viConnected))
}

axes_chart <- chart_of("axes")
if (!is.null(axes_chart)) {
  types <- vapply(axes_chart$series, function(series) as.character(series$type), character(1))
  check("axes-series", identical(types, c("bar", "line", "scatter")), paste(types, collapse = ","))
  check("axes-grids", isTRUE(axes_chart$gridCount >= 2), paste(axes_chart$gridCount))
  check("axes-x", isTRUE(axes_chart$xAxisCount >= 2), paste(axes_chart$xAxisCount))
  check("axes-y", isTRUE(axes_chart$yAxisCount >= 3), paste(axes_chart$yAxisCount))
  check("axes-legend", isTRUE(axes_chart$legendCount >= 3), paste(axes_chart$legendCount))
  check("axes-tooltip", identical(axes_chart$tooltipTrigger, "axis"), paste(axes_chart$tooltipTrigger))
  check(
    "axes-labels",
    grepl("Water", axes_chart$text, fixed = TRUE) && grepl("Jan", axes_chart$text, fixed = TRUE),
    axes_chart$text
  )
}

brush_chart <- chart_of("brush")
if (!is.null(brush_chart)) {
  check("brush-bound", isTRUE(brush_chart$brushHandlers >= 1), paste(brush_chart$handlerKeys, collapse = ","))
  check("brush-invoked", isTRUE(brush_chart$brushInvoked), paste(brush_chart$brushError))
}

drill_chart <- chart_of("drill")
if (!is.null(drill_chart)) {
  check("drill-title", isTRUE(drill_chart$drilled), paste(drill_chart$drillTitle, drill_chart$drillError))
}

merge_chart <- chart_of("dynamic-merge")
if (!is.null(merge_chart)) {
  check("merge-instance", isTRUE(merge_chart$sameInstance), paste(merge_chart$dynamicError))
  check("merge-value", isTRUE(merge_chart$mergedFirst == 9), paste(merge_chart$mergedFirst))
  check("merge-title", identical(merge_chart$dynamicTitle, "Merged"), paste(merge_chart$dynamicTitle))
}

replace_chart <- chart_of("dynamic-replace")
if (!is.null(replace_chart)) {
  check("replace-instance", identical(replace_chart$sameInstance, FALSE), paste(replace_chart$dynamicError))
  check("replace-title", identical(replace_chart$dynamicTitle, "Replaced"), paste(replace_chart$dynamicTitle))
  check("replace-size", isTRUE(replace_chart$dynamicWidth > 0), paste(replace_chart$dynamicWidth))
}

board_probe <- results[["board"]]$probe
if (!is.null(board_probe) && length(board_probe) >= 1L) {
  check("board-count", identical(length(board_probe), 3L), paste(length(board_probe)))
  groups <- vapply(board_probe, function(chart) as.character(chart$viGroup), character(1))
  connects <- vapply(board_probe, function(chart) as.character(chart$viConnect), character(1))
  connected <- vapply(board_probe, function(chart) as.character(chart$viConnected), character(1))
  widths <- vapply(board_probe, function(chart) as.numeric(chart$width), numeric(1))
  heights <- vapply(board_probe, function(chart) as.numeric(chart$height), numeric(1))
  check("board-group", identical(groups, rep("board-link", 3L)), paste(groups, collapse = ","))
  check("board-connect", identical(connects, rep("true", 3L)), paste(connects, collapse = ","))
  check("board-connected", identical(connected, rep("true", 3L)), paste(connected, collapse = ","))
  check("board-sizes", all(widths > 200 & heights > 120), paste(widths, heights, collapse = " "))
}
board_page <- paste(readLines(file.path(out_root, "board", "index.html"), warn = FALSE), collapse = "\n")
check(
  "board-offline",
  grepl("echarts.min.js", board_page, fixed = TRUE) && !grepl("https?://", board_page),
  "local board bundle"
)
if (!is.null(board_probe) && length(board_probe) >= 1L && !is.null(board_probe[[1]]$boardTrack)) {
  board_tracks <- strsplit(trimws(as.character(board_probe[[1]]$boardTrack)), "\\s+")[[1]]
  check("board-tracks", identical(length(board_tracks), 2L), board_probe[[1]]$boardTrack)
}

narrow_probe <- results[["narrow"]]$probe
if (!is.null(narrow_probe) && length(narrow_probe) >= 1L) {
  check("narrow-count", identical(length(narrow_probe), 2L), paste(length(narrow_probe)))
  narrow_tracks <- strsplit(trimws(as.character(narrow_probe[[1]]$boardTrack)), "\\s+")[[1]]
  check("narrow-stack", identical(length(narrow_tracks), 1L), paste(narrow_probe[[1]]$boardFrameWidth, narrow_probe[[1]]$boardTrack))
  check("narrow-width", isTRUE(as.numeric(narrow_probe[[1]]$boardFrameWidth) <= 720), paste(narrow_probe[[1]]$boardFrameWidth))
}

link_probe <- results[["link"]]$probe
link_by_id <- function(id) {
  if (is.null(link_probe)) return(NULL)
  for (chart in link_probe) {
    if (identical(chart$id, id)) return(chart)
  }
  NULL
}
link_on <- link_by_id("link-on")
link_off <- link_by_id("link-off")
if (!is.null(link_on)) {
  check("link-on-group", identical(link_on$liveGroup, "shared"), paste(link_on$liveGroup))
  check("link-on-connected", identical(link_on$viConnected, "true"), paste(link_on$viConnected))
  check("link-flip-instance", isTRUE(link_on$sameInstance), paste(link_on$linkError))
  check("link-flip-clear", identical(link_on$liveGroupAfter, ""), paste(link_on$liveGroupAfter))
}
if (!is.null(link_off)) {
  check("link-off-requested", identical(link_off$viGroup, "shared"), paste(link_off$viGroup))
  check("link-off-live", identical(link_off$liveGroup, ""), paste(link_off$liveGroup))
  check("link-off-connect", identical(link_off$viConnect, "false"), paste(link_off$viConnect))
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
