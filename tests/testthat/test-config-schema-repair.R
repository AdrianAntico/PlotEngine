test_that("the pinned schema keeps selector arrays on the alias and series indexes scalar", {
  schema <- jsonlite::fromJSON(
    system.file("schema", "echarts-option-6.1.0.json", package = "VisualizationIntelligence"),
    simplifyVector = FALSE
  )
  expect_true(isTRUE(schema$nodes$ModelFinderIndexQuery$array))
  expect_true(isTRUE(schema$nodes$ModelFinderIdQuery$array))
  expect_true(isTRUE(schema$nodes$ModelFinderNameQuery$array))
  line <- schema$nodes[[schema$series_types$line]]$keys$xAxisIndex
  expect_false(isTRUE(line$array))
  expect_identical(unlist(line$kinds), "number")
  expect_identical(length(unlist(line$refs)), 0L)
  zoom <- schema$nodes$InsideDataZoomOption$keys$xAxisIndex
  expect_false(isTRUE(zoom$array))
  expect_identical(unlist(zoom$refs), "ModelFinderIndexQuery")
  layer <- schema$nodes$EChartsOption$keys$colorLayer
  expect_true(isTRUE(layer$nested))
  expect_identical(unlist(layer$nested_refs), "ZRColor")
  expect_identical(length(unlist(layer$refs)), 0L)
  expect_identical(length(unlist(layer$kinds)), 0L)
  expect_true("string" %in% unlist(layer$nested_kinds))
})

test_that("the eight frozen cases accept selectors and refuse numeric objects", {
  numeric_font <- vi_resolve_config(
    user = list(textStyle = list(fontSize = 12)),
    allow_unknown = TRUE
  )
  expect_identical(numeric_font$option$textStyle$fontSize, 12)

  numeric_nested <- vi_resolve_config(
    user = list(xAxis = list(list(axisLabel = list(fontSize = 12)))),
    allow_unknown = TRUE
  )
  expect_identical(numeric_nested$option$xAxis[[1]]$axisLabel$fontSize, 12)

  expect_error(
    vi_resolve_config(
      user = list(textStyle = list(fontSize = list(bad = 12))),
      allow_unknown = TRUE
    ),
    "textStyle.fontSize"
  )
  expect_error(
    vi_resolve_config(
      user = list(xAxis = list(list(axisLabel = list(fontSize = list(bad = 12))))),
      allow_unknown = TRUE
    ),
    "axisLabel.fontSize"
  )

  selector_scalar <- vi_resolve_config(
    user = list(dataZoom = list(list(xAxisIndex = 0L))),
    allow_unknown = TRUE
  )
  expect_identical(selector_scalar$option$dataZoom[[1]]$xAxisIndex, 0L)

  selector_singleton <- vi_resolve_config(
    user = list(dataZoom = list(list(xAxisIndex = list(0L)))),
    allow_unknown = TRUE
  )
  expect_identical(selector_singleton$option$dataZoom[[1]]$xAxisIndex, list(0L))

  selector_multiple <- vi_resolve_config(
    user = list(dataZoom = list(list(xAxisIndex = c(0L, 1L)))),
    allow_unknown = TRUE
  )
  expect_identical(selector_multiple$option$dataZoom[[1]]$xAxisIndex, c(0L, 1L))

  helper <- vi_resolve_config(user = vi_zoom_options(), allow_unknown = TRUE)
  expect_identical(helper$option$dataZoom[[1]]$xAxisIndex, list(0L))
  expect_identical(helper$option$dataZoom[[2]]$xAxisIndex, list(0L))
})

