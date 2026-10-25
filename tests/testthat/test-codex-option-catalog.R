library(VisualizationIntelligence)

testthat::test_that("mixed native composition preserves values, references and unknown options", {
  original <- list(categories = c("1+2", "true", "<b>literal</b>"), values = c(10, -3, 15))
  before <- serialize(original, NULL)
  rain <- vi_series_spec("bar", original$values, "Rain", options = list(
    itemStyle = list(opacity = 0), unknownFuture = list(flag = FALSE, index = 0L)))
  temp <- vi_series_spec("line", c(1.25, 2.5, 1.75), "Temp", y_axis = 1L,
    options = vi_mark_line_options(2, labels = "Supplied reference"))
  option <- vi_cartesian_option(list(rain, temp),
    x_axis = vi_axis_spec("category", data = original$categories),
    y_axis = list(vi_axis_spec("value", "Rain"), vi_axis_spec("value", "Temp", position = "right")),
    options = c(vi_theme_options(), vi_zoom_options(), vi_toolbox_options()))
  widget <- vi_render(vi_chart(option))
  testthat::expect_identical(widget$x$option, option)
  testthat::expect_identical(option$series[[2]]$yAxisIndex, 1L)
  testthat::expect_identical(option$series[[1]]$data, list(10, -3, 15))
  testthat::expect_identical(option$xAxis[[1]]$data, as.list(original$categories))
  testthat::expect_identical(option$series[[1]]$unknownFuture, list(flag = FALSE, index = 0L))
  testthat::expect_identical(serialize(original, NULL), before)
  testthat::expect_false(any(c("source_verified", "scientifically_qualified") %in% names(option)))
})

testthat::test_that("native singleton, gap, encode and callbacks remain intentional", {
  f <- htmlwidgets::JS("function(v){return v.value;}")
  s <- vi_series_spec("line", c(NA_real_), options = list(label = list(formatter = f)))
  testthat::expect_length(s$data, 1L)
  testthat::expect_true(is.na(s$data[[1L]]))
  testthat::expect_identical(s$label$formatter, f)
  testthat::expect_identical(vi_axis_spec("category", data = "1+2")$data, list("1+2"))
  encoded <- vi_series_spec("bar", encode = list(x = "product", y = "value"))
  p <- vi_payload(data.frame(product = "A", value = 17), id = "one")
  o <- vi_cartesian_option(encoded)
  before <- serialize(p, NULL); w <- vi_render(o, p)
  testthat::expect_identical(w$x$option$series[[1]]$encode, list(x = "product", y = "value"))
  testthat::expect_identical(w$x$option$dataset$source$product, list("A"))
  testthat::expect_identical(w$x$option$dataset$source$value, list(17))
  testthat::expect_identical(serialize(p, NULL), before)
})

testthat::test_that("ambiguous generated edits and unadmitted data refuse", {
  testthat::expect_error(vi_series_spec("line", 1, options = list(data = list(99))), "conflicts")
  testthat::expect_error(vi_cartesian_option(vi_series_spec("line", 1, y_axis = 1L)), "dangling")
  testthat::expect_error(vi_series_spec("line", 1, y_axis = .5), "indexes")
  testthat::expect_error(vi_series_spec("line", Inf), "NaN/Inf")
  testthat::expect_error(vi_series_spec("line", factor("A")), "payload/preparation")
  testthat::expect_error(vi_series_spec("line", data.frame(x = 1)), "payload/preparation")
  testthat::expect_error(vi_series_spec("line", 1, options = setNames(list(1,2), c("a","a"))), "unique")
  testthat::expect_error(vi_cartesian_option(vi_series_spec("pie", list(list(value = 1)))), "Cartesian")
  testthat::expect_error(vi_cartesian_option(vi_series_spec("line", 1), options = list(yAxis = list())), "conflicts")
  testthat::expect_error(vi_zoom_options(start = 70, end = 20), "bounds")
  testthat::expect_error(vi_mark_line_options(c(2,3), labels = "one"), "without recycling")
})

testthat::test_that("native noncartesian series and supplied references add no mathematics", {
  pie <- vi_series_spec("pie", list(list(name = "A", value = 3)), options = list(radius = c("40%", "70%")))
  testthat::expect_null(pie$xAxisIndex)
  testthat::expect_identical(pie$data[[1]], list(name = "A", value = 3))
  ref <- vi_mark_line_options(c(-2, 5), axis = "x", labels = c("Low", "High"))
  testthat::expect_identical(ref$markLine$data, list(list(xAxis = -2, name = "Low"), list(xAxis = 5, name = "High")))
  testthat::expect_identical(vi_zoom_options(inside = FALSE, slider = FALSE), list())
  testthat::expect_false(vi_toolbox_options(FALSE, FALSE, FALSE)$toolbox$show)
})

