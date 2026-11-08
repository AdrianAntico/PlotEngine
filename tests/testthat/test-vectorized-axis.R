test_that("vectorized AxisParams broadcasts scalars and keeps native arrays atomic", {
  native <- PlotEngine:::.pe_native(AxisParams(
    axis = c("y", "y", "x"),
    name = c("Revenue", "Margin", "Month"),
    position = c("left", "right", "bottom"),
    nameGap = 25
  ))
  expect_identical(native$yAxis[[1]]$name, "Revenue")
  expect_identical(native$yAxis[[2]]$position, "right")
  expect_identical(native$xAxis$name, "Month")
  expect_identical(native$yAxis[[1]]$nameGap, 25)
  expect_identical(native$xAxis$nameGap, 25)
  expect_identical(PlotEngine:::.pe_native(AxisParams(axis = "y", name = "Revenue"))$yAxis$name, "Revenue")
  expect_identical(PlotEngine:::.pe_native(YAxisParams(name = "Revenue"))$name, "Revenue")
  expect_identical(PlotEngine:::.pe_native(XAxisParams(name = "Month"))$name, "Month")
  expect_error(AxisParams(axis = c("y", "y", "x"), name = c("Revenue", "Margin")), "does not match 3")
  shared <- PlotEngine:::.pe_native(AxisParams(axis = c("y", "x"), boundaryGap = c("0%", "10%")))
  expect_identical(shared$yAxis$boundaryGap, c("0%", "10%"))
  expect_identical(shared$xAxis$boundaryGap, c("0%", "10%"))
  expect_error(AxisParams(axis = c("x", "x"), coord = c(1, 2)), "ambiguous")
  explicit <- PlotEngine:::.pe_native(AxisParams(
    axis = c("x", "x"),
    coord = perTarget(list(c(1, 2), c(3, 4)))
  ))
  expect_identical(explicit$xAxis[[1]]$coord, c(1, 2))
  expect_identical(explicit$xAxis[[2]]$coord, c(3, 4))
})

test_that("invalid axis assignments and removed constructors refuse", {
  expect_error(AxisParams(), "axis types")
  expect_error(AxisParams(axis = c("y", "q")), "axis type")
  expect_error(AxisParams(axis = c("y", "x"), name = c("Revenue", NA)), "missing value")
  expect_error(AxisParams(axis = "y", grid3DIndex = 1), "not valid")
  expect_error(AxisParams(XAxisParams = XAxisParams(name = "Month")), "unused argument")
  expect_false(any(c("GroupedBars", "StackedBars", "StackedAreas", "StepLines", "SmoothLines") %in% getNamespaceExports("PlotEngine")))
})

test_that("axis identity stays stable and canonical charts keep their geometry", {
  dt <- data.table::data.table(month = c("Jan", "Feb", "Mar"), revenue = c(10, 12, 9), margin = c(1, 1.5, 0.8), group = c("A", "A", "B"))
  chart <- Lines(dt, x = "month", y = c("revenue", "margin"), AxisParams = AxisParams(
    axis = c("y", "y", "x"), name = c("Revenue", "Margin", "Month"),
    position = c("left", "right", "bottom"), nameGap = 25
  ))
  option <- PlotOption(chart)
  y <- PlotEngine:::.vi_config_components(option$yAxis)
  expect_identical(vapply(y, function(a) a$name, character(1)), c("Revenue", "Margin"))
  series <- PlotEngine:::.vi_config_components(option$series)
  expect_identical(vapply(series, function(s) s$yAxisIndex, integer(1)), c(0L, 0L))
  routed <- Lines(dt, x = "month", y = c("revenue", "margin"), y_axis = c(0L, 1L), AxisParams = AxisParams(
    axis = c("y", "y"), id = c("rev", "mar"), name = c("Revenue", "Margin")
  ))
  routed_series <- PlotEngine:::.vi_config_components(PlotOption(routed)$series)
  expect_identical(vapply(routed_series, function(s) s$yAxisIndex, integer(1)), c(0L, 1L))
  updated <- Update(routed, AxisParams = AxisParams(axis = c("y", "y"), id = c("mar", "rev"), name = c("Profit", "Sales")))
  names <- vapply(PlotEngine:::.vi_config_components(PlotOption(updated)$yAxis), function(a) paste(a$id, a$name, sep = "="), character(1))
  expect_identical(names, c("rev=Sales", "mar=Profit"))
  expect_error(Update(routed, AxisParams = AxisParams(axis = "y", id = "missing", name = "Other")), "does not match")
  path <- tempfile(fileext = ".rds")
  Save(updated, path)
  opened <- Open(path)
  opened_names <- vapply(PlotEngine:::.vi_config_components(PlotOption(opened)$yAxis), function(a) paste(a$id, a$name, sep = "="), character(1))
  expect_identical(opened_names, names)
  direct <- Lines(dt, x = "month", y = "revenue", XAxisParams = XAxisParams(name = "Month"), YAxisParams = YAxisParams(name = "Revenue"))
  dopt <- PlotOption(direct)
  expect_identical(PlotEngine:::.vi_config_components(dopt$xAxis)[[1]]$name, "Month")
  expect_identical(PlotEngine:::.vi_config_components(dopt$yAxis)[[1]]$name, "Revenue")
  expect_error(Lines(dt, x = "month", y = "revenue", AxisParams = AxisParams(axis = "y", name = "A"), YAxisParams = YAxisParams(name = "B")), "both")
  grouped <- Bars(dt, x = "month", y = "revenue", group = "group", barGap = "10%")
  expect_identical(PlotEngine:::.vi_config_components(PlotOption(grouped)$series)[[1]]$barGap, "10%")
  stacked <- Bars(dt, x = "month", y = c("revenue", "margin"), stacked = TRUE)
  expect_true(all(vapply(PlotEngine:::.vi_config_components(PlotOption(stacked)$series), function(s) identical(s$stack, "supplied"), logical(1))))
  areas <- Areas(dt, x = "month", y = c("revenue", "margin"), stacked = TRUE)
  area_series <- PlotEngine:::.vi_config_components(PlotOption(areas)$series)
  expect_true(all(vapply(area_series, function(s) identical(s$type, "line") && identical(s$stack, "supplied"), logical(1))))
  expect_identical(PlotEngine:::.vi_config_components(PlotOption(Lines(dt, x = "month", y = "revenue", step = "end"))$series)[[1]]$step, "end")
  expect_true(isTRUE(PlotEngine:::.vi_config_components(PlotOption(Lines(dt, x = "month", y = "revenue", smooth = TRUE))$series)[[1]]$smooth))
})
