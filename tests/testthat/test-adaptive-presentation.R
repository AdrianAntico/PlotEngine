# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
axis_of <- function(z) if (is.null(names(z))) z[[1L]] else z

test_that("readings use the visible gap and keep stored values exact", {
  digits <- PlotEngine:::.vi_reading_digits
  expect_identical(digits(c(0.01207444, 0.01207502)), 6L)
  expect_identical(digits(c(1.0005, 1.0015)), 5L)
  expect_identical(digits(c(0.6994252916263269, 1.001)), 4L)
  expect_identical(digits(c(1000, 2000)), 4L)
  beyond <- digits(c(1.234567891, 1.234567899))
  expect_gt(beyond, 8L)
  expect_lte(beyond, 12L)
  kind <- PlotEngine:::.vi_reading_kind
  expect_identical(kind(NULL, c(0.2, 0.4)), "number")
  expect_identical(kind("%", c(12, 40)), "percent")
  expect_identical(kind("USD", c(1, 2)), "currency")
  expect_identical(kind("probability", c(0.2, 0.4)), "proportion")
  expect_identical(kind("probability", c(0.2, 1.2)), "number")
  expect_identical(kind("kg", c(1, 2)), "number")
  expect_identical(kind("ratio", c(0.2, 0.4)), "number")
  close <- data.frame(item = c("a", "b"), loading = c(1.0005, 1.0015))
  close_option <- vi_plot_option(vi_bar(close, "item", "loading"))
  expect_match(as.character(close_option$series[[1]]$label$formatter), "digits=5", fixed = TRUE)
  expect_match(as.character(close_option$series[[1]]$label$formatter), "toPrecision", fixed = TRUE)
  expect_match(as.character(close_option$series[[1]]$label$formatter), "replace(/\\.$/", fixed = TRUE)
  expect_equal(vi_bar(close, "item", "loading")$prepared$data$loading, close$loading)
  money <- data.frame(contract = c("Call", "Put"), value = c(10.45058, 5.573526))
  money_chart <- vi_bar(
    money, "contract", "value",
    metadata = list(units = list(list(ref = vi_ref("value"), unit = "USD")))
  )
  money_option <- vi_plot_option(money_chart)
  expect_match(as.character(money_option$series[[1]]$label$formatter), "USD", fixed = TRUE)
  expect_equal(money_chart$prepared$data$value, money$value)
  probability <- data.frame(item = c("A", "B"), probability = c(0.1659, 0.6015))
  probability_option <- vi_plot_option(vi_bar(
    probability, "item", "probability",
    metadata = list(units = list(list(ref = vi_ref("probability"), unit = "probability")))
  ))
  expect_match(as.character(probability_option$series[[1]]$label$formatter), "proportion", fixed = TRUE)
  percent <- vi_plot_option(vi_bar(
    data.frame(item = c("A", "B"), share = c(12.5, 40)),
    "item", "share",
    metadata = list(units = list(list(ref = vi_ref("share"), unit = "%")))
  ))
  expect_match(as.character(percent$series[[1]]$label$formatter), "percent", fixed = TRUE)
  plain <- vi_plot_option(vi_bar(data.frame(item = c("A", "B"), share = c(0.2, 0.4)), "item", "share"))
  expect_match(as.character(plain$series[[1]]$label$formatter), "kind=\"number\"", fixed = TRUE)
})

test_that("placement moves labels, wraps long names, and leaves explicit formatters", {
  dense <- data.frame(item = sprintf("i%02d", 1:20), value = seq_len(20))
  dense_option <- vi_plot_option(vi_bar(dense, "item", "value", legend = "none"))
  gap <- axis_of(dense_option$yAxis)$boundaryGap
  expect_equal(gap[[2]], 0.08)
  expect_lte(gap[[2]], 0.42)
  expect_match(as.character(dense_option$series[[1]]$labelLayout), "viShift", fixed = TRUE)
  long <- data.frame(
    stage = c("Necessary condition for the claim", "Short"),
    count = c(4, 7)
  )
  long_option <- vi_plot_option(vi_bar(long, "stage", "count"))
  expect_match(as.character(axis_of(long_option$xAxis)$axisLabel$formatter), "viWrap", fixed = TRUE)
  short <- vi_plot_option(vi_bar(data.frame(stage = c("Need", "Claim"), count = c(4, 7)), "stage", "count"))
  expect_false(grepl("viWrap", paste(as.character(axis_of(short$xAxis)$axisLabel$formatter), collapse = ""), fixed = TRUE))
  kept <- vi_plot_option(.pe_family_engines$Bars(
    long, "stage", "count",
    x_formatter = "{value} kg", labels = TRUE, label_overlap = TRUE, label_width = 70
  ))
  expect_identical(axis_of(kept$xAxis)$axisLabel$formatter, "{value} kg")
  expect_true(kept$series[[1]]$labelLayout$hideOverlap)
  expect_equal(kept$series[[1]]$label$width, 70)
  widths <- vapply(vi_plot_option(vi_bar(data.frame(a = c("A", "B"), b = c(1, 2)), "a", "b"))$media, function(m) m$query$maxWidth, numeric(1))
  expect_true(all(c(700, 420) %in% widths))
  board <- vi_board_html(vi_board(list(vi_panel(vi_bar(data.frame(a = c("A", "B"), b = 1:2), "a", "b")))))
  css <- paste(as.character(board), collapse = " ")
  expect_match(css, "max-width:720px", fixed = TRUE)
  expect_match(css, "max-width:420px", fixed = TRUE)
})

