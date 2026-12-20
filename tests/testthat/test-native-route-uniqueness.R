test_that("palette and gradient are mutually exclusive arms of color", {
  d <- data.table::data.table(x = 1:3, y = c(4, 5, 6))
  palette <- Lines(d, "x", "y", color = c("#112233", "#445566"))
  expect_identical(unlist(PlotOption(palette)$color, use.names = FALSE), c("#112233", "#445566"))
  gradient <- ColorParams(
    type = "linear", x = 0, y = 0, x2 = 0, y2 = 1,
    ColorStopsParams = ColorStopsParams(ComponentsParams=ComponentsParams(
      ColorStopsParams(offset = 0, color = "#112233"),
      ColorStopsParams(offset = 1, color = "#445566")
    ))
  )
  painted <- Lines(d, "x", "y", ColorParams = gradient)
  expect_identical(PlotOption(painted)$color$type, "linear")
  expect_identical(PlotOption(painted)$color$colorStops[[1]]$color, "#112233")
  expect_error(Lines(d, "x", "y", color = "#112233", ColorParams = gradient), "mutually exclusive")
})

test_that("background string and object are mutually exclusive", {
  d <- data.table::data.table(x = 1:3, y = c(4, 5, 6))
  solid <- Lines(d, "x", "y", backgroundColor = "#101820")
  expect_identical(PlotOption(solid)$backgroundColor, "#101820")
  paper <- BackgroundColorParams(
    type = "linear", x = 0, y = 0, x2 = 1, y2 = 0,
    ColorStopsParams = ColorStopsParams(ComponentsParams=ComponentsParams(
      ColorStopsParams(offset = 0, color = "#101820"),
      ColorStopsParams(offset = 1, color = "#203040")
    ))
  )
  painted <- Lines(d, "x", "y", BackgroundColorParams = paper)
  expect_identical(PlotOption(painted)$backgroundColor$type, "linear")
  expect_error(
    Lines(d, "x", "y", backgroundColor = "#101820", BackgroundColorParams = paper),
    "mutually exclusive"
  )
})

test_that("series color stays independent of palette and paper", {
  d <- data.table::data.table(x = 1:3, y = c(4, 5, 6))
  chart <- Lines(
    d, "x", "y",
    color = "#112233",
    backgroundColor = "#101820",
    SeriesParams = SeriesParams(ItemStyleParams = ItemStyleParams(color = "#abcdef"))
  )
  rendered <- PlotOption(chart)
  expect_identical(rendered$color, "#112233")
  expect_identical(rendered$backgroundColor, "#101820")
  expect_identical(rendered$series[[1]]$itemStyle$color, "#abcdef")
})