test_that("valid model-finder selectors resolve and keep their array shape", {
  scalar <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataZoom = list(xAxisIndex = 0L))
  )
  expect_identical(scalar$option$dataZoom$xAxisIndex, 0L)

  singleton <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataZoom = list(xAxisIndex = list(0L)))
  )
  expect_identical(singleton$option$dataZoom$xAxisIndex, list(0L))

  multi <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataZoom = list(xAxisIndex = c(0L, 1L)))
  )
  expect_identical(multi$option$dataZoom$xAxisIndex, c(0L, 1L))

  zoom <- vi_resolve_config(user = vi_zoom_options(), defaults = FALSE)
  expect_identical(zoom$option$dataZoom[[1]]$type, "inside")
  expect_identical(zoom$option$dataZoom[[1]]$xAxisIndex, list(0L))
  expect_identical(zoom$option$dataZoom[[2]]$type, "slider")
  expect_identical(zoom$option$dataZoom[[2]]$xAxisIndex, list(0L))

  named <- vi_resolve_config(
    defaults = FALSE,
    user = vi_zoom_options(axes = c(0L, 1L), axis = "y")
  )
  expect_identical(named$option$dataZoom[[1]]$yAxisIndex, list(0L, 1L))

  related <- vi_resolve_config(
    defaults = FALSE,
    user = list(
      dataZoom = list(
        yAxisIndex = list(1L),
        radiusAxisIndex = FALSE,
        angleAxisIndex = vi_array(0L),
        singleAxisIndex = list(0L, 1L),
        xAxisId = list("left")
      ),
      visualMap = list(seriesIndex = list(0L, 1L), seriesId = c("a", "b")),
      brush = list(
        geoIndex = c(0L),
        seriesIndex = c(0L, 2L),
        gridIndex = "all",
        xAxisName = "value",
        xAxisId = vi_array("north")
      )
    )
  )
  expect_identical(related$option$dataZoom$yAxisIndex, list(1L))
  expect_identical(related$option$dataZoom$radiusAxisIndex, FALSE)
  expect_identical(related$option$dataZoom$angleAxisIndex, list(0L))
  expect_identical(related$option$dataZoom$singleAxisIndex, list(0L, 1L))
  expect_identical(related$option$dataZoom$xAxisId, list("left"))
  expect_identical(related$option$visualMap$seriesIndex, list(0L, 1L))
  expect_identical(related$option$visualMap$seriesId, c("a", "b"))
  expect_identical(related$option$brush$geoIndex, c(0L))
  expect_identical(related$option$brush$seriesIndex, c(0L, 2L))
  expect_identical(related$option$brush$gridIndex, "all")
  expect_identical(related$option$brush$xAxisName, "value")
  expect_identical(related$option$brush$xAxisId, list("north"))

  series_ok <- vi_resolve_config(
    defaults = FALSE,
    user = list(series = list(list(
      type = "bar", data = c(1, 2), xAxisIndex = 0L, yAxisIndex = 1L
    )))
  )
  expect_identical(series_ok$option$series[[1]]$xAxisIndex, 0L)
  expect_identical(series_ok$option$series[[1]]$yAxisIndex, 1L)
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(series = list(list(type = "bar", data = c(1, 2), xAxisIndex = c(0L, 1L))))
    ),
    "expected a single value"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(series = list(list(type = "line", data = c(1, 2), xAxisIndex = list(0L))))
    ),
    "expected an option object"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(dataZoom = list(xAxisIndex = list(bad = 12)))
    ),
    "xAxisIndex"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(dataZoom = list(xAxisIndex = list(list(bad = 1))))
    ),
    "xAxisIndex"
  )
})

test_that("known numeric fields reject objects and keep documented alternatives", {
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(textStyle = list(fontSize = list(bad = 12)))
    ),
    "textStyle.fontSize"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(textStyle = list(fontSize = list(bad = 12)))
    ),
    "textStyle.fontSize"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(xAxis = list(list(axisLabel = list(fontSize = list(bad = 12)))))
    ),
    "axisLabel.fontSize"
  )

  root <- vi_resolve_config(defaults = FALSE, user = list(textStyle = list(fontSize = 12)))
  expect_identical(root$option$textStyle$fontSize, 12)
  nested <- vi_resolve_config(
    defaults = FALSE,
    user = list(xAxis = list(list(type = "value", axisLabel = list(fontSize = 12))))
  )
  expect_identical(nested$option$xAxis[[1]]$axisLabel$fontSize, 12)
  text <- vi_resolve_config(defaults = FALSE, user = list(textStyle = list(fontSize = "14px")))
  expect_identical(text$option$textStyle$fontSize, "14px")

  unknown <- vi_resolve_config(
    defaults = FALSE,
    allow_unknown = TRUE,
    user = list(
      textStyle = list(fontSize = 12, customInk = "#abc"),
      customExtension = list(fontSize = list(bad = 12))
    )
  )
  expect_identical(unknown$option$textStyle$fontSize, 12)
  expect_identical(unknown$option$textStyle$customInk, "#abc")
  expect_true("textStyle.customInk" %in% unknown$report$unknown)
  expect_true("customExtension" %in% unknown$report$unknown)
  expect_identical(unknown$option$customExtension$fontSize, list(bad = 12))
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(textStyle = list(fontSize = 12, customInk = "#abc"))
    ),
    "unknown option"
  )

  gradient <- vi_resolve_config(
    defaults = FALSE,
    user = list(backgroundColor = list(
      type = "linear",
      x = 0, y = 0, x2 = 0, y2 = 1,
      colorStops = list(
        list(offset = 0, color = "#ffffff"),
        list(offset = 1, color = "#000000")
      )
    ))
  )
  expect_identical(gradient$option$backgroundColor$type, "linear")
  expect_identical(gradient$option$backgroundColor$colorStops[[2]]$color, "#000000")

  dash <- vi_resolve_config(
    defaults = FALSE,
    user = list(title = list(text = "T", borderType = c(5, 10)))
  )
  expect_identical(dash$option$title$borderType, c(5, 10))
  solid <- vi_resolve_config(
    defaults = FALSE,
    user = list(title = list(text = "T", borderType = "solid"))
  )
  expect_identical(solid$option$title$borderType, "solid")
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(title = list(text = "T", borderType = c("solid", "dashed")))
    ),
    "borderType"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(title = list(text = "T", borderType = list(bad = 5)))
    ),
    "borderType"
  )
  all_axes <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataZoom = list(list(xAxisIndex = "all")))
  )
  expect_identical(all_axes$option$dataZoom[[1]]$xAxisIndex, "all")
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(dataZoom = list(list(xAxisIndex = c("all", "none"))))
    ),
    "xAxisIndex"
  )
})

