axis_of <- function(z) if (is.null(names(z))) z[[1L]] else z
media_at <- function(option, width) {
  option$media[[which(vapply(option$media, function(m) identical(m$query$maxWidth, width), logical(1)))]]
}

test_that("dark canvases lift shared ink and keep explicit colors and encodings", {
  rows <- data.frame(region = c("North", "South"), orders = c(42, 68))
  nocturne <- vi_design_inspect(vi_designs(),"nocturne")$native
  contrast <- function(ink,paper){a<-VisualizationIntelligence:::.vi_hex_luminance(ink);b<-VisualizationIntelligence:::.vi_hex_luminance(paper);(max(a,b)+.05)/(min(a,b)+.05)}
  dark <- vi_plot_option(Bars(rows, "region", "orders", title = "Orders", y_label = "orders", background = "#0f172a"))
  expect_identical(axis_of(dark$yAxis)$axisLabel$color, nocturne$yAxis$axisLabel$color)
  expect_identical(axis_of(dark$yAxis)$nameTextStyle$color, nocturne$yAxis$nameTextStyle$color)
  expect_identical(dark$title$textStyle$color, nocturne$textStyle$color)
  expect_identical(dark$legend$textStyle$color, nocturne$textStyle$color)
  expect_identical(dark$tooltip$backgroundColor, "#0f172a")
  expect_identical(dark$tooltip$textStyle$color, nocturne$textStyle$color)
  expect_identical(dark$series[[1]]$select$itemStyle$borderWidth, nocturne$bar$select$itemStyle$borderWidth)
  expect_identical(dark$series[[1]]$select$itemStyle$borderColor, nocturne$bar$select$itemStyle$borderColor)
  expect_gte(contrast(axis_of(dark$yAxis)$axisLabel$color,dark$backgroundColor),4.5)
  expect_gte(contrast(dark$tooltip$textStyle$color,dark$tooltip$backgroundColor),4.5)
  expect_true("axisLabel" %in% names(dark$yAxis) || "axisLabel" %in% names(dark$yAxis[[1L]]))

  light <- vi_plot_option(Bars(rows, "region", "orders", title = "Orders", y_label = "orders"))
  expect_identical(axis_of(light$yAxis)$axisLabel$color, nocturne$yAxis$axisLabel$color)
  expect_identical(light$series[[1]]$select$itemStyle,nocturne$bar$select$itemStyle)

  held <- vi_plot_option(Bars(rows, "region", "orders", background = "#0f172a", foreground = "#18263b"))
  expect_identical(axis_of(held$yAxis)$axisLabel$color, "#18263b")

  native <- vi_plot_option(Bars(
    rows, "region", "orders", background = "#0f172a",
    native = list(yAxis = list(axisLabel = list(color = "#22c55e")))
  ))
  expect_identical(axis_of(native$yAxis)$axisLabel$color, "#22c55e")

  encoded <- vi_plot_option(Bars(rows, "region", "orders", background = "#0f172a", palette = c("#38bdf8", "#e07a2f")))
  expect_true("#38bdf8" %in% unlist(encoded$color))

  themed <- vi_plot_option(Bars(rows, "region", "orders", y_label = "orders", native = vi_theme_options("dark")))
  expect_identical(axis_of(themed$yAxis)$axisLabel$color, nocturne$yAxis$axisLabel$color)
  expect_identical(themed$backgroundColor,vi_theme_options("dark")$backgroundColor)
  expect_identical(themed$textStyle$color,vi_theme_options("dark")$textStyle$color)
  expect_false(identical(themed$tooltip$backgroundColor, "rgba(255,255,255,0.98)"))

  midnight <- vi_plot_option(Bars(rows, "region", "orders", y_label = "orders", theme = "midnight"))
  expect_identical(axis_of(midnight$yAxis)$nameTextStyle$color, "#d6dee8")

  designed <- vi_plot_option(vi_design_apply(Bars(rows, "region", "orders", y_label = "orders"), vi_design(mode = "dark")))
  expect_identical(axis_of(designed$yAxis)$axisLabel$color, "#f1f5f9")
  expect_identical(axis_of(designed$yAxis)$axisLine$lineStyle$color, "#94a3b8")
  expect_identical(axis_of(designed$yAxis)$splitLine$lineStyle$color, "#4b6078")
})

