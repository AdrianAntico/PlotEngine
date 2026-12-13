test_that("styling a surface scale keeps its seriesIndex and supplied geometry", {
  d <- data.table::data.table(hour = c(6, 7, 6, 7), month = c(1, 1, 2, 2),
                              late = c(5, 12, 28, 50))
  before <- PlotOption(Surface3D(d, x = "hour", y = "month", z = "late"))
  after <- PlotOption(Surface3D(d, x = "hour", y = "month", z = "late",
    VisualMapParams = VisualMapParams(show = FALSE,
      InRangeParams = InRangeParams(color = c("#4339cb", "#ff5374")))))
  expect_identical(after$series[[1]]$data, before$series[[1]]$data)
  scale <- after$visualMap[[1]]
  expect_equal(scale$seriesIndex, 0)
  expect_equal(scale$dimension, 2)
  expect_equal(c(scale$min, scale$max), range(d$late))
  expect_false(scale$show)
  expect_equal(unname(unlist(scale$inRange$color)), c("#4339cb", "#ff5374"))
})
