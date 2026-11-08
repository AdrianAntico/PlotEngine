test_that("numeric Cartesian scale configuration preserves supplied values and bindings", {
    d <- data.table::data.table(x = c(1, 10, 100), y = c(2, 20, 200))
    c <- Lines(d, x = "x", y = "y", AxisParams = AxisParams(
      axis = "y",
      type = "log",
      logBase = 10,
    ))
    expect_equal(PlotOption(c)$yAxis[[1]]$type, "log")
    changed <- Update(c, AxisParams = AxisParams(
      axis = "y",
      type = "value",
      min = 0,
      max = 250,
    ))
    expect_equal(PlotOption(changed)$yAxis[[1]]$type, "value")
    expect_equal(PlotOption(changed)$yAxis[[1]]$min, 0)
    expect_identical(changed$prepared$data, c$prepared$data)
    f <- tempfile(fileext = ".rds")
    Save(changed, f)
    expect_equal(PlotOption(Open(f)), PlotOption(changed))
})
