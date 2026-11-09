# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. These tables are supplied fixtures, not estimates.
# The chart does not fill a skipped day, add a candle, or compute a return.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- if (length(args)) args[[1]] else tempfile("vi-candles-")
dir.create(out, recursive = TRUE, showWarnings = FALSE)

readings <- function(n) {
  i <- seq_len(n)
  open <- 40 + 14 * sin(i / 2.7) + i * 0.35
  close <- open + 3.2 * cos(i / 2.1)
  low <- pmin(open, close) - (0.6 + 0.4 * abs(sin(i)))
  high <- pmax(open, close) + (0.5 + 0.5 * abs(cos(i / 2)))
  data.table::data.table(
    day = as.Date("2026-03-02") + i - 1L,
    open = open, close = close, low = low, high = high
  )
}
same_rows <- function(chart, table) {
  prepared <- chart$prepared$data
  if (!identical(nrow(prepared), nrow(table))) stop("row count changed", call. = FALSE)
  for (name in c("open", "close", "low", "high")) {
    if (!isTRUE(all.equal(prepared[[name]], table[[name]]))) stop("rows changed: ", name, call. = FALSE)
  }
}
axis_one <- function(axis) if (is.null(names(axis))) axis[[1L]] else axis

base <- readings(18L)
dense_dt <- readings(96L)
sparse_dt <- readings(5L)
thin_dt <- data.table::data.table(
  day = as.Date("2026-03-02") + seq_len(12L) - 1L,
  open = 100 + seq_len(12L) * 0.04,
  close = 100.02 + seq_len(12L) * 0.04,
  low = 99.98 + seq_len(12L) * 0.04,
  high = 100.06 + seq_len(12L) * 0.04
)
gap_dt <- readings(14L)
gap_dt$close[6L] <- NA_real_
gap_dt$day[10:nrow(gap_dt)] <- gap_dt$day[10:nrow(gap_dt)] + 3L
span <- diff(range(base$low, base$high))
peak <- max(abs(range(base$low, base$high)))
if (span / peak < 0.25) stop("minimal fixture became a thin band; widen it", call. = FALSE)

themes <- c("studio", "nocturne", "editorial", "aurora", "copper", "ink")
charts <- list(minimal = Candles(base, "day"))
for (theme in themes) charts[[paste0("theme-", theme)]] <- Candles(base, "day", design = theme)
charts$dense <- Candles(dense_dt, "day")
charts$sparse <- Candles(sparse_dt, "day")
charts$gap <- Candles(gap_dt, "day")
charts$thin <- Candles(thin_dt, "day")
rng <- range(dense_dt$low, dense_dt$high)
charts$custom <- Candles(
  dense_dt, "day",
  TitleParams = TitleParams(text = "Supplied readings"),
  zoom = "both",
  font_family = "Georgia",
  viewport = list(x = c(30, 70)),
  native = list(
    yAxis = list(min = floor(rng[[1L]]) - 1, max = ceiling(rng[[2L]]) + 1),
    series = list(list(itemStyle = list(
      color = "#145C4A", color0 = "#8C3A4E",
      borderColor = "#145C4A", borderColor0 = "#8C3A4E"
    )))
  )
)
prepared <- vi_prepare_data(base, list(units = lapply(c("open", "close", "low", "high"), function(name) {
  list(ref = vi_ref(name), unit = "USD")
})))
charts$units <- Candles(prepared, "day", TitleParams = TitleParams(text = "Supplied OHLC"))
charts$authored <- vi_navigate(Candles(dense_dt, "day", zoom = "x", TitleParams = TitleParams(text = "Authored window")), x = c(30, 70))

minimal_option <- vi_plot_option(charts$minimal)
stopifnot(identical(axis_one(minimal_option$yAxis)$scale, TRUE))
stopifnot(identical(minimal_option$series[[1L]]$itemStyle$color, "#128C83"))
stopifnot(identical(minimal_option$series[[1L]]$itemStyle$color0, "#E58B42"))
stopifnot(identical(minimal_option$series[[1L]]$barMaxWidth, "58%"))
stopifnot(identical(as.numeric(charts$minimal$display$height), 580))
stopifnot(!vi_viewport(charts$minimal)$y$enabled)
stopifnot(vi_viewport(charts$dense)$x$enabled)
stopifnot(!vi_viewport(charts$dense)$y$enabled)
dense_option <- vi_plot_option(charts$dense)
dense_shown <- any(vapply(dense_option$media, function(m) {
  is.list(m$query) && is.numeric(m$query$maxWidth) && m$query$maxWidth >= 1440 &&
    any(vapply(m$option$dataZoom, function(z) identical(z$id, "vi-adaptive-slider") && isTRUE(z$show), logical(1)))
}, logical(1)))
stopifnot(dense_shown)
stopifnot(!isTRUE(dense_option$aria$decal$show))
stopifnot(!grepl("periods are not filled", dense_option$title$subtext, fixed = TRUE))
stopifnot(axis_one(dense_option$xAxis)$nameGap >= 56)
stopifnot(!vi_viewport(charts$sparse)$x$enabled)
stopifnot(vi_viewport(charts$thin)$y$enabled)
stopifnot(identical(vi_plot_option(charts[["theme-nocturne"]])$series[[1L]]$itemStyle$color, "#5DE4C7"))
stopifnot(identical(vi_plot_option(charts[["theme-ink"]])$series[[1L]]$itemStyle$color, "#FFFFFF"))
stopifnot(identical(vi_plot_option(charts$custom)$series[[1L]]$itemStyle$color, "#145C4A"))
stopifnot(identical(axis_one(vi_plot_option(charts$custom)$yAxis)$min, floor(rng[[1L]]) - 1))
stopifnot(vi_viewport(charts$custom)$x$start == 30 && vi_viewport(charts$custom)$x$end == 70)
stopifnot(identical(vi_viewport(charts$custom)$filterMode, "none"))
stopifnot(grepl("USD", axis_one(vi_plot_option(charts$units)$yAxis)$name, fixed = TRUE))
stopifnot(identical(length(vi_plot_option(charts$gap)$series[[1L]]$data), 14L))
gap_row <- vi_plot_option(charts$gap)$series[[1L]]$data[[6L]]
stopifnot(all(is.na(unlist(gap_row[2:5]))))
stopifnot(isTRUE(all.equal(charts$gap$prepared$data$open[6L], gap_dt$open[6L])))
stopifnot(vi_viewport(charts$authored)$x$start == 30)
same_rows(charts$minimal, base)
same_rows(charts$dense, dense_dt)
same_rows(charts$gap, gap_dt)
other <- Candles(base, "day", TitleParams = TitleParams(text = "Other"))
changed <- vi_customize(charts$minimal, title = "Retitled")
stopifnot(identical(vi_plot_option(other)$title$text, "Other"))
stopifnot(identical(vi_plot_option(changed)$series[[1L]]$data[[1L]][[2L]], minimal_option$series[[1L]]$data[[1L]][[2L]]))

big <- readings(2000L)
elapsed <- system.time(vi_plot_option(Candles(big, "day")))
message("2000-row construct+option seconds: ", sprintf("%.3f", elapsed[["elapsed"]]))

for (name in names(charts)) vi_save(charts[[name]], file.path(out, paste0(name, ".html")))
vi_save(charts$authored, file.path(out, "authored.rds"))
reopened <- vi_open(file.path(out, "authored.rds"))
stopifnot(vi_viewport(reopened)$x$start == 30)
stopifnot(isTRUE(all.equal(reopened$prepared$data$open, dense_dt$open)))
message("candles atlas wrote ", out)