testthat::test_that("catalog covers gallery and maintained analytical obligations without false parity", {
  c <- vi_capability_catalog("0.1.0")
  testthat::expect_identical(c$catalog_version, "0.1.0")
  testthat::expect_length(c$capabilities, 146L)
  testthat::expect_length(c$gallery_crosswalk, 436L)
  testthat::expect_length(c$autoplots_crosswalk, 82L)
  ids <- vapply(c$capabilities, function(r) r$id, character(1))
  testthat::expect_identical(anyDuplicated(ids), 0L)
  testthat::expect_true(all(vapply(c$gallery_crosswalk, function(r) all(unlist(r$capability_ids) %in% ids), logical(1))))
  testthat::expect_true(all(vapply(c$autoplots_crosswalk, function(r) r$capability_id %in% ids, logical(1))))
  testthat::expect_true(all(vapply(c$capabilities, function(r) all(c("echarts","renderer","api","data","presentation","implementation","priority") %in% names(r)), logical(1))))
  implemented <- Filter(function(r) length(r$api$candidate_exports) > 0, c$capabilities)
  testthat::expect_true(all(vapply(implemented, function(r) all(vapply(r$api$candidate_exports, exists, logical(1), envir = asNamespace("VisualizationIntelligence"), inherits = FALSE)), logical(1))))
  extensions <- vi_capabilities(status = "EXTENSION_DEFERRED")
  testthat::expect_true(all(c("echarts.globe","echarts.map3D","echarts.flowGL") %in% vapply(extensions, `[[`, "", "id")))
  testthat::expect_true(any(vapply(vi_capabilities(search = "Forecast"), function(r) r$kind == "analytical_adapter", logical(1))))
  testthat::expect_error(vi_capabilities(priority = "P9"), "Unknown")
  testthat::expect_output(print(vi_capabilities(family = "line"), n = 1), "Additional records")
})

testthat::test_that("array identities and dimensional shape cannot silently change", {
  for (data in list(c(A = 10), list(A = 10), c(A = 10, B = 20))) {
    testthat::expect_error(vi_series_spec("bar", data), "unnamed positional array")
    testthat::expect_error(vi_axis_spec("category", data = data), "unnamed positional array")
  }
  testthat::expect_error(vi_theme_options(palette = c(A = "red")), "unnamed positional array")
  testthat::expect_error(vi_zoom_options(axes = c(first = 0L)), "indexes")
  for (data in list(matrix(1:4, ncol = 2), array(1:8, c(2,2,2)), list(matrix(1:4, ncol = 2))))
    testthat::expect_error(vi_series_spec("scatter", data), "shape is never flattened")
  point <- list(name = "A", value = list(10, 20))
  s <- vi_series_spec("scatter", list(point))
  wire <- jsonlite::toJSON(s, auto_unbox = TRUE)
  testthat::expect_match(wire, '\"data\":\\[\\{', perl = TRUE)
  testthat::expect_identical(s$data[[1]], point)
  geo <- vi_series_spec("scatter", list(list(10, 20)), options = list(coordinateSystem = "geo"))
  testthat::expect_null(geo$xAxisIndex)
  testthat::expect_error(vi_cartesian_option(geo), "coordinateSystem")
  cat <- vi_capability_catalog("0.1.0")
  json <- system.file("catalog", "visualization-capabilities-0.1.0.json", package = "VisualizationIntelligence")
  testthat::expect_identical(cat$generated_cache$source_md5, unname(tools::md5sum(json)))
})


testthat::test_that("gallery semantic requirements supplement categories", {
  c <- vi_capability_catalog("0.1.0")
  find <- function(id) Filter(function(x) identical(x$example_key, paste0("core:",id)), c$gallery_crosswalk)[[1L]]
  testthat::expect_true("config.transforms" %in% unlist(find("data-transform-filter")$capability_ids))
  testthat::expect_true("compose.interval_band" %in% unlist(find("confidence-band")$capability_ids))
  testthat::expect_identical(find("heatmap-bmap")$runtime_readiness, "EXTERNAL_INTEGRATION_NOT_PINNED")
})

testthat::test_that("presentation arrays also refuse dimensional flattening", {
  testthat::expect_error(vi_theme_options(palette = matrix(c("red","blue"), nrow=1)), "shape is never flattened")
  testthat::expect_error(vi_zoom_options(axes = matrix(0L)), "indexes")
})
