sales <- function() data.table::data.table(month = c("Jan", "Feb", "Mar"), amount = c(10, 1.0000000000000002, -0))

acceptance_areas <- function() {
  Areas(
    data = sales(),
    x = "month",
    y = "amount",
    TitleParams = TitleParams(text = "Counter takings"),
    LabelParams = LabelParams(show = TRUE, color = "#ff0033"),
    AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings")),
    DataZoomParams = DataZoomParams(
      InsideZoomParams = InsideZoomParams(filterMode = "none"),
      SliderZoomParams = SliderZoomParams(filterMode = "none", bottom = 38)
    )
  )
}

component <- function(value) if (is.null(names(value))) value[[1]] else value

test_that("acceptance constructors name axis and zoom children", {
  expect_identical(names(formals(AxisParams))[1:5], c("axis", "index", "name", "position", "nameGap"))
  expect_false(any(c("XAxisParams", "YAxisParams", "AngleAxisParams", "RadiusAxisParams", "SingleAxisParams", "ParallelAxisParams", "XAxis3DParams", "YAxis3DParams", "ZAxis3DParams") %in% names(formals(AxisParams))))
  expect_true(all(c("XAxisParams", "YAxisParams", "stacked") %in% names(formals(Bars))))
  expect_true(all(c("step", "smooth", "XAxisParams") %in% names(formals(Lines))))
  expect_false(any(c("GroupedBars", "StackedBars", "StackedAreas", "StepLines", "SmoothLines") %in% getNamespaceExports("PlotEngine")))
  expect_identical(names(formals(DataZoomParams))[1:2], c("InsideZoomParams", "SliderZoomParams"))
  expect_false("inside" %in% names(formals(DataZoomParams)))
  expect_false("slider" %in% names(formals(DataZoomParams)))
  expect_false("AxisParams" %in% names(formals(AxisPointerParams)))
  expect_true("index" %in% names(formals(XAxisParams)))
  native <- PlotEngine:::.pe_native(XAxisParams(name = "Month", index = 0))
  expect_identical(native$name, "Month")
  expect_null(native$index)
  chart <- acceptance_areas()
  option <- PlotOption(chart)
  expect_identical(component(option$xAxis)$name, "Month")
  expect_identical(component(option$yAxis)$name, "Takings")
  expect_identical(option$title$text, "Counter takings")
  expect_identical(vapply(option$dataZoom, function(z) z$type, character(1)), c("inside", "slider"))
  expect_true(all(vapply(option$dataZoom, function(z) identical(z$filterMode, "none"), logical(1))))
  expect_identical(option$dataZoom[[2]]$bottom, 38)
  series <- option$series[[1]]
  expect_identical(series$type, "line")
  expect_true(series$label$show)
  expect_identical(series$label$color, "#ff0033")
  expect_identical(series$label$position, "top")
  expect_true(series$showSymbol)
  expect_identical(series$symbolSize, 0)
  # PlotOption keeps supplied columns off the option. The prepared table and
  # the widget payload are the binary64 surfaces, including -0 and 1+ulp.
  expect_identical(chart$prepared$data$amount, sales()$amount)
  expect_identical(writeBin(vi_widget(chart)$x$option$dataset$source$amount, raw(), size = 8), writeBin(sales()$amount, raw(), size = 8))
  lines <- Lines(
    data = sales(), x = "month", y = "amount",
    AxisParams = AxisParams(axis = c("x", "y"), name = c("Month", "Takings")),
    DataZoomParams = DataZoomParams(InsideZoomParams = InsideZoomParams(filterMode = "none"), SliderZoomParams = SliderZoomParams(filterMode = "none", bottom = 38)),
    LabelParams = LabelParams(show = TRUE)
  )
  expect_identical(component(PlotOption(lines)$yAxis)$name, "Takings")
  expect_true(PlotOption(lines)$series[[1]]$label$show)
})

