test_that("the pinned schema keeps selector arrays on the alias and series indexes scalar", {
  schema <- jsonlite::fromJSON(
    system.file("schema", "echarts-option-6.1.0.json", package = "PlotEngine"),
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
  # A geographic bounding rectangle is numeric geometry, not a missing data row.
  expect_error(vi_resolve_config(
    defaults = FALSE,
    user = list(geo = list(boundingCoords = list(c(-180, NA_real_), c(180, -90))))
  ), "geo.boundingCoords")
  finite <- vi_resolve_config(defaults=FALSE,user=list(geo=list(boundingCoords=list(c(-180,90),c(180,-90)))))
  expect_identical(finite$option$geo$boundingCoords,list(c(-180,90),c(180,-90)))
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

test_that("dimension names and dataset sources keep their declared shapes", {
  schema <- jsonlite::fromJSON(
    system.file("schema", "echarts-option-6.1.0.json", package = "PlotEngine"),
    simplifyVector = FALSE
  )
  loose <- schema$nodes$DimensionDefinitionLoose
  expect_true("string" %in% unlist(loose$primitives))
  expect_true(all(c("displayName", "name", "type") %in% names(loose$keys)))
  expect_false(isTRUE(loose$open))
  cells <- schema$nodes$MatrixDimensionCellLooseOption
  expect_true(all(c("null", "string") %in% unlist(cells$primitives)))
  expect_true("value" %in% names(cells$keys))
  source <- schema$nodes$OptionSourceData
  expect_false(isTRUE(source$open))
  expect_identical(length(source$keys), 0L)
  expect_identical(
    vapply(source$alternatives, function(alt) alt$name, character(1)),
    c("original", "objectRows", "arrayRows", "keyedColumns", "typedArray")
  )
  expect_identical(unlist(schema$nodes$DatasetOption$keys$source$refs), "OptionSourceData")
  expect_false(isTRUE(schema$nodes$DatasetOption$keys$source$array))

  frame <- data.frame(g = factor(c("b", "a"), levels = c("a", "b")), v = c(1L, NA))
  produced <- vi_render(
    list(series = list(list(type = "bar"))),
    vi_payload(frame, id = "meas")
  )$x$option
  quiet <- vi_resolve_config(defaults = FALSE, user = produced)
  expect_identical(quiet$option$dataset$dimensions, list("g", "v"))
  expect_identical(quiet$option$dataset$id, "meas")
  expect_identical(quiet$option$dataset$source$g, c("b", "a"))
  expect_identical(quiet$option$dataset$source$v, c(1L, NA))
  expect_true(is.na(quiet$option$dataset$source$v[[2]]))
  expect_false(is.data.frame(quiet$option$dataset$source))
  full <- vi_resolve_config(user = produced, allow_unknown = TRUE)
  expect_identical(full$option$dataset, quiet$option$dataset)

  named <- vi_resolve_config(
    defaults = FALSE,
    user = list(
      dataset = list(dimensions = c("g", "v"), source = list(list(g = "b", v = 1L))),
      series = list(list(type = "bar", dimensions = list("lower", "upper", "count", "closure")))
    )
  )
  expect_identical(named$option$dataset$dimensions, c("g", "v"))
  expect_identical(named$option$series[[1]]$dimensions, list("lower", "upper", "count", "closure"))

  mixed <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(
      dimensions = list("g", list(name = "v", type = "number", displayName = "Value")),
      source = list(list(g = "b", v = vi_null()), list())
    ))
  )
  expect_identical(mixed$option$dataset$dimensions[[1]], "g")
  expect_identical(mixed$option$dataset$dimensions[[2]]$type, "number")
  expect_s3_class(mixed$option$dataset$source[[1]]$v, "vi_null")
  expect_identical(mixed$option$dataset$source[[2]], list())

  one <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(dimensions = list("a"), source = list(list(a = "1+2"))))
  )
  expect_identical(one$option$dataset$dimensions, list("a"))
  expect_identical(one$option$dataset$source[[1]]$a, "1+2")

  rows <- list(list("product", "score"), list("Matcha", 89.3), list("Milk Tea", NA_real_))
  array_rows <- vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = rows)))
  expect_identical(array_rows$option$dataset$source, rows)

  columns <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(source = list(
      product = c("Matcha", "Milk Tea"),
      score = c(89.3, 92.1)
    )))
  )
  expect_identical(columns$option$dataset$source$product, c("Matcha", "Milk Tea"))
  expect_identical(columns$option$dataset$source$score, c(89.3, 92.1))
  singleton <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(source = list(product = list("Matcha"), score = list(89.3))))
  )
  expect_identical(singleton$option$dataset$source$product, list("Matcha"))
  expect_identical(singleton$option$dataset$source$score, list(89.3))
  expect_error(vi_resolve_config(defaults=FALSE,user=list(dataset=list(source=list(product="Matcha",score=89.3)))),"dataset.source")
  singleton_wire <- htmlwidgets:::toJSON(htmlwidgets:::createPayload(vi_render(singleton$option)))
  expect_match(singleton_wire, '"product":["Matcha"]', fixed = TRUE)
  expect_match(singleton_wire, '"score":[', fixed = TRUE)
  expect_no_match(singleton_wire, '"product":"Matcha"', fixed = TRUE)
  expect_no_match(singleton_wire, '"score":89', fixed = TRUE)

  typed <- vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = c(1, 2, NA_real_))))
  expect_identical(typed$option$dataset$source, c(1, 2, NA_real_))
  listed <- vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = list(1L, 2L))))
  expect_identical(listed$option$dataset$source, list(1L, 2L))
  expect_identical(
    vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = list())))$option$dataset$source,
    list()
  )
  dated <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(source = list(list(day = as.Date("2020-01-02")))))
  )
  expect_identical(dated$option$dataset$source[[1]]$day, as.Date("2020-01-02"))

  several <- vi_resolve_config(
    defaults = FALSE,
    user = list(dataset = list(
      list(id = "first", dimensions = list("g"), source = list(list(g = "b"))),
      list(id = "second", dimensions = list("g"), source = list(list(g = "a", v = 2L)))
    ))
  )
  expect_identical(several$option$dataset[[1]]$source[[1]]$g, "b")
  expect_identical(several$option$dataset[[2]]$id, "second")
  expect_identical(several$option$dataset[[2]]$source[[1]]$v, 2L)

  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = "Matcha"))),
    "dataset.source"
  )
  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = 1))),
    "dataset.source"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(dataset = list(source = list(list(g = list(bad = 1)))))
    ),
    "dataset.source"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(dataset = list(source = list(list(g = "b", v = Inf))))
    ),
    "non-finite numbers are refused"
  )
  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = c(1, NaN)))),
    "non-finite numbers are refused"
  )
  expect_error(
    vi_resolve_config(defaults = FALSE, user = list(dataset = list(source = data.frame(g = "b")))),
    "tabular values"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(dataset = list(source = list(list(g = factor("b")))))
    ),
    "factors"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      user = list(dataset = list(dimensions = list(list(name = "g", unexpected = TRUE))))
    ),
    "unexpected"
  )
  expect_error(
    vi_resolve_config(
      defaults = FALSE,
      allow_unknown = TRUE,
      user = list(dataset = list(dimensions = list(list(name = "g", type = list(bad = 1)))))
    ),
    "type"
  )
})

