# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
# Derived options may be reused. They must not outlive the inputs that produced them.

readings <- function(n = 4L) {
  i <- seq_len(n)
  open <- 40 + 14 * sin(i / 2.7) + i * 0.35
  close <- open + 3.2 * cos(i / 2.1)
  data.table::data.table(
    day = as.Date("2026-03-02") + i - 1L,
    open = open, close = close,
    low = pmin(open, close) - (0.6 + 0.4 * abs(sin(i))),
    high = pmax(open, close) + (0.5 + 0.5 * abs(cos(i / 2)))
  )
}

candle_open <- function(chart) vi_plot_option(chart)$series[[1]]$data[[1]][[2]]

test_that("a resolved chart does not keep a stale option after customization", {
  dt <- readings()
  chart <- .pe_family_engines$Candles(dt, "day", title = "Before")
  before <- vi_plot_option(chart)
  edited <- vi_customize(chart, title = "After")
  after <- vi_plot_option(edited)
  expect_identical(before$title$text, "Before")
  expect_identical(after$title$text, "After")
  expect_identical(vi_plot_option(edited)$title$text, "After")
  expect_identical(edited$prepared$data$open, dt$open)
  expect_equal(candle_open(edited), dt$open[[1]])
})

test_that("a theme change does not alter supplied candle values", {
  dt <- readings()
  chart <- .pe_family_engines$Candles(dt, "day")
  themed <- vi_customize(chart, theme = "midnight")
  expect_identical(themed$prepared$data$open, dt$open)
  expect_identical(themed$prepared$data$high, dt$high)
  expect_equal(candle_open(themed), dt$open[[1]])
})

test_that("a native series color stays authoritative and does not reset the window", {
  dt <- readings(30L)
  chart <- vi_navigate(.pe_family_engines$Candles(dt, "day", zoom = TRUE), x = c(15, 55))
  colored <- vi_customize(chart, native = list(series = list(list(itemStyle = list(color = "#112233")))))
  option <- vi_plot_option(colored)
  expect_identical(option$series[[1]]$itemStyle$color, "#112233")
  expect_identical(colored$prepared$data$open, dt$open)
  window <- vi_viewport(colored)$x
  expect_equal(window$start, 15)
  expect_equal(window$end, 55)
})

test_that("navigation does not change analytical rows", {
  dt <- readings()
  chart <- .pe_family_engines$Candles(dt, "day", zoom = TRUE)
  moved <- vi_navigate(chart, x = c(10, 40))
  expect_identical(moved$prepared$data$open, dt$open)
  expect_identical(moved$prepared$data$close, dt$close)
  expect_equal(vi_viewport(moved)$x$start, 10)
  expect_equal(vi_viewport(moved)$x$end, 40)
})

test_that("clearing an authored native background removes that override", {
  # The studio paper is stored in the authored native layer. Clearing that
  # layer removes the paper and the override together; the lower default remains.
  dt <- readings()
  chart <- .pe_family_engines$Candles(dt, "day")
  painted <- vi_customize(chart, native = list(backgroundColor = "#123456"))
  expect_identical(vi_plot_option(painted)$backgroundColor, "#123456")
  cleared <- vi_customize(painted, native = list(backgroundColor = vi_clear()))
  expect_identical(vi_plot_option(cleared)$backgroundColor, "#ffffff")
  expect_false(identical(vi_plot_option(cleared)$backgroundColor, "#123456"))
  expect_identical(cleared$prepared$data$open, dt$open)
})

test_that("an edited returned option cannot poison the next read", {
  chart <- .pe_family_engines$Candles(readings(), "day")
  option <- vi_plot_option(chart)
  option$series[[1]]$data[[1]][[2]] <- -999
  option$title$text <- "poison"
  fresh <- vi_plot_option(chart)
  expect_false(identical(fresh$series[[1]]$data[[1]][[2]], -999))
  expect_false(identical(fresh$title$text, "poison"))
  expect_equal(fresh$series[[1]]$data[[1]][[2]], candle_open(chart))
})

