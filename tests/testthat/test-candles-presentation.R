# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
# Candlestick presentation. The supplied OHLC tuple stays the scientific record.

axis_one <- function(axis) if (is.null(names(axis))) axis[[1L]] else axis

ohlc <- function(n = 6L, thin = FALSE) {
  day <- as.Date("2026-01-02") + seq_len(n) - 1L
  if (thin) {
    open <- 100 + seq_len(n) * 0.02
    close <- open + 0.01
    low <- open - 0.01
    high <- close + 0.01
  } else {
    open <- seq_len(n) + 10
    close <- open + rep(c(1, -1), length.out = n)
    low <- pmin(open, close) - 1
    high <- pmax(open, close) + 1
  }
  data.frame(day = day, open = open, close = close, low = low, high = high)
}

testthat::test_that("supplied OHLC tuple, order, and gaps stay exact", {
  p <- vi_prepare_data(ohlc(2), list(units = lapply(c("open", "close", "low", "high"), function(n) list(ref = vi_ref(n), unit = "USD"))))
  z <- vi_candlestick(p, "day")
  o <- vi_plot_option(z)
  testthat::expect_identical(o$series[[1]]$data[[1]], list(0L, 11, 12, 10, 13))
  testthat::expect_false(isTRUE(o$aria$decal$show))
  testthat::expect_false(grepl("periods are not filled", o$title$subtext, fixed = TRUE))
  testthat::expect_identical(o$title[["subtext",exact=TRUE]], "")
  testthat::expect_identical(as.character(o$xAxis[[1]]$data), c("2026-01-02", "2026-01-03"))
  testthat::expect_match(o$yAxis[[1]]$name, "USD", fixed = TRUE)
  testthat::expect_true(isTRUE(o$yAxis[[1]]$scale))
  bad <- ohlc(2)
  bad$low[1] <- 20
  testthat::expect_error(vi_candlestick(vi_prepare_data(bad), "day"), class = "vi_chart_error")
  gap <- ohlc(3)
  gap$close[2] <- NA_real_
  g <- vi_plot_option(vi_candlestick(vi_prepare_data(gap), "day"))
  testthat::expect_identical(as.character(g$xAxis[[1]]$data), as.character(gap$day))
  testthat::expect_true(all(is.na(unlist(g$series[[1]]$data[[2]][2:5]))))
  testthat::expect_identical(g$series[[1]]$data[[3]][[2]], gap$open[3])
  testthat::expect_identical(g$series[[1]]$data[[3]][[3]], gap$close[3])
  skipped <- ohlc(2)
  skipped$day[2] <- skipped$day[1] + 5
  kept <- vi_plot_option(vi_candlestick(vi_prepare_data(skipped), "day"))
  testthat::expect_length(kept$series[[1]]$data, 2L)
  dup <- ohlc(2)
  dup$day[2] <- dup$day[1]
  testthat::expect_error(vi_candlestick(vi_prepare_data(dup), "day"), class = "vi_chart_error")
})

testthat::test_that("theme tokens paint rise and fall and an explicit body color wins", {
  dt <- ohlc(4)
  studio <- vi_plot_option(.pe_family_engines$Candles(dt, "day", title = "Supplied OHLC"))
  nocturne <- vi_plot_option(.pe_family_engines$Candles(dt, "day", design = "nocturne"))
  ink <- vi_plot_option(.pe_family_engines$Candles(dt, "day", design = "ink"))
  testthat::expect_identical(studio$series[[1]]$itemStyle$color, vi_design_inspect(vi_designs(),"nocturne")$settings$colors[[3]])
  testthat::expect_identical(studio$series[[1]]$itemStyle$color0, vi_design_inspect(vi_designs(),"nocturne")$settings$colors[[2]])
  testthat::expect_identical(nocturne$series[[1]]$itemStyle$color, vi_design_inspect(vi_designs(),"nocturne")$settings$colors[[3]])
  testthat::expect_identical(nocturne$series[[1]]$itemStyle$color0, vi_design_inspect(vi_designs(),"nocturne")$settings$colors[[2]])
  testthat::expect_identical(ink$series[[1]]$itemStyle$color, "#FFFFFF")
  testthat::expect_identical(ink$series[[1]]$itemStyle$color0, "#223047")
  custom <- vi_plot_option(.pe_family_engines$Candles(dt, "day", native = list(series = list(list(itemStyle = list(color = "#112233", color0 = "#445566"))))))
  testthat::expect_identical(custom$series[[1]]$itemStyle$color, "#112233")
  testthat::expect_identical(custom$series[[1]]$itemStyle$color0, "#445566")
  testthat::expect_identical(custom$series[[1]]$data[[1]][[2]], studio$series[[1]]$data[[1]][[2]])
  testthat::expect_true(isTRUE(axis_one(studio$yAxis)$scale))
  testthat::expect_identical(studio$series[[1]]$barMaxWidth, "48%")
  testthat::expect_identical(axis_one(studio$xAxis)$nameLocation, "middle")
  testthat::expect_gte(axis_one(studio$xAxis)$nameGap, 36)
  testthat::expect_match(paste(as.character(studio$series[[1]]$tooltip$formatter), collapse = ""), "close above open", fixed = TRUE)
  testthat::expect_identical(studio$toolbox$feature$restore$title, "Reset view")
})

