test_that("Lines diagnoses an empty value axis and keeps partial gaps", {
  line <- function(v) Lines(data.table::data.table(day = seq_along(v), sales = v),
                           x = "day", y = "sales")
  expect_error(line(numeric()), "No rows")
  expect_error(line(c(NA_real_, NA_real_)), "no observed values")
  expect_error(line(c("low", "high")), "numeric")
  chart <- line(c(3, NA_real_, 4))
  expect_identical(chart$prepared$data$sales, c(3, NA_real_, 4))
  expect_identical(PlotOption(chart)$series[[1]]$encode$y, "sales")
})