test_that("background-only restyle lifts ink through presentation ops", {
  rows <- data.frame(id = c("a", "b"), y = c(1, 2))
  before <- vi_plot_option(Bars(rows, "id", "y"))
  after <- vi_plot_option(Bars(rows, "id", "y", background = "#0f172a"))
  ops <- VisualizationIntelligence:::.vi_style_delta(before, after)
  expect_false(is.null(ops))
  painted <- VisualizationIntelligence:::.vi_style_apply_r(before, ops)
  expect_identical(axis_of(painted$yAxis)$axisLabel$color, axis_of(after$yAxis)$axisLabel$color)
  expect_identical(painted$series[[1]]$data, before$series[[1]]$data)
  expect_identical(painted$color, before$color)
})

test_that("scientific readings separate close values and keep units exact", {
  digits <- VisualizationIntelligence:::.vi_reading_digits
  close <- c(1, 1 + 3e-14)
  expect_identical(digits(close), 15L)
  labels <- vapply(close, function(v) VisualizationIntelligence:::.vi_reading_label(v, VisualizationIntelligence:::.vi_reading_policy(close)), "")
  expect_false(identical(labels[[1L]], labels[[2L]]))
  ends <- VisualizationIntelligence:::.vi_endpoint_text(1, 1 + .Machine$double.eps)
  expect_false(identical(ends[[1L]], ends[[2L]]))

  neg <- 1 / -Inf
  expect_identical(VisualizationIntelligence:::.vi_reading_label(neg, VisualizationIntelligence:::.vi_reading_policy(c(neg, 1))), "-0")
  expect_identical(VisualizationIntelligence:::.vi_reading_notation(c(1.2e-6, 2.4e-6)), "scientific")
  expect_identical(VisualizationIntelligence:::.vi_reading_notation(c(1, 2, 1e7)), "mixed")

  money <- VisualizationIntelligence:::.vi_reading_policy(c(10.45058, 5.573526), "USD")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(10.45058, money), "$10.45058")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(-5.573526, money), "-$5.573526")
  expect_match(as.character(VisualizationIntelligence:::.vi_reading_formatter(money)), "USD", fixed = TRUE)
  expect_match(as.character(VisualizationIntelligence:::.vi_reading_formatter(money)), "sym='$'", fixed = TRUE)
  expect_match(as.character(VisualizationIntelligence:::.vi_reading_formatter(money)), "minimumFractionDigits:2", fixed = TRUE)
  expect_identical(VisualizationIntelligence:::.vi_reading_label(12, money), "$12.00")
  tiny <- VisualizationIntelligence:::.vi_reading_policy(c(4e-7, 8e-7), "USD")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(4e-7, tiny), "$4.0e-7")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(-4e-7, tiny), "-$4.0e-7")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(8e-7, tiny), "$0.000001")
  expect_match(as.character(VisualizationIntelligence:::.vi_reading_formatter(tiny)), "toExponential(1)", fixed = TRUE)
  expect_identical(VisualizationIntelligence:::.vi_reading_label(0.004, VisualizationIntelligence:::.vi_reading_policy(0.004, "USD")), "$0.004")

  percent <- VisualizationIntelligence:::.vi_reading_policy(c(12.5, 40), "%")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(12.5, percent), "12.5%")
  src <- as.character(VisualizationIntelligence:::.vi_reading_formatter(percent))
  expect_true(regexpr("toFixed", src, fixed = TRUE) < regexpr("toPrecision", src, fixed = TRUE))

  chance <- VisualizationIntelligence:::.vi_reading_policy(c(0.1659, 0.2326, 0.6015), "probability")
  expect_identical(VisualizationIntelligence:::.vi_reading_label(0.1659, chance), "0.1659")

  hover <- vi_plot_option(vi_bar(data.frame(item = c("a", "b"), value = c(0.01207444, 0.01207502)), "item", "value"))
  expect_match(as.character(hover$tooltip$valueFormatter), "Object.is(v,-0)", fixed = TRUE)
  expect_match(as.character(hover$tooltip$valueFormatter), "toPrecision", fixed = TRUE)
})