testthat::test_that("dense candles navigate and a short series does not gain a slider", {
  short <- vi_plot_option(.pe_family_engines$Candles(ohlc(6), "day"))
  ids <- vapply(short$dataZoom, function(z) if (is.character(z$id)) z$id else "", "")
  testthat::expect_false(any(startsWith(ids, "vi-adaptive-")))
  dense <- vi_plot_option(.pe_family_engines$Candles(ohlc(80), "day"))
  dense_ids <- vapply(dense$dataZoom, function(z) if (is.character(z$id)) z$id else "", "")
  testthat::expect_true(any(dense_ids == "vi-adaptive-slider"))
  testthat::expect_true(all(vapply(dense$dataZoom, function(z) identical(z$filterMode, "none"), logical(1))))
  testthat::expect_identical(length(dense$series[[1]]$data), 80L)
  testthat::expect_false(isTRUE(dense$aria$decal$show))
  testthat::expect_false(grepl("periods are not filled", dense$title$subtext, fixed = TRUE))
  shown <- vapply(dense$media, function(m) {
    is.list(m$query) && is.numeric(m$query$maxWidth) && m$query$maxWidth >= 1440 &&
      any(vapply(m$option$dataZoom, function(z) identical(z$id, "vi-adaptive-slider") && isTRUE(z$show), logical(1)))
  }, logical(1))
  testthat::expect_true(any(shown))
  testthat::expect_identical(axis_one(dense$xAxis)$nameLocation, "middle")
  testthat::expect_gte(axis_one(dense$xAxis)$nameGap, 56)
  quiet <- vi_plot_option(.pe_family_engines$Candles(ohlc(8), "day"))
  quiet_ids <- vapply(quiet$dataZoom, function(z) if (is.character(z$id)) z$id else "", "")
  testthat::expect_false(any(startsWith(quiet_ids, "vi-adaptive-")))
  forced <- vi_plot_option(.pe_family_engines$Candles(ohlc(3), "day", zoom = "y"))
  testthat::expect_true(any(vapply(forced$dataZoom, function(z) identical(z$yAxisIndex, 0) || identical(z$yAxisIndex, 0L), logical(1))))
  off <- vi_plot_option(.pe_family_engines$Candles(ohlc(80), "day", zoom = FALSE))
  testthat::expect_true(is.null(off$dataZoom) || !length(off$dataZoom))
  locked <- vi_plot_option(.pe_family_engines$Candles(ohlc(12, thin = TRUE), "day", native = list(yAxis = list(min = 90, max = 110))))
  locked_y <- vapply(locked$dataZoom, function(z) is.list(z) && !is.null(z$yAxisIndex) && is.null(z$xAxisIndex), logical(1))
  testthat::expect_false(any(locked_y))
  testthat::expect_identical(axis_one(locked$yAxis)$min, 90)
  thin <- vi_plot_option(.pe_family_engines$Candles(ohlc(12, thin = TRUE), "day"))
  thin_y <- vapply(thin$dataZoom, function(z) is.list(z) && !is.null(z$yAxisIndex), logical(1))
  testthat::expect_true(any(thin_y))
  wide <- .pe_family_engines$Candles(ohlc(4), "day", title = "Wide")
  other <- .pe_family_engines$Candles(ohlc(4), "day", title = "Other")
  changed <- vi_customize(wide, title = "Retitled")
  testthat::expect_identical(vi_plot_option(other)$title$text, "Other")
  testthat::expect_identical(vi_plot_option(changed)$title$text, "Retitled")
  testthat::expect_identical(vi_plot_option(changed)$series[[1]]$data[[1]][[2]], vi_plot_option(other)$series[[1]]$data[[1]][[2]])
})


testthat::test_that("Candles keep the default value heading beside the plot and retain native intent", {
 d<-ohlc(12)
 c<-Candles(d,x="day")
 o<-PlotOption(c);y<-axis_one(o$yAxis)
 testthat::expect_identical(y$nameLocation,"middle")
 testthat::expect_equal(y$nameGap,44)
 own<-Candles(d,x="day",AxisParams=AxisParams(
   axis = "y",
   nameLocation = "end",
   nameGap = 18,
 ))
 testthat::expect_identical(axis_one(PlotOption(own)$yAxis)$nameLocation,"end")
 testthat::expect_equal(axis_one(PlotOption(own)$yAxis)$nameGap,18)
 testthat::expect_identical(PlotOption(own)$series,o$series)
})
