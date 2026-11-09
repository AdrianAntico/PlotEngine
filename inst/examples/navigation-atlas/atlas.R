# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public VI. These tables are display fixtures, not estimates.
# Navigation changes the visible window. It does not drop or recompute rows.
library(PlotEngine)
args <- commandArgs(trailingOnly = TRUE)
out <- if (length(args)) args[[1]] else tempfile("vi-nav-")
dir.create(out, recursive = TRUE, showWarnings = FALSE)

long <- data.table::data.table(x = 1:400, y = 50 + 15 * sin((1:400) / 18) + ((1:400) %% 7) * 0.4)
thin <- data.table::data.table(x = 1:8, y = 90:97)
negative <- data.table::data.table(x = 1:8, y = -97:-90)
mixed <- data.table::data.table(
  x = 1:48,
  a = sin((1:48) / 5) * 40,
  b = cos((1:48) / 7) * 25
)
short <- data.table::data.table(x = 1:3, y = c(4, 7, 6))
windowed <- data.table::data.table(x = 1:12, y = 90:101)

same_rows <- function(chart, table, columns) {
  prepared <- chart$prepared$data
  for (name in columns) {
    if (!isTRUE(all.equal(prepared[[name]], table[[name]]))) stop("rows changed: ", name, call. = FALSE)
  }
}

charts <- list(
  long_adaptive = Lines(long, "x", "y", TitleParams = TitleParams(text = "Supplied series")),
  thin_band = Lines(thin, "x", "y", TitleParams = TitleParams(text = "Thin band")),
  negative_band = Lines(negative, "x", "y", TitleParams = TitleParams(text = "Negative band")),
  both = Lines(mixed, "x", c("a", "b"), zoom = "both", TitleParams = TitleParams(text = "Both axes")),
  short_x = Lines(short, "x", "y", zoom = "x", TitleParams = TitleParams(text = "Explicit horizontal")),
  short_clean = Lines(short, "x", "y", TitleParams = TitleParams(text = "Short series")),
  authored = vi_navigate(Lines(windowed, "x", "y", zoom = "both", TitleParams = TitleParams(text = "Authored window")), x = c(10, 40), y = c(20, 70))
)

stopifnot(vi_viewport(charts$long_adaptive)$x$enabled)
stopifnot(vi_viewport(charts$short_clean)$x$enabled)
stopifnot(vi_viewport(charts$thin_band)$y$enabled)
stopifnot(isTRUE(vi_plot_option(charts$thin_band)$yAxis$scale))
stopifnot(vi_viewport(charts$both)$x$enabled && vi_viewport(charts$both)$y$enabled)
stopifnot(identical(vi_viewport(charts$both)$filterMode, "none"))
stopifnot(isTRUE(vi_viewport(charts$both)$displayOnly))
stopifnot(identical(tail(names(vi_plot_option(charts$short_x)$toolbox$feature), 1), "restore"))
stopifnot(identical(tail(names(vi_plot_option(charts$thin_band)$toolbox$feature), 1), "restore"))
view <- vi_viewport(charts$authored)
stopifnot(view$x$start == 10 && view$x$end == 40 && view$y$start == 20 && view$y$end == 70)
same_rows(charts$long_adaptive, long, c("x", "y"))
same_rows(charts$thin_band, thin, c("x", "y"))
same_rows(charts$authored, windowed, c("x", "y"))

for (name in names(charts)) vi_save(charts[[name]], file.path(out, paste0(name, ".html")))
vi_save(charts$authored, file.path(out, "authored.rds"))
reopened <- vi_open(file.path(out, "authored.rds"))
stopifnot(vi_viewport(reopened)$x$start == 10)
message("navigation atlas wrote ", out)
