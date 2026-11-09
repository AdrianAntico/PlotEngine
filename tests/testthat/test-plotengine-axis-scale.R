test_that("numeric Cartesian scale configuration preserves supplied values and bindings", {
    d <- data.table::data.table(x = c(1, 10, 100), y = c(2, 20, 200))
    c <- Lines(d, x = "x", y = "y", AxisParams = AxisParams(
      axis = "y",
      type = "log",
      logBase = 10,
    ))
    expect_equal(.vi_config_components(PlotOption(c)$yAxis)[[1]]$type, "log")
    changed <- Update(c, AxisParams = AxisParams(
      axis = "y",
      type = "value",
      min = 0,
      max = 250,
    ))
    changed_axis <- .vi_config_components(PlotOption(changed)$yAxis)[[1]]
    expect_equal(changed_axis$type, "value")
    expect_equal(changed_axis$min, 0)
    expect_identical(changed$prepared$data, c$prepared$data)
    f <- tempfile(fileext = ".rds")
    Save(changed, f)
    expect_equal(PlotOption(Open(f)), PlotOption(changed))
})