test_that("narrow color bars, dark boards, and focus targets reflow without shrinking the hit area", {
  scale <- VisualizationIntelligence:::.vi_responsive_media(color_bar = TRUE)
  phone <- media_at(list(media = scale), 420)
  expect_identical(phone$option$visualMap$orient, "horizontal")
  expect_gte(phone$option$grid$bottom, 44)
  expect_null(media_at(list(media = VisualizationIntelligence:::.vi_responsive_media()), 420)$option$visualMap)

  rows <- data.frame(region = c("North", "South"), orders = c(42, 68))
  dark_board <- vi_board_html(vi_board(list(vi_panel(Bars(rows, "region", "orders", background = "#0f172a")))))
  css <- paste(as.character(dark_board), collapse = " ")
  expect_match(css, "vi-board-dark", fixed = TRUE)
  expect_match(css, "max-width:720px", fixed = TRUE)
  expect_match(css, "max-width:420px", fixed = TRUE)
  expect_match(css, "#38bdf8", fixed = TRUE)

  tabs <- paste(as.character(vi_tabs_html(vi_tabs(list(Bars(rows, "region", "orders", background = "#0f172a"))))), collapse = " ")
  expect_match(tabs, "vi-composition-dark", fixed = TRUE)
  expect_match(tabs, "min-height:40px", fixed = TRUE)
  expect_match(tabs, "min-height:44px", fixed = TRUE)
  light_tabs <- paste(as.character(vi_tabs_html(vi_tabs(list(Bars(rows, "region", "orders",theme="studio"))))), collapse = " ")
  expect_false(grepl("vi-composition-dark", light_tabs, fixed = TRUE))

  js <- paste(readLines(system.file("htmlwidgets/visualizationintelligence.js", package = "VisualizationIntelligence")), collapse = "\n")
  expect_match(js, "WEBGL_lose_context", fixed = TRUE)
  expect_match(js, "/*viReducedGlide*/", fixed = TRUE)
  expect_match(js, "/*viFocusHalo*/", fixed = TRUE)
  player <- paste(readLines(system.file("htmlwidgets/lib/vi-live/vi-player.js", package = "VisualizationIntelligence")), collapse = "\n")
  expect_match(player, "/*viPaintChrome*/", fixed = TRUE)
  expect_match(player, "min-height:40px", fixed = TRUE)

  quiet <- data.frame(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(0.01207444, 0.01207490, 0.01207502, 0.01207470))
  dark_surface <- vi_surface_3d(quiet, "x", "y", "z", controls = vi_controls(theme = "vi-dark"))
  expect_identical(dark_surface$option$backgroundColor, "#0f172a")
  expect_identical(dark_surface$option$grid3D$environment, "#0f172a")
  expect_gte(dark_surface$option$grid3D$left, 140)
  expect_identical(dark_surface$option$zAxis3D$splitNumber, 4L)
  expect_identical(dark_surface$option$viewControl$distance, NULL)
  expect_identical(dark_surface$option$grid3D$viewControl$distance, 180)
  light_surface <- vi_surface_3d(quiet, "x", "y", "z")
  expect_null(light_surface$option$backgroundColor)
  expect_gte(light_surface$option$grid3D$left, 140)
  phone_surface <- media_at(dark_surface$option, 420)
  expect_gte(phone_surface$option$grid3D$left, 96)
  expect_identical(phone_surface$option$visualMap$top, 42)
})
