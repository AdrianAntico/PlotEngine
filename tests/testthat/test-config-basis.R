# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
# The configuration basis is the ordinary validation path.
# vi_resolve_config() remains the on-demand schema diagnostic.

test_that("basis cells are atomic and parameter ids are unique", {
  params <- vi_config_parameters()
  expect_gt(nrow(params), 1000)
  expect_equal(anyDuplicated(params$parameter_id), 0L)
  for (column in names(params)) {
    values <- params[[column]]
    values <- values[!is.na(values) & nzchar(values)]
    expect_false(any(startsWith(values, "{") | startsWith(values, "[")), label = column)
  }
  release <- data.table::fread(
    system.file("config", "basis", "1.0.0", "release.csv", package = "PlotEngine"),
    colClasses = "character"
  )
  expect_identical(release$basis_version[[1L]], "1.0.0")
  expect_identical(release$echarts[[1L]], "6.1.0")
})

test_that("a family view keeps that family plus the shared tables", {
  candles <- vi_config_parameters("candles")
  expect_true(all(candles$family %in% c("candles", "common", "vi")))
  expect_true(any(candles$family == "candles"))
  expect_false(any(candles$family == "lines"))
  zoom <- vi_config_parameter("vi:zoom")
  expect_true(all(c("boolean", "string") %in% zoom$accepted_types))
  expect_true(all(c("x", "y", "both", "none") %in% zoom$allowed_values))
})

test_that("diagnosis refuses known bad values and keeps unknown native fields", {
  title <- vi_config_diagnose(list(title = list(text = c("a", "b"))))
  expect_true(any(title$path == "title.text" & title$reason == "expected a single value"))
  xmin <- vi_config_diagnose(list(xAxis = list(min = Inf)))
  expect_true(any(xmin$path == "xAxis.min" & xmin$reason == "non-finite numbers are refused"))
  grid <- vi_config_diagnose(list(grid = list(left = list(1, 2))))
  expect_true(any(grid$path == "grid.left" & grid$reason == "expected an option object"))
  item <- vi_config_diagnose(list(series = list(list(itemStyle = "nope"))))
  expect_equal(sum(nzchar(item$reason)), 0L)
  data <- vi_config_diagnose(list(series = list(list(data = c(1, Inf, NA)))))
  expect_false(any(nzchar(data$reason)))
  expect_false(any(grepl("^series\\[0\\]\\.data\\[", data$path)))
  source <- vi_config_diagnose(list(dataset = list(source = list(list(y = Inf), list(y = 1)))))
  expect_false(any(nzchar(source$reason)))
  expect_false(any(grepl("^dataset\\.source\\[", source$path)))
  zoom <- vi_config_diagnose(list(dataZoom = list(list(xAxisIndex = c(0, Inf)))))
  expect_true(any(zoom$path == "dataZoom[0].xAxisIndex" & zoom$reason == "non-finite numbers are refused"))
  leaf <- vi_config_parameter("common:series.data")
  expect_match(leaf$diagnostic, "representation boundary")
  kept <- vi_config_diagnose(list(customFutureOption = 1), allow_unknown = TRUE)
  expect_true(any(kept$path == "customFutureOption" & kept$status == "unverified" & !nzchar(kept$reason)))
  also_kept <- vi_config_diagnose(list(customFutureOption = 1), allow_unknown = FALSE)
  expect_true(any(also_kept$path == "customFutureOption" & also_kept$status == "unverified" & !nzchar(also_kept$reason)))
  nested <- vi_config_diagnose(list(title = list(textStyle = list(fontSize = list(1, 2), futureFlag = TRUE))))
  expect_true(any(nested$path == "title.textStyle.fontSize" & nested$status == "invalid"))
  expect_true(any(nested$path == "title.textStyle.futureFlag" & nested$status == "unverified" & !nzchar(nested$reason)))
  span <- vi_config_diagnose(list(yAxis = list(min = 5, max = 1)))
  expect_true(any(grepl("cannot exceed", span$reason)))
})