test_that("in-place prepared data is visible on the next option read", {
  dt <- readings()
  chart <- .pe_family_engines$Candles(dt, "day")
  before <- candle_open(chart)
  legal <- chart$prepared$data$low[[1]] + 0.05
  data.table::set(chart$prepared$data, 1L, "open", legal)
  expect_equal(candle_open(chart), legal)
  expect_false(identical(candle_open(chart), before))
  expect_equal(chart$prepared$data$open[[1]], legal)
})

test_that("a saved chart reopens from the authored specification, not a derived option", {
  chart <- vi_customize(
    .pe_family_engines$Candles(readings(), "day", title = "Kept"),
    native = list(title = list(textStyle = list(fontSize = 18)))
  )
  file <- tempfile(fileext = ".rds")
  vi_save(chart, file)
  saved <- readRDS(file)
  expect_null(saved$visualization$resolution)
  opened <- vi_open(file)
  expect_identical(opened$specification, chart$specification)
  expect_identical(vi_plot_option(opened), vi_plot_option(chart))
  fresh <- vi_plot_option(opened)
  expect_identical(fresh$title$text, "Kept")
  expect_identical(fresh$title$textStyle$fontSize, 18)
  expect_identical(fresh$title$subtext, vi_plot_option(chart)$title$subtext)
  expect_identical(opened$prepared$data$open, chart$prepared$data$open)
  unlink(file)
})

test_that("the returned chart option is still schema-checked", {
  chart <- .pe_family_engines$Candles(readings(), "day", title = "Before")
  before <- vi_plot_option(chart)$title$text
  expect_error(
    vi_customize(chart, native = list(title = list(text = c("a", "b")))),
    "CONFIG_INVALID"
  )
  expect_identical(vi_plot_option(chart)$title$text, before)
})

test_that("a repeated constructor reuses the option without sharing the data table", {
  dt <- readings(30L)
  first <- .pe_family_engines$Candles(dt, "day", zoom = TRUE)
  second <- .pe_family_engines$Candles(dt, "day", zoom = TRUE)
  expect_identical(vi_plot_option(first), vi_plot_option(second))
  expect_false(identical(data.table::address(first$prepared$data), data.table::address(second$prepared$data)))
  data.table::set(first$prepared$data, 1L, "open", first$prepared$data$low[[1]] + 0.05)
  expect_false(identical(second$prepared$data$open[[1]], first$prepared$data$open[[1]]))
})

test_that("one-branch edits match a full schema resolve", {
  env <- getFromNamespace(".vi_cfg_env", "PlotEngine")
  dt <- readings(30L)
  chart <- .pe_family_engines$Candles(dt, "day", zoom = TRUE)
  full <- function(expr) {
    env$force_resolve <- TRUE
    on.exit(env$force_resolve <- NULL)
    base::force(expr)
  }
  expect_identical(
    vi_plot_option(vi_customize(chart, title = "Only title")),
    vi_plot_option(full(vi_customize(chart, title = "Only title")))
  )
  expect_identical(
    vi_plot_option(vi_customize(chart, y_min = 0)),
    vi_plot_option(full(vi_customize(chart, y_min = 0)))
  )
  expect_identical(
    vi_plot_option(vi_customize(chart, native = list(series = list(list(itemStyle = list(color = "#112233")))))),
    vi_plot_option(full(vi_customize(chart, native = list(series = list(list(itemStyle = list(color = "#112233")))))))
  )
  expect_identical(
    vi_plot_option(vi_navigate(chart, x = c(10, 70))),
    vi_plot_option(full(vi_navigate(chart, x = c(10, 70))))
  )
  expect_identical(vi_plot_option(full(.pe_family_engines$Candles(dt, "day", zoom = TRUE))), vi_plot_option(chart))
})