test_that("ordinary lines keep column transport and quiet axes gain precision", {
  ordinary <- vi_widget(vi_line(data.frame(x = c("a", "b"), y = c(10, -3)), "x", "y", labels = FALSE))
  expect_identical(ordinary$x$option$dataset$source$y, c(10, -3))
  quiet <- data.frame(horizon = factor(1:4), sigma = c(0.01207444, 0.01207490, 0.01207502, 0.01207470))
  quiet_option <- vi_plot_option(vi_line(
    quiet, "horizon", "sigma",
    y_min = min(quiet$sigma) - 1e-4, y_max = max(quiet$sigma) + 1e-4,
    labels = FALSE
  ))
  expect_match(as.character(axis_of(quiet_option$yAxis)$axisLabel$formatter), "digits=", fixed = TRUE)
  expect_null(axis_of(quiet_option$yAxis)$boundaryGap)
  timed <- system.time(PlotEngine:::.vi_reading_policy(seq(0, 1, length.out = 20000)))
  expect_lt(timed[["elapsed"]], 1)
})

test_that("heatmap, forest, scene, and 3D keep supplied values", {
  cells <- data.frame(x = c("A", "B"), y = c("C", "C"), value = c(0.6994252916263269, 2))
  heat <- vi_plot_option(vi_heatmap(cells, "x", "y", "value", colors = c("#e7eef8", "#1d4e89")))
  expect_equal(heat$series[[1]]$data[[1]][[3]], cells$value[[1]])
  expect_match(as.character(heat$series[[1]]$label$formatter), "toPrecision", fixed = TRUE)
  scale <- if (is.null(names(heat$visualMap))) heat$visualMap[[1L]] else heat$visualMap
  expect_identical(scale$inRange$color, c("#e7eef8", "#1d4e89"))
  ends <- if (is.null(names(heat$visualMap))) heat$visualMap[[1L]]$text else heat$visualMap$text
  expect_identical(ends, c("2", "0.6994253"))
  forest_data <- data.frame(label = c("A", "B"), estimate = c(1.25, 2.5), lower = c(0.5, 2), upper = c(1.5, 3))
  forest <- vi_forest(forest_data, "label", "estimate", "lower", "upper")
  expect_identical(forest$option$series[[2]]$data[[1]]$viEstimate, 1.25)
  expect_identical(forest$option$series[[2]]$data[[2]]$viEstimate, 2.5)
  expect_match(as.character(forest$option$xAxis$axisLabel$formatter), "viReading", fixed = TRUE)
  expect_match(as.character(forest$option$series[[1]]$tooltip$formatter), "viEstimate", fixed = TRUE)
  scene <- vi_scene(
    list(
      list(id = "A", x = 0, y = 0, width = 8, height = 8),
      list(id = "B", x = 40, y = 20, width = 8, height = 8)
    ),
    edges = list(list(id = "ab", source = "A", target = "B", label = "NECESSARY_FOR_THE_CLAIM"))
  )
  edge <- scene$option$series[[which(vapply(scene$option$series, function(s) identical(s$id, "vi-scene-edges"), logical(1)))]]$data[[1]]
  expect_identical(edge$label, "NECESSARY_FOR_THE_CLAIM")
  painter <- scene$controls$register_series[[which(vapply(scene$controls$register_series, function(s) identical(s$name, "vi.scene.edge"), logical(1)))]]$render
  expect_match(as.character(painter), "overflow:'none'", fixed = TRUE)
  expect_match(as.character(painter), "indexOf('_')", fixed = TRUE)
  expect_match(as.character(painter), "pitch", fixed = TRUE)
  surface <- vi_surface_3d(
    data.frame(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(0, 1, 0, 1)),
    "x", "y", "z"
  )
  expect_identical(surface$option$xAxis3D$axisLabel$margin, 12)
  expect_null(surface$option$zAxis3D$axisLabel$formatter)
  expect_true(all(surface$option$series[[1]]$data[, 3] %in% c(0, 1)))
  close_surface <- vi_surface_3d(
    data.frame(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(0.01207444, 0.01207490, 0.01207502, 0.01207470)),
    "x", "y", "z"
  )
  expect_match(as.character(close_surface$option$zAxis3D$axisLabel$formatter), "digits=", fixed = TRUE)
  expect_true(all(close_surface$option$series[[1]]$data[, 3] %in% c(0.01207444, 0.01207490, 0.01207502, 0.01207470)))
  quiet_text <- close_surface$option$visualMap$text
  expect_false(identical(quiet_text[[1]], quiet_text[[2]]))
  expect_false(identical(quiet_text[[1]], "0"))
  expect_gt(close_surface$option$visualMap$precision, 0)
  expect_false(isTRUE(close_surface$option$visualMap$calculable))
  expect_false(isTRUE(surface$option$visualMap$calculable))
  title_media <- vi_plot_option(vi_bar(data.frame(a = c("A", "B"), b = c(1, 2)), "a", "b"))$media
  narrow <- title_media[[which(vapply(title_media, function(m) identical(m$query$maxWidth, 420), logical(1)))]]
  expect_identical(narrow$option$title$textStyle$overflow, "break")
  expect_identical(narrow$option$title$textStyle$width, 268)
})

