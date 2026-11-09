# Grouped rows are zipped with column[[i]]. data.table::transpose() of the
# same list columns promotes storage before 1.16, and list.cols=TRUE still
# drops scalar attributes. Declared dependency remains data.table >= 1.14.0.
# The version matrix is tests/datatable-compat/run.R.

test_that("grouped coordinates keep scalar types through the column zip", {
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
  wide <- PlotEngine:::.vi_zip_columns(c(list(coordinates), measures))
  expect_error(PlotEngine:::.vi_zip_columns(list(1:2, 1)), "share one length")
  expect_false(grepl("transpose", paste(deparse(PlotEngine:::.vi_coordinate_rows), collapse = "\n"), fixed = TRUE))
  expect_false(grepl("transpose", paste(deparse(PlotEngine:::.vi_zip_columns), collapse = "\n"), fixed = TRUE))
  expect_length(wide, 2L)
  expect_identical(wide[[1]][[1]], 0L)
  expect_identical(wide[[2]][[2]], NA_integer_)
  expect_type(wide[[2]][[2]], "integer")
  expect_type(wide[[1]][[3]], "double")
})

test_that("grouped numeric and Date lines keep storage through the public constructor", {
  numeric_rows <- data.table::data.table(
    g = rep(c("a", "b"), each = 3),
    x = rep(1:3, 2),
    y = c(1.1, NA_real_, 3.3, 4.4, 5.5, 6.6)
  )
  chart <- Lines(numeric_rows, x = "x", y = "y", group = "g")
  expect_s3_class(chart, "vi_visualization")
  points <- PlotOption(chart)$series[[1]]$data
  expect_length(PlotOption(chart)$series, 2L)
  expect_identical(points[[1]][[1]], 1L)
  expect_type(points[[1]][[1]], "integer")
  expect_identical(points[[2]][[2]], NA_real_)
  dated <- data.table::data.table(
    g = rep(c("a", "b"), each = 3),
    x = rep(as.Date("2026-01-01") + 0:2, 2),
    y = as.numeric(1:6)
  )
  chart <- Lines(dated, x = "x", y = "y", group = "g")
  points <- PlotOption(chart)$series[[1]]$data
  expect_length(PlotOption(chart)$series, 2L)
  expect_s3_class(points[[2]][[1]], "Date")
  expect_identical(points[[2]][[1]], as.Date("2026-01-02"))
  expect_identical(points[[1]][[1]], as.Date("2026-01-01"))
  precise <- data.table::data.table(
    g = c("a", "a"),
    x = c(1, 2),
    y = c(1.2345678901234567e-20, .Machine$double.xmin)
  )
  points <- PlotOption(Lines(precise, x = "x", y = "y", group = "g"))$series[[1]]$data
  expect_identical(points[[1]][[2]], 1.2345678901234567e-20)
  expect_identical(points[[2]][[2]], .Machine$double.xmin)
  stamped <- as.POSIXct(c("2026-01-01 00:00:00", "2026-01-01 01:00:00"), tz = "UTC")
  clock <- data.table::data.table(g = c("a", "a"), x = stamped, y = c(1, 2))
  points <- PlotOption(Lines(clock, x = "x", y = "y", group = "g"))$series[[1]]$data
  expect_s3_class(points[[1]][[1]], "POSIXct")
  expect_identical(points[[2]][[1]], stamped[[2]])
})

test_that("the data.table matrix covers every declared archive when asked", {
  if (!identical(Sys.getenv("PE_DATATABLE_MATRIX", unset = ""), "1")) {
    skip("Set PE_DATATABLE_MATRIX=1 to run tests/datatable-compat/run.R")
  }
  script <- normalizePath(file.path(testthat::test_path("..", ".."), "tests", "datatable-compat", "run.R"), winslash = "/", mustWork = TRUE)
  out <- system2(file.path(R.home("bin"), "Rscript"), script, stdout = TRUE, stderr = TRUE)
  expect_true(any(grepl("^MATRIX_ALL_OK$", out)), info = paste(tail(out, 40), collapse = "\n"))
})