test_that("obsolete axis and zoom pathways are rejected", {
  expect_identical(PlotEngine:::.pe_native(AxisParams(axis = "y", name = "Takings"))$yAxis$name, "Takings")
  expect_error(AxisParams(XAxisParams = XAxisParams(name = "Month")), "unused argument")
  expect_error(DataZoomParams(inside = InsideZoomParams()), "unused argument")
  expect_error(DataZoomParams(slider = SliderZoomParams()), "unused argument")
  expect_error(DataZoomParams(InsideZoomParams = SliderZoomParams()), "InsideZoomParams")
  expect_error(Lines(data = sales(), x = "month", y = "amount", AxisParams = ComponentsParams(AxisParams(axis = "y", name = "Takings"))), "container|typed|AxisParams")
  expect_error(Lines(data = sales(), x = "month", y = "amount", AxisParams = NULL), "axis types")
})

test_that("repeated y axes keep order and an empty collection retires them", {
  frame <- data.table::data.table(month = c("Jan", "Feb"), actual = c(1, 2), plan = c(3, 4))
  chart <- Lines(
    data = frame, x = "month", y = c("actual", "plan"), y_axis = c(0L, 1L),
    AxisParams = AxisParams(axis = c("y", "y"), name = c("Actual", "Plan"))
  )
  expect_identical(vapply(PlotOption(chart)$yAxis, function(axis) axis$name, character(1)), c("Actual", "Plan"))
  expect_error(Lines(
    data = frame, x = "month", y = c("actual", "plan"), y_axis = c(0L, 1L),
    AxisParams = AxisParams(
      axis = c("y", "y"),
      name = c("Actual", "Plan"),
      index = c(0, 0),
    )
  ), "duplicate")
  expect_error(Update(chart, AxisParams = AxisParams(YAxisParams = ComponentsParams())), "unused argument")
})

test_that("explicit line labels anchor and unlabeled lines stay unmarked", {
  plain <- PlotOption(Lines(data = sales(), x = "month", y = "amount"))$series[[1]]
  expect_false(isTRUE(plain$label$show))
  expect_false(isTRUE(plain$showSymbol))
  expect_false(identical(plain$symbolSize, 0))
  hidden <- PlotOption(Lines(
    data = sales(), x = "month", y = "amount",
    LabelParams = LabelParams(show = TRUE),
    SeriesParams = SeriesParams(showSymbol = FALSE)
  ))$series[[1]]
  expect_true(hidden$showSymbol)
  expect_identical(hidden$symbolSize, 0)
  marked <- PlotOption(Lines(
    data = sales(), x = "month", y = "amount",
    LabelParams = LabelParams(show = TRUE),
    SeriesParams = SeriesParams(showSymbol = TRUE, symbolSize = 9)
  ))$series[[1]]
  expect_true(marked$showSymbol)
  expect_identical(marked$symbolSize, 9)
  bars <- PlotOption(Bars(data = sales(), x = "month", y = "amount", LabelParams = LabelParams(show = TRUE)))$series[[1]]
  expect_false(identical(bars$symbolSize, 0))
})

test_that("group headers keep authored titles", {
  frame <- data.table::data.table(month = c("Jan", "Feb", "Jan", "Feb"), amount = c(1, 2, 3, 4), shop = c("North", "North", "East", "East"))
  board <- Areas(
    data = frame, x = "month", y = "amount", group = "shop",
    TitleParams = TitleParams(text = "Counter takings"),
    DisplayParams = DisplayParams(type = "grid")
  )
  expect_identical(vapply(board$panels, function(panel) PlotOption(panel$chart)$title$text, character(1)), c("Counter takings", "Counter takings"))
  html <- paste(as.character(vi_board_html(board)), collapse = "")
  expect_match(html, '<h3 class="vi-partition-header"[^>]*>North</h3>')
  expect_match(html, '<h3 class="vi-partition-header"[^>]*>East</h3>')
  titles <- vapply(board$panels, function(panel) PlotOption(panel$chart)$title$text, character(1))
  expect_false(any(grepl("?", titles, fixed = TRUE)))
})