test_that("flat primitive array members match the accepted kinds", {
  icons <- vi_config_diagnose(list(toolbox = list(feature = list(
    magicType = list(type = c("line", "bar", "stack")),
    brush = list(type = list("rect", "polygon", "keep", "clear")),
    dataZoom = list(type = c("zoom", "back"))
  ))))
  expect_false(any(nzchar(icons$reason)))
  mixed <- vi_config_diagnose(list(toolbox = list(feature = list(magicType = list(type = list("line", 1))))))
  expect_true(any(mixed$path == "toolbox.feature.magicType.type" & mixed$reason == "value does not match the option schema"))
  numbers <- vi_config_diagnose(list(toolbox = list(feature = list(magicType = list(type = c(1, 2))))))
  expect_true(any(numbers$path == "toolbox.feature.magicType.type" & numbers$reason == "value does not match the option schema"))
  brush <- vi_config_diagnose(list(toolbox = list(feature = list(brush = list(type = list(1))))))
  expect_true(any(brush$path == "toolbox.feature.brush.type" & brush$reason == "value does not match the option schema"))
  padding <- vi_config_diagnose(list(title = list(padding = c(8, 12, 8, 12))))
  expect_false(any(padding$path == "title.padding" & nzchar(padding$reason)))
  padding_list <- vi_config_diagnose(list(title = list(padding = list(8, 12, 8, 12))))
  expect_false(any(padding_list$path == "title.padding" & nzchar(padding_list$reason)))
  bad_padding <- vi_config_diagnose(list(title = list(padding = list(8, "12"))))
  expect_true(any(bad_padding$path == "title.padding" & bad_padding$reason == "value does not match the option schema"))
  bad_atomic <- vi_config_diagnose(list(title = list(padding = c("8", "12"))))
  expect_true(any(bad_atomic$path == "title.padding" & bad_atomic$reason == "value does not match the option schema"))
  names <- vi_config_diagnose(list(brush = list(yAxisName = list("price", 1))))
  expect_false(any(names$path == "brush.yAxisName" & nzchar(names$reason)))
  bad_names <- vi_config_diagnose(list(brush = list(yAxisName = list("price", TRUE))))
  expect_true(any(bad_names$path == "brush.yAxisName" & bad_names$reason == "value does not match the option schema"))
  wide <- vi_config_diagnose(list(series = list(list(symbolSize = list(1, "native")))))
  expect_false(any(grepl("symbolSize", wide$path) & nzchar(wide$reason)))
  nested <- vi_config_diagnose(list(toolbox = list(feature = list(magicType = list(type = list(list("line")))))))
  expect_false(any(nested$path == "toolbox.feature.magicType.type" & nzchar(nested$reason)))
  empty <- vi_config_diagnose(list(toolbox = list(feature = list(magicType = list(type = list())))))
  expect_false(any(empty$path == "toolbox.feature.magicType.type" & nzchar(empty$reason)))
  data <- vi_config_diagnose(list(series = list(list(data = c(1, Inf, NA)))))
  expect_false(any(nzchar(data$reason)))
  expect_false(any(grepl("^series\\[0\\]\\.data\\[", data$path)))
  dt <- data.table::data.table(x = 1:2, y = c(1, 2))
  chart <- .pe_family_engines$Lines(dt, x = "x", y = "y", title = "Line")
  before <- vi_plot_option(chart)
  expect_error(
    vi_customize(chart, native = list(toolbox = list(feature = list(magicType = list(type = list("line", 1)))))),
    "CONFIG_INVALID"
  )
  expect_identical(vi_plot_option(chart), before)
  kept <- vi_customize(chart, native = list(toolbox = list(feature = list(magicType = list(type = c("line", "bar"))))))
  expect_identical(unlist(vi_plot_option(kept)$toolbox$feature$magicType$type), c("line", "bar"))
  padded <- vi_customize(chart, native = list(title = list(padding = c(8, 12, 8, 12))))
  expect_identical(as.numeric(unlist(vi_plot_option(padded)$title$padding)), c(8, 12, 8, 12))
})

test_that("unknown native options pass through and known mistakes still refuse", {
  dt <- data.table::data.table(x = 1:4, y = c(1, 2, 3, 4))
  chart <- .pe_family_engines$Lines(dt, x = "x", y = "y", title = "Line")
  expect_error(.pe_family_engines$Lines(dt, x = "x", y = "y", not_a_parameter = 1), "unused argument")
  chart <- vi_customize(chart, native = list(
    customFutureOption = list(enabled = TRUE),
    title = list(textStyle = list(fontSize = 18, futureFlag = 1)),
    series = list(list(itemStyle = list(color = "#112233", futureGlow = 2)))
  ))
  option <- vi_plot_option(chart)
  expect_true(option$customFutureOption$enabled)
  expect_identical(option$title$textStyle$fontSize, 18)
  expect_identical(option$title$textStyle$futureFlag, 1)
  expect_identical(option$series[[1]]$itemStyle$color, "#112233")
  expect_identical(option$series[[1]]$itemStyle$futureGlow, 2)
  expect_identical(option$title$text, "Line")
  before <- option
  expect_error(
    vi_customize(chart, native = list(title = list(text = c("a", "b")))),
    "CONFIG_INVALID"
  )
  expect_identical(vi_plot_option(chart), before)
  file <- tempfile(fileext = ".rds")
  on.exit(unlink(file), add = TRUE)
  vi_save(chart, file)
  restored <- vi_open(file)
  expect_true(vi_plot_option(restored)$customFutureOption$enabled)
  expect_identical(vi_plot_option(restored)$title$textStyle$futureFlag, 1)
  expect_identical(vi_plot_option(restored)$series[[1]]$itemStyle$futureGlow, 2)
})

