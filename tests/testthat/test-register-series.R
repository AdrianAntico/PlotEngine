save_series_html <- function(widget) {
  directory <- tempfile("vi-series-")
  dir.create(directory)
  path <- file.path(directory, "index.html")
  htmlwidgets::saveWidget(widget, path, selfcontained = FALSE)
  html <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  list(path = path, html = html)
}

process_painter <- function() {
  htmlwidgets::JS(
    "function(params, api) { var p = api.coord([api.value(0), api.value(1)]); return {type:'rect', shape:{x:p[0], y:p[1], width:api.value(2), height:api.value(3)}, style: api.style()}; }"
  )
}

test_that("a named custom series is registered without a new contract version", {
  defaults <- vi_controls()
  expect_identical(defaults$version, "0.1.1")
  expect_null(defaults$register_series)

  painter <- process_painter()
  flow <- htmlwidgets::JS(
    "function(params, api) { var a = api.coord([api.value(0), api.value(1)]); var b = api.coord([api.value(2), api.value(3)]); return {type:'line', shape:{x1:a[0], y1:a[1], x2:b[0], y2:b[1]}, style:{stroke:'#245', lineWidth: params.itemPayload.width || 1}}; }"
  )
  one <- vi_controls(update = "reset", register_series = list(name = "viProcess", render = painter))
  expect_identical(one$version, "0.1.1")
  expect_length(one$register_series, 1L)
  expect_identical(one$register_series[[1]]$name, "viProcess")
  expect_s3_class(one$register_series[[1]]$render, "JS_EVAL")

  two <- vi_controls(register_series = list(
    list(name = "viProcess", render = painter),
    list(name = "viFlow", render = flow)
  ))
  expect_identical(vapply(two$register_series, function(item) item$name, character(1)), c("viProcess", "viFlow"))

  option <- list(
    xAxis = list(type = "value", min = 0, max = 100, show = FALSE),
    yAxis = list(type = "value", min = 0, max = 100, show = FALSE),
    series = list(list(
      type = "custom",
      id = "process",
      renderItem = "viProcess",
      itemPayload = list(lane = 8),
      data = list(list(id = "ingest", name = "Ingest", value = c(10, 80, 18, 12)))
    ))
  )
  widget <- vi_render(vi_chart(option, one))
  expect_identical(widget$x$controls$update, "reset")
  expect_null(widget$x$controls$register_series)
  expect_length(widget$x$controls$registerSeries, 1L)
  expect_identical(widget$x$controls$registerSeries[[1]]$name, "viProcess")
  expect_s3_class(widget$x$controls$registerSeries[[1]]$render, "JS_EVAL")
  expect_identical(widget$x$option$series[[1]]$renderItem, "viProcess")
  expect_identical(widget$x$option$series[[1]]$itemPayload$lane, 8)
  expect_identical(widget$x$option$series[[1]]$data[[1]]$id, "ingest")

  saved <- save_series_html(widget)
  expect_match(saved$html, "function(params, api)", fixed = TRUE)
  expect_match(saved$html, '"evals":["controls.registerSeries.0.render"]', fixed = TRUE)
  expect_no_match(saved$html, "option.series.0.renderItem", fixed = TRUE)
  expect_no_match(saved$html, "eval(", fixed = TRUE)
  expect_no_match(saved$html, "d3.", fixed = TRUE)
  # Current GL extension policy supports live 2D -> 3D without an async remount.
  expect_match(saved$html, "echarts-gl-2.1.0/echarts-gl.min.js", fixed = TRUE)

  expect_error(vi_controls(register_series = list()), "register_series")
  expect_error(vi_controls(register_series = "viProcess"), "register_series")
  expect_error(
    vi_controls(register_series = list(name = "viProcess", render = "function(params, api){return null;}")),
    "htmlwidgets JavaScript function"
  )
  expect_error(
    vi_controls(register_series = list(name = "", render = painter)),
    "non-empty"
  )
  expect_error(
    vi_controls(register_series = list(
      list(name = "viProcess", render = painter),
      list(name = "viProcess", render = flow)
    )),
    "more than once"
  )
  expect_error(
    vi_controls(register_series = list(list(name = "viProcess"))),
    "htmlwidgets JavaScript function"
  )

  script <- paste(readLines(
    system.file("htmlwidgets/visualizationintelligence.js", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(script, "echarts.registerCustomSeries", fixed = TRUE)
  expect_match(script, "registeredSeries = registerPainters(controls)", fixed = TRUE)
  registered_at <- regexpr("registeredSeries = registerPainters(controls)", script, fixed = TRUE)[[1]]
  merge_at <- regexpr("chart.setOption(shownOption((x && x.option) || {}, controls, false), mergeUpdate(controls))", script, fixed = TRUE)[[1]]
  expect_true(registered_at > 0)
  expect_gt(merge_at, registered_at)
  expect_match(script, "data-vi-series", fixed = TRUE)
  expect_no_match(script, "eval(", fixed = TRUE)
  expect_no_match(script, "d3.", fixed = TRUE)
  expect_no_match(script, "echarts-gl", fixed = TRUE)

  contract <- paste(readLines(
    system.file("CONTRACT.md", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(contract, "echarts.registerCustomSeries(name, render)", fixed = TRUE)
  expect_match(contract, "does not create that payload", fixed = TRUE)
  expect_match(contract, "The package does not load D3", fixed = TRUE)
  expect_match(contract, "remains the only place a character handler is wrapped", fixed = TRUE)

  node <- Sys.which("node")
  expect_true(nzchar(node), "Node is required for the painter registration check")
  start_mark <- "/* vi-series-start */"
  end_mark <- "/* vi-series-end */"
  start <- regexpr(start_mark, script, fixed = TRUE)
  end <- regexpr(end_mark, script, fixed = TRUE)
  expect_true(start > 0)
  expect_true(end > start)
  body <- substring(script, start + nchar(start_mark), end - 1L)
  directory <- tempfile("vi-painters-")
  dir.create(directory)
  program <- file.path(directory, "painters.js")
  writeLines(c(
    "\"use strict\";",
    body,
    "const assert = require('assert');",
    "const calls = [];",
    "global.echarts = { registerCustomSeries: function(name, render) { calls.push([name, render]); } };",
    "const painter = function(params, api) { return null; };",
    "const flow = function(params, api) { return null; };",
    "assert.strictEqual(registerPainters(null), 0);",
    "assert.strictEqual(registerPainters({}), 0);",
    "assert.strictEqual(registerPainters({registerSeries: []}), 0);",
    "assert.strictEqual(calls.length, 0);",
    "assert.strictEqual(registerPainters({registerSeries: [{name: 'viProcess', render: painter}]}), 1);",
    "assert.strictEqual(calls[0][0], 'viProcess');",
    "assert.strictEqual(calls[0][1], painter);",
    "assert.strictEqual(registerPainters({registerSeries: [{name: 'skip', render: 'function(){}'}, {name: '', render: painter}, {render: painter}]}), 0);",
    "assert.strictEqual(calls.length, 1);",
    "assert.strictEqual(registerPainters({registerSeries: [{name: 'viProcess', render: painter}, {name: 'viFlow', render: flow}]}), 2);",
    "assert.strictEqual(calls[1][0], 'viProcess');",
    "assert.strictEqual(calls[2][0], 'viFlow');",
    "assert.strictEqual(calls[2][1], flow);",
    "process.stdout.write('ok');"
  ), program)
  output <- system2(node, program, stdout = TRUE, stderr = TRUE)
  expect_identical(paste(output, collapse = "\n"), "ok")
})