test_that("tooltip position lists stay numeric when a sibling alternative is an object", {
  numeric_pos <- vi_resolve_config(
    defaults = FALSE,
    user = list(tooltip = list(position = list(10, 20)))
  )
  expect_identical(numeric_pos$option$tooltip$position, list(10, 20))
  mixed_pos <- vi_resolve_config(
    defaults = FALSE,
    user = list(tooltip = list(position = list(10, "50%")))
  )
  expect_identical(mixed_pos$option$tooltip$position, list(10, "50%"))
  text_pos <- vi_resolve_config(
    defaults = FALSE,
    user = list(tooltip = list(position = list("50%", "50%")))
  )
  expect_identical(text_pos$option$tooltip$position, list("50%", "50%"))
  series_pos <- vi_resolve_config(
    defaults = FALSE,
    user = list(series = list(list(type = "bar", tooltip = list(position = list(10, 20)))))
  )
  expect_identical(series_pos$option$series[[1]]$tooltip$position, list(10, 20))
})

test_that("toolbox icon unions admit native strings and refuse numbers and objects", {
  schema <- jsonlite::fromJSON(
    system.file("schema", "echarts-option-6.1.0.json", package = "PlotEngine"),
    simplifyVector = FALSE
  )
  for (name in c("IconType", "IconType$1", "IconType$2")) {
    node <- schema$nodes[[name]]
    expect_false(isTRUE(node$open))
    expect_identical(unlist(node$primitives), "string")
    expect_identical(length(node$keys), 0L)
  }
  magic <- schema$nodes$ToolboxMagicTypeFeatureOption$keys$type
  expect_true(isTRUE(magic$array))
  expect_identical(unlist(magic$refs), "IconType$2")
  expect_false(isTRUE(magic$any))
  brush <- schema$nodes$ToolboxBrushFeatureOption$keys$type
  expect_identical(unlist(brush$refs), "IconType")
  zoom <- schema$nodes$ToolboxDataZoomFeatureOption$keys$type
  expect_identical(unlist(zoom$refs), "IconType$1")

  admitted <- list(
    list(type = c("line", "bar", "stack")),
    list(type = "line"),
    list(type = list("line")),
    list(type = c("rect", "polygon", "lineX", "lineY", "keep", "clear")),
    list(type = c("zoom", "back"))
  )
  features <- c("magicType", "magicType", "magicType", "brush", "dataZoom")
  for (i in seq_along(admitted)) {
    option <- list(toolbox = list(feature = list()))
    option$toolbox$feature[[features[[i]]]] <- admitted[[i]]
    expect_silent(vi_config_validate(option, allow_unknown = FALSE))
  }
  # The resolved pinned schema declares a literal union, not an open string.
  expect_error(vi_config_validate(
    list(toolbox = list(feature = list(magicType = list(type = "future")))),
    allow_unknown = FALSE
  ), "native array/tuple/union")
  expect_error(
    vi_config_validate(list(toolbox = list(feature = list(magicType = list(type = list(1))))), allow_unknown = FALSE),
    "expected an option object|value does not match the option schema"
  )
  expect_error(
    vi_config_validate(list(toolbox = list(feature = list(magicType = list(type = list(list(name = "line")))))), allow_unknown = FALSE),
    "expected an option object|value does not match the option schema"
  )
  expect_error(
    vi_config_validate(list(toolbox = list(feature = list(brush = list(type = 1)))), allow_unknown = FALSE),
    "value does not match the option schema"
  )
})
