test_that("constructors identify the contract and refuse foreign widgets", {
  payload <- vi_payload(data.frame(x = 1), id = "meas", roles = list(x = "measure"))
  expect_s3_class(payload, "vi_payload")
  expect_identical(payload$contract, "visualizationintelligence.payload")
  expect_identical(payload$version, "0.1.1")
  expect_identical(payload$roles$x, "measure")

  controls <- vi_controls(
    renderer = "svg",
    theme = "viLab",
    on = vi_on("click", "function(params){return params.name;}", query = list(seriesName = "Temp")),
    register_theme = list(name = "viLab", theme = list(backgroundColor = "#102030")),
    init = list(useDirtyRect = TRUE),
    group = "linked"
  )
  expect_s3_class(controls, "vi_controls")
  expect_s3_class(controls$on[[1]]$handler, "JS_EVAL")

  chart <- vi_chart(list(series = list(list(type = "bar"))), controls)
  expect_identical(chart$contract, "visualizationintelligence.chart")
  expect_identical(chart$option$series[[1]]$type, "bar")

  foreign <- structure(list(), class = "echarts4r")
  expect_error(vi_chart(foreign), "echarts4r")
  expect_error(vi_render(foreign), "echarts4r")
  expect_error(vi_render(structure(list(), class = "echarty")), "echarty")
  expect_error(vi_render(payload), "vi_chart")
  expect_error(vi_controls(renderer = "webgl"), "canvas")
  expect_error(vi_on("click", function() 1), "JavaScript")
  expect_error(vi_payload(id = c("a", "b")), "single")
})

test_that("widget controls stay outside the option", {
  option <- list(series = list(list(type = "bar", data = c(1, 2))))
  controls <- vi_controls(
    renderer = "svg",
    theme = "viLab",
    on = vi_on("click", "function(params){return params.name;}"),
    register_theme = list(name = "viLab", theme = list(backgroundColor = "#102030")),
    group = "linked"
  )
  widget <- vi_render(vi_chart(option, controls), width = 640, height = 360, elementId = "events")
  expect_s3_class(widget, "htmlwidget")
  expect_null(widget$x$option$on)
  expect_identical(widget$x$controls$renderer, "svg")
  expect_identical(widget$x$controls$theme, "viLab")
  expect_identical(widget$x$controls$group, "linked")
  expect_identical(widget$x$controls$on[[1]]$event, "click")
  expect_s3_class(widget$x$controls$on[[1]]$handler, "JS_EVAL")
  expect_identical(widget$x$controls$registerTheme$name, "viLab")
  expect_null(widget$x$controls$register_theme)
  expect_identical(widget$elementId, "events")
})

test_that("both datasets stop the render and leave the caller unchanged", {
  option <- list(
    dataset = list(source = list(list(a = 1))),
    series = list(list(type = "bar"))
  )
  original_source <- option$dataset$source
  expect_error(
    vi_render(option, vi_payload(data.frame(a = 2))),
    "Refusing to merge"
  )
  expect_identical(option$dataset$source, original_source)
})

test_that("payload attachment does not mutate the caller option or table", {
  option <- list(series = list(list(type = "bar", yAxisIndex = 1L)))
  frame <- data.frame(g = factor(c("b", "a"), levels = c("a", "b")), v = c(1L, NA))
  payload <- vi_payload(frame, id = "meas", roles = list(g = "label"))
  chart <- vi_chart(option)
  widget <- vi_render(chart, payload)
  expect_null(option$dataset)
  expect_null(chart$option$dataset)
  expect_identical(option$series[[1]]$yAxisIndex, 1L)
  expect_true(is.factor(frame$g))
  expect_identical(payload$roles$g, "label")
  expect_null(widget$x$option$roles)
  expect_identical(widget$x$option$dataset$id, "meas")
  expect_identical(widget$x$option$dataset$dimensions, list("g", "v"))
  expect_identical(widget$x$option$dataset$source$g, c("b", "a"))
  expect_identical(widget$x$option$dataset$source$v, c(1L, NA))
  expect_true(is.na(widget$x$option$dataset$source$v[[2]]))
})