test_that("an invalid native edit is refused and the chart stays unchanged", {
  dt <- data.table::data.table(x = 1:4, y = c(1, 2, 3, 4))
  chart <- .pe_family_engines$Lines(dt, x = "x", y = "y", title = "Line")
  before <- vi_plot_option(chart)
  expect_error(
    vi_customize(chart, native = list(title = list(text = c("a", "b")))),
    "CONFIG_INVALID"
  )
  expect_identical(vi_plot_option(chart), before)
})

test_that("inspection reports resolved fields without copying observations", {
  dt <- data.table::data.table(x = 1:6, y = 1:6)
  chart <- .pe_family_engines$Lines(dt, x = "x", y = "y", title = "Line")
  fields <- vi_config_inspect(chart)
  expect_true("title" %in% fields$path)
  expect_identical(vi_config_inspect(chart, "title.text")$resolved, "Line")
  expect_false(any(grepl("1, 2, 3, 4, 5, 6", fields$resolved)))
  cand <- data.table::data.table(
    day = as.Date("2026-03-02") + 0:5,
    open = c(10, 11, 12, 13, 14, 15),
    close = c(11, 12, 11, 14, 13, 16),
    low = c(9, 10, 10, 12, 12, 14),
    high = c(12, 13, 13, 15, 15, 17)
  )
  candles <- .pe_family_engines$Candles(cand, "day", title = "Candle")
  one <- vi_config_inspect(candles, "series[0].data")
  expect_match(one$resolved, "^array\\(")
  expect_false(grepl("10", one$resolved))
})

test_that("ordinary charts match the schema resolver and clear a heatmap label sentinel", {
  env <- getFromNamespace(".vi_cfg_env", "PlotEngine")
  env$basis_oracle <- TRUE
  env$basis_oracle_stop <- TRUE
  on.exit({
    env$basis_oracle <- NULL
    env$basis_oracle_stop <- NULL
  }, add = TRUE)
  dt <- data.table::data.table(x = 1:6, y = seq(2, 4, length.out = 6), g = rep(c("a", "b"), 3))
  expect_s3_class(.pe_family_engines$Lines(dt, x = "x", y = "y", title = "Line"), "vi_visualization")
  expect_s3_class(.pe_family_engines$Bars(dt, x = "g", y = "y", title = "Bar"), "vi_visualization")
  heat <- data.table::data.table(x = rep(letters[1:4], each = 4), y = rep(letters[1:4], 4), z = 1:16)
  option <- vi_plot_option(.pe_family_engines$Heatmap(heat, XVar = "x", YVar = "y", ZVar = "z", title = "Heat"))
  expect_equal(option$series[[1L]]$label$color,option$textStyle$color)
  expect_equal(option$series[[1L]]$label$backgroundColor,option$backgroundColor)
  expect_false(inherits(option$series[[1L]]$label$color, "vi_null"))
})

test_that("nested findings keep component positions, explicit nulls and sibling order", {
  option <- list(list(data=c(NA_real_, Inf), lineStyle=list(width=2)),
                 list(data=c(3, 4), lineStyle=list(width=vi_null())))
  prefix <- .vi_basis_flatten(TRUE, "custom", list())
  rows <- data.table::rbindlist(.vi_basis_flatten(option, "series", prefix))
  expect_identical(rows$path, c("custom", "series", "series[0]", "series[0].data",
    "series[0].lineStyle", "series[0].lineStyle.width", "series[1]",
    "series[1].data", "series[1].lineStyle", "series[1].lineStyle.width"))
  expect_identical(tail(rows$value_type, 1), "sentinel")
})

test_that("theme records preserve native unique-name semantics", {
  for (keys in list(c("offset", "color"), c("color", "color"), c("", "color"),
                    c(NA_character_, "NA"), c(NA_character_, NA_character_),
                    c("x", "y", "x"))) {
    option <- setNames(rep(list(1), length(keys)), keys)
    expect_identical(.vi_cfg_is_object(option), all(nzchar(keys)) && !anyDuplicated(keys))
  }
})