test_that("semantic families keep their own marks", {
  d <- data.frame(item = c("A", "B"), reading = c(0.25, 0.75))
  scientific <- vi_plot_option(vi_design_apply(vi_line(d, "item", "reading"), vi_design(style = "scientific")))
  expect_identical(axis_of(scientific$yAxis)$splitLine$lineStyle$type, "solid")
  expect_identical(scientific$series[[1]]$symbol, "emptyCircle")
  minimal <- vi_plot_option(vi_design_apply(vi_bar(d, "item", "reading"), vi_design(style = "minimal")))
  expect_false(isTRUE(axis_of(minimal$yAxis)$splitLine$show))
  expect_identical(minimal$series[[1]]$itemStyle$borderRadius, c(0, 0, 0, 0))
})

test_that("narrow frames keep long names, quiet surfaces, and exact hover readings", {
  media_at <- function(option, width) {
    option$media[[which(vapply(option$media, function(m) identical(m$query$maxWidth, width), logical(1)))]]
  }
  stages <- data.frame(
    stage = c("Calibration window", "Held out sample", "Quiet regime", "Reported total", "Decision point", "Reserve case"),
    value = c(3.2, 2.8, 2.1, 4.4, 1.6, 3.9)
  )
  named <- vi_plot_option(vi_bar(stages, "stage", "value", legend = "none"))
  phone <- media_at(named, 420)
  tablet <- media_at(named, 700)
  expect_identical(phone$option$xAxis$axisLabel$rotate, 90)
  expect_identical(phone$option$xAxis$axisLabel$align, "right")
  expect_identical(phone$option$xAxis$axisLabel$interval, 0)
  expect_match(as.character(phone$option$xAxis$axisLabel$formatter), "viPlain", fixed = TRUE)
  expect_true(isTRUE(attr(phone$option$xAxis$axisLabel$formatter, "vi_columns_safe")))
  expect_false(isTRUE(phone$option$xAxis$axisLabel$hideOverlap))
  expect_gt(phone$option$xAxis$nameGap, 60)
  expect_lt(phone$option$grid$bottom, 40)
  designed_names <- vi_plot_option(vi_design_apply(
    vi_bar(stages, "stage", "value", legend = "none"),
    vi_design(style = "scientific")
  ))
  expect_identical(media_at(designed_names, 420)$option$xAxis$axisLabel$rotate, 90)
  expect_gt(media_at(designed_names, 420)$option$xAxis$nameGap, 60)
  horizontal <- vi_plot_option(.pe_family_engines$Bars(stages, "stage", "value", orientation = "horizontal", legend = "none"))
  phone_h <- media_at(horizontal, 420)
  expect_null(phone_h$option$xAxis$axisLabel$rotate)
  expect_identical(phone_h$option$yAxis$axisLabel$overflow, "break")
  expect_false(isTRUE(phone_h$option$yAxis$axisLabel$hideOverlap))
  expect_gte(phone_h$option$grid$left, 120)
  expect_match(as.character(phone_h$option$yAxis$axisLabel$formatter), "viPlain", fixed = TRUE)
  expect_identical(tablet$option$xAxis$axisLabel$overflow, "break")
  expect_null(tablet$option$xAxis$axisLabel$rotate)
  short <- vi_plot_option(vi_bar(data.frame(a = c("A", "B"), b = c(1, 2)), "a", "b"))
  expect_null(media_at(short, 420)$option$xAxis$axisLabel$rotate)
  expect_identical(media_at(short, 420)$option$xAxis$nameGap, 36)
  expect_identical(media_at(short, 420)$option$yAxis$splitNumber, 4)
  expect_identical(media_at(short, 700)$option$yAxis$splitNumber, 5)
  hover <- vi_plot_option(vi_bar(
    data.frame(item = c("a", "b"), value = c(0.01207444, 0.01207502)),
    "item", "value"
  ))
  expect_match(as.character(hover$tooltip$valueFormatter), "toPrecision", fixed = TRUE)
  expect_match(as.character(hover$tooltip$valueFormatter), "viHover", fixed = TRUE)
  expect_false(grepl("maximumFractionDigits", as.character(hover$tooltip$valueFormatter), fixed = TRUE))
  expect_true(isTRUE(attr(hover$tooltip$valueFormatter, "vi_columns_safe")))
  surface <- vi_surface_3d(
    data.frame(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(0.01207444, 0.01207490, 0.01207502, 0.01207470)),
    "x", "y", "z"
  )
  frame <- media_at(surface$option, 420)
  # The 12.0 native phone viewport uses balanced 24px insets, not the retired 96px gutter.
  expect_equal(frame$option$grid3D$left, 24)
  expect_equal(frame$option$grid3D$right, 24)
  expect_gte(frame$option$grid3D$boxWidth, 64)
  expect_gte(frame$option$grid3D$bottom, 40)
  expect_identical(frame$option$visualMap$orient, "horizontal")
  expect_identical(frame$option$visualMap$top, 42)
  expect_length(frame$option$graphic, 0)
  expect_identical(frame$option$xAxis3D$name, "x")
  expect_identical(frame$option$yAxis3D$name, "y")
  expect_equal(frame$option$xAxis3D$nameGap, 16)
  expect_equal(frame$option$yAxis3D$nameGap, 16)
  expect_gte(frame$option$xAxis3D$axisLabel$fontSize, 12)
  expect_gte(frame$option$yAxis3D$axisLabel$fontSize, 12)
  shared <- vi_prepare_network(
    data.frame(id = c("a", "b", "c"), label = c("Alpha source", "Beta source", "Shared target")),
    data.frame(source = c("a", "b", "a"), target = c("c", "c", "b"), flow = c(1, 2, 3))
  )
  net <- vi_plot_option(vi_network(shared, label = "label", weight = "flow", layout = "circular"))
  curves <- vapply(net$series[[1]]$links, function(z) if (is.null(z$lineStyle$curveness)) NA_real_ else z$lineStyle$curveness, numeric(1))
  expect_false(isTRUE(all.equal(curves[1], curves[2])))
  expect_identical(net$series[[1]]$links[[3]]$lineStyle, NULL)
  expect_null(media_at(net, 700)$option$yAxis)
  expect_null(media_at(net, 420)$option$grid)
  expect_identical(media_at(net, 420)$option$title$textStyle$overflow, "break")
  expect_identical(net$series[[1]]$label$overflow, "break")
  expect_identical(net$series[[1]]$label$width, 96)
  expect_true(isTRUE(net$series[[1]]$labelLayout$hideOverlap))
  expect_null(net$series[[1]]$labelLayout$moveOverlap)
  script <- paste(readLines(system.file(
    "htmlwidgets/plotengine.js",
    package = "PlotEngine"
  )), collapse = "\n")
  expect_match(script, "viQuietMotion", fixed = TRUE)
  expect_match(script, "restoreAuthoredRectangle", fixed = TRUE)
  expect_match(script, "viFocus", fixed = TRUE)
  expect_no_match(script, "eval(", fixed = TRUE)
  board <- vi_board_html(vi_board(list(vi_panel(vi_bar(data.frame(a = c("A", "B"), b = 1:2), "a", "b")))))
  expect_match(paste(as.character(board), collapse = " "), "focus-within", fixed = TRUE)
})