test_that("repeated line, bar, and point charts reuse the option without sharing rows", {
  env <- getFromNamespace(".vi_cfg_env", "PlotEngine")
  line_dt <- data.table::data.table(x = 1:8, y = seq(1, 3, length.out = 8))
  bar_dt <- data.table::data.table(x = sprintf("c%02d", 1:6), y = 1:6)
  point_dt <- data.table::data.table(x = 1:8, y = seq(2, 5, length.out = 8))
  full <- function(expr) {
    env$force_resolve <- TRUE
    on.exit(env$force_resolve <- NULL)
    base::force(expr)
  }
  check <- function(build, column) {
    env$design_slot <- NULL
    env$design_slots <- NULL
    first <- build()
    second <- build()
    renamed <- build(title = "Other title")
    expect_identical(vi_plot_option(first), vi_plot_option(second))
    expect_false(identical(vi_plot_option(first)$title$text, vi_plot_option(renamed)$title$text))
    expect_false(identical(data.table::address(first$prepared$data), data.table::address(second$prepared$data)))
    current <- first$prepared$data[[column]][[1]]
    legal <- if (is.integer(current)) current + 1L else current + 0.25
    data.table::set(first$prepared$data, 1L, column, legal)
    expect_false(identical(second$prepared$data[[column]][[1]], legal))
    expect_identical(vi_plot_option(full(build())), vi_plot_option(second))
  }
  check(function(title = "Line") .pe_family_engines$Lines(line_dt, x = "x", y = "y", title = title), "y")
  check(function(title = "Bar") .pe_family_engines$Bars(bar_dt, x = "x", y = "y", title = title), "y")
  check(function(title = "Point") .pe_family_engines$Points(point_dt, x = "x", y = "y", title = title), "y")
})

test_that("a repeated forest reuses the option and does not share that option", {
  env <- getFromNamespace(".vi_cfg_env", "PlotEngine")
  dt <- data.table::data.table(
    label = sprintf("e%02d", 1:4),
    estimate = c(1, 2, 3, 4),
    lower = c(0.5, 1.5, 2.5, 3.5),
    upper = c(1.5, 2.5, 3.5, 4.5)
  )
  env$design_slot <- NULL
  env$design_slots <- NULL
  env$force_resolve <- TRUE
  on.exit(env$force_resolve <- NULL, add = TRUE)
  forced <- .pe_family_engines$Forest(dt, label = "label", estimate = "estimate", lower = "lower", upper = "upper")
  env$force_resolve <- NULL
  first <- .pe_family_engines$Forest(dt, label = "label", estimate = "estimate", lower = "lower", upper = "upper")
  second <- .pe_family_engines$Forest(dt, label = "label", estimate = "estimate", lower = "lower", upper = "upper")
  expect_identical(first$option, second$option)
  expect_identical(first$option, forced$option)
  first$option$title$text <- "poison"
  expect_false(identical(second$option$title$text, "poison"))
  expect_identical(second$option$series[[1]]$data, forced$option$series[[1]]$data)
})

test_that("several distinct charts stay cached together", {
  env <- getFromNamespace(".vi_cfg_env", "PlotEngine")
  env$design_slot <- NULL
  env$design_slots <- NULL
  env$force_resolve <- NULL
  lines <- data.table::data.table(x = 1:4, y = c(1, 2, 3, 4))
  bars <- data.table::data.table(x = c("a", "b", "c"), y = c(1, 2, 3))
  first <- .pe_family_engines$Lines(lines, x = "x", y = "y", title = "Held line")
  expect_true(length(env$design_slots) >= 1L)
  env$design_slots[[1L]]$chart$cache_mark <- "from-cache"
  .pe_family_engines$Bars(bars, x = "x", y = "y", title = "Held bar")
  expect_length(env$design_slots, 2L)
  second <- .pe_family_engines$Lines(lines, x = "x", y = "y", title = "Held line")
  expect_identical(second$cache_mark, "from-cache")
  expect_null(first$cache_mark)
  expect_false(identical(data.table::address(first$prepared$data), data.table::address(second$prepared$data)))
})
