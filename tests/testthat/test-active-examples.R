test_that("the active area and heatmap atlas uses the current API", {
  root <- normalizePath(testthat::test_path("../../inst/examples/visual-excellence-2"), mustWork = TRUE)
  banned <- c("y_label", "ylim", "palette=", "cell_border", "vi_customize", "vi.layer(")
  for (name in c("atlas.py", "atlas.R", "README.md")) {
    text <- paste(readLines(file.path(root, name), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    for (token in banned) expect_false(grepl(token, text, fixed = TRUE), info = paste(name, token))
  }
  d <- data.table::data.table(step = 0:1, share_a = c(40, 40), share_b = c(35, 35), share_c = c(25, 25))
  share <- Areas(
    data = d, x = "step", y = c("share_a", "share_b", "share_c"), stacked = TRUE,
    YAxisParams = YAxisParams(name = "Supplied share", min = 0, max = 100),
    LegendParams = LegendParams(show = TRUE)
  )
  axis <- PlotOption(share)$yAxis
  if (is.null(names(axis))) axis <- axis[[1]]
  expect_identical(axis$min, 0)
  expect_identical(axis$max, 100)
  heat <- Heatmap(
    data = data.table::data.table(period = "Jan", feature = "Signal", intensity = NA_real_),
    x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    LabelParams = LabelParams(show = TRUE),
    LegendParams = LegendParams(show = FALSE)
  )
  scale <- PlotOption(heat)$visualMap
  if (is.null(names(scale))) scale <- scale[[1]]
  expect_identical(scale$min, -1)
  expect_identical(scale$max, 1)
  expect_false(isTRUE(PlotOption(heat)$legend$show))
})