test_that("nested arrays and object arrays keep their declared shape", {
  bounds <- vi_resolve_config(
    defaults = FALSE,
    user = list(geo = list(boundingCoords = list(c(-180, 90), c(180, -90))))
  )
  expect_identical(bounds$option$geo$boundingCoords, list(c(-180, 90), c(180, -90)))
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(geo = list(boundingCoords = c(-180, 90, 180, -90)))
    ),
    "boundingCoords"
  )
  points <- vi_resolve_config(
    defaults = FALSE,
    user = list(series = list(list(
      type = "line",
      data = c(1, 2),
      labelLayout = list(labelLinePoints = list(c(0, 0), c(10, 10), c(20, 0)))
    )))
  )
  expect_identical(
    points$option$series[[1]]$labelLayout$labelLinePoints,
    list(c(0, 0), c(10, 10), c(20, 0))
  )
  lines <- vi_resolve_config(
    defaults = FALSE,
    user = list(series = list(list(
      type = "lines",
      data = list(list(coords = list(c(0, 0), c(1, 1))))
    )))
  )
  expect_identical(lines$option$series[[1]]$data[[1]]$coords, list(c(0, 0), c(1, 1)))
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(series = list(list(
        type = "lines",
        data = list(list(coords = c(0, 0, 1, 1)))
      )))
    ),
    "coords"
  )
  pipe <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(transform = list(list(type = "filter"))))
  )
  expect_identical(pipe$option$dataset$transform[[1]]$type, "filter")
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(dataset = list(transform = c(1, 2)))
    ),
    "transform"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(dataset = list(transform = list(1, 2)))
    ),
    "transform"
  )

  rows <- list(c("#fff", "#000"), c("#111", "#222"))
  layer <- vi_resolve_config(defaults = FALSE, user = list(colorLayer = rows))
  expect_identical(layer$option$colorLayer, rows)
  gradient <- list(
    type = "linear", x = 0, y = 0, x2 = 1, y2 = 0,
    colorStops = list(
      list(offset = 0, color = "#fff"),
      list(offset = 1, color = "#000")
    )
  )
  painted <- vi_resolve_config(
    defaults = FALSE,
    user = list(colorLayer = list(list(gradient), list("#111")))
  )
  expect_identical(painted$option$colorLayer[[1]][[1]]$type, "linear")
  expect_identical(painted$option$colorLayer[[2]][[1]], "#111")
  palette <- vi_resolve_config(
    defaults = FALSE,
    user = list(color = c("#111111", "#222222"))
  )
  expect_identical(palette$option$color, c("#111111", "#222222"))
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(colorLayer = c("#fff", "#000"))
    ),
    "colorLayer"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(colorLayer = list("#fff", "#000"))
    ),
    "colorLayer"
  )
  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(colorLayer = "#fff")),
    "colorLayer"
  )
  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(colorLayer = gradient)),
    "colorLayer"
  )
  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(colorLayer = list(gradient, gradient))),
    "colorLayer"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(geo = list(boundingCoords = list(c(-180, Inf), c(180, -90))))
    ),
    "non-finite numbers are refused"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(dataZoom = list(xAxisIndex = list(0, Inf)))
    ),
    "non-finite numbers are refused"
  )
  missing <- vi_resolve_config(
    defaults = FALSE,
    user = list(geo = list(boundingCoords = list(c(-180, NA_real_), c(180, -90))))
  )
  expect_identical(missing$option$geo$boundingCoords[[1]][[2]], NA_real_)
})

test_that("resolved index arrays survive the 17-digit widget payload", {
  resolved <- vi_resolve_config(
    defaults = FALSE,
    user = list(
      xAxis = list(
        list(type = "category", data = c("A", "B")),
        list(type = "category", data = c("A", "B"))
      ),
      yAxis = list(type = "value"),
      dataZoom = list(
        list(type = "slider", xAxisIndex = list(0L)),
        list(type = "inside", xAxisIndex = c(0L, 1L))
      ),
      series = list(list(type = "bar", data = c(1, 2), xAxisIndex = 0L))
    )
  )
  widget <- vi_render(resolved$option, width = 640, height = 360, elementId = "index-shape")
  expect_identical(attr(widget$x, "TOJSON_ARGS")$digits, 17L)
  payload <- htmlwidgets:::toJSON(htmlwidgets:::createPayload(widget))
  text <- paste(as.character(payload), collapse = "")
  expect_match(text, '"xAxisIndex":[0]', fixed = TRUE)
  expect_match(text, '"xAxisIndex":[0,1]', fixed = TRUE)
  expect_true(grepl('"xAxisIndex":0[,}]', text))
})
