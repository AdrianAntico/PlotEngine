test_that("constructing subsequent lines refreshes the theme's data range", {
  state <- getFromNamespace(".vi_cfg_env", "PlotEngine")
  old <- state$force_resolve
  on.exit(state$force_resolve <- old)
  line <- function(y) Lines(data.table::data.table(day=seq_along(y), units=y),
                            x="day", y="units", LabelParams=LabelParams(show=FALSE))
  original <- c(30.25, 33.5, 31.75, 39.25)
  state$force_resolve <- FALSE
  first <- line(original)
  for (y in list(original+2, original-10, c(NA,2.1,3.2,4.3), rep(12,4),
                 c(1,2,3,4)*1e9, original)) {
    state$force_resolve <- FALSE
    fast <- line(y)
    state$force_resolve <- TRUE
    oracle <- line(y)
    expect_identical(PlotOption(fast), PlotOption(oracle))
    expect_identical(fast$specification, oracle$specification)
    expect_identical(fast$prepared$data, oracle$prepared$data)
    bounds <- PlotOption(fast)$visualMap
    expect_equal(c(bounds$min,bounds$max),range(y,finite=TRUE))
  }
  state$force_resolve <- FALSE
  fast <- line(original+3)
  path <- tempfile(fileext=".rds")
  Save(fast,path)
  reopened <- Open(path)
  expect_identical(PlotOption(reopened),PlotOption(fast))
  expect_identical(PlotOption(Update(reopened, data=first$prepared$data)),PlotOption(Update(fast,data=first$prepared$data)))
  for (y in list(rep(NA_real_, 4), original)) {
    state$force_resolve <- FALSE
    fast <- line(y)
    state$force_resolve <- TRUE
    expect_identical(PlotOption(fast), PlotOption(line(y)))
  }
  expect_identical(first$prepared$data$units,original)
})