test_that("a prepared dataset source is attached unchanged", {
  dataset <- list(
    id = "ready",
    dimensions = list("a"),
    source = list(list(a = "1+2"))
  )
  payload <- vi_payload(dataset)
  widget <- vi_render(list(series = list(list(type = "bar"))), payload)
  expect_identical(widget$x$option$dataset$source, dataset$source)
  expect_identical(payload$dataset$source[[1]]$a, "1+2")
  expect_error(
    vi_render(list(series = list(list(type = "bar"))), vi_payload(dataset, id = "other")),
    "does not match"
  )
})

test_that("a one-column table keeps an array of dimensions", {
  widget <- vi_render(
    list(series = list(list(type = "bar"))),
    vi_payload(data.frame(g = factor("b", levels = c("a", "b"))))
  )
  expect_identical(widget$x$option$dataset$dimensions, list("g"))
  expect_identical(widget$x$option$dataset$source$g, list("b"))
})

test_that("length-one data arrays stay lists and indexes stay scalars", {
  expect_identical(vi_array(10), list(10))
  option <- list(
    xAxisIndex = 0L,
    series = list(list(type = "bar", data = vi_array(10), yAxisIndex = 1L))
  )
  widget <- vi_render(option)
  expect_identical(widget$x$option$xAxisIndex, 0L)
  expect_identical(widget$x$option$series[[1]]$yAxisIndex, 1L)
  expect_identical(widget$x$option$series[[1]]$data, list(10))
})

test_that("the foundation imports htmlwidgets and not the refused packages", {
  description <- utils::packageDescription("VisualizationIntelligence")
  imports <- description[["Imports"]]
  suggests <- description[["Suggests"]]
  expect_match(imports, "htmlwidgets")
  expect_match(suggests, "digest")
  refused <- "dplyr|tibble|echarts4r|echarty|\\bshiny\\b|crosstalk|countrycode|data\\.tree"
  expect_no_match(imports, refused)
  # Public live updates use Shiny only as an optional suggested host.
  expect_no_match(suggests, "dplyr|tibble|echarts4r|echarty|crosstalk|countrycode|data\\.tree")
  expect_match(suggests, "\\bshiny\\b")
  expect_identical(description[["Version"]], "0.3.0")
  expect_identical(description[["License"]], "AGPL (>= 3) + file LICENSE")
})

