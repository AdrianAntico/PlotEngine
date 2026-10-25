save_widget_html <- function(widget) {
  directory <- tempfile("vi-html-")
  dir.create(directory)
  path <- file.path(directory, "index.html")
  htmlwidgets::saveWidget(widget, path, selfcontained = FALSE)
  html <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  list(path = path, html = html)
}

mixed_option <- function() {
  list(
    title = list(text = "Mixed bar and line"),
    xAxis = list(type = "category", data = list("Jan", "1+2", "true", "Apr")),
    yAxis = list(
      list(type = "value", name = "Water"),
      list(type = "value", name = "Temp")
    ),
    dataZoom = list(list(type = "slider", xAxisIndex = 0L)),
    series = list(
      list(
        name = "Rain",
        type = "bar",
        data = c(10, 20, 30, 40),
        label = list(show = TRUE, formatter = "function(p){return 'X'+p.value;}")
      ),
      list(name = "Evap", type = "bar", data = c(5, 15, 25, 35)),
      list(name = "Temp", type = "line", yAxisIndex = 1L, data = c(2, 4, 6, 8))
    )
  )
}

test_that("saved HTML keeps indexes, canary strings, and the local ECharts file", {
  widget <- vi_render(mixed_option(), width = 960, height = 560, elementId = "mixed")
  expect_identical(widget$x$option$series[[3]]$yAxisIndex, 1L)
  expect_identical(widget$x$option$dataZoom[[1]]$xAxisIndex, 0L)
  expect_identical(
    widget$x$option$series[[1]]$label$formatter,
    "function(p){return 'X'+p.value;}"
  )
  saved <- save_widget_html(widget)
  expect_match(saved$html, '"yAxisIndex":1', fixed = TRUE)
  expect_no_match(saved$html, '"yAxisIndex":0', fixed = TRUE)
  expect_match(saved$html, '"xAxisIndex":0', fixed = TRUE)
  expect_no_match(saved$html, '"xAxisIndex":-1', fixed = TRUE)
  expect_match(saved$html, '"data":["Jan","1+2","true","Apr"]', fixed = TRUE)
  expect_match(
    saved$html,
    '"formatter":"function(p){return \'X\'+p.value;}"',
    fixed = TRUE
  )
  expect_match(saved$html, "echarts.min.js", fixed = TRUE)
  expect_no_match(saved$html, "echarts4r.js", fixed = TRUE)
  # Current GL extension policy supports live 2D -> 3D without an async remount.
  expect_match(saved$html, "echarts-gl-2.1.0/echarts-gl.min.js", fixed = TRUE)
  expect_match(saved$html, '"evals":[]', fixed = TRUE)
})

test_that("a custom-series function stays a function and payload cells keep their types", {
  option <- list(
    xAxis = list(type = "value"),
    yAxis = list(type = "value"),
    series = list(list(
      type = "custom",
      data = list(list(10, 20)),
      renderItem = htmlwidgets::JS(
        "function(params, api) { return {type:'circle', shape:{cx:1, cy:1, r:14}}; }"
      )
    ))
  )
  frame <- data.frame(
    label = c("1", "true"),
    flag = c(TRUE, FALSE),
    amount = c(1L, NA_integer_),
    stringsAsFactors = FALSE
  )
  widget <- vi_render(option, vi_payload(frame))
  expect_s3_class(widget$x$option$series[[1]]$renderItem, "JS_EVAL")
  expect_null(option$dataset)
  saved <- save_widget_html(widget)
  expect_match(saved$html, "function(params, api)", fixed = TRUE)
  expect_match(saved$html, '"evals":["option.series.0.renderItem"]', fixed = TRUE)
  expect_match(saved$html, '"label":["1","true"]', fixed = TRUE)
  expect_match(saved$html, '"flag":[true,false]', fixed = TRUE)
  expect_match(saved$html, '"amount":[1,null]', fixed = TRUE)
  expect_match(saved$html, '"dimensions":["label","flag","amount"]', fixed = TRUE)
})

test_that("a named dataset collection is transmitted as a JSON array", {
  collection <- list(
    source = list(source = data.frame(
      product = "Matcha",
      amount = 3,
      stringsAsFactors = FALSE
    )),
    filtered = list(
      id = "filtered",
      fromDatasetId = "raw",
      transform = list(type = "filter")
    )
  )
  widget <- vi_render(
    list(series = list(list(type = "bar"))),
    vi_payload(collection)
  )
  saved <- save_widget_html(widget)
  expect_match(saved$html, '"dataset":[', fixed = TRUE)
  expect_no_match(saved$html, '"dataset":{"source"', fixed = TRUE)
  expect_match(saved$html, '"product":["Matcha"]', fixed = TRUE)
  expect_match(saved$html, '"amount":[3]', fixed = TRUE)
  expect_match(saved$html, '"dimensions":["product","amount"]', fixed = TRUE)
})

test_that("a named length-one array stays a JSON array", {
  widget <- vi_render(list(
    series = list(list(type = "bar", data = vi_array(c(a = 10))))
  ))
  saved <- save_widget_html(widget)
  expect_match(saved$html, '"data":[10]', fixed = TRUE)
  expect_no_match(saved$html, '"a":10', fixed = TRUE)
})

test_that("an empty query is null on the wire", {
  widget <- vi_render(vi_chart(
    list(series = list(list(type = "bar", data = c(1, 2)))),
    vi_controls(on = vi_on(
      "click",
      "function(params){return params.name;}",
      query = list()
    ))
  ))
  saved <- save_widget_html(widget)
  expect_match(saved$html, '"query":null', fixed = TRUE)
  expect_no_match(saved$html, '"query":[]', fixed = TRUE)
})

test_that("click handlers are transmitted on controls", {
  widget <- vi_render(vi_chart(
    list(series = list(list(type = "bar", data = c(1, 2)))),
    vi_controls(on = vi_on("click", "function(params){return params.name;}"))
  ))
  saved <- save_widget_html(widget)
  expect_match(saved$html, '"event":"click"', fixed = TRUE)
  expect_match(saved$html, "function(params){return params.name;}", fixed = TRUE)
  expect_match(saved$html, "controls.on.0.handler", fixed = TRUE)
  expect_null(widget$x$option$on)
})
