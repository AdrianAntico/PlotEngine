test_that("Lines diagnoses an empty value axis and keeps partial gaps", {
  line <- function(v) Lines(data.table::data.table(day = seq_along(v), sales = v),
                           x = "day", y = "sales")
  expect_error(line(numeric()), "No rows")
  expect_error(line(c(NA, NA)), "no observed values")
  expect_warning(placeholder <- line(c(NA_real_, NA_real_)), "no observed values")
  expect_identical(placeholder$prepared$data$sales, c(NA_real_, NA_real_))
  fresh <- data.table::data.table(day = 1:2, sales = c(2, 4))
  expect_identical(PlotOption(Update(placeholder, data = fresh)), PlotOption(line(c(2, 4))))
  expect_error(line(c("low", "high")), "numeric")
  chart <- line(c(3, NA_real_, 4))
  expect_identical(chart$prepared$data$sales, c(3, NA_real_, 4))
  expect_identical(PlotOption(chart)$series[[1]]$encode$y, "sales")
})
