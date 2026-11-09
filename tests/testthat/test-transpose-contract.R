# .vi_coordinate_rows passes length-1 atomic scalars to data.table::transpose.
# That call is unchanged from 6b409c9. data.table 1.17.8 on R 4.5.2
# (x86_64-w64-mingw32) keeps integer, double, NA, Date, and scalar attributes.
# transpose() of bare atomic vectors promotes integers and is not this path.
# Declared dependency: data.table >= 1.14.0. No skip: a breaking transpose fails here.

test_that("grouped coordinates keep scalar types through data.table transpose", {
  rows <- PlotEngine:::.vi_coordinate_rows(1:3, c(1.1, NA_real_, 3.3))
  expect_length(rows, 3L)
  expect_identical(rows[[1]][[1]], 1L)
  expect_type(rows[[1]][[1]], "integer")
  expect_type(rows[[1]][[2]], "double")
  expect_identical(rows[[2]][[2]], NA_real_)
  expect_identical(rows[[3]][[1]], 3L)
  dates <- as.Date("2026-01-01") + 0:2
  dated <- PlotEngine:::.vi_coordinate_rows(dates, c(1.1, 2.2, 3.3))
  expect_s3_class(dated[[1]][[1]], "Date")
  expect_identical(dated[[2]][[1]], dates[[2]])
  expect_type(dated[[2]][[2]], "double")
  marked <- list(structure(1L, unit = "m"), structure(2L, unit = "m"))
  attributed <- PlotEngine:::.vi_coordinate_rows(marked, c(1.5, 2.5))
  expect_type(attributed[[1]][[1]], "integer")
  expect_identical(attr(attributed[[1]][[1]], "unit"), "m")
  expect_identical(attributed[[2]][[2]], 2.5)
  coordinates <- 0:1
  measures <- list(c(1L, NA_integer_), c(1.5, 2.5))
  wide <- data.table::transpose(c(
    list(unname(as.list(coordinates))),
    lapply(measures, function(column) unname(as.list(column)))
  ))
  expect_length(wide, 2L)
  expect_identical(wide[[1]][[1]], 0L)
  expect_identical(wide[[2]][[2]], NA_integer_)
  expect_type(wide[[2]][[2]], "integer")
  expect_type(wide[[1]][[3]], "double")
})