test_that("the installed contract and the pinned ECharts build are present", {
  contract <- readLines(
    system.file("CONTRACT.md", package = "VisualizationIntelligence"),
    warn = FALSE
  )
  expect_true(any(grepl("visualizationintelligence.chart", contract, fixed = TRUE)))
  script <- paste(readLines(
    system.file("htmlwidgets/visualizationintelligence.js", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(script, "setOption", fixed = TRUE)
  expect_no_match(script, "evalFun", fixed = TRUE)
  expect_no_match(script, "eval(", fixed = TRUE)
  yaml <- paste(readLines(
    system.file("htmlwidgets/visualizationintelligence.yaml", package = "VisualizationIntelligence"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(yaml, "6.1.0", fixed = TRUE)
  expect_no_match(yaml, "echarts4r", fixed = TRUE)

  library_path <- system.file(
    "htmlwidgets/lib/echarts-6.1.0/echarts.min.js",
    package = "VisualizationIntelligence"
  )
  info <- file.info(library_path)
  raw <- readChar(library_path, as.integer(info$size), useBytes = TRUE)
  expect_match(substr(raw, 1, 400), "Licensed to the Apache Software Foundation", fixed = TRUE)
  hits <- gregexpr('version:"6.1.0"', raw, fixed = TRUE)[[1]]
  expect_identical(length(hits), 1L)
  expect_true(hits[[1]] > 0L)
  expect_true(file.exists(system.file(
    "htmlwidgets/lib/echarts-6.1.0/LICENSE",
    package = "VisualizationIntelligence"
  )))
  expect_true(file.exists(system.file(
    "htmlwidgets/lib/echarts-6.1.0/NOTICE",
    package = "VisualizationIntelligence"
  )))
  expect_true(requireNamespace("digest", quietly = TRUE))
  bytes <- readBin(library_path, "raw", as.integer(info$size))
  expect_identical(
    toupper(digest::digest(charToRaw(gsub("\r\n", "\n", rawToChar(bytes), fixed = TRUE)), algo = "sha256", serialize = FALSE)),
    "B66B25AEB4DF84E33199DC21694014D336D222CBD9DEB0E5A7C14BD6AA0D0FD0"
  )
})

test_that("data.table columns keep labels and the original table", {
  skip_if_not_installed("data.table")
  table <- data.table::data.table(
    g = factor(c("b", "a"), levels = c("a", "b")),
    v = c(1L, 2L)
  )
  widget <- vi_render(
    list(series = list(list(type = "bar"))),
    vi_payload(table, id = "dt")
  )
  expect_true(is.factor(table$g))
  expect_identical(widget$x$option$dataset$source$g, c("b", "a"))
  expect_identical(widget$x$option$dataset$source$v, c(1L, 2L))
  data.table::set(table, j = "v", value = c(9L, 9L))
  expect_identical(table$v, c(9L, 9L))
  expect_identical(widget$x$option$dataset$source$v, c(1L, 2L))
  expect_identical(widget$x$option$dataset$id, "dt")
})

test_that("a named dataset collection is prepared element-wise", {
  raw <- data.frame(product = "Matcha", amount = 3, stringsAsFactors = FALSE)
  collection <- list(
    source = list(source = raw),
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
  dataset <- widget$x$option$dataset
  expect_null(names(dataset))
  expect_length(dataset, 2L)
  expect_identical(dataset[[1]]$dimensions, list("product", "amount"))
  expect_identical(dataset[[1]]$source$product, list("Matcha"))
  expect_identical(dataset[[1]]$source$amount, list(3))
  expect_identical(dataset[[2]]$id, "filtered")
  expect_identical(dataset[[2]]$fromDatasetId, "raw")
  expect_error(
    vi_render(
      list(series = list(list(type = "bar"))),
      vi_payload(collection, id = "one")
    ),
    "one dataset"
  )
})

test_that("a dataset object with a data.frame source stays one dataset", {
  dataset <- list(
    id = "raw",
    source = data.frame(product = "Matcha", amount = 3, stringsAsFactors = FALSE)
  )
  widget <- vi_render(
    list(series = list(list(type = "bar"))),
    vi_payload(dataset)
  )
  expect_identical(widget$x$option$dataset$id, "raw")
  expect_identical(widget$x$option$dataset$dimensions, list("product", "amount"))
  expect_identical(widget$x$option$dataset$source$product, list("Matcha"))
  expect_identical(widget$x$option$dataset$source$amount, list(3))
  expect_false(is.data.frame(widget$x$option$dataset$source))
})

test_that("c() of handlers is refused and list() keeps both", {
  click <- vi_on("click", "function(params){return params.name;}")
  other <- vi_on("dblclick", "function(params){return params.name;}")
  expect_error(vi_controls(on = c(click, other)), "list\\(vi_on")
  controls <- vi_controls(on = list(click, other))
  expect_identical(
    vapply(controls$on, function(handler) handler$event, character(1)),
    c("click", "dblclick")
  )
})

test_that("vi_array drops atomic names and refuses a named list", {
  named <- vi_array(c(a = 10))
  expect_identical(named, list(10))
  expect_null(names(named))
  expect_error(vi_array(list(a = 10)), "named list")
})

test_that("an empty event query is stored as NULL", {
  handler <- vi_on(
    "click",
    "function(params){return params.name;}",
    query = list()
  )
  expect_null(handler$query)
})

test_that("Shiny output helpers exist without importing shiny", {
  output <- visualizationintelligenceOutput("plot")
  expect_s3_class(output, "shiny.tag.list")
  expect_true(is.function(renderVisualizationintelligence))
})
